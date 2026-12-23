// Package subscription turns a subscription link into a list of nodes.
//
// A node is a mihomo proxy mapping, because mihomo is the engine that will
// run it. Share links are converted by mihomo's own converter, Clash/Mihomo
// YAML is taken as is, proxy-providers are downloaded and resolved.
package subscription

import (
	"context"
	"encoding/base64"
	"errors"
	"fmt"
	"io"
	"net/http"
	neturl "net/url"
	"strings"
	"time"
)

// Format is what the subscription body turned out to be.
type Format string

const (
	FormatLinks Format = "links" // share links, plain or base64
	FormatClash Format = "clash" // Clash / Mihomo YAML
	// FormatConfig is a WireGuard or AmneziaWG config, pasted or downloaded.
	FormatConfig Format = "config"
)

// Node is one proxy from a subscription.
type Node struct {
	Name   string
	Type   string // vless, hysteria2, trojan, ...
	Server string
	Port   string
	// Proxy is the mihomo proxy mapping, ready for adapter.ParseProxy or a
	// `proxies:` list in a mihomo config.
	Proxy map[string]any
}

// Info is subscription metadata. Every field is optional: providers send
// whatever they like, in headers or in comment lines of the body.
type Info struct {
	Title          string
	Upload         int64
	Download       int64
	Total          int64     // bytes, 0 means unlimited
	Expire         time.Time // zero means never
	UpdateInterval time.Duration
	WebPage        string
	Support        string
	Announce       string
	// Routing is the provider's routing profile: the "routing" header, a
	// routing link in the body, Happ's per-app headers. Its rules are the
	// subscription's until the person writes their own.
	Routing *Routing `json:",omitempty"`
}

// Subscription is a fetched and parsed subscription.
type Subscription struct {
	URL       string
	Format    Format
	Info      Info
	Nodes     []Node
	FetchedAt time.Time
}

// ErrUnsupported means the body was read fine, but its format is not one we
// understand yet.
var ErrUnsupported = errors.New("subscription: unsupported format")

// maxBody caps a single download. Real subscriptions are a few KB.
const maxBody = 8 << 20

// DefaultUserAgent is what we send unless told otherwise. Many panels decide
// the body format by User-Agent: "clash" and "mihomo" get YAML.
const DefaultUserAgent = "Crocell/0.1 (mihomo; clash.meta)"

// Fetcher downloads and resolves subscriptions.
type Fetcher struct {
	Client    *http.Client
	UserAgent string
	// Headers go on top of the usual ones, but only to the subscription's
	// own host: a body may name other links, and those hosts get nothing.
	Headers map[string]string
	host    string // of the link Fetch was given
}

func (f *Fetcher) client() *http.Client {
	if f.Client != nil {
		return f.Client
	}
	return &http.Client{Timeout: 30 * time.Second}
}

func (f *Fetcher) userAgent() string {
	if f.UserAgent != "" {
		return f.UserAgent
	}
	return DefaultUserAgent
}

// As returns a fetcher that sends userAgent instead and headers on top, for
// the providers that serve a subscription only to their own client. An
// empty userAgent keeps f's.
func (f *Fetcher) As(userAgent string, headers map[string]string) *Fetcher {
	if userAgent == "" && len(headers) == 0 {
		return f
	}
	g := *f
	if userAgent != "" {
		g.UserAgent = userAgent
	}
	g.Headers = headers
	return &g
}

// CheckHeader reports whether a request header can be sent as written.
func CheckHeader(name, value string) error {
	if name == "" || strings.ContainsFunc(name, func(c rune) bool {
		return c <= ' ' || c >= 0x7f || strings.ContainsRune(`()<>@,;:\"/[]?={}`, c)
	}) {
		return fmt.Errorf("subscription: %q is not a header name", name)
	}
	if strings.ContainsAny(value, "\r\n\x00") {
		return fmt.Errorf("subscription: the value of %s has a line break in it", name)
	}
	return nil
}

// IsLink tells a subscription link from text pasted as is: a share link, a
// WireGuard config, a vpn:// key.
func IsLink(input string) bool {
	return strings.HasPrefix(input, "https://") || strings.HasPrefix(input, "http://")
}

