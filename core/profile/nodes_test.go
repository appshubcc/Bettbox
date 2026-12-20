package profile

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	mrand "math/rand"
	"net"
	"net/http"
	"net/http/httptest"
	"net/netip"
	"net/url"
	"reflect"
	"slices"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	"github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

const nodesProfile = `
proxies:
  - {name: hk1, type: ss, server: 1.1.1.1, port: 443, cipher: aes-128-gcm, password: p}
  - {name: us1, type: ss, server: 2.2.2.2, port: 443, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [香港, 手动选择]}
  - {name: 手动选择, type: select, proxies: [hk1, us1]}
  - {name: 香港, type: select, proxies: [hk1]}
  - {name: 全部, type: select, include-all: true}
  - {name: 嵌套, type: select, proxies: [香港]}
rules:
  - MATCH,默认代理
`

func nodeProxy(name string) map[string]any {
	return map[string]any{
		"name": name, "type": "socks5", "server": "9.9.9.9", "port": 1080,
	}
}

func patchedGroup(t *testing.T, groups []map[string]any, name string) map[string]any {
	t.Helper()
	for _, group := range groups {
		if group["name"] == name {
			return group
		}
	}
	t.Fatalf("group %s not found", name)
	return nil
}

func TestPatchNodesLanding(t *testing.T) {
	raw := parsePatchProfile(t, nodesProfile)
	patchNodes(raw, []PatchNode{{
		Proxy:  nodeProxy("land"),
		Dialer: "香港",
		Groups: []string{"默认代理", "香港", "嵌套", "缺失"},
	}})
	node := raw.Proxy[len(raw.Proxy)-1]
	if node["name"] != "land" || node["dialer-proxy"] != "香港" {
		t.Fatalf("unexpected node: %v", node)
	}
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "默认代理")); !reflect.DeepEqual(got, []string{"香港", "手动选择", "land"}) {
		t.Errorf("默认代理 = %v", got)
	}
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "香港")); !reflect.DeepEqual(got, []string{"hk1"}) {
		t.Errorf("front group must stay untouched: %v", got)
	}
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "嵌套")); !reflect.DeepEqual(got, []string{"香港", "land"}) {
		t.Errorf("嵌套 = %v", got)
	}
	if got := patchedGroup(t, raw.ProxyGroup, "全部")["exclude-filter"]; got != "^land$" {
		t.Errorf("include-all group exclude-filter = %v", got)
	}
	if _, err := ApplyPatch(raw, &PatchParams{HealthCheckTimeout: defaultHealthCheckTimeout}); err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	if got := cfg.Proxies["land"].ProxyInfo().DialerProxy; got != "香港" {
		t.Errorf("parsed dialer-proxy = %q", got)
	}
}

func TestPatchNodesFallbackAndRename(t *testing.T) {
	raw := parsePatchProfile(t, nodesProfile)
	proxy := nodeProxy("hk1")
	proxy["dialer-proxy"] = "stale"
	patchNodes(raw, []PatchNode{{
		Proxy:  proxy,
		Dialer: "日本",
		Groups: []string{"手动选择", "全部"},
	}})
	node := raw.Proxy[len(raw.Proxy)-1]
	if node["name"] != "hk1 2" {
		t.Fatalf("name = %v", node["name"])
	}
	if _, exist := node["dialer-proxy"]; exist {
		t.Errorf("missing front must drop dialer-proxy: %v", node)
	}
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "手动选择")); !reflect.DeepEqual(got, []string{"hk1 2", "hk1", "us1"}) {
		t.Errorf("手动选择 = %v", got)
	}
	if _, exist := patchedGroup(t, raw.ProxyGroup, "全部")["exclude-filter"]; exist {
		t.Errorf("targeted include-all group must not exclude the node")
	}
	if proxy["name"] != "hk1" || proxy["dialer-proxy"] != "stale" {
		t.Errorf("source proxy mutated: %v", proxy)
	}
}

func TestPatchNodesChainedCycle(t *testing.T) {
	raw := parsePatchProfile(t, nodesProfile)
	patchNodes(raw, []PatchNode{
		{Proxy: nodeProxy("a"), Dialer: "香港", Groups: []string{"手动选择"}},
		{Proxy: nodeProxy("b"), Dialer: "手动选择", Groups: []string{"香港", "默认代理"}},
	})
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "香港")); !reflect.DeepEqual(got, []string{"hk1"}) {
		t.Errorf("香港 = %v", got)
	}
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "默认代理")); !reflect.DeepEqual(got, []string{"香港", "手动选择", "b"}) {
		t.Errorf("默认代理 = %v", got)
	}
}

