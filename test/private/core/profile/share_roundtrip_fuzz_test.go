package profile

import (
	"fmt"
	"sort"
	"strings"
	"testing"
	"time"
	"unicode/utf8"

	"github.com/metacubex/mihomo/adapter"
)

var shareValuePool = []string{
	"", "a", "香港 01", "p@ss:word", "a#b", "a?b&c=d", "50%", "a/b", "a b", " lead", "trail ",
	"x+y", "a\nb", "[::1]", "2001:db8::1", "1.2.3.4", "example.com", "h2,http/1.1", "0123abcd",
	"b831381d-6324-4d53-ad4f-8cda48b30811", "SbVKOEMjK0sIlbwg4akyBg5mL5KZwwB-ed4eEE7YnRc",
	"AAAAAAAAAAAAAAAAAAAAAA==", "aes-256-gcm", "2022-blake3-aes-128-gcm", "chacha20-ietf-poly1305",
	"/ray?ed=2048", "Sec-WebSocket-Protocol", "\u00a0", "%2F", "true", "0", "443", "1000-2000",
	"cHJpdmF0ZWtleXByaXZhdGVrZXlwcml2YXRla2V5MDA=", "10.0.0.2/32", "fd00::2/128", "chrome", "bbr",
}

type shareGen struct {
	fb *fuzzBytes
}

func (g shareGen) value() string {
	if g.fb.byte()&3 == 0 {
		return strings.Map(func(r rune) rune {
			if r < 0x20 || r == 0x7f || r == utf8.RuneError {
				return -1
			}
			return r
		}, strings.ToValidUTF8(g.fb.str(24), ""))
	}
	return g.fb.pick(shareValuePool)
}

func (g shareGen) maybe(m map[string]any, key string) {
	if g.fb.bool() {
		m[key] = g.value()
	}
}

func (g shareGen) maybeBool(m map[string]any, key string) {
	if g.fb.bool() {
		m[key] = g.fb.bool()
	}
}

var shareTypes = []string{"ss", "ssr", "vmess", "vless", "trojan", "hysteria", "hysteria2", "tuic", "anytls", "socks5", "http", "wireguard", "naive", "masque", "mieru"}

