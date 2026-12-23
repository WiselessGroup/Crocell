package daemon

import (
	"context"
	"errors"
	"net/http"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	pb "git.wiseless.net/fureunoir/crocell/core/api/crocellv1"
	"git.wiseless.net/fureunoir/crocell/core/diagnose"
	"git.wiseless.net/fureunoir/crocell/core/engine"
	"git.wiseless.net/fureunoir/crocell/core/probe"
)

const (
	nodeA = "trojan://one@a.example.invalid:443#A"
	nodeB = "trojan://two@b.example.invalid:443#B"
)

// serve sets what the provider answers from now on.
func (h *harness) serve(info string, links ...string) {
	h.webMu.Lock()
	defer h.webMu.Unlock()
	h.info, h.links = info, []byte(strings.Join(links, "\n"))
}

func (h *harness) fetched() int {
	h.webMu.Lock()
	defer h.webMu.Unlock()
	return h.fetches
}

func (h *harness) sub(t *testing.T) *pb.Subscription {
	t.Helper()
	l, err := h.client.ListSubscriptions(context.Background(), &pb.ListSubscriptionsRequest{})
	if err != nil || len(l.Subscriptions) != 1 {
		t.Fatal(l, err)
	}
	return l.Subscriptions[0]
}

// movedBy is a clock the test moves.
func movedBy(at *atomic.Int64) func(*Config) {
	at.Store(time.Now().UnixNano())
	return func(c *Config) { c.Now = func() time.Time { return time.Unix(0, at.Load()) } }
}

func TestSubscriptionsRefreshByThemselves(t *testing.T) {
	var at atomic.Int64
	h := newHarness(t, movedBy(&at))
	ctx := context.Background()
	h.serve("upload=1; download=2; total=100", nodeA)
	h.add(t) // names no interval: once a day
	before := h.status(t).SubscriptionsRevision

	pass := func(d time.Duration) int {
		at.Add(int64(d))
		n := h.fetched()
		h.svc.refreshDue(ctx)
		return h.fetched() - n
	}
	if n := pass(23 * time.Hour); n != 0 {
		t.Errorf("%d fetches before the day is over", n)
	}
	h.serve("upload=1; download=50; total=100", nodeA)
	if n := pass(2 * time.Hour); n != 1 {
		t.Fatalf("%d fetches after a day, want 1", n)
	}
	if got := h.sub(t).DownloadBytes; got != 50 {
		t.Errorf("download = %d, the numbers did not move", got)
	}
	if h.status(t).SubscriptionsRevision == before {
		t.Error("clients are not told to list the subscriptions again")
	}

	// A provider that is down: what we have stays, and it is not hammered.
	h.webMu.Lock()
	h.onlyUA = "nobody"
	h.webMu.Unlock()
	if n := pass(25 * time.Hour); n != 1 {
		t.Fatalf("%d fetches, want 1", n)
	}
	if n := pass(refreshRetry / 2); n != 0 {
		t.Errorf("tried again %v after a failure", refreshRetry/2)
	}
	if n := pass(refreshRetry); n != 1 {
		t.Errorf("%d fetches after the pause, want 1", n)
	}
	if s := h.sub(t); s.DownloadBytes != 50 || len(s.Nodes) != 1 {
		t.Errorf("a failed refresh lost what there was: %v", s)
	}
}

