package daemon

import (
	"maps"

	"git.wiseless.net/fureunoir/crocell/core/probe"
)

// maxHops stops nodes that are dialled through each other in a circle.
const maxHops = 8

// throughHops gives a node check the whole chain: the mapping of the node
// named in "dialer-proxy", of the one that node goes through, and so on. A
// name that is no node of the subscription (a proxy group) stays as it is.
func throughHops(nodes []storedNode, proxy map[string]any) map[string]any {
	return hop(nodes, proxy, maxHops)
}

func hop(nodes []storedNode, proxy map[string]any, left int) map[string]any {
	name, _ := proxy["dialer-proxy"].(string)
	if name == "" || left == 0 {
		return proxy
	}
	for _, n := range nodes {
		if n.Name == name {
			out := maps.Clone(proxy)
			out[probe.Via] = hop(nodes, n.Proxy, left-1)
			return out
		}
	}
	return proxy
}

// entryHop is the node of a chain this device connects to.
func entryHop(nodes []storedNode, proxy map[string]any) map[string]any {
	p := throughHops(nodes, proxy)
	for {
		via, ok := p[probe.Via].(map[string]any)
		if !ok {
			return p
		}
		p = via
	}
}
