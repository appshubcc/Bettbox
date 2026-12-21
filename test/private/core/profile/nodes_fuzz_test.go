package profile

import (
	"encoding/base64"
	"encoding/json"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/common/convert"
)

var shareLinkSeeds = []string{
	"ss://YWVzLTI1Ni1nY206cGFzc3dvcmQ@1.2.3.4:8388#ss1",
	"ss://aes-128-gcm:pass@example.com:443?plugin=obfs-local%3Bobfs%3Dtls%3Bobfs-host%3Dbing.com#n",
	"ss://MjAyMi1ibGFrZTMtYWVzLTEyOC1nY206QUFBQUFBQUFBQUFBQUFBQUFBQUFBQT09@[2001:db8::1]:443/?udp-over-tcp=true#v6",
	"ssr://" + base64.RawURLEncoding.EncodeToString([]byte("ssr.example.com:443:auth_sha1_v4:chacha20-ietf:tls1.2_ticket_auth:"+base64.RawURLEncoding.EncodeToString([]byte("secret"))+"/?remarks="+base64.RawURLEncoding.EncodeToString([]byte("SSR"))+"&obfsparam="+base64.RawURLEncoding.EncodeToString([]byte("a.com")))),
	"vmess://" + base64.StdEncoding.EncodeToString([]byte(`{"v":"2","ps":"vm","add":"v.example.com","port":"443","id":"b831381d-6324-4d53-ad4f-8cda48b30811","aid":"0","scy":"auto","net":"ws","type":"none","host":"v.example.com","path":"/ray","tls":"tls","sni":"v.example.com","alpn":"h2,http/1.1","fp":"chrome"}`)),
	"vmess://" + base64.StdEncoding.EncodeToString([]byte(`{"add":"1.1.1.1","port":443,"id":"b831381d-6324-4d53-ad4f-8cda48b30811","net":"grpc","path":"svc","tls":"tls"}`)),
	"vmess://auto:b831381d-6324-4d53-ad4f-8cda48b30811@v.example.com:443?remarks=r&obfs=websocket&path=/w&obfsParam=%7B%22Host%22:%22h.com%22%7D&tls=1",
	"vless://b831381d-6324-4d53-ad4f-8cda48b30811@1.1.1.1:443?encryption=none&flow=xtls-rprx-vision&security=reality&sni=www.apple.com&fp=safari&pbk=SbVKOEMjK0sIlbwg4akyBg5mL5KZwwB-ed4eEE7YnRc&sid=0123abcd&type=grpc&serviceName=svc#VLESS",
	"vless://b831381d-6324-4d53-ad4f-8cda48b30811@x.com:443?type=xhttp&path=%2Fx&mode=packet-up&extra=%7B%22xPaddingBytes%22%3A%22100-1000%22%7D&security=tls#xh",
	"vless://b831381d-6324-4d53-ad4f-8cda48b30811@x.com:443?type=ws&path=%2Fws%3Fed%3D2048&host=h&security=tls&alpn=h2%2Chttp%2F1.1&ech=AEX%2B#ws",
	"trojan://pass%20word@t.example.com:443?sni=t.example.com&allowInsecure=1&alpn=h2,http/1.1#Trojan",
	"trojan://p@t.example.com:443?type=grpc&serviceName=s&security=tls#g",
	"hysteria2://auth@h.example.com:443?sni=h&obfs=salamander&obfs-password=x&insecure=1&mport=1000-2000#hy2",
	"hy2://auth@h.example.com:20000-30000/?up=10&down=100#hy",
	"hysteria2+realm://auth@realm.example.com/abc?token=t&stun=stun.l.google.com:19302#realm",
	"hysteria://h.example.com:443?protocol=udp&auth=a&peer=h&upmbps=10&downmbps=50&alpn=h3&obfsParam=x#hy1",
	"tuic://b831381d-6324-4d53-ad4f-8cda48b30811:pass@t.example.com:443?congestion_control=bbr&alpn=h3&sni=t&udp_relay_mode=native#tuic",
	"anytls://pass@a.example.com:443?sni=a&insecure=1#anytls",
	"socks5://user:pass@s.example.com:1080#socks",
	"socks://dXNlcjpwYXNz@1.2.3.4:1080#b64",
	"http://user:pass@h.example.com:8080#http",
	"https://h.example.com:8443#https",
	"wireguard://" + "cHJpdmF0ZWtleXByaXZhdGVrZXlwcml2YXRla2V5MDA=" + "@wg.example.com:51820?publickey=cHVibGlja2V5cHVibGlja2V5cHVibGlja2V5MDAwMDA%3D&address=10.0.0.2%2F32,fd00::2%2F128&reserved=1,2,3&mtu=1280#wg",
	"wg://key@1.2.3.4:51820?publickey=pk&ip=10.0.0.2&reserved=AQID#wg2",
	"naive+https://user:pass@n.example.com:443?padding=true#naive",
	"naive+quic://user:pass@n.example.com#nq",
	"masque://key@m.example.com:443?public-key=pk&ip=172.16.0.2&ipv6=fd01::2#masque",
	"mierus://user:pass@m.example.com?port=2999&protocol=TCP&profile=p#mieru",
	"clash://install-config?url=https%3A%2F%2Fexample.com%2Fsub",
	"https://example.com/sub?token=abc",
	"v2rayn://foo",
	"   vless://b831381d-6324-4d53-ad4f-8cda48b30811@1.1.1.1:443#a vmess://x trojan://p@h:1#t",
	"proxies:\n  - {name: a, type: ss, server: 1.1.1.1, port: 8388, cipher: aes-128-gcm, password: x}\n",
	"- name: a\n  type: trojan\n  server: t.com\n  port: 443\n  password: p\n",
	"name：b\ntype: socks5\nserver: s.com\nport: 1080\n",
	"```yaml\nproxies:\n\t- name: c\n\t  type: http\n\t  server: h\n\t  port: 80\n```",
	"{\n // comment\n \"outbounds\": [{\"type\":\"vless\"}]\n}",
	`{"routing": {}, "url": "http://a//b"}`,
	base64.StdEncoding.EncodeToString([]byte("trojan://p@t.example.com:443#a\nss://YWVzLTI1Ni1nY206cGFzc3dvcmQ@1.2.3.4:8388#b\n")),
	"\ufeff\u200bvless://b831381d-6324-4d53-ad4f-8cda48b30811@[::1]:443?security=tls\u00a0#x",
}

