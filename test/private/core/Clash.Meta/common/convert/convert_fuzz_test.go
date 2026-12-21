package convert_test

import (
	"encoding/base64"
	"runtime/debug"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/common/convert"
	_ "github.com/metacubex/mihomo/config"
)

var convertSeeds = []string{
	"ss://YWVzLTI1Ni1nY206cGFzc3dvcmQ@1.2.3.4:8388#ss1",
	"ss://aes-128-gcm:pass@example.com:443?plugin=obfs-local%3Bobfs%3Dtls%3Bobfs-host%3Dbing.com#n",
	"ss://YWVzLTI1Ni1nY206cGFzc3dvcmRAMS4yLjMuNDo4Mzg4#legacy",
	"vmess://" + base64.StdEncoding.EncodeToString([]byte(`{"v":"2","ps":"vm","add":"v.example.com","port":"443","id":"b831381d-6324-4d53-ad4f-8cda48b30811","aid":"0","scy":"auto","net":"ws","type":"none","host":"v.example.com","path":"/ray","tls":"tls","sni":"v.example.com","alpn":"h2,http/1.1","fp":"chrome"}`)),
	"vmess://" + base64.StdEncoding.EncodeToString([]byte(`{"add":"1.1.1.1","port":443,"id":"b831381d-6324-4d53-ad4f-8cda48b30811","net":"kcp","type":"wechat-video","path":"seed","tls":""}`)),
	"vless://b831381d-6324-4d53-ad4f-8cda48b30811@1.1.1.1:443?encryption=none&flow=xtls-rprx-vision&security=reality&sni=www.apple.com&fp=safari&pbk=SbVKOEMjK0sIlbwg4akyBg5mL5KZwwB-ed4eEE7YnRc&sid=0123abcd&type=grpc&serviceName=svc#VLESS",
	"vless://b831381d-6324-4d53-ad4f-8cda48b30811@x.com:443?type=xhttp&path=%2Fx&mode=packet-up&extra=%7B%22xPaddingBytes%22%3A%22100-1000%22%2C%22downloadSettings%22%3A%7B%22address%22%3A%22d.com%22%7D%7D&security=tls#xh",
	"vless://b831381d-6324-4d53-ad4f-8cda48b30811@x.com:443?type=kcp&seed=s&headerType=srtp#kcp",
	"trojan://pass%20word@t.example.com:443?sni=t.example.com&allowInsecure=1&alpn=h2,http/1.1&type=ws&path=/a#Trojan",
	"hysteria2://auth@h.example.com:443,20000-30000/?sni=h&obfs=salamander&obfs-password=x&insecure=1#hy2",
	"hysteria2+realm+http://auth@realm.example.com/abc?token=t&stun=stun.l.google.com:19302,stun2#realm",
	"hysteria://h.example.com:443?protocol=udp&auth=a&peer=h&upmbps=10&downmbps=50&alpn=h3#hy1",
	"tuic://b831381d-6324-4d53-ad4f-8cda48b30811:pass@t.example.com:443?congestion_control=bbr&alpn=h3,h3-29&sni=t#tuic",
	"tuic://token@t.example.com:443#v4",
	"anytls://pass@a.example.com:443?sni=a&insecure=1&hpkp=x#anytls",
	"socks5://dXNlcjpwYXNz@s.example.com:1080#socks",
	"socks://user:pass@[2001:db8::1]:1080",
	"http://user:pass@h.example.com:8080#http",
	"https://dXNlcjpwYXNz@h.example.com:8443#https",
	"wireguard://cHJpdmF0ZWtleXByaXZhdGVrZXlwcml2YXRla2V5MDA=@wg.example.com:51820?publickey=cHVibGlja2V5cHVibGlja2V5cHVibGlja2V5MDAwMDA%3D&address=10.0.0.2%2F32,fd00::2%2F128&reserved=1,2,3&mtu=1280&dns=1.1.1.1#wg",
	"wg://key@1.2.3.4:51820?publickey=pk&ip=10.0.0.2&reserved=AQID",
	"naive+https://user:pass@n.example.com:443?padding=true&ech=AEX%2B#naive",
	"naive+quic://pass@n.example.com",
	"masque://key@m.example.com:443?publickey=pk&address=172.16.0.2,fd01::2&mtu=1280&dns=1.1.1.1#masque",
	"mierus://user:pass@m.example.com?port=2999-3010&protocol=TCP&profile=p&multiplexing=MULTIPLEXING_LOW#mieru",
	"ssr://" + base64.RawURLEncoding.EncodeToString([]byte("ssr.example.com:443:auth_sha1_v4:chacha20-ietf:tls1.2_ticket_auth:"+base64.RawURLEncoding.EncodeToString([]byte("secret"))+"/?remarks="+base64.RawURLEncoding.EncodeToString([]byte("SSR")))),
	base64.StdEncoding.EncodeToString([]byte("trojan://p@t.example.com:443#a\nss://YWVzLTI1Ni1nY206cGFzc3dvcmQ@1.2.3.4:8388#a\n")),
}

func FuzzConvertsV2Ray(f *testing.F) {
	for _, s := range convertSeeds {
		f.Add([]byte(s))
	}
	f.Fuzz(func(t *testing.T, data []byte) {
		done := make(chan struct{})
		var panicked any
		var stack []byte
		go func() {
			defer close(done)
			defer func() {
				if panicked = recover(); panicked != nil {
					stack = debug.Stack()
				}
			}()
			proxies, err := convert.ConvertsV2Ray(data)
			if err == nil && len(proxies) == 0 {
				panic("no proxies and no error")
			}
			for _, mapping := range proxies {
				if proxy, err := adapter.ParseProxy(mapping); err == nil {
					_ = proxy.Close()
				}
			}
		}()
		select {
		case <-done:
			if panicked != nil {
				t.Fatalf("panic: %v\n%s", panicked, stack)
			}
		case <-time.After(20 * time.Second):
			t.Fatal("timeout")
		}
	})
}
