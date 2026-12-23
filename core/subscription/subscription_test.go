package subscription

import (
	"bytes"
	"compress/zlib"
	"context"
	"crypto/x509"
	"encoding/base64"
	"encoding/binary"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	neturl "net/url"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/component/ca"
	"github.com/metacubex/mihomo/log"
)

func readFixture(t *testing.T, name string) []byte {
	t.Helper()
	b, err := os.ReadFile("testdata/" + name)
	if err != nil {
		t.Fatal(err)
	}
	return b
}

func TestParseLinks(t *testing.T) {
	for _, fixture := range []string{"links.txt", "links.b64"} {
		t.Run(fixture, func(t *testing.T) {
			format, info, nodes, err := Parse(readFixture(t, fixture))
			if err != nil {
				t.Fatal(err)
			}
			if format != FormatLinks {
				t.Errorf("format = %q, want links", format)
			}
			if info.Title != "WISELESS" {
				t.Errorf("title = %q, want WISELESS", info.Title)
			}
			if info.UpdateInterval != time.Hour {
				t.Errorf("update interval = %v, want 1h", info.UpdateInterval)
			}
			if info.Total != 0 || !info.Expire.IsZero() {
				t.Errorf("total=0 expire=0 must mean unlimited, got %d %v", info.Total, info.Expire)
			}
			if len(nodes) != 4 {
				t.Fatalf("got %d nodes, want 4", len(nodes))
			}

			byName := map[string]Node{}
			for _, n := range nodes {
				byName[n.Name] = n
			}

			hy := byName["auto-2 (HYSTERIA)"]
			if hy.Type != "hysteria2" || hy.Proxy["obfs"] != "salamander" {
				t.Errorf("hysteria2 node = %+v", hy.Proxy)
			}

			xhttp := byName["🇳🇱 nl"]
			if xhttp.Proxy["network"] != "xhttp" {
				t.Errorf("nl network = %v, want xhttp", xhttp.Proxy["network"])
			}
			if xhttp.Proxy["client-fingerprint"] != "firefox" {
				t.Errorf("nl fingerprint = %v, want firefox", xhttp.Proxy["client-fingerprint"])
			}
			if _, ok := xhttp.Proxy["reality-opts"]; !ok {
				t.Error("nl lost reality-opts")
			}

			vision := byName["auto-2"]
			if vision.Proxy["flow"] != "xtls-rprx-vision" {
				t.Errorf("auto-2 flow = %v", vision.Proxy["flow"])
			}
		})
	}
}

func TestFetchClashWithProvider(t *testing.T) {
	links := readFixture(t, "links.b64")
	mux := http.NewServeMux()
	srv := httptest.NewServer(mux)
	defer srv.Close()

	clash := strings.Replace(string(readFixture(t, "clash.yaml")), "PROVIDER_URL", srv.URL+"/provider", 1)
	mux.HandleFunc("/sub", func(w http.ResponseWriter, r *http.Request) {
		if !strings.Contains(r.UserAgent(), "clash") {
			t.Errorf("user agent %q should mention clash", r.UserAgent())
		}
		w.Header().Set("Profile-Title", "base64:0KLQtdGB0YI=") // "Тест"
		w.Header().Set("Subscription-Userinfo", "upload=10; download=20; total=1073741824; expire=1893456000")
		w.Header().Set("Profile-Update-Interval", "12")
		_, _ = w.Write([]byte(clash))
	})
	mux.HandleFunc("/provider", func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write(links)
	})

	sub, err := (&Fetcher{}).Fetch(context.Background(), srv.URL+"/sub")
	if err != nil {
		t.Fatal(err)
	}
	if sub.Format != FormatClash {
		t.Errorf("format = %q, want clash", sub.Format)
	}
	if got := len(sub.Nodes); got != 5 {
		t.Errorf("got %d nodes, want 1 inline + 4 from provider", got)
	}
	if sub.Info.Title != "Тест" {
		t.Errorf("title = %q", sub.Info.Title)
	}
	if sub.Info.Total != 1<<30 || sub.Info.Download != 20 || sub.Info.Expire.Unix() != 1893456000 {
		t.Errorf("userinfo = %+v", sub.Info)
	}
	if sub.Info.UpdateInterval != 12*time.Hour {
		t.Errorf("update interval = %v", sub.Info.UpdateInterval)
	}
}

