package daemon

import (
	"context"
	"encoding/json"
	"log"
	"maps"
	"net"
	"net/http"
	"reflect"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/dialer"
	"google.golang.org/grpc/status"

	pb "git.wiseless.net/fureunoir/crocell/core/api/crocellv1"
	"git.wiseless.net/fureunoir/crocell/core/probe"
	"git.wiseless.net/fureunoir/crocell/core/subscription"
)

const (
	// How often a subscription is fetched when its provider does not say,
	// and the least we agree to when it does.
	defaultRefresh = 24 * time.Hour
	leastRefresh   = time.Hour
	// refreshLook is how often the service looks for what is due, and
	// refreshRetry how long a failed fetch waits for the next try.
	refreshLook  = 5 * time.Minute
	refreshRetry = 15 * time.Minute
	// recheckTimeout caps the fetch a broken connection makes: people are
	// waiting to hear why it is broken.
	recheckTimeout = 8 * time.Second
	// askAgain is how often a connection that stays broken asks its
	// subscription once more: the cure may take the provider a while.
	askAgain = 10 * time.Minute
	// healEvery keeps a provider that changes its nodes on every fetch from
	// turning a dead node into a string of reconnects.
	healEvery = 10 * time.Minute
)

// keepFresh refreshes subscriptions as often as their providers ask, until
// ctx ends. Without it the traffic left and the nodes stay as they were on
// the day the subscription was added.
func (s *Service) keepFresh(ctx context.Context) {
	for {
		s.refreshDue(ctx)
		if !sleep(ctx, refreshLook) {
			return
		}
	}
}

func (s *Service) refreshDue(ctx context.Context) {
	// Round drops the monotonic reading: that clock stands still while the
	// device sleeps, and a day would take a week of evenings.
	now := s.now().Round(0)
	s.mu.Lock()
	var due []storedSub
	for _, sub := range s.st.Subscriptions {
		if !subscription.IsLink(sub.URL) || now.Before(s.retryAt[sub.ID]) {
			continue
		}
		if s.conn.failing && s.conn.subID == sub.ID {
			continue // the check loop asks for this one, past the tunnel
		}
		every := defaultRefresh
		if sub.Info.UpdateInterval > 0 {
			every = max(sub.Info.UpdateInterval, leastRefresh)
		}
		// A date in the future is a clock that was set back.
		if age := now.Sub(sub.FetchedAt); age >= every || age < 0 {
			due = append(due, *sub)
		}
	}
	s.mu.Unlock()

	for _, sub := range due {
		if ctx.Err() != nil {
			return
		}
		_, err := s.refresh(ctx, s.fetcher, &sub)
		s.mu.Lock()
		if err != nil {
			s.retryAt[sub.ID] = now.Add(refreshRetry)
		} else {
			delete(s.retryAt, sub.ID)
		}
		s.mu.Unlock()
		if err != nil && ctx.Err() == nil {
			log.Printf("crocelld: refresh %q: %s", sub.title(), status.Convert(err).Message())
		}
	}
}

// recheckSubscription fetches the connected subscription and reports whether
// that worked. While the connection is broken it goes past the tunnel. The
// answer may be right there: the traffic is used up, or the provider gave the
// node new keys.
func (s *Service) recheckSubscription(ctx context.Context, broken bool) (fresh bool) {
	s.mu.Lock()
	sub := s.findSubLocked(s.conn.subID)
	if sub == nil || !subscription.IsLink(sub.URL) {
		s.mu.Unlock()
		return false
	}
	old := *sub
	s.mu.Unlock()

	fetcher := *s.fetcher
	if broken {
		fetcher.Client = s.direct
	}
	limited, cancel := context.WithTimeout(ctx, recheckTimeout)
	defer cancel()
	_, err := s.refresh(limited, &fetcher, &old)
	if err == nil || ctx.Err() != nil {
		return err == nil
	}
	log.Printf("crocelld: refresh %q: %s", old.title(), status.Convert(err).Message())
	// A refresh may have brought new keys while the old ones still worked.
	s.mu.Lock()
	defer s.mu.Unlock()
	s.healLocked()
	return false
}

// usedUpLocked reports whether the connected subscription has a limit and has
// reached it.
func (s *Service) usedUpLocked() bool {
	sub := s.findSubLocked(s.conn.subID)
	return sub != nil && sub.Info.Total > 0 && sub.Info.Upload+sub.Info.Download >= sub.Info.Total
}

// blameTraffic turns a diagnosis into "out of traffic" when the numbers say
// so. They count only when they are fresh, or when the node is there and
// silent, which is just how a used up account looks. A network that is down,
// filtered or tampered with stays what it is.
func (s *Service) blameTraffic(v pb.Verdict, fresh bool) pb.Verdict {
	s.mu.Lock()
	defer s.mu.Unlock()
	if !s.usedUpLocked() {
		return v
	}
	switch v {
	case pb.Verdict_VERDICT_NODE_DOWN:
		return pb.Verdict_VERDICT_NO_TRAFFIC
	case pb.Verdict_VERDICT_NODE_BLOCKED, pb.Verdict_VERDICT_UNSPECIFIED:
		if fresh {
			return pb.Verdict_VERDICT_NO_TRAFFIC
		}
	}
	return v
}

