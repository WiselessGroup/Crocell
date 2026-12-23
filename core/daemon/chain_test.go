package daemon

import (
	"testing"

	"git.wiseless.net/fureunoir/crocell/core/probe"
)

func TestThroughHops(t *testing.T) {
	n := func(name, via string) storedNode {
		p := map[string]any{"name": name, "server": name + ".example.invalid"}
		if via != "" {
			p["dialer-proxy"] = via
		}
		return storedNode{Name: name, Proxy: p}
	}
	nodes := []storedNode{n("exit", "mid"), n("mid", "entry"), n("entry", ""), n("grouped", "some group"), n("x", "y"), n("y", "x")}

	p := throughHops(nodes, nodes[0].Proxy)
	mid, _ := p[probe.Via].(map[string]any)
	entry, _ := mid[probe.Via].(map[string]any)
	if mid["name"] != "mid" || entry["name"] != "entry" || entry[probe.Via] != nil {
		t.Errorf("chain = %v", p)
	}
	if nodes[0].Proxy[probe.Via] != nil {
		t.Error("the stored node was changed")
	}
	for i, want := range map[int]string{0: "entry", 2: "entry", 3: "grouped"} {
		if got := entryHop(nodes, nodes[i].Proxy)["name"]; got != want {
			t.Errorf("entry of %s = %v, want %s", nodes[i].Name, got, want)
		}
	}
	throughHops(nodes, nodes[4].Proxy) // a circle ends
}