func TestDuplicateNamesAreRenamed(t *testing.T) {
	nodes := uniqueNames([]Node{
		{Name: "a", Proxy: map[string]any{"name": "a"}},
		{Name: "a", Proxy: map[string]any{"name": "a"}},
		{Name: "b", Proxy: map[string]any{"name": "b"}},
	})
	if nodes[1].Name == "a" || nodes[1].Proxy["name"] != nodes[1].Name {
		t.Errorf("duplicate not renamed: %+v", nodes[1])
	}
}

func TestTitleFromContentDisposition(t *testing.T) {
	h := http.Header{}
	h.Set("Content-Disposition", `attachment; filename="WISELESS.txt"`)
	if got := infoFromHeader(h).Title; got != "WISELESS" {
		t.Errorf("title = %q", got)
	}
}

func TestJSONIsReportedAsUnsupported(t *testing.T) {
	_, _, _, err := Parse([]byte(`{"outbounds": []}`))
	if err == nil || !strings.Contains(err.Error(), "JSON") {
		t.Errorf("err = %v", err)
	}
}

const awgConf = `[Interface]
# Name = office
PrivateKey = cHJpdmF0ZQ==
Address = 10.8.1.2/32, fd00::2/128
DNS = 1.1.1.1
MTU = 1376
Jc = 4
Jmin = 10
Jmax = 50
S1 = 86
S2 = 130
H1 = 1234567
H2 = 2345678-2345700
H3 = 3456789
H4 = 4567890
I1 = <b 0xc0ff>

[Peer]
PublicKey = cHVibGlj
PresharedKey = cHNr
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = awg.example.net:51820
PersistentKeepalive = 25
`

func TestAmneziaWGConfig(t *testing.T) {
	sub, err := (&Fetcher{}).Fetch(context.Background(), awgConf)
	if err != nil {
		t.Fatal(err)
	}
	if sub.Format != FormatConfig || len(sub.Nodes) != 1 || sub.Info.Title != "office" {
		t.Fatalf("format %q, title %q, nodes %v", sub.Format, sub.Info.Title, sub.Nodes)
	}
	p := sub.Nodes[0].Proxy
	for k, want := range map[string]any{
		"type": "wireguard", "name": "office", "server": "awg.example.net", "port": 51820,
		"private-key": "cHJpdmF0ZQ==", "public-key": "cHVibGlj", "pre-shared-key": "cHNr",
		"ip": "10.8.1.2/32", "ipv6": "fd00::2/128", "mtu": 1376, "persistent-keepalive": 25, "udp": true,
	} {
		if p[k] != want {
			t.Errorf("%s = %v, want %v", k, p[k], want)
		}
	}
	awg, _ := p["amnezia-wg-option"].(map[string]any)
	for k, want := range map[string]any{"jc": 4, "jmin": 10, "jmax": 50, "s1": 86, "s2": 130, "h2": "2345678-2345700", "i1": "<b 0xc0ff>"} {
		if awg[k] != want {
			t.Errorf("amnezia %s = %v, want %v", k, awg[k], want)
		}
	}
}

func TestPlainWireGuardHasNoAmneziaOption(t *testing.T) {
	conf := "[Interface]\nPrivateKey = a\nAddress = 10.0.0.2/32\n[Peer]\nPublicKey = b\nEndpoint = wg.example.net:51820\n"
	_, _, nodes, err := Parse([]byte(conf))
	if err != nil {
		t.Fatal(err)
	}
	if _, has := nodes[0].Proxy["amnezia-wg-option"]; has || nodes[0].Name != "WireGuard wg.example.net" {
		t.Errorf("node = %+v", nodes[0])
	}
}

func TestWireGuardLinks(t *testing.T) {
	links := "awg://cHJpdg==@awg.example.net:51820?publickey=cHVi&address=10.8.1.2/32&jc=4&jmin=10&jmax=50&h1=7#Finland\n" +
		"wireguard://cHJpdg==@wg.example.net:443?public_key=cHVi&ip=10.8.1.3&reserved=1,2,3#Plain\n" +
		"trojan://secret@tr.example.net:443#Trojan\n"
	_, _, nodes, err := Parse([]byte(links))
	if err != nil {
		t.Fatal(err)
	}
	if len(nodes) != 3 {
		t.Fatalf("nodes = %d", len(nodes))
	}
	byName := map[string]Node{}
	for _, n := range nodes {
		byName[n.Name] = n
	}
	awg := byName["Finland"].Proxy
	if awg["type"] != "wireguard" || awg["server"] != "awg.example.net" || awg["amnezia-wg-option"] == nil {
		t.Errorf("awg link = %v", awg)
	}
	if plain := byName["Plain"].Proxy; plain["amnezia-wg-option"] != nil || fmt.Sprint(plain["reserved"]) != "[1 2 3]" {
		t.Errorf("wireguard link = %v", plain)
	}
	if byName["Trojan"].Type != "trojan" {
		t.Error("the converter's links must still work next to ours")
	}
}

