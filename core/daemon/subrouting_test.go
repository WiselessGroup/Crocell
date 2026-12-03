package daemon

import (
	"context"
	"encoding/base64"
	"slices"
	"testing"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "git.wiseless.net/fureunoir/crocell/core/api/crocellv1"
	"git.wiseless.net/fureunoir/crocell/core/engine"
)

func TestCombine(t *testing.T) {
	global := []rule{
		{Kind: "domain", Value: "Shop.example", Action: "proxy"},
		{Kind: "domain", Value: "both.example", Action: "direct"},
		{Kind: "domain", Value: "mine.example", Action: "block"},
	}
	own := []rule{
		{Kind: "domain", Value: "shop.example", Action: "direct"},
		{Kind: "domain", Value: "both.example", Action: "direct"},
		{Kind: "domain", Value: "theirs.example", Action: "direct"},
	}
	values := func(rules []rule) (out []string) {
		for _, r := range rules {
			out = append(out, r.Value+" "+r.Action)
		}
		return
	}
	for _, c := range []struct {
		mode, ownFinal string
		want           []string
		final          string
	}{
		{"", "direct", []string{"Shop.example proxy", "both.example direct", "mine.example block"}, "proxy"},
		{modeLeft, "direct", []string{"Shop.example proxy", "both.example direct", "mine.example block"}, "proxy"},
		{modeRight, "direct", []string{"shop.example direct", "both.example direct", "theirs.example direct"}, "direct"},
		{modeRight, "", []string{"shop.example direct", "both.example direct", "theirs.example direct"}, "proxy"},
		// The subscription wins the dispute over shop.example.
		{modeUnion, "", []string{"shop.example direct", "both.example direct", "theirs.example direct", "mine.example block"}, "proxy"},
		{modeUnion, "direct", []string{"shop.example direct", "both.example direct", "theirs.example direct", "mine.example block"}, "direct"},
		// The same site with another action is not the same rule.
		{modeIntersection, "direct", []string{"both.example direct"}, "proxy"},
	} {
		got, final := combine(c.mode, global, "proxy", own, c.ownFinal)
		if !slices.Equal(values(got), c.want) || final != c.final {
			t.Errorf("%q, own final %q: got %v, %s", c.mode, c.ownFinal, values(got), final)
		}
	}
}

// What the engine was last started with, as "value action".
func (h *harness) connectedRules(t *testing.T, sub *pb.Subscription) ([]string, engine.Action) {
	t.Helper()
	if _, err := h.client.Connect(context.Background(), &pb.ConnectRequest{SubscriptionId: sub.Id}); err != nil {
		t.Fatal(err)
	}
	last := h.eng.last()
	var out []string
	for _, r := range last.Rules {
		out = append(out, r.Value+" "+map[engine.Action]string{engine.Proxy: "proxy", engine.Direct: "direct", engine.Block: "block"}[r.Action])
	}
	slices.Sort(out)
	return out, last.Final
}