// Nobody waits for a refresh in the background, so it must not undo what the
// person does while it runs.
func TestRefreshGivesWayToThePerson(t *testing.T) {
	h := newHarness(t)
	ctx := context.Background()
	sub := h.add(t)
	h.svc.mu.Lock()
	old := *h.svc.findSubLocked(sub.Id)
	h.svc.mu.Unlock()

	if _, err := h.client.UpdateSubscription(ctx, &pb.UpdateSubscriptionRequest{Id: sub.Id, Title: "Mine", UserAgent: "Other/1"}); err != nil {
		t.Fatal(err)
	}
	if _, err := h.svc.refresh(ctx, h.svc.fetcher, &old); err != nil {
		t.Fatal(err)
	}
	if s := h.sub(t); s.Title != "Mine" || s.UserAgent != "Other/1" {
		t.Errorf("the edit is undone: %q, %q", s.Title, s.UserAgent)
	}

	if _, err := h.client.RemoveSubscription(ctx, &pb.RemoveSubscriptionRequest{Id: sub.Id}); err != nil {
		t.Fatal(err)
	}
	if _, err := h.svc.refresh(ctx, h.svc.fetcher, &old); err == nil {
		t.Error("a removed subscription came back")
	}
	if l, _ := h.client.ListSubscriptions(ctx, &pb.ListSubscriptionsRequest{}); len(l.Subscriptions) != 0 {
		t.Error("a removed subscription came back")
	}
}

func fast(c *Config) { c.CheckInterval = 20 * time.Millisecond }

func TestUsedUpTrafficIsSaid(t *testing.T) {
	h := newHarness(t, fast)
	h.serve("upload=10; download=20; total=100", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	// Someone else on the subscription spends the rest, and the node shuts.
	h.serve("upload=10; download=90; total=100", nodeA)
	h.setCheckErr(errors.New("EOF"))
	waitFor(t, "the verdict", func() bool {
		return h.status(t).GetLiveCheck().GetVerdict() == pb.Verdict_VERDICT_NO_TRAFFIC
	})
	if got := h.sub(t).DownloadBytes; got != 90 {
		t.Errorf("download = %d: the verdict is out, the numbers are old", got)
	}

	h.serve("upload=0; download=0; total=100", nodeA) // reset
	h.setCheckErr(nil)
	waitFor(t, "the numbers after a reset", func() bool { return h.sub(t).DownloadBytes == 0 })
	if v := h.status(t).GetLiveCheck().GetVerdict(); v != pb.Verdict_VERDICT_UNSPECIFIED {
		t.Errorf("still %v", v)
	}
	if n := h.eng.starts(); n != 1 {
		t.Errorf("%d starts: the tunnel was not to be touched", n)
	}
}

func TestNoInternetBeatsUsedUpTraffic(t *testing.T) {
	h := newHarness(t, fast, func(c *Config) {
		c.Diagnose = func(context.Context, string, string) diagnose.Report {
			return diagnose.Report{Verdict: diagnose.NoInternet}
		}
	})
	h.serve("upload=10; download=90; total=100", nodeA)
	sub := h.add(t)
	h.setCheckErr(errors.New("EOF"))
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	waitFor(t, "a verdict", func() bool { return h.status(t).GetLiveCheck().GetVerdict() != 0 })
	if v := h.status(t).GetLiveCheck().GetVerdict(); v != pb.Verdict_VERDICT_NO_INTERNET {
		t.Errorf("verdict = %v", v)
	}
}

// The provider set a node up again: same name, new password.
func TestNewKeysAreFollowed(t *testing.T) {
	const nodeA2 = "trojan://fresh@a.example.invalid:443#A"
	h := newHarness(t, fast)
	ctx := context.Background()
	h.serve("", nodeA, nodeB)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[0].Id}); err != nil {
		t.Fatal(err)
	}

	// While the old keys work the tunnel stays, and the node keeps its place.
	h.serve("", nodeA2, nodeB)
	if _, err := h.client.RefreshSubscription(ctx, &pb.RefreshSubscriptionRequest{Id: sub.Id}); err != nil {
		t.Fatal(err)
	}
	if n := h.eng.starts(); n != 1 {
		t.Fatalf("a refresh restarted a working tunnel, %d starts", n)
	}
	st, now := h.status(t), h.sub(t)
	if st.NodeName != "A" || st.NodeId != now.Nodes[0].Id || st.NodeId == sub.Nodes[0].Id {
		t.Errorf("the connection lost its node: %q %q", st.NodeName, st.NodeId)
	}

	// Once they stop working, it connects with the new ones. Once: a node
	// that is dead whatever its keys must not loop.
	h.setCheckErr(errors.New("EOF"))
	waitFor(t, "a reconnect", func() bool { return h.eng.starts() == 2 })
	if got := h.eng.last().Nodes[0].Proxy["password"]; got != "fresh" {
		t.Errorf("reconnected with %v", got)
	}
	h.serve("", "trojan://again@a.example.invalid:443#A", nodeB)
	time.Sleep(300 * time.Millisecond)
	if n := h.eng.starts(); n != 2 {
		t.Errorf("%d starts, the reconnects do not stop", n)
	}
}

