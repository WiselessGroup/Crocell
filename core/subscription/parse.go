package subscription

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/url"
	"strings"

	"github.com/metacubex/mihomo/common/convert"
	"go.yaml.in/yaml/v3"
)

// maxProviderDepth stops a provider that points at itself.
const maxProviderDepth = 2

type parsed struct {
	format Format
	info   Info
	nodes  []Node
}

// Parse resolves a subscription body that is already downloaded. Clash
// proxy-providers are not followed, use Fetcher.Fetch for that.
func Parse(body []byte) (Format, Info, []Node, error) {
	p, err := (&Fetcher{}).parse(context.Background(), body, maxProviderDepth)
	if err != nil {
		return "", Info{}, nil, err
	}
	return p.format, p.info, p.nodes, nil
}

func (f *Fetcher) parse(ctx context.Context, body []byte, depth int) (*parsed, error) {
	body = bytes.TrimPrefix(bytes.TrimSpace(body), []byte("\xef\xbb\xbf"))
	if len(body) == 0 {
		return nil, fmt.Errorf("subscription: empty body")
	}

	// Before the JSON check: a config starts with "[Interface]".
	if looksLikeWgConf(body) {
		p, err := parseWgConf(body)
		if err != nil {
			return nil, fmt.Errorf("%w: %v", ErrUnsupported, err)
		}
		return &parsed{format: FormatConfig, nodes: toNodes([]map[string]any{p})}, nil
	}

	if body[0] == '{' || body[0] == '[' {
		// sing-box and Xray JSON configs. Next on the list.
		return nil, fmt.Errorf("%w: JSON configs are not supported yet", ErrUnsupported)
	}

	if clash, ok := asClash(body); ok {
		return f.parseClash(ctx, clash, depth)
	}
	return parseLinks(body)
}

func parseLinks(body []byte) (*parsed, error) {
	decoded := convert.DecodeBase64(body)
	if looksLikeWgConf(decoded) {
		p, err := parseWgConf(decoded)
		if err != nil {
			return nil, fmt.Errorf("%w: %v", ErrUnsupported, err)
		}
		return &parsed{format: FormatConfig, nodes: toNodes([]map[string]any{p})}, nil
	}

	// WireGuard's and naive's kinds of links are ours; the converter takes
	// the rest.
	var ours []map[string]any
	var others [][]byte
	var skipped error // a link we know but can't run; fatal only if alone
	var routing *Routing
	for _, line := range bytes.Split(decoded, []byte("\n")) {
		line = bytes.TrimSpace(line)
		if IsRoutingLink(string(line)) {
			// Happ and INCY take a routing link among the nodes.
			if r, err := ParseRouting(string(line)); err == nil {
				routing = mergeRouting(routing, r)
			}
			continue
		}
		scheme, _, _ := strings.Cut(string(line), "://")
		switch strings.ToLower(scheme) {
		case "wireguard", "wg", "awg", "amneziawg":
			p, err := parseWgLink(string(line))
			if err != nil {
				return nil, fmt.Errorf("%w: %v", ErrUnsupported, err)
			}
			ours = append(ours, p)
		case "naive+https", "naive+quic", "naive":
			p, err := parseNaiveLink(string(line))
			if err != nil {
				skipped = err
				continue
			}
			ours = append(ours, p)
		case "vpn":
			ps, err := parseAmneziaKey(string(line))
			if err != nil {
				return nil, err
			}
			ours = append(ours, ps...)
		default:
			link, err := unmask(string(line))
			if err != nil {
				skipped = err
				continue
			}
			others = append(others, []byte(link))
		}
	}

	rest := bytes.TrimSpace(bytes.Join(others, []byte("\n")))
	if skipped != nil && len(ours) == 0 && len(rest) == 0 {
		return nil, fmt.Errorf("%w: %v", ErrUnsupported, skipped)
	}

	var proxies []map[string]any
	if len(rest) > 0 || len(ours) == 0 {
		var err error
		proxies, err = convert.ConvertsV2Ray(rest)
		if err != nil && len(ours) == 0 {
			if skipped != nil { // what is left is comments, and this is the reason
				err = skipped
			}
			return nil, fmt.Errorf("%w: %v", ErrUnsupported, err)
		}
	}

	info := infoFromComments(decoded)
	info.Routing = mergeRouting(info.Routing, routing)
	return &parsed{
		format: FormatLinks,
		info:   info,
		nodes:  uniqueNames(toNodes(append(proxies, ours...))),
	}, nil
}

