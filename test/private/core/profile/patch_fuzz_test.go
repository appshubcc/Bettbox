package profile

import (
	"encoding/json"
	"os"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/config"
)

var patchNames = []string{"G", "Auto", "HK", "JP", "a", "b", "c", "GLOBAL", "DIRECT", "REJECT", "PASS", "Proxy", "Streaming", "香港", ""}

var patchRules = []string{
	"MATCH,G", "DOMAIN-SUFFIX,netflix.com,Streaming", "IP-CIDR,10.0.0.0/8,DIRECT,no-resolve", "RULE-SET,inline,G,src,no-resolve",
	"GEOIP,CN,DIRECT", "AND,((NETWORK,UDP),(DST-PORT,443)),REJECT", "SUB-RULE,(NETWORK,tcp),sub1", "MATCH", "DOMAIN,a.com,HK",
	" IP-CIDR, 10.0.0.0/8 , Auto ,no-resolve", "RULE-SET,cn_bettbox,DIRECT", "DOMAIN-WILDCARD,*.a.com,JP", ",,,", "x",
}

var patchConfigSeeds = []string{
	"mixed-port: 7890\nproxies:\n  - {name: a, type: ss, server: 1.1.1.1, port: 8388, cipher: aes-128-gcm, password: x}\n  - {name: b, type: trojan, server: t.com, port: 443, password: p}\nproxy-groups:\n  - {name: G, type: select, proxies: [Auto, a, b]}\n  - {name: Auto, type: url-test, proxies: [a, b], url: 'http://www.gstatic.com/generate_204', interval: 300}\n  - {name: HK, type: select, filter: 'HK', include-all: true}\n  - {name: GLOBAL, type: select, proxies: [G]}\nrules:\n  - DOMAIN,a.com,HK\n  - RULE-SET,inline,G\n  - MATCH,G\nrule-providers:\n  inline: {type: inline, behavior: domain, payload: [a.com]}\n",
	"mode: direct\nglobal-ua: profile-ua\nsecret: keep\ntun:\n  device: utun9\n  mtu: 1400\n",
	"dns:\n  enable: true\n  listen: 0.0.0.0:53\n  nameserver: [8.8.8.8]\n  nameserver-policy: {'+.cn': 223.5.5.5}\nhosts: {a.com: 1.1.1.1}\nproxy-providers:\n  p: {type: http, url: 'http://example.invalid/sub', path: ./p.yaml, interval: 3600}\n",
	"proxy-groups:\n  - {name: A, type: select, proxies: [B]}\n  - {name: B, type: select, proxies: [A]}\n  - {name: C, type: fallback, use: [p], filter: x}\nrules: [MATCH,A]\n",
	"",
}

func patchParamsFromFuzz(fb *fuzzBytes) *PatchParams {
	p := &PatchParams{HealthCheckTimeout: fb.intn(10000)}
	raw := func(options []string) json.RawMessage {
		if !fb.bool() {
			return nil
		}
		return json.RawMessage(fb.pick(options))
	}
	p.General = raw([]string{`{"mode":"rule"}`, `{"global-ua":null}`, `{"allow-lan":true,"tun":{"enable":true,"stack":"system"}}`, `null`, `{"mixed-port":"x"}`, `[]`, `{"external-controller":"0.0.0.0:9090","secret":""}`})
	p.GeoXUrl = raw([]string{`{"geoip":"https://a/geoip.dat"}`, `1`, `null`})
	p.Dns = raw([]string{`{"enable":true,"nameserver":["1.1.1.1"]}`, `{"listen":"0.0.0.0:1053"}`, `"x"`, `null`})
	p.Ntp = raw([]string{`{"enable":true,"server":"time.apple.com"}`, `{}`})
	p.Sniffer = raw([]string{`{"enable":true}`, `{"sniff":{"TLS":{"ports":[443]}}}`})
	p.Experimental = raw([]string{`{"quic-go-disable-gso":true}`, `{}`})
	p.Tunnels = raw([]string{`[{"network":["tcp"],"address":"127.0.0.1:1","target":"a.com:80","proxy":"G"}]`, `["tcp,udp,127.0.0.1:2,b.com:443,DIRECT"]`, `{}`})
	p.OverrideDns = fb.bool()
	p.NodeDns = fb.bool()
	p.SelectGlobal = fb.bool()
	if fb.bool() {
		p.ProvidersPath = fb.pick([]string{"/tmp/providers", "", "rel/path", "C:\\x"})
	}
	if fb.bool() {
		p.NodeExcludeFilter = fb.pick([]string{"HK", "(", "(?i)expire|剩余", "", "a`b"})
	}
	if fb.bool() {
		v := fb.intn(1000) - 1
		p.TestInterval = &v
	}
	if fb.bool() {
		v := fb.intn(1000) - 1
		p.TestTolerance = &v
	}
	for n := fb.intn(4); n > 0; n-- {
		p.Hosts = append(p.Hosts, PatchHost{Key: fb.pick([]string{"a.com", "+.b.com", "", "*"}), Value: fb.pick([]string{"1.1.1.1", "lan", ""})})
	}
	if fb.bool() {
		p.OverrideRules = &PatchRules{}
		for n := fb.intn(4); n > 0; n-- {
			p.OverrideRules.Rules = append(p.OverrideRules.Rules, fb.pick(patchRules))
		}
	}
	if fb.bool() {
		p.SharedRules = &PatchSharedRules{Fallback: fb.pick(patchNames)}
		for n := fb.intn(4); n > 0; n-- {
			p.SharedRules.Rules = append(p.SharedRules.Rules, fb.pick(patchRules))
		}
	}
	for n := fb.intn(3); n > 0; n-- {
		p.PrependRules = append(p.PrependRules, fb.pick(patchRules))
	}
	for n := fb.intn(3); n > 0; n-- {
		p.DisabledGroups = append(p.DisabledGroups, fb.pick(patchNames))
	}
	for n := fb.intn(3); n > 0; n-- {
		node := PatchNode{
			ID:          fb.pick([]string{"n1", "n2", ""}),
			Dialer:      fb.pick(patchNames),
			Beside:      fb.pick(patchNames),
			Regions:     fb.bool(),
			Landing:     fb.bool(),
			AutoConnect: fb.bool(),
			Scripted:    fb.bool(),
		}
		for g := fb.intn(3); g > 0; g-- {
			node.Groups = append(node.Groups, fb.pick(patchNames))
		}
		if fb.bool() {
			node.Proxy = map[string]any{"name": fb.pick(patchNames), "type": fb.pick([]string{"ss", "socks5", "tailscale", "direct"}), "server": "1.2.3.4", "port": 1080, "cipher": "aes-128-gcm", "password": "x"}
		}
		p.Nodes = append(p.Nodes, node)
	}
	return p
}