func addShareSeeds(f *testing.F) {
	for _, s := range shareLinkSeeds {
		f.Add(s)
	}
}

func parseConverted(t *testing.T, proxies []map[string]any) {
	for _, mapping := range proxies {
		cp := cloneMapping(mapping)
		if !ensureNodeName(cp) {
			continue
		}
		if err := checkUnsupportedProxy(cp); err != nil {
			continue
		}
		if proxy, err := adapter.ParseProxy(cp); err == nil {
			_ = proxy.Close()
		}
	}
}

func FuzzConvertShareLine(f *testing.F) {
	addShareSeeds(f)
	f.Fuzz(func(t *testing.T, line string) {
		withTimeout(t, 20*time.Second, func() {
			proxies, _, err := convertShareLine(line)
			if err == nil && len(proxies) == 0 {
				t.Fatal("no proxies and no error")
			}
			parseConverted(t, proxies)
		})
	})
}

func FuzzConvertShareLinks(f *testing.F) {
	addShareSeeds(f)
	f.Fuzz(func(t *testing.T, text string) {
		withTimeout(t, 20*time.Second, func() {
			proxies, skipped, err := convertShareLinks(text)
			if skipped < 0 {
				t.Fatal("negative skipped")
			}
			if err == nil && len(proxies) == 0 {
				t.Fatal("no proxies and no error")
			}
			parseConverted(t, proxies)
		})
	})
}

func FuzzParseNodes(f *testing.F) {
	addShareSeeds(f)
	f.Fuzz(func(t *testing.T, text string) {
		withTimeout(t, 30*time.Second, func() {
			proxies, invalid, err := parseNodes(text)
			if invalid < 0 {
				t.Fatal("negative invalid count")
			}
			if err == nil && len(proxies) == 0 {
				t.Fatal("no proxies and no error")
			}
			var result parseNodesResult
			if err := json.Unmarshal([]byte(HandleParseNodes(text)), &result); err != nil {
				t.Fatalf("HandleParseNodes returned invalid JSON: %v", err)
			}
		})
	})
}

func FuzzShareHelpers(f *testing.F) {
	addShareSeeds(f)
	f.Fuzz(func(t *testing.T, text string) {
		withTimeout(t, 20*time.Second, func() {
			_, _ = normalizeShareLink(text)
			stripped := stripJSONLineComments(text)
			if !strings.Contains(text, "//") && stripped != text {
				t.Fatalf("stripJSONLineComments changed comment-free text: %q -> %q", text, stripped)
			}
			if len(stripped) > len(text) {
				t.Fatal("stripJSONLineComments grew text")
			}
			_ = looksLikeFullConfig(text)
			_, _ = yamlNodeMappings(text)
			_ = rebaseYaml(text)
			_, _ = convert.TryDecodeBase64(text)
			scheme, extracted, ok := extractShareScheme(text)
			if ok && (scheme == "" || !strings.HasSuffix(text, extracted)) {
				t.Fatalf("bad extract %q %q", scheme, extracted)
			}
		})
	})
}