// Unwrap turns a wrapped subscription link into the https link inside it:
// incy:// from INCY (see incy.go), or the sub:// link Shadowrocket exports,
// "sub://" + base64 of the link, usually unpadded, then "#" and a label. The
// sub:// label can be a piece of the link's key, so it is dropped, not kept
// as a title. Anything else comes back as is. Errors never quote the input.
func Unwrap(input string) (string, error) {
	link, _, err := UnwrapNamed(input)
	return link, err
}

// UnwrapNamed is Unwrap that also returns the name an incy:// link carries,
// for a title when the provider sends none. sub:// and plain links have none.
func UnwrapNamed(input string) (link, name string, err error) {
	input = strings.TrimSpace(input)
	if isIncy(input) {
		return unwrapIncy(input)
	}
	if !strings.HasPrefix(strings.ToLower(input), "sub://") {
		return input, "", nil
	}
	payload, _, _ := strings.Cut(input[len("sub://"):], "#")
	payload = strings.TrimRight(payload, "=")
	decoded, err := base64.RawStdEncoding.DecodeString(payload)
	if err != nil {
		decoded, err = base64.RawURLEncoding.DecodeString(payload)
	}
	link = strings.TrimSpace(string(decoded))
	if err != nil || !IsLink(link) {
		return "", "", errors.New("subscription: this sub:// link has no subscription link inside")
	}
	return link, "", nil
}

// Fetch downloads a subscription and resolves it into nodes. Anything that is
// not an http(s) link is taken as the subscription's body itself.
func (f *Fetcher) Fetch(ctx context.Context, url string) (*Subscription, error) {
	url, name, err := UnwrapNamed(url)
	if err != nil {
		return nil, err
	}
	if !IsLink(url) {
		return f.fromText(ctx, url)
	}
	if len(f.Headers) > 0 {
		g := *f
		if u, err := neturl.Parse(url); err == nil {
			g.host = u.Host
		}
		f = &g
	}
	body, header, err := f.get(ctx, url)
	if err != nil {
		return nil, err
	}

	parsed, err := f.parse(ctx, body, 0)
	if err != nil {
		return nil, err
	}

	info := parsed.info
	mergeInfo(&info, infoFromHeader(header))
	if info.Title == "" {
		info.Title = name
	}
	if info.Routing != nil && info.Routing.Name == "" {
		info.Routing.Name = info.Title // only the per-app headers came
	}

	return &Subscription{
		URL:       url,
		Format:    parsed.format,
		Info:      info,
		Nodes:     parsed.nodes,
		FetchedAt: time.Now(),
	}, nil
}

func (f *Fetcher) fromText(ctx context.Context, text string) (*Subscription, error) {
	parsed, err := f.parse(ctx, []byte(text), 0)
	if err != nil {
		return nil, err
	}
	info := parsed.info
	// Nothing else names it: no provider, no headers.
	if info.Title == "" && len(parsed.nodes) > 0 {
		info.Title = parsed.nodes[0].Name
	}
	return &Subscription{URL: text, Format: parsed.format, Info: info, Nodes: parsed.nodes, FetchedAt: time.Now()}, nil
}

// withoutURL takes the link out of an error: net/http quotes it, re-encoded or
// after a redirect, so looking for the link we know would not find it.
func withoutURL(err error) error {
	if u, ok := errors.AsType[*neturl.Error](err); ok {
		return u.Err
	}
	return err
}

func (f *Fetcher) get(ctx context.Context, url string) ([]byte, http.Header, error) {
	if !strings.HasPrefix(url, "https://") && !strings.HasPrefix(url, "http://") {
		return nil, nil, fmt.Errorf("subscription: not an http(s) link")
	}

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return nil, nil, fmt.Errorf("subscription: %w", withoutURL(err))
	}
	req.Header.Set("User-Agent", f.userAgent())
	if f.host != "" && req.URL.Host == f.host {
		for k, v := range f.Headers {
			req.Header.Set(k, v)
		}
	}

	resp, err := f.client().Do(req)
	if err != nil {
		return nil, nil, fmt.Errorf("subscription: fetch: %w", withoutURL(err))
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return nil, nil, fmt.Errorf("subscription: fetch: HTTP %d", resp.StatusCode)
	}

	body, err := io.ReadAll(io.LimitReader(resp.Body, maxBody+1))
	if err != nil {
		return nil, nil, fmt.Errorf("subscription: read: %w", err)
	}
	if len(body) > maxBody {
		return nil, nil, fmt.Errorf("subscription: body larger than %d bytes", maxBody)
	}
	return body, resp.Header, nil
}