const managedLikeProfile = `
proxies:
  - {name: hk1, type: ss, server: 1.1.1.1, port: 443, cipher: aes-128-gcm, password: p}
  - {name: chained, type: ss, server: 3.3.3.3, port: 443, cipher: aes-128-gcm, password: p, dialer-proxy: hk1}
  - {name: 直连 IPv4, type: direct}
proxy-providers:
  remote: {type: inline, payload: [{name: r1, type: socks5, server: 4.4.4.4, port: 1080}]}
  pinned: {type: inline, payload: [{name: p1, type: socks5, server: 5.5.5.5, port: 1080}], override: {dialer-proxy: hk1}}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [香港, 手动选择]}
  - {name: 手动选择, type: select, include-all: true}
  - {name: 自动选择, type: url-test, include-all: true}
  - {name: AI, type: select, proxies: [默认代理, 手动选择, 香港]}
  - {name: AdBlock, type: select, proxies: [REJECT, PASS, 直连, 默认代理]}
  - {name: 直连, type: select, proxies: [直连 IPv4]}
  - {name: 香港, type: select, proxies: [hk1]}
  - {name: 低倍率节点, type: select, proxies: [hk1]}
rules:
  - MATCH,默认代理
`

func TestPatchNodesBeside(t *testing.T) {
	raw := parsePatchProfile(t, managedLikeProfile)
	patchNodes(raw, []PatchNode{{
		Proxy:  nodeProxy("land"),
		Dialer: "香港",
		Groups: []string{"默认代理", "手动选择"},
		Beside: "默认代理",
	}})
	joined := map[string]bool{"默认代理": true, "AI": true}
	for _, name := range []string{"默认代理", "AI", "AdBlock", "直连", "香港", "低倍率节点"} {
		members := groupMembers(patchedGroup(t, raw.ProxyGroup, name))
		has := len(members) > 0 && members[len(members)-1] == "land"
		if has != joined[name] {
			t.Errorf("%s members = %v", name, members)
		}
	}
	if _, exist := patchedGroup(t, raw.ProxyGroup, "手动选择")["exclude-filter"]; exist {
		t.Errorf("手动选择 must keep the node")
	}
	if got := patchedGroup(t, raw.ProxyGroup, "自动选择")["exclude-filter"]; got != "^land$" {
		t.Errorf("自动选择 exclude-filter = %v", got)
	}
	if _, err := config.ParseRawConfig(raw); err != nil {
		t.Fatal(err)
	}
}

func TestPatchNodesLibraryCycle(t *testing.T) {
	raw := parsePatchProfile(t, nodesProfile)
	patchNodes(raw, []PatchNode{
		{Proxy: nodeProxy("a"), Dialer: "b"},
		{Proxy: nodeProxy("b"), Dialer: "a"},
		{Proxy: nodeProxy("hk1"), Dialer: "us1"},
		{Proxy: nodeProxy("c"), Dialer: "hk1"},
	})
	dialers := map[string]any{}
	for _, proxy := range raw.Proxy[2:] {
		dialers[proxy["name"].(string)] = proxy["dialer-proxy"]
	}
	want := map[string]any{"a": "b", "b": nil, "hk1 2": "us1", "c": "hk1"}
	if !reflect.DeepEqual(dialers, want) {
		t.Errorf("dialers = %v", dialers)
	}
	if _, err := config.ParseRawConfig(raw); err != nil {
		t.Fatal(err)
	}
}

func TestParseNodes(t *testing.T) {
	uri := "ss://" + base64.StdEncoding.EncodeToString([]byte("aes-128-gcm:pass")) + "@1.2.3.4:8388#uri-node"
	cases := []struct {
		name  string
		text  string
		names []string
	}{
		{"uri", uri, []string{"uri-node"}},
		{"base64", base64.StdEncoding.EncodeToString([]byte(uri + "\n")), []string{"uri-node"}},
		{"single", "name: one\ntype: socks5\nserver: 1.1.1.1\nport: 1080\ndialer-proxy: x", []string{"one"}},
		{"flow", "- {name: two, type: http, server: 1.1.1.1, port: 80}", []string{"two"}},
		{"full", "mixed-port: 7890\nproxies:\n  - {name: three, type: socks5, server: 1.1.1.1, port: 1}\n  - {name: bad, type: nope}", []string{"three"}},
	}
	for _, item := range cases {
		proxies, _, err := parseNodes(item.text)
		if err != nil {
			t.Errorf("%s: %v", item.name, err)
			continue
		}
		names := make([]string, 0, len(proxies))
		for _, proxy := range proxies {
			names = append(names, proxy["name"].(string))
			if _, exist := proxy["dialer-proxy"]; exist {
				t.Errorf("%s: dialer-proxy must be stripped", item.name)
			}
		}
		if !reflect.DeepEqual(names, item.names) {
			t.Errorf("%s: names = %v, want %v", item.name, names, item.names)
		}
	}
	if _, _, err := parseNodes("hello world"); err == nil {
		t.Errorf("plain text must fail")
	}
}

type socksRelay struct {
	listener net.Listener
	mu       sync.Mutex
	targets  []string
}

