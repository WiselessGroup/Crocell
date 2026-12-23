// Package daemon is the Core service behind crocelld: it owns subscriptions,
// settings and the running engine, and speaks the crocell.v1 API.
//
// On desktop it runs inside the privileged crocelld process and the client
// talks to it over a local socket. The same type can be embedded in a mobile
// VPN service later.
package daemon

import (
	"context"
	"errors"
	"fmt"
	"log"
	"maps"
	"net"
	"net/http"
	"path/filepath"
	"slices"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/component/dialer"
	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
	"google.golang.org/protobuf/types/known/timestamppb"

	pb "git.wiseless.net/fureunoir/crocell/core/api/crocellv1"
	"git.wiseless.net/fureunoir/crocell/core/diagnose"
	"git.wiseless.net/fureunoir/crocell/core/engine"
	"git.wiseless.net/fureunoir/crocell/core/geo"
	"git.wiseless.net/fureunoir/crocell/core/internal/version"
	"git.wiseless.net/fureunoir/crocell/core/killswitch"
	"git.wiseless.net/fureunoir/crocell/core/probe"
	"git.wiseless.net/fureunoir/crocell/core/procs"
	"git.wiseless.net/fureunoir/crocell/core/subscription"
)

// Engine is the part of core/engine the service drives. Tests swap it.
type Engine interface {
	Start(engine.Options) error
	Stop()
	Select(name string) error
	Traffic() engine.Traffic
	// Current names the node in use, which with AutoNode the engine picks.
	Current() string
}

type realEngine struct{}

func (realEngine) Start(o engine.Options) error { return engine.Start(o) }
func (realEngine) Stop()                        { engine.Stop() }
func (realEngine) Select(name string) error     { return engine.Select(name) }
func (realEngine) Traffic() engine.Traffic      { return engine.CurrentTraffic() }
func (realEngine) Current() string              { return engine.Current() }

// Config sets the service up. Only StateDir is required.
type Config struct {
	StateDir string
	Engine   Engine                // default: mihomo
	Fetcher  *subscription.Fetcher // default: plain HTTP
	// Direct fetches a subscription past the tunnel when the tunnel does not
	// work. Default: through mihomo's dialer, which keeps off TUN.
	Direct *http.Client
	Probe  func(ctx context.Context, proxy map[string]any) probe.Result // default: probe.Node
	// Check tests the live path while connected: through TUN or the mixed
	// port. full adds the bulk download that shows a provider cutting the
	// connection; it runs once per connection. Default: probe.System /
	// probe.ViaProxy.
	Check func(ctx context.Context, mode pb.TunnelMode, port int, full bool) probe.Result
	// Diagnose looks past the tunnel once the live check failed twice in a
	// row. Default: diagnose.Run through mihomo's dialer, which keeps off TUN.
	Diagnose func(ctx context.Context, node, nodeType string) diagnose.Report
	// GeoClient fetches geoip.dat / geosite.dat. Default: plain HTTP.
	GeoClient *http.Client
	// CheckInterval is how often a live connection is re-checked. One small
	// HTTPS request: cheap, and it is how "it silently stopped working"
	// turns into a notification. Default: DefaultCheckInterval.
	CheckInterval time.Duration
	// Tun builds the interface where the OS owns it (Android's VpnService).
	// With it every connection is a tunnel: there is no system proxy mode.
	Tun TunProvider
	// Programs lists what program rules can name. Default: running
	// processes. Android passes its installed apps.
	Programs func() ([]procs.Process, error)
	// Package is the app's own package, kept out of its tunnel (Android).
	Package string
	// StateKey encrypts the state when the platform keeps the key (the
	// Android Keystore). Default: see crypt.go.
	StateKey []byte
	// ReconnectDelay is how long settings must stay unchanged before a live
	// connection picks them up. Adding three rules in a row restarts the
	// tunnel once, not three times. Default: DefaultReconnectDelay.
	ReconnectDelay time.Duration
	// Shutdown ends the process, for "quit completely". Nil where the service
	// is not ours to stop: the core inside the Android app.
	Shutdown func()
	// Firewall holds the Kill Switch rules. Nil: there is no Kill Switch here
	// (Android, and every test that doesn't bring a fake).
	Firewall killswitch.Firewall
	// Now is the clock node usage is counted by. Default: time.Now.
	Now func() time.Time
}

const (
	DefaultCheckInterval  = 2 * time.Minute
	DefaultReconnectDelay = 1500 * time.Millisecond
)

func realDiagnose(ctx context.Context, node, nodeType string) diagnose.Report {
	return diagnose.Run(ctx, diagnose.Env{
		Dial: func(ctx context.Context, network, addr string) (net.Conn, error) {
			return dialer.DialContext(ctx, network, addr)
		},
		Node:    node,
		NodeUDP: udpNode(nodeType),
	})
}

// udpNode: QUIC and WireGuard, where a TCP connect to the port means nothing.
func udpNode(t string) bool {
	switch t {
	case "hysteria", "hysteria2", "tuic", "wireguard", "amneziawg":
		return true
	}
	return false
}

func realCheck(ctx context.Context, mode pb.TunnelMode, port int, full bool) probe.Result {
	if mode == pb.TunnelMode_TUNNEL_MODE_TUN {
		return probe.System(ctx, full)
	}
	return probe.ViaProxy(ctx, port, full)
}

type Service struct {
	pb.UnimplementedCoreServer

	store     store
	homeDir   string
	eng       Engine
	fetcher   *subscription.Fetcher
	direct    *http.Client // see Config.Direct
	probe     func(context.Context, map[string]any) probe.Result
	check     func(context.Context, pb.TunnelMode, int, bool) probe.Result
	every     time.Duration // live check interval
	settle    time.Duration // see Config.ReconnectDelay
	askAgain  time.Duration // see askAgain
	tun       TunProvider   // Android only
	programs  func() ([]procs.Process, error)
	diagnoser func(ctx context.Context, node, nodeType string) diagnose.Report
	pkg       string
	shutdown  func()
	now       func() time.Time
	fw        killswitch.Firewall

	// op serialises connect/disconnect/reconfigure, which can take seconds
	// (TUN setup). mu guards the fields below and is never held across them.
	op sync.Mutex

	mu      sync.Mutex
	st      *state
	conn    connection
	probes  map[string]*pb.ProbeResult // by node id
	changed chan struct{}              // closed and replaced on every change

	stopChecks context.CancelFunc // ends the running check loop, if any
	reconnect  *time.Timer        // pending pick-up of new settings
	usageSaved time.Time          // when node usage last reached the disk
	fwUp       bool               // the Kill Switch rules are in place
	quitting   bool               // Shutdown was called
	closed     bool               // Close was called

	revision uint64               // grows with every subscription fetched
	retryAt  map[string]time.Time // by subscription id, after a failed refresh
	healed   time.Time            // when followRefreshLocked last reconnected

	geo      *geo.Manager
	geoMu    sync.Mutex // one update at a time
	geoBusy  bool       // guarded by mu
	geoError string     // guarded by mu
}