func (g shareGen) mapping() map[string]any {
	kind := g.fb.pick(shareTypes)
	m := map[string]any{"type": kind, "name": g.value(), "server": g.fb.pick([]string{"example.com", "1.2.3.4", "2001:db8::1", "sub.example.co.uk", "xn--fiqs8s.example"})}
	if g.fb.byte()&7 == 0 {
		m["server"] = g.value()
	}
	switch g.fb.intn(4) {
	case 0:
		m["port"] = g.fb.intn(65535) + 1
	case 1:
		m["port"] = "8443"
	default:
		m["port"] = 443
	}
	switch kind {
	case "ss":
		m["cipher"] = g.fb.pick([]string{"aes-128-gcm", "aes-256-gcm", "chacha20-ietf-poly1305", "2022-blake3-aes-128-gcm", g.value()})
		m["password"] = g.value()
		g.maybeBool(m, "udp-over-tcp")
		switch g.fb.intn(3) {
		case 1:
			m["plugin"] = "obfs"
			m["plugin-opts"] = map[string]any{"mode": g.fb.pick([]string{"tls", "http", g.value()}), "host": g.value()}
		case 2:
			m["plugin"] = "v2ray-plugin"
			m["plugin-opts"] = map[string]any{"mode": "websocket", "host": g.value(), "path": g.value(), "tls": g.fb.bool()}
		}
	case "ssr":
		for _, k := range []string{"cipher", "password", "obfs", "protocol", "obfs-param", "protocol-param"} {
			m[k] = g.value()
		}
	case "vmess", "vless", "trojan":
		if kind == "trojan" {
			m["password"] = g.value()
			g.maybe(m, "sni")
		} else {
			m["uuid"] = g.fb.pick([]string{"b831381d-6324-4d53-ad4f-8cda48b30811", g.value()})
			g.maybe(m, "servername")
		}
		if kind == "vmess" {
			m["alterId"] = g.fb.intn(3)
			m["cipher"] = g.fb.pick([]string{"auto", "none", "zero", g.value()})
		}
		if kind == "vless" {
			g.maybe(m, "flow")
			g.maybe(m, "encryption")
			g.maybeBool(m, "packet-addr")
			if g.fb.bool() {
				m["reality-opts"] = map[string]any{"public-key": g.value(), "short-id": g.value()}
			}
		}
		g.maybeBool(m, "tls")
		g.maybeBool(m, "skip-cert-verify")
		g.maybe(m, "client-fingerprint")
		g.maybe(m, "fingerprint")
		if g.fb.bool() {
			m["alpn"] = []any{g.value(), g.value()}
		}
		switch net := g.fb.pick([]string{"", "tcp", "ws", "grpc", "http", "h2", "xhttp"}); net {
		case "ws":
			m["network"] = net
			opts := map[string]any{"path": g.value(), "headers": map[string]any{"Host": g.value()}}
			if g.fb.bool() {
				opts["max-early-data"] = g.fb.intn(4096)
				opts["early-data-header-name"] = "Sec-WebSocket-Protocol"
			}
			g.maybeBool(opts, "v2ray-http-upgrade")
			m["ws-opts"] = opts
		case "grpc":
			m["network"] = net
			m["grpc-opts"] = map[string]any{"grpc-service-name": g.value()}
		case "http":
			m["network"] = net
			m["http-opts"] = map[string]any{"path": []any{g.value()}, "headers": map[string]any{"Host": []any{g.value()}}, "method": g.value()}
		case "h2":
			m["network"] = net
			m["h2-opts"] = map[string]any{"path": g.value(), "host": []any{g.value()}}
		case "xhttp":
			m["network"] = net
			m["xhttp-opts"] = map[string]any{"path": g.value(), "host": g.value(), "mode": g.fb.pick([]string{"auto", "packet-up", "stream-one", g.value()})}
		case "tcp":
			m["network"] = net
		}
	case "hysteria":
		for _, k := range []string{"sni", "obfs", "auth-str", "protocol", "up", "down"} {
			g.maybe(m, k)
		}
		g.maybeBool(m, "skip-cert-verify")
		if g.fb.bool() {
			m["alpn"] = []any{g.value()}
		}
	case "hysteria2":
		for _, k := range []string{"password", "sni", "obfs", "obfs-password", "fingerprint", "up", "down", "ports"} {
			g.maybe(m, k)
		}
		g.maybeBool(m, "skip-cert-verify")
		if g.fb.bool() {
			m["alpn"] = []any{g.value()}
		}
	case "tuic":
		if g.fb.bool() {
			m["uuid"] = g.value()
			m["password"] = g.value()
		} else {
			m["token"] = g.value()
		}
		for _, k := range []string{"congestion-controller", "sni", "udp-relay-mode"} {
			g.maybe(m, k)
		}
		g.maybeBool(m, "disable-sni")
		if g.fb.bool() {
			m["alpn"] = []any{g.value()}
		}
	case "anytls":
		m["password"] = g.value()
		g.maybe(m, "sni")
		g.maybe(m, "fingerprint")
		g.maybeBool(m, "skip-cert-verify")
	case "socks5", "http":
		g.maybe(m, "username")
		g.maybe(m, "password")
		g.maybeBool(m, "tls")
	case "wireguard", "masque":
		m["private-key"] = g.value()
		m["public-key"] = g.value()
		g.maybe(m, "ip")
		g.maybe(m, "ipv6")
		if g.fb.bool() {
			m["mtu"] = g.fb.intn(9000)
		}
		if g.fb.bool() {
			m["dns"] = []any{g.value()}
		}
		if kind == "wireguard" {
			g.maybe(m, "pre-shared-key")
			if g.fb.bool() {
				m["reserved"] = []any{g.fb.intn(256), g.fb.intn(256), g.fb.intn(256)}
			}
		} else {
			g.maybe(m, "sni")
			g.maybe(m, "uri")
			g.maybeBool(m, "skip-cert-verify")
		}
	case "naive":
		g.maybe(m, "username")
		g.maybe(m, "password")
		g.maybe(m, "sni")
		m["protocol"] = g.fb.pick([]string{"https", "quic", ""})
		if g.fb.bool() {
			m["insecure-concurrency"] = g.fb.intn(8)
		}
	case "mieru":
		m["username"] = g.value()
		m["password"] = g.value()
		m["transport"] = g.fb.pick([]string{"TCP", "UDP", g.value()})
		g.maybe(m, "multiplexing")
		g.maybe(m, "handshake-mode")
		g.maybe(m, "traffic-pattern")
	}
	return m
}