func newSocksRelay(t *testing.T) *socksRelay {
	t.Helper()
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	relay := &socksRelay{listener: listener}
	t.Cleanup(func() { _ = listener.Close() })
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			go relay.serve(conn)
		}
	}()
	return relay
}

func (r *socksRelay) port() int {
	return r.listener.Addr().(*net.TCPAddr).Port
}

func (r *socksRelay) seen() []string {
	r.mu.Lock()
	defer r.mu.Unlock()
	return append([]string(nil), r.targets...)
}

func (r *socksRelay) serve(conn net.Conn) {
	defer func() { _ = conn.Close() }()
	head := make([]byte, 2)
	if _, err := io.ReadFull(conn, head); err != nil {
		return
	}
	if _, err := io.ReadFull(conn, make([]byte, head[1])); err != nil {
		return
	}
	if _, err := conn.Write([]byte{5, 0}); err != nil {
		return
	}
	request := make([]byte, 4)
	if _, err := io.ReadFull(conn, request); err != nil {
		return
	}
	var host string
	switch request[3] {
	case 1:
		addr := make([]byte, 4)
		if _, err := io.ReadFull(conn, addr); err != nil {
			return
		}
		host = net.IP(addr).String()
	case 3:
		size := make([]byte, 1)
		if _, err := io.ReadFull(conn, size); err != nil {
			return
		}
		name := make([]byte, size[0])
		if _, err := io.ReadFull(conn, name); err != nil {
			return
		}
		host = string(name)
	default:
		return
	}
	portBytes := make([]byte, 2)
	if _, err := io.ReadFull(conn, portBytes); err != nil {
		return
	}
	target := net.JoinHostPort(host, strconv.Itoa(int(portBytes[0])<<8|int(portBytes[1])))
	r.mu.Lock()
	r.targets = append(r.targets, target)
	r.mu.Unlock()
	upstream, err := net.Dial("tcp", target)
	if err != nil {
		_, _ = conn.Write([]byte{5, 5, 0, 1, 0, 0, 0, 0, 0, 0})
		return
	}
	defer func() { _ = upstream.Close() }()
	if _, err := conn.Write([]byte{5, 0, 0, 1, 0, 0, 0, 0, 0, 0}); err != nil {
		return
	}
	go func() { _, _ = io.Copy(upstream, conn) }()
	_, _ = io.Copy(conn, upstream)
}

func TestPatchNodesChainTraffic(t *testing.T) {
	target := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_, _ = io.WriteString(w, "landed")
	}))
	t.Cleanup(target.Close)
	targetAddr := target.Listener.Addr().(*net.TCPAddr)
	front := newSocksRelay(t)
	landing := newSocksRelay(t)

	raw := parsePatchProfile(t, fmt.Sprintf(`
proxies:
  - {name: hk1, type: socks5, server: 127.0.0.1, port: %d}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [香港]}
  - {name: 香港, type: select, proxies: [hk1]}
rules:
  - MATCH,默认代理
`, front.port()))
	patchNodes(raw, []PatchNode{{
		Proxy:  map[string]any{"name": "land", "type": "socks5", "server": "127.0.0.1", "port": landing.port()},
		Dialer: "香港",
		Groups: []string{"默认代理"},
	}})
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	tunnel.UpdateProxies(cfg.Proxies, cfg.Providers)
	t.Cleanup(func() { tunnel.UpdateProxies(map[string]constant.Proxy{}, map[string]provider.ProxyProvider{}) })

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	conn, err := cfg.Proxies["land"].DialContext(ctx, &constant.Metadata{
		NetWork: constant.TCP,
		Type:    constant.INNER,
		DstIP:   netip.MustParseAddr("127.0.0.1"),
		DstPort: uint16(targetAddr.Port),
	})
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = conn.Close() }()
	_ = conn.SetDeadline(time.Now().Add(10 * time.Second))
	if _, err := io.WriteString(conn, "GET / HTTP/1.0\r\nHost: target\r\n\r\n"); err != nil {
		t.Fatal(err)
	}
	body, err := io.ReadAll(conn)
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasSuffix(string(body), "landed") {
		t.Fatalf("unexpected response: %q", body)
	}
	if got, want := front.seen(), []string{net.JoinHostPort("127.0.0.1", strconv.Itoa(landing.port()))}; !reflect.DeepEqual(got, want) {
		t.Errorf("front relay targets = %v, want %v", got, want)
	}
	if got, want := landing.seen(), []string{targetAddr.String()}; !reflect.DeepEqual(got, want) {
		t.Errorf("landing relay targets = %v, want %v", got, want)
	}
}