type connection struct {
	state  pb.ConnectionState
	subID  string
	nodeID string
	since  time.Time
	err    string
	mode   pb.TunnelMode
	port   int

	nodes    []storedNode // what the engine was started with
	nodeName string       // of nodeID, for when a refresh takes the node away
	failing  bool         // the last live check did not pass

	counted time.Time // node usage is counted up to here
	auto    bool      // the engine moves between nodes by itself

	check    *pb.ProbeResult
	checking bool
}

// New loads saved state. Nothing connects until a client asks.
func New(cfg Config) (*Service, error) {
	if cfg.StateDir == "" {
		return nil, errors.New("daemon: no state dir")
	}
	s := &Service{
		store:     store{dir: cfg.StateDir},
		homeDir:   filepath.Join(cfg.StateDir, "engine"),
		eng:       cfg.Engine,
		fetcher:   cfg.Fetcher,
		direct:    cfg.Direct,
		retryAt:   map[string]time.Time{},
		probe:     cfg.Probe,
		probes:    map[string]*pb.ProbeResult{},
		changed:   make(chan struct{}),
		conn:      connection{state: pb.ConnectionState_CONNECTION_STATE_DISCONNECTED},
		tun:       cfg.Tun,
		programs:  cfg.Programs,
		diagnoser: cfg.Diagnose,
		pkg:       cfg.Package,
		shutdown:  cfg.Shutdown,
		now:       cfg.Now,
		fw:        cfg.Firewall,
	}
	if s.now == nil {
		s.now = time.Now
	}
	if s.eng == nil {
		s.eng = realEngine{}
	}
	if s.fetcher == nil {
		s.fetcher = &subscription.Fetcher{}
		if s.fw != nil {
			s.fetcher.Client = s.ownClient(30 * time.Second)
		}
	}
	if s.direct == nil {
		s.direct = directClient()
	}
	if s.probe == nil {
		s.probe = probe.Node
	}
	if s.programs == nil {
		s.programs = procs.List
	}
	s.check = cfg.Check
	if s.check == nil {
		s.check = realCheck
	}
	if s.diagnoser == nil {
		s.diagnoser = realDiagnose
	}
	s.every = cfg.CheckInterval
	if s.every <= 0 {
		s.every = DefaultCheckInterval
	}
	s.askAgain = askAgain
	s.settle = cfg.ReconnectDelay
	if s.settle <= 0 {
		s.settle = DefaultReconnectDelay
	}

	sealer, err := newSealer(cfg.StateDir, cfg.StateKey)
	if err != nil {
		return nil, err
	}
	s.store.sealer = sealer
	s.geo = &geo.Manager{Dir: s.homeDir, Client: cfg.GeoClient}
	if s.geo.Client == nil && s.fw != nil {
		s.geo.Client = s.ownClient(2 * time.Minute)
	}

	st, err := s.store.load()
	if err != nil {
		return nil, err
	}
	if s.tun != nil && !st.MobileModeSet {
		st.Settings.TunnelMode = "tun"
		st.MobileModeSet = true
		if err := s.store.save(st); err != nil {
			return nil, err
		}
	}
	s.st = st
	// Before anything else: a crash may have left rules behind, and a reboot
	// took them away. Nothing to come back to means nothing to wait for.
	if st.Wanted && s.findSubLocked(st.Last.SubscriptionID) == nil {
		st.Wanted = false
	}
	if err := s.syncFirewall(); err != nil {
		log.Printf("crocelld: Kill Switch: %v", err)
	}
	return s, nil
}

// Close disconnects. Called when the daemon shuts down.
func (s *Service) Close() {
	s.op.Lock()
	defer s.op.Unlock()
	s.mu.Lock()
	s.closed = true
	s.endChecksLocked()
	if s.reconnect != nil {
		s.reconnect.Stop()
	}
	s.countUsageLocked()
	if err := s.store.save(s.st); err != nil {
		log.Printf("crocelld: save state: %v", err)
	}
	quitting := s.quitting
	s.mu.Unlock()
	s.eng.Stop()
	if s.tun != nil {
		s.tun.Close()
	}
	// Any other way out leaves the rules up: this is what they are for.
	if quitting {
		if err := s.syncFirewall(); err != nil {
			log.Printf("crocelld: Kill Switch: %v", err)
		}
	}
}

// notifyLocked wakes every WatchStatus stream. Caller holds mu.
func (s *Service) notifyLocked() {
	close(s.changed)
	s.changed = make(chan struct{})
}

func (s *Service) setConn(c connection) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.setConnLocked(c)
}

func (s *Service) setConnLocked(c connection) {
	s.endChecksLocked()
	s.countUsageLocked()
	if c.state == pb.ConnectionState_CONNECTION_STATE_CONNECTED {
		c.counted = s.now()
	}
	s.conn = c
	s.notifyLocked()
}

func (s *Service) endChecksLocked() {
	if s.stopChecks != nil {
		s.stopChecks()
		s.stopChecks = nil
	}
}