// A node that came with a refresh is not in the running engine.
func TestSelectingARefreshedNodeReconnects(t *testing.T) {
	h := newHarness(t)
	ctx := context.Background()
	h.serve("", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	h.serve("", nodeA, nodeB)
	if _, err := h.client.RefreshSubscription(ctx, &pb.RefreshSubscriptionRequest{Id: sub.Id}); err != nil {
		t.Fatal(err)
	}
	nodes := h.sub(t).Nodes
	st, err := h.client.SelectNode(ctx, &pb.SelectNodeRequest{SubscriptionId: sub.Id, NodeId: nodes[1].Id})
	if err != nil {
		t.Fatal(err)
	}
	if st.NodeName != "B" || h.eng.starts() != 2 || h.eng.last().Selected != "B" {
		t.Errorf("node %q, %d starts", st.NodeName, h.eng.starts())
	}
	// Now it is there: back to A in place.
	if _, err := h.client.SelectNode(ctx, &pb.SelectNodeRequest{SubscriptionId: sub.Id, NodeId: nodes[0].Id}); err != nil {
		t.Fatal(err)
	}
	if h.eng.starts() != 2 {
		t.Error("switching between known nodes restarted the tunnel")
	}
}

// Refreshes go on while nothing is connected, and "Connect" names no node.
func TestLastNodeSurvivesNewKeys(t *testing.T) {
	var at atomic.Int64
	h := newHarness(t, movedBy(&at))
	ctx := context.Background()
	h.serve("", nodeA, nodeB)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[1].Id}); err != nil {
		t.Fatal(err)
	}
	if _, err := h.client.Disconnect(ctx, &pb.DisconnectRequest{}); err != nil {
		t.Fatal(err)
	}

	h.serve("", nodeA, "trojan://fresh@b.example.invalid:443#B")
	at.Add(int64(25 * time.Hour))
	h.svc.refreshDue(ctx)
	if name := h.status(t).NodeName; name != "B" {
		t.Errorf("the screen shows %q", name)
	}
	if st, err := h.client.Connect(ctx, &pb.ConnectRequest{}); err != nil || st.NodeName != "B" {
		t.Fatalf("connect: %v, %v", st, err)
	}
	if _, err := h.client.Disconnect(ctx, &pb.DisconnectRequest{}); err != nil {
		t.Fatal(err)
	}

	h.serve("", nodeA) // B is gone for good
	at.Add(int64(25 * time.Hour))
	h.svc.refreshDue(ctx)
	if st, err := h.client.Connect(ctx, &pb.ConnectRequest{}); err != nil || st.NodeName != "A" {
		t.Fatalf("connect: %v, %v", st, err)
	}
}

// The provider took away the node in use. It keeps its name while it runs,
// and new settings still find something to connect to.
func TestNodeTakenAwayWhileConnected(t *testing.T) {
	h := newHarness(t)
	ctx := context.Background()
	h.serve("", nodeA, nodeB)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	h.serve("", nodeB)
	if _, err := h.client.RefreshSubscription(ctx, &pb.RefreshSubscriptionRequest{Id: sub.Id}); err != nil {
		t.Fatal(err)
	}
	if st := h.status(t); st.NodeName != "A" || h.eng.starts() != 1 {
		t.Errorf("node %q, %d starts", st.NodeName, h.eng.starts())
	}
	h.svc.reconnectSoon()
	waitFor(t, "a reconnect", func() bool { return h.eng.starts() == 2 })
	if got := h.eng.last().Selected; got != "B" {
		t.Errorf("reconnected to %q", got)
	}
}