const regionMarkedProfile = `
proxies:
  - {name: hk1, type: ss, server: 1.1.1.1, port: 443, cipher: aes-128-gcm, password: p}
  - {name: us1, type: ss, server: 2.2.2.2, port: 443, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: 默认代理, type: select, proxies: [香港, 美国, 手动选择]}
  - {name: 手动选择, type: select, include-all: true}
  - {name: AI, type: select, proxies: [默认代理, 手动选择, 香港, 美国]}
  - {name: 香港-自动选择, type: url-test, x-region: 香港, proxies: [hk1]}
  - {name: 香港, type: select, x-region: 香港, x-region-nodes: [HK Home, HK Land], proxies: [香港-自动选择, hk1]}
  - {name: 美国-自动选择, type: url-test, x-region: 美国, proxies: [us1]}
  - {name: 美国, type: select, x-region: 美国, x-region-nodes: [US Home], proxies: [美国-自动选择, us1]}
  - {name: 其他节点, type: select, proxies: [hk1]}
rules:
  - MATCH,默认代理
`

func TestPatchNodesRegions(t *testing.T) {
	raw := parsePatchProfile(t, regionMarkedProfile)
	defaults := []string{"默认代理", "手动选择"}
	patchNodes(raw, []PatchNode{
		{Proxy: nodeProxy("HK Home"), Groups: defaults, Beside: "默认代理", Regions: true},
		{Proxy: nodeProxy("HK Land"), Dialer: "香港", Groups: defaults, Beside: "默认代理", Landing: true},
		{Proxy: nodeProxy("US Pick"), Dialer: "香港", Groups: []string{"美国"}, Landing: true},
		{Proxy: nodeProxy("US Manual"), Groups: []string{"美国"}},
	})
	want := map[string][]string{
		"默认代理":    {"香港", "美国", "手动选择", "HK Home", "HK Land"},
		"AI":      {"默认代理", "手动选择", "香港", "美国", "HK Home", "HK Land"},
		"香港-自动选择": {"hk1", "HK Home"},
		"香港":      {"香港-自动选择", "HK Home", "hk1"},
		"美国-自动选择": {"us1", "US Manual"},
		"美国":      {"美国-自动选择", "US Pick", "US Manual", "us1"},
		"其他节点":    {"hk1"},
	}
	for name, members := range want {
		group := patchedGroup(t, raw.ProxyGroup, name)
		if got := groupMembers(group); !reflect.DeepEqual(got, members) {
			t.Errorf("%s members = %v", name, got)
		}
		if _, exist := group[regionMarker]; exist {
			t.Errorf("%s keeps %s", name, regionMarker)
		}
		if _, exist := group[regionNodesMarker]; exist {
			t.Errorf("%s keeps %s", name, regionNodesMarker)
		}
	}
	if _, err := config.ParseRawConfig(raw); err != nil {
		t.Fatal(err)
	}
}

func TestPatchNodesStripsRegionMarkersWithoutNodes(t *testing.T) {
	raw := parsePatchProfile(t, regionMarkedProfile)
	patchNodes(raw, nil)
	for _, group := range raw.ProxyGroup {
		if _, exist := group[regionMarker]; exist {
			t.Errorf("%v keeps %s", group["name"], regionMarker)
		}
	}
}