// startChecksLocked checks the live connection now and then every
// CheckInterval, until the connection changes. Caller holds mu.
func (s *Service) startChecksLocked() {
	s.endChecksLocked()
	ctx, cancel := context.WithCancel(context.Background())
	s.stopChecks = cancel
	mode, port, nodeID := s.conn.mode, s.conn.port, s.conn.nodeID

	go func() {
		failed := 0
		// 64 KB every two minutes would be about 2 MB an hour of mobile
		// data, so the bulk download runs once per connection, when the
		// provider cuts it right after connecting. It repeats only while
		// the node stays cut, to see it come back, and then at the normal
		// pace rather than the quick one for a node that is down.
		full := true
		var diag *pb.ProbeResult // what diagnose found, kept until it works again
		var why pb.Verdict       // diagnose's own word, before the traffic is blamed
		var asked time.Time      // when the subscription was last asked why
		for {
			s.mu.Lock()
			if ctx.Err() != nil {
				s.mu.Unlock()
				return
			}
			s.followAutoNodeLocked()
			s.conn.checking = true
			s.notifyLocked()
			s.mu.Unlock()

			res := s.check(ctx, mode, port, full)
			full = res.Cut || (full && res.Err != nil) // a failed trace never got to the bulk part
			r := toProtoProbe(nodeID, res)
			switch {
			case r.GetError() == "":
				diag = nil
			case r.GetCut():
				// The check itself found out why. The provider may have moved
				// the node to get round it.
				if failed > 0 && time.Since(asked) >= s.askAgain {
					asked = time.Now()
					s.recheckSubscription(ctx, true)
				}
			case failed == 1 && diag == nil:
				// The second failure in a row is the one people hear about:
				// look past the tunnel once, so they hear why. The provider
				// is asked as well: it knows about limits and new keys.
				asked = time.Now()
				fresh := make(chan bool, 1)
				go func() { fresh <- s.recheckSubscription(ctx, true) }()
				diag = s.diagnose(ctx)
				why = diag.Verdict
				diag.Verdict = s.blameTraffic(why, <-fresh)
			case diag != nil && time.Since(asked) >= s.askAgain:
				asked = time.Now()
				diag.Verdict = s.blameTraffic(why, s.recheckSubscription(ctx, true))
			}
			if diag != nil && !r.GetCut() {
				r.Verdict, r.OtherTools = diag.GetVerdict(), diag.GetOtherTools()
			}
			if r.GetError() != "" {
				log.Printf("crocelld: live check: %s", r.GetError())
			}

			s.mu.Lock()
			if ctx.Err() != nil {
				s.mu.Unlock()
				return
			}
			wait := s.every
			switch {
			case r.GetError() == "":
				failed = 0
				if s.conn.check.GetVerdict() == pb.Verdict_VERDICT_NO_TRAFFIC {
					// There is traffic again: show how much.
					go s.recheckSubscription(ctx, false)
				}
			case failed == 0:
				// Right after a (re)connect the tunnel may still be settling.
				// Look again shortly before telling anyone it is down.
				failed++
				wait = min(recheckDelay, s.every)
				s.conn.failing = true
				s.mu.Unlock()
				if !sleep(ctx, wait) {
					return
				}
				continue
			case r.GetCut():
				failed++
			default:
				// Down: keep looking often, so recovery shows up soon too.
				failed++
				wait = min(downCheckInterval, s.every)
			}
			s.countUsageLocked()
			s.saveUsageSoonLocked()
			s.conn.check, s.conn.checking, s.conn.failing = r, false, r.GetError() != ""
			s.notifyLocked()
			s.mu.Unlock()

			if !sleep(ctx, wait) {
				return
			}
		}
	}()
}

const (
	recheckDelay      = 3 * time.Second
	downCheckInterval = 20 * time.Second
)

// diagnose looks past the tunnel at why the live connection does not work.
func (s *Service) diagnose(ctx context.Context) *pb.ProbeResult {
	s.mu.Lock()
	var node, typ string
	if sub := s.findSubLocked(s.conn.subID); sub != nil {
		nodes := sub.Nodes
		n, ok := sub.node(s.conn.nodeID)
		if !ok { // a refresh took it away, and it still runs
			nodes = s.conn.nodes
			if i := slices.IndexFunc(nodes, func(x storedNode) bool { return x.Name == s.conn.nodeName }); i >= 0 {
				n, ok = nodes[i], true
			}
		}
		if ok {
			entry := entryHop(nodes, n.Proxy)
			server, _ := entry["server"].(string)
			typ, _ = entry["type"].(string)
			if port, ok := entry["port"]; ok && server != "" {
				node = net.JoinHostPort(server, fmt.Sprint(port))
			}
		}
	}
	// Android shows no other app's processes, and runs one VPN at a time.
	desktop := s.tun == nil
	s.mu.Unlock()

	rep := s.diagnoser(ctx, node, typ)
	out := &pb.ProbeResult{Verdict: verdictToProto(rep.Verdict)}
	if desktop {
		if list, err := s.programs(); err == nil {
			names := make([]string, len(list))
			for i, p := range list {
				names[i] = p.Name
			}
			out.OtherTools = diagnose.OtherTools(names)
		}
	}
	log.Printf("crocelld: diagnosis: %s (%s); alongside: %v", rep.Verdict, rep.Detail, out.OtherTools)
	return out
}

func verdictToProto(v diagnose.Verdict) pb.Verdict {
	switch v {
	case diagnose.NoInternet:
		return pb.Verdict_VERDICT_NO_INTERNET
	case diagnose.Whitelist:
		return pb.Verdict_VERDICT_WHITELIST
	case diagnose.NodeBlocked:
		return pb.Verdict_VERDICT_NODE_BLOCKED
	case diagnose.NodeDown:
		return pb.Verdict_VERDICT_NODE_DOWN
	case diagnose.Intercepted:
		return pb.Verdict_VERDICT_INTERCEPTED
	}
	return pb.Verdict_VERDICT_UNSPECIFIED
}

// sleep waits d, or reports false when ctx ends first.
func sleep(ctx context.Context, d time.Duration) bool {
	t := time.NewTimer(d)
	defer t.Stop()
	select {
	case <-ctx.Done():
		return false
	case <-t.C:
		return true
	}
}

// ---------- State ----------

func (s *Service) GetStatus(context.Context, *pb.GetStatusRequest) (*pb.Status, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.followAutoNodeLocked()
	return s.statusLocked(), nil
}

// followAutoNodeLocked notices that the engine moved to another node. It has no
// way of telling us, so whoever is about to report the node looks first. The new
// node becomes the one to resume, and its check starts over.
func (s *Service) followAutoNodeLocked() {
	c := &s.conn
	if !c.auto || c.state != pb.ConnectionState_CONNECTION_STATE_CONNECTED {
		return
	}
	// The engine knows the names it was started with. In the subscription
	// they may belong to other nodes by now.
	name := s.eng.Current()
	if name == "" || name == c.nodeName {
		return
	}
	i := slices.IndexFunc(c.nodes, func(n storedNode) bool { return n.Name == name })
	sub := s.findSubLocked(c.subID)
	if i < 0 || sub == nil {
		return
	}
	n, ok := counterpart(c.nodes[i], sub)
	if !ok {
		n = c.nodes[i]
	}
	log.Printf("crocelld: moved to %q by itself", name)
	s.countUsageLocked()
	c.nodeID, c.nodeName, c.check, c.failing = n.ID, name, nil, false
	s.st.Last = selection{SubscriptionID: sub.ID, NodeID: n.ID}
	if err := s.store.save(s.st); err != nil {
		log.Printf("crocelld: save state: %v", err)
	}
	s.startChecksLocked()
	s.notifyLocked()
}