func (h *harness) refresh(t *testing.T, id string) {
	t.Helper()
	if _, err := h.client.RefreshSubscription(context.Background(), &pb.RefreshSubscriptionRequest{Id: id}); err != nil {
		t.Fatal(err)
	}
}

func TestNewKeysAreFollowedMoreThanOnce(t *testing.T) {
	h := newHarness(t)
	h.serve("", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	for _, key := range []string{"two", "three"} {
		h.serve("", "trojan://"+key+"@a.example.invalid:443#A")
		h.refresh(t, sub.Id)
		if st, now := h.status(t), h.sub(t); st.NodeId != now.Nodes[0].Id {
			t.Errorf("%s: the connection lost its node", key)
		}
	}
}

// The keys changed while the old ones still worked, and once they stop the
// provider cannot be reached.
func TestKnownKeysAreUsedWithoutTheProvider(t *testing.T) {
	h := newHarness(t, fast, func(c *Config) {
		c.Direct = &http.Client{Transport: roundTrip(func(*http.Request) (*http.Response, error) { return nil, errors.New("blocked") })}
	})
	h.serve("", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	h.serve("", "trojan://fresh@a.example.invalid:443#A")
	h.refresh(t, sub.Id)
	h.setCheckErr(errors.New("EOF"))
	waitFor(t, "a reconnect", func() bool { return h.eng.starts() == 2 })
	if got := h.eng.last().Nodes[0].Proxy["password"]; got != "fresh" {
		t.Errorf("reconnected with %v", got)
	}
}

type roundTrip func(*http.Request) (*http.Response, error)

func (f roundTrip) RoundTrip(r *http.Request) (*http.Response, error) { return f(r) }

// The cure can come long after the diagnosis.
func TestABrokenConnectionKeepsAsking(t *testing.T) {
	h := newHarness(t, fast)
	h.svc.askAgain = 100 * time.Millisecond
	h.serve("", nodeA)
	sub := h.add(t)
	h.setCheckErr(errors.New("EOF"))
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	waitFor(t, "the first diagnosis", func() bool { return h.status(t).GetLiveCheck().GetVerdict() != 0 })
	h.serve("upload=0; download=100; total=100", nodeA)
	waitFor(t, "the new verdict", func() bool {
		return h.status(t).GetLiveCheck().GetVerdict() == pb.Verdict_VERDICT_NO_TRAFFIC
	})
	h.serve("", "trojan://fresh@a.example.invalid:443#A")
	waitFor(t, "a reconnect", func() bool { return h.eng.starts() == 2 })
}

func TestOldNumbersDoNotHideABlock(t *testing.T) {
	const (
		down, blocked = pb.Verdict_VERDICT_NODE_DOWN, pb.Verdict_VERDICT_NODE_BLOCKED
		none          = pb.Verdict_VERDICT_NO_TRAFFIC
	)
	h := newHarness(t)
	h.serve("upload=0; download=100; total=100", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	for _, c := range []struct {
		v     pb.Verdict
		fresh bool
		want  pb.Verdict
	}{
		{down, false, none}, {down, true, none}, {blocked, true, none}, {blocked, false, blocked},
		{pb.Verdict_VERDICT_WHITELIST, true, pb.Verdict_VERDICT_WHITELIST},
		{pb.Verdict_VERDICT_INTERCEPTED, true, pb.Verdict_VERDICT_INTERCEPTED},
		{pb.Verdict_VERDICT_NO_INTERNET, true, pb.Verdict_VERDICT_NO_INTERNET},
	} {
		if got := h.svc.blameTraffic(c.v, c.fresh); got != c.want {
			t.Errorf("%v, fresh %v: got %v, want %v", c.v, c.fresh, got, c.want)
		}
	}
}

// Healing is decided first and done later. What the person does in between
// wins.
func TestHealingGivesWayToThePerson(t *testing.T) {
	h := newHarness(t)
	ctx := context.Background()
	h.serve("", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	h.serve("", "trojan://fresh@a.example.invalid:443#A")

	h.svc.op.Lock() // as Disconnect does, a moment earlier
	h.svc.mu.Lock()
	h.svc.conn.failing = true
	h.svc.mu.Unlock()
	h.refresh(t, sub.Id) // decides to reconnect, and waits for op
	h.svc.setConn(connection{state: pb.ConnectionState_CONNECTION_STATE_DISCONNECTED})
	h.svc.op.Unlock()
	time.Sleep(100 * time.Millisecond)
	if n := h.eng.starts(); n != 1 {
		t.Errorf("%d starts: the VPN came back after a disconnect", n)
	}
}

func TestSameNodeIsRecognised(t *testing.T) {
	h := newHarness(t)
	ctx := context.Background()
	const ws = "trojan://one@a.example.invalid:443?type=ws&path=%2Fx#A"
	h.serve("", ws, nodeB)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[1].Id}); err != nil {
		t.Fatal(err)
	}
	for range 5 { // the converter picks a User-Agent at random
		h.refresh(t, sub.Id)
	}
	if _, err := h.client.SelectNode(ctx, &pb.SelectNodeRequest{SubscriptionId: sub.Id, NodeId: h.sub(t).Nodes[0].Id}); err != nil {
		t.Fatal(err)
	}
	if n := h.eng.starts(); n != 1 {
		t.Errorf("%d starts for a node that did not change", n)
	}

	// The hop in front is a part of the node.
	hop := storedNode{Name: "hop", Proxy: map[string]any{"name": "hop", "password": "1"}}
	exit := storedNode{Name: "exit", Proxy: map[string]any{"name": "exit", "dialer-proxy": "hop"}}
	c := &connection{nodes: []storedNode{hop, exit}}
	if _, ok := c.running(&storedSub{Nodes: []storedNode{hop, exit}}, exit); !ok {
		t.Error("an unchanged chain is not recognised")
	}
	changed := storedNode{Name: "hop", Proxy: map[string]any{"name": "hop", "password": "2"}}
	if _, ok := c.running(&storedSub{Nodes: []storedNode{changed, exit}}, exit); ok {
		t.Error("new keys on the first hop go unnoticed")
	}
}

func TestFailedRefreshKeepsTheLinkOutOfErrors(t *testing.T) {
	h := newHarness(t)
	for _, url := range []string{
		"http://127.0.0.1:1/sub/very-secret-token-abcdef#Мой VPN",
		"http://127.0.0.1:1/sub/very-secret-token-abcdef?x=a b",
	} {
		_, err := h.client.AddSubscription(context.Background(), &pb.AddSubscriptionRequest{Url: url})
		if err == nil || strings.Contains(err.Error(), "very-secret-token") {
			t.Errorf("err = %v", err)
		}
	}
}

// A provider numbers its nodes and puts a new one on top: the names shift, and
// the connection stays with its server.
func TestShiftedNamesMoveNobody(t *testing.T) {
	const x, y = "trojan://k@x.example.invalid:443#Node%201", "trojan://k@y.example.invalid:443#Node%202"
	h := newHarness(t, fast)
	ctx := context.Background()
	h.serve("", x, y)
	sub := h.add(t)
	h.setSettings(t, func(s *pb.Settings) { s.AutoNode = true })
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[0].Id}); err != nil {
		t.Fatal(err)
	}
	h.eng.moveTo("Node 1")
	h.serve("", "trojan://k@new.example.invalid:443#Node%201", "trojan://k@x.example.invalid:443#Node%202", "trojan://k@y.example.invalid:443#Node%203")
	h.refresh(t, sub.Id)
	time.Sleep(100 * time.Millisecond) // a few looks at the engine
	if st := h.status(t); st.NodeId != sub.Nodes[0].Id || st.NodeName != "Node 2" {
		t.Errorf("connected to %q %s, want x under its new name", st.NodeName, st.NodeId)
	}

	// A move the engine does make is told in its old names: "Node 2" is y.
	h.eng.moveTo("Node 2")
	waitFor(t, "the move", func() bool { return h.status(t).NodeId == sub.Nodes[1].Id })
	if st := h.status(t); st.NodeName != "Node 3" {
		t.Errorf("moved to %q", st.NodeName)
	}
	// Renamed or not, it is in the engine: no restart.
	if _, err := h.client.SelectNode(ctx, &pb.SelectNodeRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[0].Id}); err != nil {
		t.Fatal(err)
	}
	h.eng.mu.Lock()
	defer h.eng.mu.Unlock()
	if len(h.eng.started) != 1 || h.eng.selected[len(h.eng.selected)-1] != "Node 1" {
		t.Errorf("%d starts, selected %v", len(h.eng.started), h.eng.selected)
	}
}