func amneziaKey(t *testing.T, doc map[string]any) string {
	t.Helper()
	raw, err := json.Marshal(doc)
	if err != nil {
		t.Fatal(err)
	}
	var z bytes.Buffer
	w := zlib.NewWriter(&z)
	w.Write(raw)
	w.Close()
	head := binary.BigEndian.AppendUint32(nil, uint32(len(raw)))
	return "vpn://" + base64.RawURLEncoding.EncodeToString(append(head, z.Bytes()...))
}

func TestAmneziaVPNKey(t *testing.T) {
	last, _ := json.Marshal(map[string]any{"config": awgConf, "hostName": "awg.example.net"})
	key := amneziaKey(t, map[string]any{
		"description": "My server",
		"hostName":    "awg.example.net",
		"containers": []any{
			map[string]any{"container": "amnezia-awg", "awg": map[string]any{"last_config": string(last)}},
			map[string]any{"container": "amnezia-xray", "xray": map[string]any{"last_config": "{}"}},
		},
	})
	sub, err := (&Fetcher{}).Fetch(context.Background(), key)
	if err != nil {
		t.Fatal(err)
	}
	if len(sub.Nodes) != 1 || sub.Nodes[0].Name != "My server" || sub.Nodes[0].Proxy["amnezia-wg-option"] == nil {
		t.Fatalf("nodes = %+v", sub.Nodes)
	}

	xrayOnly := amneziaKey(t, map[string]any{"containers": []any{map[string]any{"container": "amnezia-xray"}}})
	if _, err := (&Fetcher{}).Fetch(context.Background(), xrayOnly); !errors.Is(err, ErrUnsupported) || !strings.Contains(err.Error(), "amnezia-xray") {
		t.Errorf("xray-only key: %v", err)
	}
	if _, err := (&Fetcher{}).Fetch(context.Background(), "vpn://%%%"); err == nil {
		t.Error("garbage key accepted")
	}
}

func TestPastedShareLinkIsASubscription(t *testing.T) {
	sub, err := (&Fetcher{}).Fetch(context.Background(), "  trojan://secret@tr.example.net:443#Solo\n")
	if err != nil {
		t.Fatal(err)
	}
	if len(sub.Nodes) != 1 || sub.Info.Title != "Solo" {
		t.Errorf("sub = %+v", sub)
	}
}

func TestShadowrocketSubLink(t *testing.T) {
	const link = "https://sub.example.net/s/ab?c=d>>~"
	cases := map[string]string{
		"unpadded with label": "sub://" + base64.RawStdEncoding.EncodeToString([]byte(link)) + "#tail",
		"padded":              "sub://" + base64.StdEncoding.EncodeToString([]byte(link)),
		"url-safe":            "sub://" + base64.RawURLEncoding.EncodeToString([]byte(link)) + "#tail",
		"spaces and case":     "  SUB://" + base64.RawStdEncoding.EncodeToString([]byte(link)) + "\n",
	}
	for name, input := range cases {
		t.Run(name, func(t *testing.T) {
			got, err := Unwrap(input)
			if err != nil {
				t.Fatal(err)
			}
			if got != link {
				t.Errorf("got %q", got)
			}
		})
	}

	for _, plain := range []string{"https://sub.example.net/x", "trojan://secret@tr.example.net:443#Solo"} {
		if got, err := Unwrap(plain); err != nil || got != plain {
			t.Errorf("Unwrap(%q) = %q, %v", plain, got, err)
		}
	}
}

func TestBadSubLinkErrorKeepsTheInputOut(t *testing.T) {
	for _, input := range []string{
		"sub://not base64 secretkey",
		"sub://" + base64.RawStdEncoding.EncodeToString([]byte("trojan://secretkey@tr.example.net:443")),
	} {
		_, err := Unwrap(input)
		if err == nil {
			t.Fatalf("no error for %q", input)
		}
		if strings.Contains(err.Error(), "secretkey") {
			t.Errorf("error quotes the input: %v", err)
		}
	}
}