func (s *Service) statusLocked() *pb.Status {
	c := s.conn
	// Disconnected: report the node that Connect would resume, so the client
	// can show what is selected before anything runs.
	if c.state == pb.ConnectionState_CONNECTION_STATE_DISCONNECTED && c.subID == "" {
		c.subID, c.nodeID = s.st.Last.SubscriptionID, s.st.Last.NodeID
	}
	st := &pb.Status{
		State:              c.state,
		SubscriptionId:     c.subID,
		NodeId:             c.nodeID,
		Error:              c.err,
		TunnelMode:         c.mode,
		LiveCheck:          c.check,
		Checking:           c.checking,
		CoreVersion:        version.Version,
		Favorites:          s.favoritesLocked(),
		Quitting:           s.quitting,
		KillSwitchBlocking: s.fwUp && c.state != pb.ConnectionState_CONNECTION_STATE_CONNECTED,

		SubscriptionsRevision: s.revision,
	}
	st.NodeName = c.nodeName
	if sub := s.findSubLocked(c.subID); sub != nil {
		if n, ok := sub.node(c.nodeID); ok {
			st.NodeName = n.Name
		}
	}
	if c.state == pb.ConnectionState_CONNECTION_STATE_CONNECTED {
		st.ConnectedSince = timestamppb.New(c.since)
		st.MixedPort = uint32(c.port)
		t := s.eng.Traffic()
		st.Traffic = &pb.Traffic{
			UpBytes: uint64(t.Up), DownBytes: uint64(t.Down),
			UpRate: uint64(t.UpRate), DownRate: uint64(t.DownRate),
		}
	}
	return st
}

// WatchStatus sends the status on every change, and once a second while
// connected so the client can show live speed. Nothing ticks while nobody
// watches or nothing is connected.
func (s *Service) WatchStatus(_ *pb.WatchStatusRequest, stream grpc.ServerStreamingServer[pb.Status]) error {
	ctx := stream.Context()
	ticker := time.NewTicker(time.Second)
	defer ticker.Stop()

	for {
		s.mu.Lock()
		s.followAutoNodeLocked()
		st := s.statusLocked()
		changed := s.changed
		s.mu.Unlock()

		if err := stream.Send(st); err != nil {
			return err
		}

		var tick <-chan time.Time
		if st.State == pb.ConnectionState_CONNECTION_STATE_CONNECTED {
			tick = ticker.C
		}
		select {
		case <-ctx.Done():
			return nil
		case <-changed:
		case <-tick:
		}
	}
}

// ---------- Connection ----------

func (s *Service) Connect(ctx context.Context, req *pb.ConnectRequest) (*pb.Status, error) {
	s.op.Lock()
	defer s.op.Unlock()
	return s.connectOp(ctx, req)
}