// unmask looks at how a link's traffic is disguised on both ends ("fm", Xray's
// finalmask). A mask mihomo cannot repeat is an error: such a node would look
// like any other and never answer. Fragments and noise are the client's own
// business, a server does not need them. The link comes back with the mask in
// the parameters the converter reads, where there are such.
func unmask(link string) (string, error) {
	scheme, rest, ok := strings.Cut(link, "://")
	if !ok {
		return link, nil
	}
	scheme = strings.ToLower(scheme)
	// Not url.Parse: it refuses the port lists of Hysteria2.
	body, fragment, named := strings.Cut(rest, "#")
	_, rawQuery, _ := strings.Cut(body, "?")
	q, _ := url.ParseQuery(rawQuery)
	mask, network := q.Get("fm"), q.Get("type")
	if scheme == "vmess" && mask == "" {
		// The older kind of link: base64 of JSON.
		var v struct{ Fm, Net string }
		if json.Unmarshal(convert.DecodeBase64([]byte(body)), &v) == nil {
			mask, network = v.Fm, v.Net
		}
	}
	var fm map[string]json.RawMessage
	if mask == "" || json.Unmarshal([]byte(mask), &fm) != nil {
		return link, nil
	}
	hysteria := scheme == "hysteria2" || scheme == "hy2"
	// Only the layer the transport runs on: a panel may leave the other mask
	// behind when the transport changes, and the server ignores it.
	layers := []string{"tcp"}
	switch {
	case hysteria || network == "kcp" || network == "mkcp":
		layers = []string{"udp"}
	case network == "xhttp" || network == "splithttp": // TCP, or QUIC with h3
		layers = []string{"tcp", "udp"}
	}
	for _, layer := range layers {
		var masks []struct {
			Type     string
			Settings struct{ Password string }
		}
		if json.Unmarshal(fm[layer], &masks) != nil {
			continue
		}
		for _, m := range masks {
			switch {
			case m.Type == "fragment" || m.Type == "noise":
			case m.Type == "mkcp-original" && (network == "kcp" || network == "mkcp"):
				// What mKCP does anyway.
			case m.Type == "salamander" && hysteria && (q.Get("obfs") == "salamander" || q.Get("obfs") == "" && m.Settings.Password != ""):
				if q.Get("obfs") == "" {
					q.Set("obfs", "salamander")
					q.Set("obfs-password", m.Settings.Password)
					before, _, _ := strings.Cut(body, "?")
					link = scheme + "://" + before + "?" + q.Encode()
					if named {
						link += "#" + fragment
					}
				}
			default:
				return "", fmt.Errorf("this node hides its traffic with %q, which Crocell does not support yet", m.Type)
			}
		}
	}
	return link, nil
}

type clashDoc struct {
	Proxies        []map[string]any          `yaml:"proxies"`
	ProxyProviders map[string]map[string]any `yaml:"proxy-providers"`
}

func asClash(body []byte) (*clashDoc, bool) {
	// A list of links is valid YAML too (one long string), so we only accept
	// documents that really have proxies or providers.
	var doc clashDoc
	if err := yaml.Unmarshal(body, &doc); err != nil {
		return nil, false
	}
	if len(doc.Proxies) == 0 && len(doc.ProxyProviders) == 0 {
		return nil, false
	}
	return &doc, true
}

func (f *Fetcher) parseClash(ctx context.Context, doc *clashDoc, depth int) (*parsed, error) {
	nodes := toNodes(doc.Proxies)
	var unsupported error // one such provider is no reason to lose the others

	for name, provider := range doc.ProxyProviders {
		if depth >= maxProviderDepth {
			break
		}
		url, _ := provider["url"].(string)
		if typ, _ := provider["type"].(string); typ != "http" || url == "" {
			// file and inline providers would need local files; skip.
			continue
		}

		body, _, err := f.get(ctx, url)
		if err != nil {
			return nil, fmt.Errorf("subscription: provider %q: %w", name, err)
		}
		sub, err := f.parse(ctx, body, depth+1)
		if errors.Is(err, ErrUnsupported) {
			unsupported = fmt.Errorf("subscription: provider %q: %w", name, err)
			continue
		}
		if err != nil {
			return nil, fmt.Errorf("subscription: provider %q: %w", name, err)
		}
		nodes = append(nodes, sub.nodes...)
	}

	if len(nodes) == 0 && unsupported != nil {
		return nil, unsupported
	}
	return &parsed{format: FormatClash, nodes: uniqueNames(nodes)}, nil
}

func toNodes(proxies []map[string]any) []Node {
	nodes := make([]Node, 0, len(proxies))
	for _, p := range proxies {
		name, _ := p["name"].(string)
		typ, _ := p["type"].(string)
		server, _ := p["server"].(string)
		if name == "" || typ == "" {
			continue
		}
		nodes = append(nodes, Node{
			Name:   name,
			Type:   typ,
			Server: server,
			Port:   fmt.Sprint(p["port"]),
			Proxy:  p,
		})
	}
	return nodes
}

// uniqueNames renames duplicates the way mihomo's converter does, because a
// mihomo config refuses two proxies with one name. Providers often clash.
func uniqueNames(nodes []Node) []Node {
	seen := make(map[string]int, len(nodes))
	for i := range nodes {
		name := nodes[i].Name
		if n := seen[name]; n > 0 {
			name = fmt.Sprintf("%s-%02d", name, n)
			nodes[i].Name = name
			nodes[i].Proxy["name"] = name
		}
		seen[nodes[i].Name]++
	}
	return nodes
}

// infoFromComments reads "#key: value" lines that some panels (Remnawave,
// Marzban forks) put at the top of a link list.
func infoFromComments(body []byte) Info {
	h := make(map[string]string)
	for _, line := range strings.Split(string(body), "\n") {
		line = strings.TrimSpace(line)
		if !strings.HasPrefix(line, "#") {
			if line != "" {
				break // comments only live in the header
			}
			continue
		}
		key, value, ok := strings.Cut(strings.TrimPrefix(line, "#"), ":")
		if !ok {
			continue
		}
		h[strings.ToLower(strings.TrimSpace(key))] = strings.TrimSpace(value)
	}
	return infoFromMap(h)
}