func shareNorm(v any) string {
	switch x := v.(type) {
	case nil:
		return ""
	case []any:
		parts := make([]string, len(x))
		for i, item := range x {
			parts[i] = shareNorm(item)
		}
		return strings.Join(parts, ",")
	case []string:
		return strings.Join(x, ",")
	case map[string]any:
		keys := make([]string, 0, len(x))
		for k := range x {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		parts := make([]string, 0, len(keys))
		for _, k := range keys {
			parts = append(parts, k+"="+shareNorm(x[k]))
		}
		return "{" + strings.Join(parts, ";") + "}"
	case bool:
		if !x {
			return ""
		}
		return "true"
	}
	return fmt.Sprint(v)
}

func sharePath(m map[string]any, path string) any {
	var cur any = m
	for _, key := range strings.Split(path, ".") {
		mm, ok := cur.(map[string]any)
		if !ok {
			return nil
		}
		cur = mm[key]
	}
	return cur
}

var shareComparable = map[string][]string{
	"ss":        {"name", "server", "port", "cipher", "password", "udp-over-tcp", "plugin", "plugin-opts.mode", "plugin-opts.host", "plugin-opts.path", "plugin-opts.tls"},
	"ssr":       {"name", "server", "port", "cipher", "password", "obfs", "protocol", "obfs-param", "protocol-param"},
	"vmess":     {"name", "server", "port", "uuid", "alterId", "cipher", "tls", "servername", "alpn", "client-fingerprint", "network", "ws-opts.path", "ws-opts.headers.Host", "grpc-opts.grpc-service-name", "h2-opts.path", "h2-opts.host"},
	"vless":     {"name", "server", "port", "uuid", "flow", "tls", "servername", "alpn", "client-fingerprint", "fingerprint", "skip-cert-verify", "network", "reality-opts.public-key", "reality-opts.short-id", "ws-opts.path", "ws-opts.headers.Host", "grpc-opts.grpc-service-name", "h2-opts.path", "h2-opts.host", "xhttp-opts.path", "xhttp-opts.host", "xhttp-opts.mode", "packet-addr"},
	"trojan":    {"name", "server", "port", "password", "sni", "alpn", "client-fingerprint", "fingerprint", "skip-cert-verify", "network", "ws-opts.path", "ws-opts.headers.Host", "grpc-opts.grpc-service-name"},
	"hysteria":  {"name", "server", "port", "sni", "obfs", "alpn", "auth-str", "protocol", "up", "down", "skip-cert-verify"},
	"hysteria2": {"name", "server", "password", "sni", "obfs", "obfs-password", "alpn", "fingerprint", "up", "down", "skip-cert-verify"},
	"tuic":      {"name", "server", "port", "uuid", "password", "token", "congestion-controller", "alpn", "sni", "disable-sni", "udp-relay-mode"},
	"anytls":    {"name", "server", "port", "password", "sni", "fingerprint", "skip-cert-verify"},
	"socks5":    {"name", "server", "port", "username", "password"},
	"http":      {"name", "server", "port", "username", "password", "tls"},
	"wireguard": {"name", "server", "port", "private-key", "public-key", "pre-shared-key", "ip", "ipv6", "mtu", "reserved", "dns"},
	"naive":     {"name", "server", "port", "username", "password", "sni", "insecure-concurrency"},
	"masque":    {"name", "server", "port", "private-key", "public-key", "ip", "ipv6", "sni", "uri", "mtu", "skip-cert-verify", "dns"},
	"mieru":     {"name", "server", "port", "username", "password", "transport", "multiplexing", "handshake-mode", "traffic-pattern"},
}

func FuzzShareLinkRoundTrip(f *testing.F) {
	for i := 0; i < len(shareTypes); i++ {
		f.Add([]byte{byte(i), 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1})
		f.Add([]byte{byte(i), 0, 0, 3, 2, 5, 7, 9, 11, 13, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1})
	}
	f.Fuzz(func(t *testing.T, data []byte) {
		g := shareGen{fb: &fuzzBytes{data: data}}
		mapping := g.mapping()
		kind := mapping["type"].(string)
		withTimeout(t, 20*time.Second, func() {
			link := proxyShareLink(mapping)
			if link == "" {
				return
			}
			proxies, _, err := convertShareLine(link)
			if err != nil || len(proxies) != 1 {
				reportDiff(t, "roundtrip/"+kind+"/import", data, "%s: link %q did not import: %v (%d)", kind, link, err, len(proxies))
				return
			}
			got := proxies[0]
			gotKind, _ := got["type"].(string)
			wantKind := kind
			if kind == "socks5" || kind == "http" {
				wantKind = kind
			}
			if !strings.EqualFold(gotKind, wantKind) {
				reportDiff(t, "roundtrip/"+kind+"/type", data, "%s: type became %q via %q", kind, gotKind, link)
			}
			for _, field := range shareComparable[kind] {
				want, have := shareNorm(sharePath(mapping, field)), shareNorm(sharePath(got, field))
				if field == "port" && kind == "mieru" {
					have = shareNorm(got["port"])
				}
				if want == "" && field != "name" {
					continue
				}
				if want != have {
					reportDiff(t, "roundtrip/"+kind+"/"+field, data, "%s.%s: %q -> %q via %q", kind, field, want, have, link)
				}
			}
			if proxy, err := adapter.ParseProxy(cloneMapping(got)); err == nil {
				_ = proxy.Close()
			}
		})
	})
}