// connectOp is Connect for a caller that holds op.
func (s *Service) connectOp(ctx context.Context, req *pb.ConnectRequest) (*pb.Status, error) {
	s.mu.Lock()
	subID, nodeID := req.GetSubscriptionId(), req.GetNodeId()
	if subID == "" {
		subID = s.st.Last.SubscriptionID
	}
	if nodeID == "" && subID == s.st.Last.SubscriptionID {
		nodeID = s.st.Last.NodeID
	}
	sub := s.findSubLocked(subID)
	if sub == nil {
		s.mu.Unlock()
		return nil, status.Error(codes.NotFound, "no such subscription")
	}
	if nodeID == "" && len(sub.Nodes) > 0 {
		nodeID = sub.Nodes[0].ID
	}
	node, ok := sub.node(nodeID)
	if !ok && len(sub.Nodes) > 0 && (req.GetNodeId() == "" || nodeID == s.conn.nodeID) {
		// Nobody picked it just now: it is the node from last time, or the one
		// in use, and the provider has taken it away since.
		node, ok = sub.Nodes[0], true
	}
	if !ok {
		s.mu.Unlock()
		return nil, status.Error(codes.NotFound, "no such node")
	}
	opts, mode, err := s.engineOptionsLocked(sub, node)
	nodes := sub.Nodes
	if err == nil {
		s.st.Wanted = true
		s.st.Last = selection{SubscriptionID: sub.ID, NodeID: node.ID}
		if err := s.store.save(s.st); err != nil {
			log.Printf("crocelld: save state: %v", err)
		}
	}
	s.mu.Unlock()
	if err != nil {
		return nil, status.Error(codes.InvalidArgument, err.Error())
	}

	s.setConn(connection{state: pb.ConnectionState_CONNECTION_STATE_CONNECTING, subID: sub.ID, nodeID: node.ID, mode: mode})

	// The rules go up before the tunnel does. If they can't, no tunnel: the
	// person asked for this protection and would think they have it.
	err = s.syncFirewall()
	if err != nil {
		err = fmt.Errorf(say("Kill Switch не включился: %w", "Kill Switch did not turn on: %w"), err)
	}
	// Geo rules need the files in place: mihomo would otherwise try to fetch
	// them itself in the middle of Start, with no word to the client.
	if err == nil {
		var fetched bool
		fetched, err = s.ensureGeo(ctx, opts.Rules)
		if fetched && err == nil {
			// Only now can a provider's sets be checked against the databases.
			s.mu.Lock()
			if again, _, e := s.engineOptionsLocked(sub, node); e == nil {
				opts.Rules, opts.Final = again.Rules, again.Final
			}
			s.mu.Unlock()
		}
	}
	if err == nil && s.tun != nil {
		if opts.Tun != nil {
			err = s.openTun(&opts, sub)
		} else {
			err = s.tun.Hold(opts.MixedPort)
		}
	}
	if err == nil {
		err = s.eng.Start(opts)
		if err != nil && s.tun != nil {
			s.tun.Close()
		}
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	// A refresh may have given the node a new id while the tunnel came up.
	id := node.ID
	if s.conn.subID == sub.ID {
		id = s.conn.nodeID
	}
	if err != nil {
		log.Printf("crocelld: connect to %q (%s) failed: %s", node.Name, mode, scrub(err.Error(), sub.URL))
		s.setConnLocked(connection{
			state: pb.ConnectionState_CONNECTION_STATE_FAILED, subID: sub.ID, nodeID: id,
			mode: mode, err: scrub(err.Error(), sub.URL),
		})
	} else {
		log.Printf("crocelld: connected to %q (%s)", node.Name, mode)
		s.setConnLocked(connection{
			state: pb.ConnectionState_CONNECTION_STATE_CONNECTED, subID: sub.ID, nodeID: id,
			mode: mode, port: opts.MixedPort, since: time.Now(), auto: opts.AutoNode, nodes: nodes, nodeName: node.Name,
		})
		s.startChecksLocked()
	}
	s.st.Last = selection{SubscriptionID: sub.ID, NodeID: id}
	if err := s.store.save(s.st); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	return s.statusLocked(), nil
}

func (s *Service) engineOptionsLocked(sub *storedSub, node storedNode) (engine.Options, pb.TunnelMode, error) {
	set := s.st.Settings
	routed, final := s.routingLocked(sub)
	rules, err := engineRules(routed)
	if err != nil {
		return engine.Options{}, 0, err
	}
	opts := engine.Options{
		HomeDir:   s.homeDir,
		MixedPort: set.MixedPort,
		Nodes:     sub.engineNodes(),
		Selected:  node.Name,
		AutoNode:  set.AutoNode,
		Rules:     rules,
		Final:     engine.Proxy,
		IPv6:      !set.DisableIPv6,
		AllowLAN:  set.AllowLAN,
		DNS: engine.DNSOptions{
			Servers:       set.DNS.Servers,
			DirectServers: set.DNS.DirectServers,
			RealIP:        set.DNS.RealIP,
		},
	}
	if final == "direct" {
		opts.Final = engine.Direct
	}
	if opts.MixedPort == 0 {
		opts.MixedPort = defaultMixedPort
	}
	if isURL(set.Geo.GeoIPSource) {
		opts.GeoIPURL = set.Geo.GeoIPSource
	}
	if isURL(set.Geo.GeoSiteSource) {
		opts.GeoSiteURL = set.Geo.GeoSiteSource
	}

	mode := pb.TunnelMode_TUNNEL_MODE_SYSTEM_PROXY
	if s.tun != nil && set.TunnelMode != "tun" {
		// Proxy mode on a phone: no VPN at all, only the mixed port, which
		// people point Telegram or a browser at. Program rules cannot match
		// anything there.
		opts.Rules = withoutPrograms(opts.Rules)
		return opts, pb.TunnelMode_TUNNEL_MODE_SYSTEM_PROXY, nil
	}
	if s.tun != nil {
		opts.Rules = withoutPrograms(opts.Rules)
		// gVisor only. The system stack (and "mixed", which uses it for TCP)
		// answers through a kernel socket of this app, and the app is kept
		// out of its own VPN, so those answers left by the phone's network
		// and every TCP connection timed out.
		opts.Tun = &engine.TunOptions{Stack: "gvisor"}
		return opts, pb.TunnelMode_TUNNEL_MODE_TUN, nil
	}
	if set.TunnelMode == "tun" {
		mode = pb.TunnelMode_TUNNEL_MODE_TUN
		opts.Tun = &engine.TunOptions{Stack: set.TunStack}
	}
	return opts, mode, nil
}

// openTun asks the platform for the interface and gives its fd to the
// engine. Program rules are worked out again: opts no longer has them.
func (s *Service) openTun(opts *engine.Options, sub *storedSub) error {
	s.mu.Lock()
	routed, _ := s.routingLocked(sub)
	rules, err := engineRules(routed)
	s.mu.Unlock()
	if err != nil {
		return err
	}
	req := tunRequest(rules, opts.Final, opts.IPv6, s.pkg)
	log.Printf("crocelld: VPN interface %s %s, allow %v, disallow %v", req.Address4, req.Address6, req.Allow, req.Disallow)
	fd, err := s.tun.Open(req)
	if err != nil {
		return fmt.Errorf(say("VPN не поднялся: %w", "the VPN did not come up: %w"), err)
	}
	opts.Tun.FileDescriptor = fd
	return nil
}

func (s *Service) Disconnect(context.Context, *pb.DisconnectRequest) (*pb.Status, error) {
	s.op.Lock()
	defer s.op.Unlock()

	s.mu.Lock()
	prev := s.conn
	s.mu.Unlock()

	s.setConn(connection{state: pb.ConnectionState_CONNECTION_STATE_DISCONNECTING, subID: prev.subID, nodeID: prev.nodeID, mode: prev.mode})
	s.eng.Stop()
	if s.tun != nil {
		s.tun.Close()
	}
	s.mu.Lock()
	s.st.Wanted = false
	s.mu.Unlock()
	if err := s.syncFirewall(); err != nil {
		log.Printf("crocelld: Kill Switch: %v", err)
	}
	s.setConn(connection{state: pb.ConnectionState_CONNECTION_STATE_DISCONNECTED})

	s.mu.Lock()
	defer s.mu.Unlock()
	if err := s.store.save(s.st); err != nil {
		log.Printf("crocelld: save state: %v", err)
	}
	return s.statusLocked(), nil
}

// quitGrace lets the status with Quitting set reach the clients before the
// server stops.
const quitGrace = 300 * time.Millisecond

// Shutdown disconnects and ends the process. The last connection stays
// remembered, so the next start carries on from there.
func (s *Service) Shutdown(context.Context, *pb.ShutdownRequest) (*pb.ShutdownResponse, error) {
	if s.shutdown == nil {
		return nil, status.Error(codes.Unimplemented, "there is no service to stop here")
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	if !s.quitting {
		s.quitting = true
		s.notifyLocked()
		log.Printf("crocelld: asked to quit")
		time.AfterFunc(quitGrace, s.shutdown)
	}
	return &pb.ShutdownResponse{}, nil
}

// SelectNode switches nodes. Within the connected subscription that is
// instant (mihomo's selector); another subscription means a reconnect.
func (s *Service) SelectNode(ctx context.Context, req *pb.SelectNodeRequest) (*pb.Status, error) {
	// First, so that a connect under way ends before the pick is judged: the
	// service reconnects by itself, right when people reach for another node.
	s.op.Lock()
	defer s.op.Unlock()

	s.mu.Lock()
	connected := s.conn.state == pb.ConnectionState_CONNECTION_STATE_CONNECTED
	conn := s.conn // its nodes: the subscription may have been refreshed since
	sub := s.findSubLocked(req.GetSubscriptionId())
	s.mu.Unlock()

	if sub == nil {
		return nil, status.Error(codes.NotFound, "no such subscription")
	}
	node, ok := sub.node(req.GetNodeId())
	if !ok {
		return nil, status.Error(codes.NotFound, "no such node")
	}

	if !connected {
		s.mu.Lock()
		defer s.mu.Unlock()
		s.st.Last = selection{SubscriptionID: sub.ID, NodeID: node.ID}
		if err := s.store.save(s.st); err != nil {
			return nil, status.Error(codes.Internal, err.Error())
		}
		// After a failed connect the status still names the node that
		// failed; picking another one starts over from it.
		if s.conn.state == pb.ConnectionState_CONNECTION_STATE_FAILED ||
			s.conn.state == pb.ConnectionState_CONNECTION_STATE_DISCONNECTED {
			s.conn = connection{state: pb.ConnectionState_CONNECTION_STATE_DISCONNECTED, subID: sub.ID, nodeID: node.ID}
		}
		s.notifyLocked() // the client shows the selection before connecting
		return s.statusLocked(), nil
	}
	name, running := conn.running(sub, node)
	if conn.subID != sub.ID || !running {
		return s.connectOp(ctx, &pb.ConnectRequest{SubscriptionId: sub.ID, NodeId: node.ID})
	}
	if err := s.eng.Select(name); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}

	s.mu.Lock()
	defer s.mu.Unlock()
	s.countUsageLocked()
	s.conn.nodeID, s.conn.nodeName = node.ID, name
	s.conn.check, s.conn.failing = nil, false
	s.startChecksLocked() // a new node: check it right away
	s.st.Last = selection{SubscriptionID: sub.ID, NodeID: node.ID}
	s.notifyLocked()
	if err := s.store.save(s.st); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	return s.statusLocked(), nil
}

// ---------- Subscriptions ----------

func (s *Service) findSubLocked(id string) *storedSub {
	for _, sub := range s.st.Subscriptions {
		if sub.ID == id {
			return sub
		}
	}
	return nil
}

func (s *Service) ListSubscriptions(context.Context, *pb.ListSubscriptionsRequest) (*pb.ListSubscriptionsResponse, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	resp := &pb.ListSubscriptionsResponse{}
	for _, sub := range s.st.Subscriptions {
		resp.Subscriptions = append(resp.Subscriptions, s.subToProtoLocked(sub))
	}
	return resp, nil
}

func (s *Service) AddSubscription(ctx context.Context, req *pb.AddSubscriptionRequest) (*pb.Subscription, error) {
	// Unwrapped first, so the link scrub looks for is the one errors quote,
	// and the same subscription keeps one id however it was pasted.
	url, name, err := subscription.UnwrapNamed(req.GetUrl())
	if err != nil {
		return nil, status.Error(codes.InvalidArgument, err.Error())
	}
	// Adding a link twice refreshes it, with what the person set for it.
	s.mu.Lock()
	var old *storedSub
	if i := slices.IndexFunc(s.st.Subscriptions, func(x *storedSub) bool {
		return x.URL == url || x.ID == subscriptionID(url)
	}); i >= 0 {
		c := *s.st.Subscriptions[i]
		old = &c
	}
	s.mu.Unlock()
	return s.fetchAndStore(ctx, url, name, old)
}

// fetchAndStore fetches url and stores the result: in place of old when
// there is one, keeping its id, name and User-Agent, or as a new
// subscription. name is what an incy:// link calls it.
func (s *Service) fetchAndStore(ctx context.Context, url, name string, old *storedSub) (*pb.Subscription, error) {
	stored, err := s.fetch(ctx, s.fetcher, url, name, old)
	if err != nil {
		return nil, err
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.storeLocked(stored, old)
}

func (s *Service) fetch(ctx context.Context, fetcher *subscription.Fetcher, url, name string, old *storedSub) (*storedSub, error) {
	if old != nil {
		fetcher = fetcher.As(old.UserAgent, old.Headers)
	}
	fetched, err := fetcher.Fetch(ctx, url)
	if err != nil {
		return nil, status.Error(codes.InvalidArgument, scrub(err.Error(), url))
	}
	if fetched.Info.Title == "" {
		fetched.Info.Title = name
	}
	return toStored(url, fetched), nil
}

// storeLocked puts a fetched subscription in place of old, or adds it.
func (s *Service) storeLocked(stored, old *storedSub) (*pb.Subscription, error) {
	i := -1
	if old != nil {
		i = slices.IndexFunc(s.st.Subscriptions, func(x *storedSub) bool { return x.ID == old.ID })
	}
	if i >= 0 {
		prev := s.st.Subscriptions[i]
		// The id stays when the link is replaced: the connection, the
		// last node and its usage all point at it.
		stored.ID, stored.Name, stored.UserAgent, stored.Headers = prev.ID, old.Name, old.UserAgent, old.Headers
		stored.OwnRules, stored.RoutingMode = prev.OwnRules, prev.RoutingMode
		// Only the https link is kept, so a refresh has no incy:// name to
		// fall back on: keep the one it had.
		if stored.Info.Title == "" {
			stored.Info.Title = prev.Info.Title
		}
		s.followAutoNodeLocked() // by the names the engine knows
		s.st.Subscriptions[i] = stored
		s.followRefreshLocked(prev, stored)
	} else {
		stored.RoutingMode = modeUnion
		s.st.Subscriptions = append(s.st.Subscriptions, stored)
	}
	s.forgetUsageLocked(stored.ID, stored.Nodes)
	s.revision++
	if err := s.store.save(s.st); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	s.notifyLocked()
	return s.subToProtoLocked(stored), nil
}

func (s *Service) RefreshSubscription(ctx context.Context, req *pb.RefreshSubscriptionRequest) (*pb.Subscription, error) {
	s.mu.Lock()
	sub := s.findSubLocked(req.GetId())
	var old storedSub
	if sub != nil {
		old = *sub
	}
	s.mu.Unlock()
	if sub == nil {
		return nil, status.Error(codes.NotFound, "no such subscription")
	}
	return s.refresh(ctx, s.fetcher, &old)
}

// refresh fetches a subscription again and changes nothing else about it.
func (s *Service) refresh(ctx context.Context, fetcher *subscription.Fetcher, old *storedSub) (*pb.Subscription, error) {
	fetched, err := s.fetch(ctx, fetcher, old.URL, "", old)
	if err != nil {
		return nil, err
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	// The fetch took a while, and nobody waits for it: the person may have
	// edited or removed the subscription in the meantime.
	cur := s.findSubLocked(old.ID)
	if cur == nil {
		return nil, status.Error(codes.NotFound, "no such subscription")
	}
	if !sameSource(cur, old) {
		return s.subToProtoLocked(cur), nil
	}
	now := *cur
	return s.storeLocked(fetched, &now)
}

// UpdateSubscription applies "Edit". A new link or User-Agent is fetched
// first, and nothing changes when that fails: a typo must not cost the
// nodes that worked.
func (s *Service) UpdateSubscription(ctx context.Context, req *pb.UpdateSubscriptionRequest) (*pb.Subscription, error) {
	s.mu.Lock()
	sub := s.findSubLocked(req.GetId())
	var edited storedSub
	if sub != nil {
		edited = *sub
	}
	s.mu.Unlock()
	if sub == nil {
		return nil, status.Error(codes.NotFound, "no such subscription")
	}

	edited.Name = strings.TrimSpace(req.GetTitle())
	if edited.Name == edited.Info.Title {
		edited.Name = "" // left as the provider calls it: follow the provider
	}
	edited.UserAgent = strings.TrimSpace(req.GetUserAgent())
	edited.Headers = nil
	for name, value := range req.GetHeaders() {
		name, value = strings.TrimSpace(name), strings.TrimSpace(value)
		if err := subscription.CheckHeader(name, value); err != nil {
			return nil, status.Error(codes.InvalidArgument, say(
				"Заголовок «"+name+"» так отправить нельзя: в имени только латинские буквы, цифры и дефис, значение в одну строку.",
				"The header \""+name+"\" can't be sent like this: letters, digits and hyphens in the name, a one-line value."))
		}
		if edited.Headers == nil {
			edited.Headers = map[string]string{}
		}
		edited.Headers[name] = value
	}
	url, name := edited.URL, ""
	if strings.TrimSpace(req.GetUrl()) != "" {
		var err error
		if url, name, err = subscription.UnwrapNamed(req.GetUrl()); err != nil {
			return nil, status.Error(codes.InvalidArgument, err.Error())
		}
		s.mu.Lock()
		taken := slices.ContainsFunc(s.st.Subscriptions, func(x *storedSub) bool {
			return x.ID != edited.ID && (x.URL == url || x.ID == subscriptionID(url))
		})
		s.mu.Unlock()
		if taken {
			return nil, status.Error(codes.AlreadyExists, say(
				"Эта ссылка уже добавлена отдельной подпиской.",
				"This link is already added as another subscription."))
		}
	}

	if url != edited.URL || edited.UserAgent != sub.UserAgent || !maps.Equal(edited.Headers, sub.Headers) {
		return s.fetchAndStore(ctx, url, name, &edited)
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	cur := s.findSubLocked(edited.ID)
	if cur == nil {
		return nil, status.Error(codes.NotFound, "no such subscription")
	}
	cur.Name = edited.Name
	if err := s.store.save(s.st); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	s.notifyLocked()
	return s.subToProtoLocked(cur), nil
}

// RefreshAllSubscriptions fetches every subscription that has a link to fetch.
// Pasted text has nothing to go back to. A few at a time: one provider being
// down should not hold up the rest for its whole timeout.
func (s *Service) RefreshAllSubscriptions(ctx context.Context, _ *pb.RefreshAllSubscriptionsRequest) (*pb.RefreshAllSubscriptionsResponse, error) {
	s.mu.Lock()
	var subs []storedSub
	for _, sub := range s.st.Subscriptions {
		if subscription.IsLink(sub.URL) {
			subs = append(subs, *sub)
		}
	}
	s.mu.Unlock()

	failures := make([]*pb.RefreshFailure, len(subs))
	sem := make(chan struct{}, 4)
	var wg sync.WaitGroup
	for i, sub := range subs {
		wg.Add(1)
		go func() {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			if _, err := s.refresh(ctx, s.fetcher, &sub); err != nil {
				log.Printf("crocelld: refresh %q: %s", sub.title(), status.Convert(err).Message())
				failures[i] = &pb.RefreshFailure{SubscriptionId: sub.ID, Title: sub.title(), Error: status.Convert(err).Message()}
			}
		}()
	}
	wg.Wait()

	resp := &pb.RefreshAllSubscriptionsResponse{}
	for _, f := range failures {
		if f != nil {
			resp.Failed = append(resp.Failed, f)
		} else {
			resp.Refreshed++
		}
	}
	return resp, nil
}

func (s *Service) RemoveSubscription(ctx context.Context, req *pb.RemoveSubscriptionRequest) (*pb.RemoveSubscriptionResponse, error) {
	s.mu.Lock()
	inUse := s.conn.subID == req.GetId() && s.conn.state != pb.ConnectionState_CONNECTION_STATE_DISCONNECTED
	s.mu.Unlock()
	if inUse {
		if _, err := s.Disconnect(ctx, &pb.DisconnectRequest{}); err != nil {
			return nil, err
		}
	}

	s.mu.Lock()
	defer s.mu.Unlock()
	s.st.Subscriptions = slices.DeleteFunc(s.st.Subscriptions, func(x *storedSub) bool { return x.ID == req.GetId() })
	if s.st.Last.SubscriptionID == req.GetId() {
		s.st.Last = selection{}
	}
	s.forgetUsageLocked(req.GetId(), nil)
	if err := s.store.save(s.st); err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	s.notifyLocked()
	return &pb.RemoveSubscriptionResponse{}, nil
}

// ---------- Probes ----------

func (s *Service) ProbeNodes(req *pb.ProbeNodesRequest, stream grpc.ServerStreamingServer[pb.ProbeResult]) error {
	s.mu.Lock()
	sub := s.findSubLocked(req.GetSubscriptionId())
	var nodes, all []storedNode
	if sub != nil {
		all = sub.Nodes
		for _, n := range sub.Nodes {
			if len(req.GetNodeIds()) == 0 || slices.Contains(req.GetNodeIds(), n.ID) {
				nodes = append(nodes, n)
			}
		}
	}
	s.mu.Unlock()
	if sub == nil {
		return status.Error(codes.NotFound, "no such subscription")
	}

	ctx := stream.Context()
	results := make(chan *pb.ProbeResult)
	// Probes mostly wait on the network; 16 at once keeps a big subscription
	// to a few rounds of probe.Timeout at worst.
	sem := make(chan struct{}, 16)
	var wg sync.WaitGroup
	for _, n := range nodes {
		wg.Add(1)
		go func() {
			defer wg.Done()
			sem <- struct{}{}
			defer func() { <-sem }()
			r := toProtoProbe(n.ID, s.probe(ctx, throughHops(all, n.Proxy)))
			select {
			case results <- r:
			case <-ctx.Done():
			}
		}()
	}
	go func() { wg.Wait(); close(results) }()

	for r := range results {
		s.mu.Lock()
		s.probes[r.NodeId] = r
		s.mu.Unlock()
		if err := stream.Send(r); err != nil {
			return err
		}
	}
	return nil
}

// ---------- Settings ----------

func (s *Service) GetSettings(context.Context, *pb.GetSettingsRequest) (*pb.Settings, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	return settingsToProto(s.st.Settings), nil
}

// UpdateSettings replaces all settings. If connected, the new settings apply
// right away by reconnecting to the same node.
func (s *Service) UpdateSettings(ctx context.Context, req *pb.Settings) (*pb.Settings, error) {
	set, err := settingsFromProto(req)
	if err == nil && s.tun != nil {
		err = checkMobileRules(set.Rules)
	}
	if err != nil {
		return nil, status.Error(codes.InvalidArgument, err.Error())
	}

	// A new geo source is tried before it is saved, so a bad link is
	// refused with a reason instead of failing later, quietly.
	s.mu.Lock()
	old := s.st.Settings.Geo
	s.mu.Unlock()
	downloads, err := s.tryGeoSources(ctx, old, set.Geo)
	if err != nil {
		return nil, status.Error(codes.InvalidArgument, err.Error())
	}

	s.mu.Lock()
	s.st.Settings = set
	err = s.store.save(s.st)
	live := s.conn.live()
	s.mu.Unlock()
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	if len(downloads) > 0 {
		if err := s.installGeo(downloads); err != nil {
			return nil, status.Error(codes.Internal, err.Error())
		}
	}
	if err := s.syncFirewall(); err != nil {
		return nil, status.Errorf(codes.Internal, say("Kill Switch: %v", "Kill Switch: %v"), err)
	}

	if live {
		s.reconnectSoon()
	}
	return settingsToProto(set), nil
}

// reconnectSoon restarts a live connection with the current settings once
// they stop changing. A failure shows up in the status, which the app
// turns into a notification.
func (s *Service) reconnectSoon() {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.reconnect != nil {
		s.reconnect.Stop()
	}
	s.reconnect = time.AfterFunc(s.settle, func() {
		s.op.Lock() // a connect under way started with the settings of before
		defer s.op.Unlock()
		s.mu.Lock()
		conn, closed := s.conn, s.closed
		s.mu.Unlock()
		if conn.state != pb.ConnectionState_CONNECTION_STATE_CONNECTED || closed {
			return // disconnected in the meantime
		}
		if _, err := s.connectOp(context.Background(), &pb.ConnectRequest{SubscriptionId: conn.subID, NodeId: conn.nodeID}); err != nil {
			log.Printf("crocelld: reconnect with new settings: %v", err)
		}
	})
}

// live reports whether there is a tunnel, or one on its way, that settings
// have to reach.
func (c *connection) live() bool {
	return c.state == pb.ConnectionState_CONNECTION_STATE_CONNECTED || c.state == pb.ConnectionState_CONNECTION_STATE_CONNECTING
}

// ---------- Conversions ----------

func (s *Service) subToProtoLocked(sub *storedSub) *pb.Subscription {
	out := &pb.Subscription{
		Id:                  sub.ID,
		Title:               sub.title(),
		UserAgent:           sub.UserAgent,
		Headers:             sub.Headers,
		UrlMasked:           maskURL(sub.URL),
		Format:              string(sub.Format),
		UploadBytes:         uint64(sub.Info.Upload),
		DownloadBytes:       uint64(sub.Info.Download),
		TotalBytes:          uint64(sub.Info.Total),
		UpdateIntervalHours: uint32(sub.Info.UpdateInterval / time.Hour),
		WebPage:             sub.Info.WebPage,
		Support:             sub.Info.Support,
		Announce:            sub.Info.Announce,
		FetchedAt:           timestamppb.New(sub.FetchedAt),
	}
	if !sub.Info.Expire.IsZero() {
		out.Expire = timestamppb.New(sub.Info.Expire)
	}
	out.Routing = routingToProto(sub.Info.Routing)
	s.routingToSubProto(sub, out)
	ru := ruMatcher(s.geo.Prefixes("ru"))
	for _, n := range sub.Nodes {
		typ, _ := n.Proxy["type"].(string)
		if n.Proxy["amnezia-wg-option"] != nil {
			typ = "amneziawg" // what people call it; mihomo's type stays wireguard
		}
		if n.Proxy[subscription.NaiveKey] == true {
			typ = "naive" // runs as trusttunnel, see subscription.parseNaiveLink
		}
		network, _ := n.Proxy["network"].(string)
		server, _ := n.Proxy["server"].(string)
		var port uint32
		fmt.Sscan(fmt.Sprint(n.Proxy["port"]), &port)
		out.Nodes = append(out.Nodes, &pb.Node{
			Id: n.ID, Name: n.Name, Type: typ, Network: network, Server: server, Port: port,
			LastProbe: s.probes[n.ID],
			Whitelist: whitelistHint(n.Name, n.Proxy, s.probes[n.ID].GetEntryIps(), ru),
		})
	}
	return out
}

func toProtoProbe(nodeID string, r probe.Result) *pb.ProbeResult {
	out := &pb.ProbeResult{
		NodeId:      nodeID,
		EntryIps:    r.EntryIPs,
		ExitIp:      r.ExitIP,
		ExitCountry: r.ExitCountry,
		ExitColo:    r.ExitColo,
		LatencyMs:   uint32(r.Latency / time.Millisecond),
		Cut:         r.Cut,
		ProbedAt:    timestamppb.Now(),
	}
	if r.Cut {
		out.Verdict = pb.Verdict_VERDICT_CUT
	}
	if r.Err != nil {
		out.Error = r.Err.Error()
	}
	return out
}

func (s *Service) ReadRouting(_ context.Context, req *pb.ReadRoutingRequest) (*pb.RoutingProfile, error) {
	r, err := subscription.ParseRouting(req.GetText())
	switch {
	case errors.Is(err, subscription.ErrRoutingOff):
		return nil, status.Error(codes.InvalidArgument, say(
			"Эта ссылка выключает правила, а не добавляет их. Правила из профиля можно убрать в настройках.",
			"This link turns routing off rather than adding rules. Rules from a profile can be removed in Settings."))
	case errors.Is(err, subscription.ErrNotRouting), errors.Is(err, subscription.ErrRoutingUnknown):
		return nil, status.Error(codes.InvalidArgument, say(
			"Это не ссылка с правилами. Crocell понимает ссылки вида happ://routing/add/… и …/onadd/….",
			"This is not a routing link. Crocell understands links like happ://routing/add/… and …/onadd/…."))
	case err != nil:
		return nil, status.Error(codes.InvalidArgument, say(
			"Ссылка с правилами повреждена или обрезана. Скопируйте её целиком ещё раз.",
			"The routing link is damaged or cut short. Copy all of it again."))
	}
	if r.Name == "" {
		r.Name = say("Правила по ссылке", "Rules from a link")
	}
	return routingToProto(r), nil
}