func TestPatchNodesScripted(t *testing.T) {
	raw := parsePatchProfile(t, nodesProfile)
	prependScriptNodes(raw, []map[string]any{nodeProxy("家宽"), nodeProxy("hk1"), nodeProxy("gone")})
	data, err := json.Marshal(raw)
	if err != nil {
		t.Fatal(err)
	}
	raw, err = decodeScriptedConfig(data)
	if err != nil {
		t.Fatal(err)
	}
	if got := raw.Proxy[1]["name"]; got != "hk1 2" {
		t.Fatalf("renamed script node = %v", got)
	}
	raw.Proxy = slices.DeleteFunc(raw.Proxy, func(proxy map[string]any) bool { return proxy["name"] == "gone" })
	hk := patchedGroup(t, raw.ProxyGroup, "香港")
	hk["proxies"] = append(hk["proxies"].([]any), "家宽")
	patchNodes(raw, []PatchNode{
		{Proxy: nodeProxy("家宽"), Groups: []string{"香港", "手动选择"}, Scripted: true},
		{Proxy: nodeProxy("hk1"), Groups: []string{"手动选择"}, Scripted: true},
		{Proxy: nodeProxy("gone"), Groups: []string{"手动选择"}, Scripted: true},
	})
	if len(raw.Proxy) != 4 {
		t.Fatalf("proxies = %v", raw.Proxy)
	}
	for _, proxy := range raw.Proxy {
		if _, exist := proxy[nodeMarker]; exist {
			t.Errorf("%v keeps %s", proxy["name"], nodeMarker)
		}
	}
	if got := groupMembers(hk); !reflect.DeepEqual(got, []string{"hk1", "家宽"}) {
		t.Errorf("香港 = %v", got)
	}
	if got := groupMembers(patchedGroup(t, raw.ProxyGroup, "手动选择")); !reflect.DeepEqual(got, []string{"家宽", "hk1 2", "hk1", "us1"}) {
		t.Errorf("手动选择 = %v", got)
	}
	if got, exist := patchedGroup(t, raw.ProxyGroup, "全部")["exclude-filter"]; exist {
		t.Errorf("include-all group must keep script nodes: %v", got)
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	for _, name := range []string{"家宽", "hk1 2"} {
		if _, ok := cfg.Proxies[name]; !ok {
			t.Errorf("%s missing", name)
		}
	}
}

const compatTestUUID = "3f6a1b2c-1111-4222-8333-444455556666"

var compatRealityKey = base64.RawURLEncoding.EncodeToString(make([]byte, 32))

func escapeCompat(s string) string { return strings.ReplaceAll(url.QueryEscape(s), "+", "%20") }

func mustParseOneNode(t *testing.T, link string) map[string]any {
	t.Helper()
	nodes, invalid, err := parseNodes(link)
	if err != nil || len(nodes) != 1 || invalid != 0 {
		t.Fatalf("parse %q: nodes=%d invalid=%d err=%v", link, len(nodes), invalid, err)
	}
	return nodes[0]
}

func expectImportReason(t *testing.T, text, reason, detail string) {
	t.Helper()
	_, _, err := parseNodes(text)
	var importErr *importError
	if !errors.As(err, &importErr) || importErr.Reason != reason || (detail != "" && importErr.Detail != detail) {
		t.Fatalf("parse %q: want reason %s/%s, got %v", text, reason, detail, err)
	}
	var result parseNodesResult
	_ = json.Unmarshal([]byte(HandleParseNodes(text)), &result)
	if result.Reason != reason || (detail != "" && result.Detail != detail) {
		t.Fatalf("HandleParseNodes reason=%q detail=%q, want %q/%q", result.Reason, result.Detail, reason, detail)
	}
}

func expectProxyField(t *testing.T, proxy map[string]any, key string, want any) {
	t.Helper()
	got := proxy[key]
	if fmt.Sprint(got) != fmt.Sprint(want) {
		t.Fatalf("%s = %#v, want %#v (proxy %v)", key, got, want, proxy)
	}
}

func TestShareLinkShadowsocksAndSocks(t *testing.T) {
	proxy := mustParseOneNode(t, "ss://YWVzLTEyOC1nY206b2M%2Fb2pIeHReTFdzRyRJNGJkUnQ@1.2.3.4:8388#trunc")
	expectProxyField(t, proxy, "password", "oc?ojHxt^LWsG$I4bdRt")
	expectProxyField(t, proxy, "cipher", "aes-128-gcm")

	proxy = mustParseOneNode(t, "ss://YWVzLTEyOC1nY206b2M/b2pIeHReTFdzRyRJNGJkUnQ@1.2.3.4:8388#raw")
	expectProxyField(t, proxy, "password", "oc?ojHxt^LWsG$I4bdRt")

	rng := mrand.New(mrand.NewSource(7))
	chars := []rune("abcXYZ0189?>~!@#$%^&*密码")
	for _, method := range []string{"aes-256-gcm", "aes-128-gcm", "chacha20-ietf-poly1305"} {
		for i := 0; i < 100; i++ {
			pw := make([]rune, 6+rng.Intn(18))
			for j := range pw {
				pw[j] = chars[rng.Intn(len(chars))]
			}
			b := base64.StdEncoding.EncodeToString([]byte(method + ":" + string(pw)))
			link := "ss://" + url.PathEscape(strings.TrimRight(b, "=")) + "@1.2.3.4:8388#n"
			p := mustParseOneNode(t, link)
			if p["password"] != string(pw) || p["cipher"] != method {
				t.Fatalf("%s %q decoded as %v / %v", method, string(pw), p["cipher"], p["password"])
			}
		}
	}

	proxy = mustParseOneNode(t, "ss://YWVzLTI1Ni1nY206cGFzc0AxLjIuMy40OjgzODg=#legacy")
	expectProxyField(t, proxy, "cipher", "aes-256-gcm")
	expectProxyField(t, proxy, "password", "pass")
	expectProxyField(t, proxy, "name", "legacy")

	proxy = mustParseOneNode(t, "socks://dTp4Pnk%2Feg@1.2.3.4:1080#slash")
	expectProxyField(t, proxy, "username", "u")
	expectProxyField(t, proxy, "password", "x>y?z")

	proxy = mustParseOneNode(t, "socks://dTp4Pnk/eg@1.2.3.4:1080#rawslash")
	expectProxyField(t, proxy, "username", "u")
	expectProxyField(t, proxy, "password", "x>y?z")

	proxy = mustParseOneNode(t, "socks://user:p%40ss@1.2.3.4:1080#plain")
	expectProxyField(t, proxy, "username", "user")
	expectProxyField(t, proxy, "password", "p@ss")

	proxy = mustParseOneNode(t, "socks://Og@1.2.3.4:1080#")
	expectProxyField(t, proxy, "username", "")
	expectProxyField(t, proxy, "name", "1.2.3.4:1080")
}

func TestShareLinkTuicVmessVlessTrojanHy2(t *testing.T) {
	proxy := mustParseOneNode(t, "tuic://"+escapeCompat(compatTestUUID+":tpass")+"@example.com:443?sni=example.com&alpn=h3&allow_insecure=1&congestion_control=bbr#tuic")
	expectProxyField(t, proxy, "uuid", compatTestUUID)
	expectProxyField(t, proxy, "password", "tpass")
	expectProxyField(t, proxy, "skip-cert-verify", true)
	if _, ok := proxy["token"]; ok {
		t.Fatalf("token kept: %v", proxy)
	}

	vmessLink := func(payload map[string]any) string {
		raw, _ := json.Marshal(payload)
		return "vmess://" + base64.StdEncoding.EncodeToString(raw)
	}
	echRaw := base64.StdEncoding.EncodeToString([]byte("ech-config-list"))
	ng := map[string]any{
		"v": "2", "ps": "ng", "add": "example.com", "port": "443", "id": compatTestUUID, "aid": "0",
		"scy": "auto", "net": "tcp", "type": "none", "host": "", "path": "", "tls": "tls", "sni": "example.com",
		"alpn": "", "fp": "chrome", "insecure": true, "pcs": "sha256fp", "ech": strings.TrimRight(echRaw, "="),
	}
	proxy = mustParseOneNode(t, vmessLink(ng))
	if _, ok := proxy["alpn"]; ok {
		t.Fatalf("empty alpn kept: %v", proxy["alpn"])
	}
	expectProxyField(t, proxy, "client-fingerprint", "chrome")
	expectProxyField(t, proxy, "skip-cert-verify", true)
	expectProxyField(t, proxy, "fingerprint", "sha256fp")
	expectProxyField(t, proxy, "ech-opts", map[string]any{"enable": true, "config": echRaw})

	kcp := map[string]any{
		"v": 2, "ps": "kcp", "add": "example.com", "port": 443, "id": compatTestUUID, "aid": 0,
		"net": "kcp", "type": "wechat-video", "path": "seed1", "tls": "",
	}
	proxy = mustParseOneNode(t, vmessLink(kcp))
	expectProxyField(t, proxy, "network", "kcp")
	expectProxyField(t, proxy, "mkcp-opts", map[string]any{"seed": "seed1", "header": "wechat-video"})

	proxy = mustParseOneNode(t, "vmess://"+compatTestUUID+"@example.com:443?type=kcp&seed=s1#aead-kcp")
	expectProxyField(t, proxy, "mkcp-opts", map[string]any{"seed": "s1"})

	expectImportReason(t, vmessLink(map[string]any{"v": 2, "ps": "x", "add": "example.com", "port": 443, "id": compatTestUUID, "net": "xhttp", "path": "/x", "tls": "tls"}), importReasonUnsupportedTransport, "vmess+xhttp")
	expectImportReason(t, vmessLink(map[string]any{"v": 2, "ps": "q", "add": "example.com", "port": 443, "id": compatTestUUID, "net": "quic"}), importReasonUnsupportedTransport, "vmess+quic")

	proxy = mustParseOneNode(t, "vless://"+compatTestUUID+"@e.com:443?encryption=none&security=none&type=raw#raw")
	expectProxyField(t, proxy, "network", "tcp")

	proxy = mustParseOneNode(t, "vless://"+compatTestUUID+"@e.com:443?encryption=none&security=tls&sni=e.com&type=splithttp&path=%2Fs#sh")
	expectProxyField(t, proxy, "network", "xhttp")
	expectProxyField(t, proxy, "xhttp-opts", map[string]any{"path": "/s"})

	proxy = mustParseOneNode(t, "vless://"+compatTestUUID+"@e.com:443?encryption=none&security=tls&sni=e.com&ech=cloudflare-ech.com+https://1.1.1.1/dns-query&type=tcp#ech-plus")
	expectProxyField(t, proxy, "ech-opts", map[string]any{"enable": true, "query-server-name": "cloudflare-ech.com"})

	expectImportReason(t, "vless://"+compatTestUUID+"@e.com:443?encryption=none&security=none&type=kcp&seed=a#k", importReasonUnsupportedTransport, "vless+kcp")
	expectImportReason(t, "vless://"+compatTestUUID+"@e.com:443?encryption=none&security=none&type=quic#q", importReasonUnsupportedTransport, "vless+quic")

	proxy = mustParseOneNode(t, "trojan://pw@example.com:443?security=reality&sni=www.apple.com&fp=chrome&pbk="+compatRealityKey+"&sid=ab&support-x25519mlkem768=1&type=tcp&headerType=none#tr")
	expectProxyField(t, proxy, "reality-opts", map[string]any{"public-key": compatRealityKey, "short-id": "ab", "support-x25519mlkem768": true})
	expectImportReason(t, "trojan://pw@example.com:443?security=tls&sni=e.com&type=xhttp&path=%2Fx#tx", importReasonUnsupportedTransport, "trojan+xhttp")
	expectImportReason(t, "trojan://pw@example.com:443?security=tls&sni=e.com&headerType=http#th", importReasonUnsupportedTransport, "trojan+tcp-http")

	proxy = mustParseOneNode(t, "hysteria2://"+escapeCompat("hy:pw")+"@example.com:443?sni=example.com&alpn=h3&insecure=1&obfs=salamander&obfs-password=o%20b&mport=20000:30000,40000#hy")
	expectProxyField(t, proxy, "ports", "20000-30000,40000")
	expectProxyField(t, proxy, "password", "hy:pw")

	proxy = mustParseOneNode(t, "hysteria2://pw@example.com:443?sni=example.com&obfs=gecko&obfs-password=x&minPacketSize=120&maxPacketSize=1200#gecko")
	expectProxyField(t, proxy, "obfs", "gecko")
	expectProxyField(t, proxy, "obfs-min-packet-size", 120)
	expectProxyField(t, proxy, "obfs-max-packet-size", 1200)

	expectImportReason(t, "hysteria2://pw@example.com:443?sni=example.com&obfs=custom&obfs-password=x#badobfs", importReasonUnsupportedTransport, "hysteria2 obfs custom")

	proxy = mustParseOneNode(t, "hysteria2://pw@example.com:20000-30000?sni=example.com&allow_insecure=1&ech="+escapeCompat(echRaw)+"#hop")
	expectProxyField(t, proxy, "ports", "20000-30000")
	expectProxyField(t, proxy, "skip-cert-verify", true)
	expectProxyField(t, proxy, "ech-opts", map[string]any{"enable": true, "config": echRaw})

	proxy = mustParseOneNode(t, "hysteria2+realm+http://tok@realm.example.com:8080/myrealm?sni=example.com&auth=pw#r")
	realm := proxy["realm-opts"].(map[string]any)
	if realm["server-url"] != "http://realm.example.com:8080" || realm["realm-id"] != "myrealm" {
		t.Fatalf("realm opts %v", realm)
	}
}

func TestShareLinkWireGuardNaiveMasque(t *testing.T) {
	privBytes := make([]byte, 32)
	privBytes[0], privBytes[1], privBytes[31] = 0xfb, 0xff, 0x40
	pubBytes := make([]byte, 32)
	pubBytes[0], pubBytes[1], pubBytes[31] = 0xfb, 0xef, 0x01
	priv := base64.StdEncoding.EncodeToString(privBytes)
	pub := base64.StdEncoding.EncodeToString(pubBytes)
	link := "wireguard://" + strings.TrimRight(priv, "=") + "@1.2.3.4:51820?publickey=" + strings.TrimRight(pub, "=") +
		"&reserved=" + escapeCompat("1,2,3") + "&address=" + escapeCompat("10.0.0.2/32, fd00::2/128") + "&mtu=1280&dns=" + escapeCompat("1.1.1.1,8.8.8.8") + "#wg"
	proxy := mustParseOneNode(t, link)
	expectProxyField(t, proxy, "type", "wireguard")
	expectProxyField(t, proxy, "private-key", priv)
	expectProxyField(t, proxy, "public-key", pub)
	expectProxyField(t, proxy, "reserved", []int{1, 2, 3})
	expectProxyField(t, proxy, "ip", "10.0.0.2/32")
	expectProxyField(t, proxy, "ipv6", "fd00::2/128")
	expectProxyField(t, proxy, "mtu", 1280)

	naiveLink := "naive+https://" + escapeCompat("us:er") + ":" + escapeCompat("p@ss") + "@example.com:443?sni=example.com&insecure-concurrency=2#nv"
	if features.NoNaive {
		expectImportReason(t, naiveLink, importReasonUnsupportedTransport, "naive")
		expectImportReason(t, "name: nv\ntype: naive\nserver: example.com\nport: 443", importReasonUnsupportedTransport, "naive")
	} else {
		proxy = mustParseOneNode(t, naiveLink)
		expectProxyField(t, proxy, "type", "naive")
		expectProxyField(t, proxy, "username", "us:er")
		expectProxyField(t, proxy, "password", "p@ss")
		expectProxyField(t, proxy, "protocol", "https")
		expectProxyField(t, proxy, "insecure-concurrency", 2)
		if _, ok := proxy["udp"]; ok {
			t.Fatalf("unexpected udp field on naive proxy: %v", proxy)
		}

		proxy = mustParseOneNode(t, "naive+quic://secret@example.com#nq")
		expectProxyField(t, proxy, "protocol", "quic")
		expectProxyField(t, proxy, "port", 443)
		expectProxyField(t, proxy, "password", "secret")
	}

	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	privDER, _ := x509.MarshalECPrivateKey(key)
	pubDER, _ := x509.MarshalPKIXPublicKey(&key.PublicKey)
	mPriv := base64.StdEncoding.EncodeToString(privDER)
	mPub := base64.StdEncoding.EncodeToString(pubDER)
	mLink := "masque://" + escapeCompat(mPriv) + "@example.com:443?publickey=" + escapeCompat(mPub) +
		"&address=" + escapeCompat("172.16.0.2/32,2606:4700::2/128") + "&dns=1.1.1.1#mq"
	proxy = mustParseOneNode(t, mLink)
	expectProxyField(t, proxy, "type", "masque")
	expectProxyField(t, proxy, "private-key", mPriv)
	expectProxyField(t, proxy, "ip", "172.16.0.2/32")
	expectProxyField(t, proxy, "ipv6", "2606:4700::2/128")
}

func TestShareLinkImportReasonsAndSkipped(t *testing.T) {
	expectImportReason(t, "v2rayn://"+base64.StdEncoding.EncodeToString([]byte(`{"ConfigType":5}`)), importReasonInnerFormat, "")
	expectImportReason(t, "nekobox://AAAA", importReasonInnerFormat, "")
	expectImportReason(t, "https://sub.example.com:8443/api/v1/client/subscribe?token=abc", importReasonSubscriptionURL, "")
	expectImportReason(t, "https://sub.example.com:8443/?token=abc", importReasonSubscriptionURL, "")
	expectImportReason(t, "https://example.com/sub", importReasonSubscriptionURL, "")
	expectImportReason(t, "clash://install-config?url=https%3A%2F%2Fexample.com%2Fsub", importReasonSubscriptionURL, "")
	expectImportReason(t, "mihomo://install-config?url=https%3A%2F%2Fexample.com%2Fsub", importReasonSubscriptionURL, "")
	expectImportReason(t, "sing-box://import-remote-profile?url=https%3A%2F%2Fexample.com%2Fsub", importReasonSubscriptionURL, "")
	expectImportReason(t, "hello world", importReasonNoLinks, "")
	expectImportReason(t, "{\n  \"outbounds\": [{\"protocol\": \"vless\"}]\n}", importReasonFullConfig, "")
	expectImportReason(t, "// leading comment\n{\n  \"outbounds\": [{\"protocol\": \"vless\"}]\n}", importReasonFullConfig, "")
	expectImportReason(t, "```json\n{\n  // comment\n  \"outbounds\": [{\"protocol\": \"vless\"}]\n}\n```", importReasonFullConfig, "")
	expectImportReason(t, "foo://bar@x.com:1#f", importReasonUnsupportedScheme, "foo")
	expectImportReason(t, "链接: foo://bar@x.com:1#f\nnot a link", importReasonUnsupportedScheme, "foo")

	httpsProxy := mustParseOneNode(t, "https://1.2.3.4:443#https-proxy")
	expectProxyField(t, httpsProxy, "type", "http")
	expectProxyField(t, httpsProxy, "tls", true)

	proxy := mustParseOneNode(t, "vless://"+compatTestUUID+"@e.com:443?encryption=none&security=tls&type=tcp#HK https://t.me/channel")
	expectProxyField(t, proxy, "name", "HK https://t.me/channel")

	priv := base64.StdEncoding.EncodeToString(make([]byte, 32))
	text := strings.Join([]string{
		"免费节点分享：",
		"频道：https://t.me/channel",
		"wireguard://" + escapeCompat(priv) + "@1.2.3.4:51820?publickey=" + escapeCompat(priv) + "&address=10.0.0.2#wg",
		"vless://" + compatTestUUID + "@e.com:443?encryption=none&security=tls&type=tcp#ok",
		"v2rayn://AAAA",
		"foo://bar@x.com:1",
	}, "\r\n")
	nodes, invalid, err := parseNodes(text)
	if err != nil || len(nodes) != 2 || invalid != 2 {
		t.Fatalf("nodes=%d invalid=%d err=%v", len(nodes), invalid, err)
	}
	var result parseNodesResult
	_ = json.Unmarshal([]byte(HandleParseNodes(text)), &result)
	if result.Invalid != 2 || result.Reason != "" {
		t.Fatalf("result %+v", result)
	}

	nodes, invalid, err = parseNodes("节点 socks://Og@1.2.3.4:1080#a vless://" + compatTestUUID + "@e.com:443?encryption=none&type=tcp#b")
	if err != nil || len(nodes) != 2 || invalid != 0 {
		t.Fatalf("one-line paste: nodes=%d invalid=%d err=%v", len(nodes), invalid, err)
	}
}