func cloneParams(t *testing.T, p *PatchParams) *PatchParams {
	data, err := json.Marshal(p)
	if err != nil {
		t.Fatal(err)
	}
	cp := &PatchParams{}
	if err := json.Unmarshal(data, cp); err != nil {
		t.Fatal(err)
	}
	return cp
}

func rawFromText(text string) (*config.RawConfig, error) {
	return config.UnmarshalRawConfig([]byte(text))
}

func FuzzApplyPatch(f *testing.F) {
	for i, seed := range patchConfigSeeds {
		f.Add(seed, []byte{byte(i), 1, 1, 1, 0, 1, 1, 0, 1, 1, 1, 1, 2, 3, 4, 5, 6, 7, 8, 9})
		f.Add(seed, []byte{0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff})
	}
	checkParse := os.Getenv("FUZZ_PATCH_PARSE") != ""
	f.Fuzz(func(t *testing.T, text string, paramBytes []byte) {
		raw1, err := rawFromText(text)
		if err != nil {
			return
		}
		raw2, _ := rawFromText(text)
		params := patchParamsFromFuzz(&fuzzBytes{data: paramBytes})
		snapshot := cloneParams(t, params)
		withTimeout(t, 30*time.Second, func() {
			g1, err1 := ApplyPatch(raw1, params)
			if !reflect.DeepEqual(cloneParams(t, params), snapshot) {
				t.Fatalf("ApplyPatch modified params")
			}
			g2, err2 := ApplyPatch(raw2, cloneParams(t, snapshot))
			out1, _ := yaml.Marshal(raw1)
			out2, _ := yaml.Marshal(raw2)
			if g1 != g2 || (err1 == nil) != (err2 == nil) || string(out1) != string(out2) {
				t.Fatalf("ApplyPatch not deterministic: %q %v / %q %v\n%s\n----\n%s", g1, err1, g2, err2, out1, out2)
			}
			if err1 != nil || !checkParse {
				return
			}
			before, _ := rawFromText(text)
			if before == nil {
				return
			}
			if cfg, err := config.ParseRawConfig(before); err == nil {
				closeConfig(cfg)
				if cfg2, err := config.ParseRawConfig(raw1); err != nil {
					reportDiff(t, "patch/unparseable", append([]byte(text+"\x00"), paramBytes...), "parseable input became unparseable: %v", err)
				} else {
					closeConfig(cfg2)
				}
			}
		})
	})
}