// Nodes on one server with one key differ only in the details, and their ids
// only in the order.
func TestSwappedTwinsKeepTheirPlace(t *testing.T) {
	const de, nl = "trojan://k@x.example.invalid:443?sni=de.example.invalid#DE", "trojan://k@x.example.invalid:443?sni=nl.example.invalid#NL"
	h := newHarness(t)
	ctx := context.Background()
	h.serve("", de, nl)
	sub := h.add(t)
	if _, err := h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[1].Id}); err != nil {
		t.Fatal(err)
	}
	h.svc.mu.Lock()
	h.svc.st.Usage = map[string]nodeUsage{
		usageKey(sub.Id, sub.Nodes[0].Id): {Connected: time.Hour},
		usageKey(sub.Id, sub.Nodes[1].Id): {Connected: 2 * time.Hour},
	}
	h.svc.mu.Unlock()
	h.serve("", nl, de)
	h.refresh(t, sub.Id)
	st, now := h.status(t), h.sub(t)
	if st.NodeName != "NL" || st.NodeId != now.Nodes[0].Id {
		t.Errorf("connected to %q", st.NodeName)
	}
	h.svc.mu.Lock()
	got := h.svc.st.Usage[usageKey(sub.Id, now.Nodes[0].Id)].Connected
	n := len(h.svc.st.Usage)
	h.svc.mu.Unlock()
	if got < 2*time.Hour || n != 2 {
		t.Errorf("NL was used for %v, %d entries", got, n)
	}
}