func TestFetchFollowsSubLink(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Write(readFixture(t, "links.txt"))
	}))
	defer srv.Close()
	sub, err := (&Fetcher{}).Fetch(context.Background(), "sub://"+base64.RawStdEncoding.EncodeToString([]byte(srv.URL))+"#tail")
	if err != nil {
		t.Fatal(err)
	}
	if sub.URL != srv.URL || len(sub.Nodes) == 0 {
		t.Errorf("url = %q, %d nodes", sub.URL, len(sub.Nodes))
	}
}

// A body can name links on other hosts. The person's headers may carry a
// device id or a token, so they go to the subscription's own host and nowhere
// else.
func TestHeadersStayWithTheSubscriptionHost(t *testing.T) {
	links := readFixture(t, "links.b64")
	other := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("X-Hwid") != "" {
			t.Error("the header went to another host")
		}
		_, _ = w.Write(links)
	}))
	defer other.Close()
	clash := strings.Replace(string(readFixture(t, "clash.yaml")), "PROVIDER_URL", other.URL+"/provider", 1)
	own := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Header.Get("X-Hwid") != "abc" || r.UserAgent() != "Happ/2.0" {
			http.Error(w, "not your client", http.StatusForbidden)
			return
		}
		_, _ = w.Write([]byte(clash))
	}))
	defer own.Close()

	f := (&Fetcher{}).As("", map[string]string{"X-Hwid": "abc", "User-Agent": "Happ/2.0"})
	sub, err := f.Fetch(context.Background(), own.URL+"/sub")
	if err != nil {
		t.Fatal(err)
	}
	if len(sub.Nodes) != 5 {
		t.Errorf("got %d nodes, want 1 inline + 4 from the provider", len(sub.Nodes))
	}
}

// vcn is the name the certificate is made out to when it is not the SNI.
// Dropping it fails the handshake with a node that is fine.
func TestCertificateNameFromLink(t *testing.T) {
	const id = "00000000-0000-4000-8000-000000000001"
	_, _, nodes, err := Parse([]byte("vless://" + id + "@n.example.invalid:443?security=tls&type=tcp&sni=front.example.invalid&vcn=real.example.invalid,other.example.invalid#A\n" +
		"trojan://pw@n.example.invalid:443?sni=front.example.invalid&vcn=real.example.invalid#B\n" +
		"vless://" + id + "@n.example.invalid:443?security=tls&type=tcp&sni=front.example.invalid#C"))
	if err != nil || len(nodes) != 3 {
		t.Fatalf("%d nodes, %v", len(nodes), err)
	}
	for i, want := range []any{"real.example.invalid,other.example.invalid", "real.example.invalid", nil} {
		if got := nodes[i].Proxy["name-cert-verify"]; got != want {
			t.Errorf("%s: name-cert-verify = %v, want %v", nodes[i].Name, got, want)
		}
		if _, err := adapter.ParseProxy(nodes[i].Proxy); err != nil {
			t.Errorf("%s: %v", nodes[i].Name, err)
		}
	}
}

func TestMaskedNodesAreLeftOut(t *testing.T) {
	link := func(fm, name string) string {
		return "vless://00000000-0000-4000-8000-000000000001@n.example.invalid:443?security=tls&type=tcp&fm=" + neturl.QueryEscape(fm) + "#" + name
	}
	sudoku := link(`{"tcp":[{"type":"sudoku","settings":{"password":"x"}}]}`, "sudoku")
	_, _, nodes, err := Parse([]byte(strings.Join([]string{
		sudoku,
		strings.Replace(link(`{"udp":[{"type":"header-custom"}]}`, "header"), "type=tcp", "type=kcp", 1),
		link(`{"udp":[{"type":"mkcp-original"}]}`, "leftover"), // the server ignores it on TCP
		link(`{"tcp":[{"type":"fragment","settings":{"packets":"tlshello"}}],"udp":[{"type":"noise"}]}`, "fragment"),
		link(`{"fragment":{"packets":"tlshello"}}`, "ours"),
		link(`not json`, "junk"),
	}, "\n")))
	if err != nil {
		t.Fatal(err)
	}
	var got []string
	for _, n := range nodes {
		got = append(got, n.Name)
	}
	if strings.Join(got, ",") != "leftover,fragment,ours,junk" {
		t.Errorf("kept %v", got)
	}
	// A mask mihomo knows is no reason to lose a node.
	hy := "hysteria2://pw@h.example.invalid:443,5000-6000?sni=x&fm=" + neturl.QueryEscape(`{"udp":[{"type":"salamander","settings":{"password":"mask"}}]}`) + "#hy"
	_, _, nodes, err = Parse([]byte(hy))
	if err != nil || len(nodes) != 1 || nodes[0].Proxy["obfs"] != "salamander" || nodes[0].Proxy["obfs-password"] != "mask" || nodes[0].Name != "hy" {
		t.Errorf("salamander: %v, %v", nodes, err)
	}
	// The older vmess links carry it in JSON.
	vmess := "vmess://" + base64.StdEncoding.EncodeToString([]byte(`{"v":"2","ps":"old","add":"h.example.invalid","port":"443","id":"00000000-0000-4000-8000-000000000001","net":"tcp","fm":"{\"tcp\":[{\"type\":\"sudoku\"}]}"}`))
	if _, _, _, err := Parse([]byte(vmess)); !errors.Is(err, ErrUnsupported) || !strings.Contains(err.Error(), "sudoku") {
		t.Errorf("vmess: %v", err)
	}
	if _, _, _, err := Parse([]byte("#profile-title: X\n" + sudoku)); err == nil || !strings.Contains(err.Error(), "sudoku") {
		t.Errorf("with a header comment: %v", err)
	}
	// Alone, it says why there is nothing.
	if _, _, _, err := Parse([]byte(sudoku)); !errors.Is(err, ErrUnsupported) || !strings.Contains(err.Error(), "sudoku") {
		t.Errorf("err = %v", err)
	}
}