func mergeConfigFromFuzz(fb *fuzzBytes) map[string]any {
	var proxies []any
	names := []string{}
	for n := fb.intn(5); n > 0; n-- {
		name := fb.pick(patchNames)
		if fb.bool() {
			name = fb.str(8)
		}
		names = append(names, name)
		proxy := map[string]any{"name": name, "type": fb.pick([]string{"ss", "trojan", "direct"}), "server": fb.pick([]string{"a.com", "b.com", "1.1.1.1"}), "port": fb.intn(3) + 1}
		if fb.bool() {
			proxy["dialer-proxy"] = fb.pick(patchNames)
		}
		if fb.bool() {
			delete(proxy, "name")
		}
		proxies = append(proxies, proxy)
	}
	var groups []any
	for n := fb.intn(4); n > 0; n-- {
		group := map[string]any{"name": fb.pick(patchNames), "type": fb.pick([]string{"select", "url-test", "fallback"})}
		var members []any
		for m := fb.intn(4); m > 0; m-- {
			if len(names) > 0 && fb.bool() {
				members = append(members, names[fb.intn(len(names))])
			} else {
				members = append(members, fb.pick(patchNames))
			}
		}
		if fb.bool() {
			group["proxies"] = members
		}
		if fb.bool() {
			group["use"] = []any{fb.pick([]string{"p", "q"})}
		}
		groups = append(groups, group)
	}
	cfg := map[string]any{}
	if proxies != nil || fb.bool() {
		cfg["proxies"] = proxies
	}
	if groups != nil {
		cfg["proxy-groups"] = groups
	}
	if fb.bool() {
		cfg["rules"] = []any{fb.pick(patchRules), fb.pick(patchRules)}
	}
	if fb.bool() {
		cfg["dns"] = map[string]any{"nameserver": []any{fb.pick([]string{"1.1.1.1", "https://dns/x"})}, "nameserver-policy": map[string]any{fb.pick([]string{"+.cn", "geosite:cn", "rule-set:x"}): "223.5.5.5"}, "fake-ip-filter": []any{"rule-set:x", "+.lan"}}
	}
	if fb.bool() {
		cfg["rule-providers"] = map[string]any{"x": map[string]any{"type": "inline", "behavior": "domain", "payload": []any{"a.com"}}}
	}
	if fb.bool() {
		cfg["hosts"] = map[string]any{"a.com": fb.pick([]string{"1.1.1.1", "lan"})}
	}
	return cfg
}

func FuzzMergeProfiles(f *testing.F) {
	f.Add([]byte{3, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20})
	f.Add([]byte{1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0})
	f.Fuzz(func(t *testing.T, data []byte) {
		fb := &fuzzBytes{data: data}
		var inputs []mergeInput
		for n := fb.intn(4) + 1; n > 0; n-- {
			inputs = append(inputs, mergeInput{config: mergeConfigFromFuzz(fb), prefix: fb.pick([]string{"", "A", "云", "A"})})
		}
		nodesOnly := fb.bool()
		inputDangling := false
		for _, input := range inputs {
			known := map[string]bool{}
			for _, proxy := range mapItems(input.config["proxies"]) {
				known[stringValue(proxy["name"])] = true
			}
			for _, group := range mapItems(input.config["proxy-groups"]) {
				known[stringValue(group["name"])] = true
			}
			for _, group := range mapItems(input.config["proxy-groups"]) {
				for _, member := range listValue(group["proxies"]) {
					if name := stringValue(member); !known[name] && !reservedProxyNames[name] {
						inputDangling = true
					}
				}
			}
		}
		withTimeout(t, 20*time.Second, func() {
			if nodesOnly {
				for i := range inputs {
					inputs[i].config = pickKeys(inputs[i].config, mergeNodesKeys)
					dropUnresolvedDialers(inputs[i].config)
				}
			}
			merged, report := mergeProfileConfigs(inputs)
			if nodesOnly {
				dropRuleSetReferences(mapValue(merged["dns"]))
				addNodesGroup(merged)
			}
			proxyNames := map[string]bool{}
			for _, proxy := range mapItems(merged["proxies"]) {
				name := stringValue(proxy["name"])
				if proxyNames[name] {
					t.Fatalf("duplicate proxy name %q", name)
				}
				proxyNames[name] = true
			}
			groupNames := map[string]bool{}
			for _, group := range mapItems(merged["proxy-groups"]) {
				name := stringValue(group["name"])
				if groupNames[name] {
					t.Fatalf("duplicate group name %q", name)
				}
				if proxyNames[name] {
					t.Fatalf("group name %q collides with proxy", name)
				}
				groupNames[name] = true
			}
			for _, group := range mapItems(merged["proxy-groups"]) {
				for _, member := range listValue(group["proxies"]) {
					name := stringValue(member)
					if !inputDangling && !nodesOnly && !proxyNames[name] && !groupNames[name] && !reservedProxyNames[strings.ToUpper(name)] && !reservedProxyNames[name] {
						reportDiff(t, "merge/dangling", data, "group %q references unknown %q", stringValue(group["name"]), name)
					}
				}
			}
			if report.Proxies != len(proxyNames) {
				reportDiff(t, "merge/report", data, "report.Proxies=%d, have %d", report.Proxies, len(proxyNames))
			}
			if _, err := marshalYamlNode(orderedYamlNode(merged, nil)); err != nil {
				t.Fatalf("merged config does not marshal: %v", err)
			}
		})
	})
}