// slowEngine holds Start until it is let go.
type slowEngine struct {
	*fakeEngine
	started, release chan struct{}
}

func (e slowEngine) Start(o engine.Options) error {
	e.started <- struct{}{}
	<-e.release
	return e.fakeEngine.Start(o)
}

func TestWhatHappensWhileConnecting(t *testing.T) {
	slow := slowEngine{&fakeEngine{}, make(chan struct{}, 4), make(chan struct{}, 4)}
	h := newHarness(t, func(c *Config) { c.Engine = slow })
	ctx := context.Background()
	h.serve("", nodeA, nodeB)
	sub := h.add(t)
	go h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id, NodeId: sub.Nodes[0].Id})
	<-slow.started

	// New keys come in: the connection is of the node with the new id.
	h.serve("", "trojan://fresh@a.example.invalid:443#A", nodeB)
	h.refresh(t, sub.Id)
	now := h.sub(t)
	// And the person picks another node, which has to win.
	picked := make(chan *pb.Status, 1)
	go func() {
		st, err := h.client.SelectNode(ctx, &pb.SelectNodeRequest{SubscriptionId: sub.Id, NodeId: now.Nodes[1].Id})
		if err != nil {
			t.Error(err)
		}
		picked <- st
	}()
	time.Sleep(50 * time.Millisecond)
	slow.release <- struct{}{}
	if st := <-picked; st.GetNodeName() != "B" || st.GetState() != pb.ConnectionState_CONNECTION_STATE_CONNECTED {
		t.Errorf("status = %v", st)
	}
	h.svc.mu.Lock()
	last := h.svc.st.Last.NodeID
	h.svc.mu.Unlock()
	if last != now.Nodes[1].Id {
		t.Error("the pick is not remembered")
	}
}

