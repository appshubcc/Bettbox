package profile

import (
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/config"
)

var providerSchemaSeeds = []string{
	"type: inline\nfilter: 'HK|香港'\n",
	"type: inline\nexclude-filter: '(?i)expire'\nexclude-type: ss|Vmess\ndialer-proxy: d\n",
	"type: inline\noverride:\n  additional-prefix: '[p] '\n  additional-suffix: ' s'\n  udp: true\n  proxy-name:\n    - {pattern: '(\\d+)', target: 'N$1'}\n",
	"type: inline\noverride:\n  override-expr:\n    - '.name = 1'\n    - '.port += 1'\n",
	"type: inline\nfilter: 'a`b`(c'\n",
	"type: inline\nfilter: '(a+)+$'\n",
}

var providerContentSeeds = []string{
	"proxies:\n  - {name: HK 01, type: ss, server: 1.1.1.1, port: 8388, cipher: aes-128-gcm, password: x}\n  - {name: JP 02, type: vmess, server: j.com, port: 443, uuid: b831381d-6324-4d53-ad4f-8cda48b30811, alterId: 0, cipher: auto}\n  - {name: 7, type: trojan, server: t.com, port: 443, password: p}\n  - {type: http, server: h.com, port: 80}\n",
	"proxies:\n",
	"trojan://p@t.example.com:443#HK\nss://YWVzLTI1Ni1nY206cGFzc3dvcmQ@1.2.3.4:8388#JP\n",
	"not yaml: [",
}

func FuzzProviderContent(f *testing.F) {
	for i, content := range providerContentSeeds {
		f.Add([]byte(content), providerSchemaSeeds[i%len(providerSchemaSeeds)])
	}
	for _, schema := range providerSchemaSeeds {
		f.Add([]byte(providerContentSeeds[0]), schema)
	}
	dir := f.TempDir()
	f.Fuzz(func(t *testing.T, content []byte, schemaText string) {
		withTimeout(t, 20*time.Second, func() {
			proxies, err := parseProviderContent(content, "")
			if err == nil && proxies == nil {
				t.Fatal("nil proxies without error")
			}
			var mapping map[string]any
			if yaml.Unmarshal([]byte(schemaText), &mapping) != nil || mapping == nil {
				return
			}
			mapping["type"] = "inline"
			payload := make([]any, 0, len(proxies))
			for _, proxy := range proxies {
				payload = append(payload, proxy)
			}
			mapping["payload"] = payload
			raw := config.DefaultRawConfig()
			raw.Proxy = []map[string]any{{"name": "HK 01"}}
			raw.ProxyProvider = map[string]map[string]any{"p": mapping, "q": mapping}
			_ = expandProxyProviders(raw, expandOptions{ProvidersPath: dir, Offline: true})
		})
	})
}
