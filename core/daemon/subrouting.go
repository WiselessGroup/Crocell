package daemon

import (
	"context"
	"slices"
	"strings"

	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	pb "git.wiseless.net/fureunoir/crocell/core/api/crocellv1"
	"git.wiseless.net/fureunoir/crocell/core/engine"
)

// A subscription can carry rules of its own: the provider's routing profile,
// or what the person wrote in its place. While connected to it they meet
// the global rules the way the subscription's mode says. See ADR-0005.

type subRouting struct {
	Rules []rule `json:"rules,omitempty"`
	Final string `json:"final,omitempty"` // "proxy", "direct", or "" for the global one
}

// Modes, named as set operations: global rules left, the subscription's
// right. "" is a subscription from before 0.9.1 and means modeLeft, so an
// update changes nobody's routing.
const (
	modeUnion        = "union"        // both, the subscription wins a dispute
	modeRight        = "right"        // the subscription's only
	modeLeft         = "left"         // the global ones only
	modeIntersection = "intersection" // only the rules both have
)

var modeNames = map[string]pb.RoutingMode{
	modeUnion:        pb.RoutingMode_ROUTING_MODE_UNION,
	modeRight:        pb.RoutingMode_ROUTING_MODE_DIFFERENCE_RIGHT,
	modeLeft:         pb.RoutingMode_ROUTING_MODE_DIFFERENCE_LEFT,
	modeIntersection: pb.RoutingMode_ROUTING_MODE_INTERSECTION,
}

// ruleKey is what makes two rules the same rule, whatever their action.
func ruleKey(r rule) string {
	v := r.Value
	if r.Kind != "process_path" && r.Kind != "process_name" {
		v = strings.ToLower(v)
	}
	return r.Kind + "\x00" + v
}

// combine applies a subscription's rules to the global ones.
func combine(mode string, global []rule, globalFinal string, own []rule, ownFinal string) ([]rule, string) {
	final := ownFinal
	if final == "" {
		final = globalFinal
	}
	switch mode {
	case modeRight:
		return own, final
	case modeUnion:
		taken := map[string]bool{}
		for _, r := range own {
			taken[ruleKey(r)] = true
		}
		out := slices.Clone(own)
		for _, r := range global {
			if !taken[ruleKey(r)] {
				out = append(out, r)
			}
		}
		return out, final
	case modeIntersection:
		theirs := map[string]string{}
		for _, r := range global {
			theirs[ruleKey(r)] = r.Action
		}
		var out []rule
		for _, r := range own {
			if theirs[ruleKey(r)] == r.Action {
				out = append(out, r)
			}
		}
		return out, globalFinal
	}
	return global, globalFinal
}

// ownRulesLocked is the subscription's side: the person's rules, or the
// provider's profile cut down to what this device can carry out. ok is false
// when it has neither.
//
// A profile's "everything else" is never taken: one line in somebody else's
// subscription would send all traffic past the VPN with nobody the wiser.
// Only the person sets a final action, here or in the global settings.
func (s *Service) ownRulesLocked(sub *storedSub) (rules []rule, final string, ok bool) {
	if sub.OwnRules != nil {
		return sub.OwnRules.Rules, sub.OwnRules.Final, true
	}
	p := sub.Info.Routing
	if p == nil {
		return nil, "", false
	}
	for _, x := range p.Rules {
		r := rule{Kind: x.Kind, Value: x.Value, Action: x.Action}
		// A profile is written for phones: its programs are Android packages.
		if s.tun == nil && r.Kind == "process_name" {
			continue
		}
		if s.tun != nil && checkMobileRules([]rule{r}) != nil {
			continue
		}
		if checkRules([]rule{r}) != nil {
			continue // nothing the provider sends may stop a connection
		}
		rules = append(rules, r)
	}
	return rules, "", len(rules) > 0
}

// checkRules is the check the engine would make at start.
func checkRules(rules []rule) error {
	converted, err := engineRules(rules)
	if err != nil {
		return err
	}
	return engine.Validate(converted)
}

// routingLocked is the rules and the final action a connection to sub runs
// on. Nil: the global ones.
func (s *Service) routingLocked(sub *storedSub) ([]rule, string) {
	set := s.st.Settings
	if sub == nil {
		return set.Rules, set.Final
	}
	own, final, ok := s.ownRulesLocked(sub)
	if !ok {
		return set.Rules, set.Final
	}
	// A set missing from the databases stops mihomo from starting. In the
	// global rules that is the person's to fix; here it may be the
	// provider's, so the rule is left out.
	info := s.geo.Info()
	own = slices.DeleteFunc(slices.Clone(own), func(r rule) bool {
		known := map[string][]string{"geosite": info.GeoSite, "geoip": info.GeoIP}[r.Kind]
		return len(known) > 0 && !slices.Contains(known, strings.ToLower(r.Value))
	})
	return combine(sub.RoutingMode, set.Rules, set.Final, own, final)
}

// SetSubscriptionRouting saves a subscription's rules and mode.
func (s *Service) SetSubscriptionRouting(_ context.Context, req *pb.SetSubscriptionRoutingRequest) (*pb.Subscription, error) {
	mode := nameOf(modeNames, req.GetMode())
	if mode == "" {
		mode = modeLeft
	}
	var own *subRouting
	if req.GetEdited() {
		own = &subRouting{}
		switch req.GetFinalAction() {
		case pb.RouteAction_ROUTE_ACTION_PROXY:
			own.Final = "proxy"
		case pb.RouteAction_ROUTE_ACTION_DIRECT:
			own.Final = "direct"
		}
		for _, r := range req.GetRules() {
			own.Rules = append(own.Rules, rule{
				Kind: nameOf(kindNames, r.GetKind()), Value: strings.TrimSpace(r.GetValue()), Action: nameOf(actionNames, r.GetAction()),
			})
		}
		err := checkRules(own.Rules)
		if err == nil && s.tun != nil {
			err = checkMobileRules(own.Rules)
		}
		if err != nil {
			return nil, status.Error(codes.InvalidArgument, err.Error())
		}
	}

	s.mu.Lock()
	sub := s.findSubLocked(req.GetId())
	if sub == nil {
		s.mu.Unlock()
		return nil, status.Error(codes.NotFound, "no such subscription")
	}
	sub.OwnRules, sub.RoutingMode = own, mode
	err := s.store.save(s.st)
	out := s.subToProtoLocked(sub)
	live := s.conn.state == pb.ConnectionState_CONNECTION_STATE_CONNECTED && s.conn.subID == sub.ID
	s.notifyLocked()
	s.mu.Unlock()
	if err != nil {
		return nil, status.Error(codes.Internal, err.Error())
	}
	if live {
		s.reconnectSoon()
	}
	return out, nil
}

// routingToSubProto fills in what the client shows as the subscription's rules.
func (s *Service) routingToSubProto(sub *storedSub, out *pb.Subscription) {
	out.RoutingMode = modeNames[sub.RoutingMode]
	out.RulesEdited = sub.OwnRules != nil
	rules, final, _ := s.ownRulesLocked(sub)
	for _, r := range rules {
		out.Rules = append(out.Rules, &pb.RouteRule{Kind: kindNames[r.Kind], Value: r.Value, Action: actionNames[r.Action]})
	}
	out.FinalAction = actionNames[final]
}

// rulesInUseLocked is what the current or the last connection runs on, for
// deciding whether the geo databases are worth keeping fresh.
func (s *Service) rulesInUseLocked() []rule {
	rules, _ := s.routingLocked(s.findSubLocked(s.st.Last.SubscriptionID))
	return rules
}