func TestRefreshWhileConnectingKeepsTheNewId(t *testing.T) {
	slow := slowEngine{&fakeEngine{}, make(chan struct{}, 4), make(chan struct{}, 4)}
	h := newHarness(t, func(c *Config) { c.Engine = slow })
	ctx := context.Background()
	h.serve("", nodeA)
	sub := h.add(t)
	done := make(chan struct{})
	go func() { defer close(done); h.client.Connect(ctx, &pb.ConnectRequest{SubscriptionId: sub.Id}) }()
	<-slow.started
	h.serve("", "trojan://fresh@a.example.invalid:443#A")
	h.refresh(t, sub.Id)
	slow.release <- struct{}{}
	<-done
	if st, now := h.status(t), h.sub(t); st.NodeId != now.Nodes[0].Id {
		t.Error("the connection holds an id that is gone")
	}
}

func TestOutOfTrafficIsTakenBack(t *testing.T) {
	h := newHarness(t, fast)
	h.svc.askAgain = 50 * time.Millisecond
	h.serve("upload=0; download=100; total=100", nodeA)
	sub := h.add(t)
	h.setCheckErr(errors.New("EOF"))
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	verdict := func(v pb.Verdict) func() bool {
		return func() bool { return h.status(t).GetLiveCheck().GetVerdict() == v }
	}
	waitFor(t, "out of traffic", verdict(pb.Verdict_VERDICT_NO_TRAFFIC))
	h.serve("upload=0; download=0; total=100", nodeA) // paid, and the node is still blocked
	waitFor(t, "the real reason", verdict(pb.Verdict_VERDICT_NODE_BLOCKED))
}

func TestACutConnectionAsksToo(t *testing.T) {
	h := newHarness(t, fast)
	h.svc.askAgain = 50 * time.Millisecond
	h.svc.check = func(context.Context, pb.TunnelMode, int, bool) probe.Result {
		return probe.Result{Cut: true, Err: probe.ErrCut}
	}
	h.serve("", nodeA)
	sub := h.add(t)
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	h.serve("", "trojan://one@elsewhere.example.invalid:443#A")
	waitFor(t, "the node's new address", func() bool { return h.eng.starts() == 2 })
}

func TestOldNaiveNodesGetOneConnection(t *testing.T) {
	h := newHarness(t)
	sub, err := h.client.AddSubscription(context.Background(), &pb.AddSubscriptionRequest{Url: "naive+https://u:p@n.example.invalid#N"})
	if err != nil {
		t.Fatal(err)
	}
	h.svc.mu.Lock()
	delete(h.svc.findSubLocked(sub.Id).Nodes[0].Proxy, "max-connections") // as 0.9 stored it
	err = h.svc.store.save(h.svc.st)
	h.svc.mu.Unlock()
	if err != nil {
		t.Fatal(err)
	}
	st, err := h.svc.store.load()
	if err != nil {
		t.Fatal(err)
	}
	if n := st.Subscriptions[0].Nodes[0]; n.Proxy["max-connections"] != 1 || n.ID != sub.Nodes[0].Id {
		t.Errorf("max-connections = %v", n.Proxy["max-connections"])
	}
}