// XHTTP behind a CDN: one connection up, another down, by another address.
func TestXHTTPWithItsOwnDownload(t *testing.T) {
	extra := `{"xmux":{"maxConcurrency":"16-32"},"downloadSettings":{"address":"down.example.invalid","port":443,"network":"xhttp","security":"tls","tlsSettings":{"serverName":"cdn.example.invalid"},"xhttpSettings":{"path":"/p"}}}`
	_, _, nodes, err := Parse([]byte("vless://00000000-0000-4000-8000-000000000001@up.example.invalid:443?security=tls&type=xhttp&sni=cdn.example.invalid&host=cdn.example.invalid&path=%2Fp&mode=auto&vcn=up.example.invalid&extra=" + neturl.QueryEscape(extra) + "#X"))
	if err != nil || len(nodes) != 1 {
		t.Fatalf("%d nodes, %v", len(nodes), err)
	}
	opts, _ := nodes[0].Proxy["xhttp-opts"].(map[string]any)
	if opts["reuse-settings"] == nil {
		t.Errorf("xmux is lost: %v", opts)
	}
	down, _ := opts["download-settings"].(map[string]any)
	if down["server"] != "down.example.invalid" || down["servername"] != "cdn.example.invalid" {
		t.Errorf("download-settings = %v", down)
	}
	if name, ok := down["name-cert-verify"]; !ok || name != "" {
		t.Errorf("the download is checked for %v, the upload's certificate name", name)
	}
	if _, err := adapter.ParseProxy(nodes[0].Proxy); err != nil {
		t.Error(err)
	}
}

// Several names mean any of them, for a plain check and for a pinned one.
func TestAnyCertificateNameWillDo(t *testing.T) {
	srv := httptest.NewTLSServer(http.NotFoundHandler()) // made out to example.com
	defer srv.Close()
	cert := srv.Certificate()
	roots := x509.NewCertPool()
	roots.AddCert(cert)
	check := ca.NewNameCertVerifier("old.example.invalid,example.com", roots, nil)
	if err := check([]*x509.Certificate{cert}); err != nil {
		t.Error(err)
	}
	if err := ca.NewNameCertVerifier("old.example.invalid, example.com", roots, nil)([]*x509.Certificate{cert}); err != nil {
		t.Error(err)
	}
	for _, list := range []string{"old.example.invalid", "old.example.invalid,", ",", " , "} { // x509 takes "" for any name
		if err := ca.NewNameCertVerifier(list, roots, nil)([]*x509.Certificate{cert}); err == nil {
			t.Errorf("a certificate for another name passed for %q", list)
		}
	}
}

func TestBadLinkStaysOutOfTheLog(t *testing.T) {
	events := log.Subscribe()
	defer log.UnSubscribe(events)
	const id = "00000000-0000-4000-8000-00000000dead"
	Parse([]byte("vless://" + id + "@n.example.invalid?type=tcp#no-port\n" + "trojan://pw@n.example.invalid:443#B"))
	for {
		select {
		case e := <-events:
			if strings.Contains(e.Payload, id) {
				t.Errorf("the log has the link: %s", e.Payload)
			}
			if strings.Contains(e.Payload, "vless") {
				return
			}
		case <-time.After(2 * time.Second):
			t.Fatal("nothing was logged about the bad link")
		}
	}
}