func TestSubscriptionRulesMeetTheGlobalOnes(t *testing.T) {
	h := newHarness(t)
	ctx := context.Background()
	h.webMu.Lock()
	h.routing = "happ://routing/onadd/" + base64.StdEncoding.EncodeToString([]byte(
		`{"Name":"Провайдер","GlobalProxy":"false","DirectSites":["full:shop.example","full:bank.example","regexp:.*"],"DirectIp":[]}`))
	h.webMu.Unlock()
	h.setSettings(t, func(s *pb.Settings) {
		s.Rules = []*pb.RouteRule{
			{Kind: pb.RuleKind_RULE_KIND_DOMAIN, Value: "shop.example", Action: pb.RouteAction_ROUTE_ACTION_PROXY},
			{Kind: pb.RuleKind_RULE_KIND_DOMAIN, Value: "ads.example", Action: pb.RouteAction_ROUTE_ACTION_BLOCK},
		}
	})

	sub := h.add(t)
	if sub.RoutingMode != pb.RoutingMode_ROUTING_MODE_UNION || sub.RulesEdited || len(sub.Rules) != 2 {
		t.Fatalf("a new subscription: mode %v, edited %v, rules %v", sub.RoutingMode, sub.RulesEdited, sub.Rules)
	}
	// The profile says "everything else past the VPN". That is not its call.
	if got, final := h.connectedRules(t, sub); !slices.Equal(got, []string{"ads.example block", "bank.example direct", "shop.example direct"}) || final != engine.Proxy {
		t.Errorf("union: %v, final %v", got, final)
	}

	set := func(req *pb.SetSubscriptionRoutingRequest) *pb.Subscription {
		t.Helper()
		req.Id = sub.Id
		got, err := h.client.SetSubscriptionRouting(ctx, req)
		if err != nil {
			t.Fatal(err)
		}
		return got
	}
	set(&pb.SetSubscriptionRoutingRequest{Mode: pb.RoutingMode_ROUTING_MODE_DIFFERENCE_LEFT})
	if got, _ := h.connectedRules(t, sub); !slices.Equal(got, []string{"ads.example block", "shop.example proxy"}) {
		t.Errorf("global only: %v", got)
	}
	set(&pb.SetSubscriptionRoutingRequest{Mode: pb.RoutingMode_ROUTING_MODE_DIFFERENCE_RIGHT})
	if got, _ := h.connectedRules(t, sub); !slices.Equal(got, []string{"bank.example direct", "shop.example direct"}) {
		t.Errorf("the subscription's only: %v", got)
	}

	// The person's own rules take the profile's place, and a refresh keeps them.
	mine := set(&pb.SetSubscriptionRoutingRequest{
		Mode: pb.RoutingMode_ROUTING_MODE_DIFFERENCE_RIGHT, Edited: true, FinalAction: pb.RouteAction_ROUTE_ACTION_DIRECT,
		Rules: []*pb.RouteRule{{Kind: pb.RuleKind_RULE_KIND_DOMAIN, Value: "mine.example", Action: pb.RouteAction_ROUTE_ACTION_PROXY}},
	})
	if !mine.RulesEdited || len(mine.Rules) != 1 || mine.FinalAction != pb.RouteAction_ROUTE_ACTION_DIRECT {
		t.Errorf("own rules: %+v", mine)
	}
	if _, err := h.client.RefreshSubscription(ctx, &pb.RefreshSubscriptionRequest{Id: sub.Id}); err != nil {
		t.Fatal(err)
	}
	if got, final := h.connectedRules(t, sub); !slices.Equal(got, []string{"mine.example proxy"}) || final != engine.Direct {
		t.Errorf("own rules after a refresh: %v, final %v", got, final)
	}

	_, err := h.client.SetSubscriptionRouting(ctx, &pb.SetSubscriptionRoutingRequest{
		Id: sub.Id, Edited: true,
		Rules: []*pb.RouteRule{{Kind: pb.RuleKind_RULE_KIND_DOMAIN, Value: "not a domain", Action: pb.RouteAction_ROUTE_ACTION_PROXY}},
	})
	if status.Code(err) != codes.InvalidArgument {
		t.Errorf("a broken rule should be refused: %v", err)
	}

	// Back to the provider's profile.
	if back := set(&pb.SetSubscriptionRoutingRequest{Mode: pb.RoutingMode_ROUTING_MODE_UNION}); back.RulesEdited || len(back.Rules) != 2 {
		t.Errorf("the profile should be back: %+v", back.Rules)
	}
}

// Before 0.9.1 a subscription had no mode, and the provider's profile was
// only an offer. An update must not start applying it.
func TestSubscriptionFromBeforeRulesKeepsTheGlobalOnes(t *testing.T) {
	h := newHarness(t)
	h.webMu.Lock()
	h.routing = "happ://routing/onadd/" + base64.StdEncoding.EncodeToString([]byte(`{"Name":"Провайдер","DirectSites":["full:bank.example"]}`))
	h.webMu.Unlock()
	sub := h.add(t)

	h.svc.mu.Lock()
	h.svc.st.Subscriptions[0].RoutingMode = ""
	h.svc.mu.Unlock()
	if got, _ := h.connectedRules(t, sub); len(got) != 0 {
		t.Errorf("an old subscription got the profile's rules: %v", got)
	}
	again, err := h.client.RefreshSubscription(context.Background(), &pb.RefreshSubscriptionRequest{Id: sub.Id})
	if err != nil || again.RoutingMode != pb.RoutingMode_ROUTING_MODE_UNSPECIFIED {
		t.Errorf("a refresh gave it a mode: %v, %v", again.GetRoutingMode(), err)
	}
}