// followRefreshLocked runs right after next took the place of prev. A node the
// provider gave new keys has a new id, so whatever points at a node (the
// connection, the last choice, the usage) moves to the one of the same name.
// The tunnel is left alone while it works.
func (s *Service) followRefreshLocked(prev, next *storedSub) {
	moved := func(id string) string {
		if was, ok := prev.node(id); ok {
			if n, ok := counterpart(was, next); ok {
				return n.ID
			}
		}
		return id // the provider took it away
	}
	if s.st.Last.SubscriptionID == next.ID {
		s.st.Last.NodeID = moved(s.st.Last.NodeID)
	}
	if s.conn.subID == next.ID {
		s.conn.nodeID = moved(s.conn.nodeID)
	}
	// Into a map of its own first: two nodes may have swapped ids.
	usage := map[string]nodeUsage{}
	for _, n := range prev.Nodes {
		from := usageKey(next.ID, n.ID)
		if u, ok := s.st.Usage[from]; ok {
			delete(s.st.Usage, from)
			usage[usageKey(next.ID, moved(n.ID))] = u
		}
	}
	maps.Copy(s.st.Usage, usage)
	s.healLocked()
}

// healLocked reconnects a connection that does not work when its node is not
// the one the engine was started with any more: the new keys are the likely
// cure.
func (s *Service) healLocked() {
	c := s.conn
	sub := s.findSubLocked(c.subID)
	if sub == nil || !c.failing || c.state != pb.ConnectionState_CONNECTION_STATE_CONNECTED {
		return
	}
	node, ok := sub.node(c.nodeID)
	now := s.now().Round(0)
	if !ok || now.Sub(s.healed) < healEvery {
		return
	}
	if name, ok := c.running(sub, node); ok && name == c.nodeName {
		return
	}
	s.healed = now
	log.Printf("crocelld: %q has changed, connecting to it again", node.Name)
	go func() {
		s.op.Lock()
		defer s.op.Unlock()
		// Disconnecting or picking another node may have come first.
		s.mu.Lock()
		still := s.conn.state == c.state && s.conn.subID == c.subID && s.conn.nodeID == c.nodeID &&
			s.conn.failing && !s.quitting && !s.closed
		s.mu.Unlock()
		if !still {
			return
		}
		if _, err := s.connectOp(context.Background(), &pb.ConnectRequest{SubscriptionId: c.subID, NodeId: c.nodeID}); err != nil {
			log.Printf("crocelld: reconnect after a refresh: %v", err)
		}
	}()
}

// running finds node, as sub has it now, among the ones the engine was started
// with, those it is dialled through included. It returns the engine's name for
// it: the provider may have renamed it since.
func (c *connection) running(sub *storedSub, node storedNode) (name string, ok bool) {
	now := throughHops(sub.Nodes, node.Proxy)
	for _, n := range c.nodes {
		if (!ok || n.Name == node.Name) && sameProxy(throughHops(c.nodes, n.Proxy), now) {
			name, ok = n.Name, true
		}
	}
	return name, ok
}

// counterpart finds a node in a newer version of its subscription. The id is a
// hash of the server and the key, and nodes that share both get it with a
// number that follows their order, so among those the node itself decides,
// then its name. New keys make a new id, and then only the name is left.
func counterpart(was storedNode, next *storedSub) (storedNode, bool) {
	base := func(id string) string { b, _, _ := strings.Cut(id, "-"); return b }
	best, rank := storedNode{}, 0
	for _, n := range next.Nodes {
		r := 0
		if n.Name == was.Name {
			r = 1
		}
		if base(n.ID) == base(was.ID) {
			r += 2
			if n.ID == was.ID {
				r++
			}
			if n.Name == was.Name {
				r++
			}
			if sameProxy(n.Proxy, was.Proxy) {
				r += 4
			}
		}
		if r > rank {
			best, rank = n, r
		}
	}
	return best, rank > 0
}

// sameProxy tells whether two mappings make the same connection, whatever they
// are called. It compares through JSON: nodes loaded from disk have float64
// where freshly parsed ones have int.
func sameProxy(a, b map[string]any) bool {
	x, okA := plain(a)
	y, okB := plain(b)
	return okA && okB && reflect.DeepEqual(x, y)
}

func plain(proxy map[string]any) (out map[string]any, ok bool) {
	raw, err := json.Marshal(proxy)
	if err != nil || json.Unmarshal(raw, &out) != nil {
		return nil, false
	}
	for p := out; p != nil; p, _ = p[probe.Via].(map[string]any) {
		delete(p, "name")
		if p[probe.Via] != nil {
			delete(p, "dialer-proxy") // a name too, and the hop itself is here
		}
		// The link converter makes up a User-Agent for WebSocket each time.
		if ws, _ := p["ws-opts"].(map[string]any); ws != nil {
			if h, _ := ws["headers"].(map[string]any); h != nil {
				delete(h, "User-Agent")
			}
		}
	}
	return out, true
}

// sameSource reports whether two versions of a subscription are fetched the
// same way. False: it was edited in between.
func sameSource(a, b *storedSub) bool {
	return a.URL == b.URL && a.UserAgent == b.UserAgent && maps.Equal(a.Headers, b.Headers)
}

// directClient goes to the network past the tunnel, names included: with TUN
// up the system resolver asks the tunnel.
func directClient() *http.Client {
	resolver := &net.Resolver{PreferGo: true, Dial: func(ctx context.Context, network, _ string) (net.Conn, error) {
		return dialer.DialContext(ctx, network, "77.88.8.8:53")
	}}
	transport := http.DefaultTransport.(*http.Transport).Clone()
	transport.Proxy = nil
	transport.DisableKeepAlives = true
	transport.DialContext = func(ctx context.Context, network, addr string) (net.Conn, error) {
		host, port, err := net.SplitHostPort(addr)
		if err != nil {
			return nil, err
		}
		ips, err := resolver.LookupHost(ctx, host)
		if err != nil {
			return nil, err
		}
		for _, ip := range ips {
			var c net.Conn
			if c, err = dialer.DialContext(ctx, network, net.JoinHostPort(ip, port)); err == nil {
				return c, nil
			}
		}
		return nil, err
	}
	return &http.Client{Transport: transport}
}
