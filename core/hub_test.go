package main

import (
	"core/profile"
	"encoding/json"
	"os"
	"path/filepath"
	"reflect"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

func TestLogHistoryCarriesTime(t *testing.T) {
	handleClearLogs()
	t.Cleanup(func() { handleClearLogs() })
	recordLogHistory(logEntry{
		Event: log.Event{LogLevel: log.WARNING, Payload: "[DNS] timeout"},
		Time:  1760000000123,
	})
	var items []map[string]any
	if err := json.Unmarshal([]byte(handleGetLogs()), &items); err != nil {
		t.Fatal(err)
	}
	if len(items) != 1 {
		t.Fatalf("len = %d, want 1", len(items))
	}
	want := map[string]any{
		"LogLevel": "warning",
		"Payload":  "[DNS] timeout",
		"time":     float64(1760000000123),
	}
	if !reflect.DeepEqual(items[0], want) {
		t.Errorf("entry = %v, want %v", items[0], want)
	}
}

func TestResidentRawConfigDropsProxiesAndGroups(t *testing.T) {
	raw, err := profile.Parse([]byte(`proxies:
  - {name: a, type: ss, server: 1.1.1.1, port: 1, cipher: aes-128-gcm, password: p}
proxy-groups:
  - {name: g, type: select, proxies: [a]}
proxy-providers:
  inline: {type: inline, payload: [{name: b, type: ss, server: 1.1.1.1, port: 2, cipher: aes-128-gcm, password: p}]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://example.com/ads.mrs, format: mrs}
dns:
  enable: true
  enhanced-mode: fake-ip
rules:
  - GEOSITE,google,g
  - MATCH,g
`), "")
	if err != nil {
		t.Fatal(err)
	}
	resident := residentRawConfig(raw)
	if resident.Proxy != nil || resident.ProxyGroup != nil {
		t.Fatalf("proxies or groups kept: %d %d", len(resident.Proxy), len(resident.ProxyGroup))
	}
	if len(raw.Proxy) != 1 || len(raw.ProxyGroup) != 1 {
		t.Fatalf("source changed: %d %d", len(raw.Proxy), len(raw.ProxyGroup))
	}
	if !resident.DNS.Enable || len(resident.Rule) != 2 || len(resident.RuleProvider) != 1 {
		t.Fatalf("resident lost fields: %+v", resident.DNS.Enable)
	}
	if _, err := marshalInlineProviderContent(resident, "inline"); err != nil {
		t.Fatal(err)
	}
	if residentRawConfig(nil) != nil {
		t.Fatal("nil config should stay nil")
	}
}

func TestDialerDependents(t *testing.T) {
	raw, err := config.UnmarshalRawConfig([]byte(`
proxies:
  - {name: hk1, type: socks5, server: 127.0.0.1, port: 1, udp: true}
  - {name: jp1, type: ss, server: 127.0.0.1, port: 2, cipher: aes-128-gcm, password: x}
proxy-groups:
  - {name: 香港, type: select, proxies: [hk1]}
  - {name: 前置, type: select, proxies: [香港, jp1]}
  - {name: 默认代理, type: select, proxies: [前置]}
rules:
  - MATCH,默认代理
`))
	if err != nil {
		t.Fatal(err)
	}
	nodeProxy := func(name string) map[string]any {
		return map[string]any{"name": name, "type": "socks5", "server": "127.0.0.1", "port": 1080}
	}
	profile.PatchNodes(raw, []profile.PatchNode{
		{Proxy: nodeProxy("land"), Dialer: "前置", Groups: []string{"默认代理"}},
		{Proxy: nodeProxy("relay"), Dialer: "land"},
		{Proxy: nodeProxy("plain"), Groups: []string{"默认代理"}},
	})
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		t.Fatal(err)
	}
	tunnel.UpdateProxies(cfg.Proxies, cfg.Providers)
	t.Cleanup(func() { tunnel.UpdateProxies(map[string]constant.Proxy{}, map[string]provider.ProxyProvider{}) })

	for group, want := range map[string][]string{
		"前置":   {"land", "relay"},
		"香港":   {"land", "relay"},
		"默认代理": {},
	} {
		if got := dialerDependents(group); !reflect.DeepEqual(got, want) {
			t.Errorf("dialerDependents(%s) = %v, want %v", group, got, want)
		}
	}
	if !dialerSupportsUDP("前置") {
		t.Errorf("hk1 supports UDP")
	}
	if err := cfg.Proxies["前置"].(*adapter.Proxy).ProxyAdapter.(outboundgroup.SelectAble).Set("jp1"); err != nil {
		t.Fatal(err)
	}
	if got := dialerDependents("香港"); len(got) != 0 {
		t.Errorf("香港 is no longer on the chain: %v", got)
	}
	if dialerSupportsUDP("前置") || dialerSupportsUDP("relay") {
		t.Errorf("jp1 has no UDP, so the chain through it must report no UDP")
	}
	if !dialerSupportsUDP("absent") {
		t.Errorf("unknown dialers must not warn")
	}
}

func TestPrepareSetupReuse(t *testing.T) {
	dir := t.TempDir()
	profilePath := filepath.Join(dir, "profile.yaml")
	content := "proxies:\n  - {name: A, type: ss, server: a.example.com, port: 1, cipher: aes-128-gcm, password: p}\nproxy-groups:\n  - {name: Main, type: select, proxies: [A]}\nrules:\n  - MATCH,Main\n"
	if err := os.WriteFile(profilePath, []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}
	params := func(patch string) *profile.SetupParams {
		setup := profile.DefaultSetupParams()
		setup.ProfilePath = profilePath
		patchCfg := &profile.PatchParams{HealthCheckTimeout: 5000}
		if err := profile.UnmarshalJSON([]byte(patch), patchCfg); err != nil {
			t.Fatal(err)
		}
		setup.Patch = patchCfg
		return setup
	}

	validated, err := prepareSetup(params(`{"select-global":true}`))
	if err != nil {
		t.Fatal(err)
	}
	if validated.reused || validated.global != "Main" {
		t.Fatalf("first prepare: reused=%t global=%q", validated.reused, validated.global)
	}
	storePreparedSetup(validated)

	applied, err := prepareSetup(params(`{"select-global":true}`))
	if err != nil {
		t.Fatal(err)
	}
	if applied != validated || !applied.reused {
		t.Errorf("identical params should reuse the validated config")
	}

	storePreparedSetup(validated)
	changed, err := prepareSetup(params(`{"select-global":false}`))
	if err != nil {
		t.Fatal(err)
	}
	if changed == validated || changed.reused {
		t.Errorf("different params must not reuse the validated config")
	}
	if again, _ := prepareSetup(params(`{"select-global":true}`)); again == validated {
		t.Errorf("a missed lookup should clear the cached config")
	}

	storePreparedSetup(validated)
	if err := os.WriteFile(profilePath, []byte(content+"\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	if edited, _ := prepareSetup(params(`{"select-global":true}`)); edited == validated {
		t.Errorf("a changed profile must not reuse the validated config")
	}
}

func TestMarshalProxies(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	constant.SetHomeDir(t.TempDir())
	defer constant.SetHomeDir(previousHome)
	rawCfg, err := config.UnmarshalRawConfig([]byte(`
proxies:
  - {name: A, type: ss, server: a.example.com, port: 1, cipher: aes-128-gcm, password: p}
  - {name: B, type: ss, server: b.example.com, port: 1, cipher: aes-128-gcm, password: p}
proxy-providers:
  inline:
    type: inline
    payload:
      - {name: C, type: trojan, server: c.example.com, port: 443, password: p}
proxy-groups:
  - {name: Main, type: select, proxies: [Auto, Balance, A, DIRECT], icon: main.png}
  - {name: Auto, type: url-test, proxies: [A, B], use: [inline], url: "https://example.com/204", interval: 300, lazy: true, hidden: true}
  - {name: Balance, type: load-balance, proxies: [A, B], url: "https://example.com/204", interval: 300, lazy: true}
rules:
  - MATCH,Main
`))
	if err != nil {
		t.Fatal(err)
	}
	cfg, err := config.ParseRawConfig(rawCfg)
	if err != nil {
		t.Fatal(err)
	}
	for _, pd := range cfg.Providers {
		if err := pd.Initial(); err != nil {
			t.Fatal(err)
		}
	}
	compact, err := marshalProxies(cfg.Proxies)
	if err != nil {
		t.Fatal(err)
	}
	payload := struct {
		Names  []string         `json:"names"`
		Types  []string         `json:"types"`
		Groups []map[string]any `json:"groups"`
	}{}
	if err := json.Unmarshal(compact, &payload); err != nil {
		t.Fatal(err)
	}
	if len(payload.Names) != len(payload.Types) {
		t.Fatalf("names %d, types %d", len(payload.Names), len(payload.Types))
	}
	full, _ := json.Marshal(cfg.Proxies)
	expected := map[string]map[string]any{}
	_ = json.Unmarshal(full, &expected)
	order := make([]string, 0, len(payload.Groups))
	for _, group := range payload.Groups {
		name := group["name"].(string)
		order = append(order, name)
		item := expected[name]
		if item == nil {
			t.Fatalf("unexpected group %s", name)
		}
		var members []any
		for _, member := range group["all"].([]any) {
			index := int(member.(float64))
			members = append(members, payload.Names[index])
			if top := expected[payload.Names[index]]; top != nil && top["type"] != payload.Types[index] {
				t.Errorf("%s type = %s, want %v", payload.Names[index], payload.Types[index], top["type"])
			}
		}
		if !reflect.DeepEqual(members, item["all"]) {
			t.Errorf("%s members = %v, want %v", name, members, item["all"])
		}
		for _, key := range []string{"name", "type", "now", "testUrl", "hidden", "icon"} {
			if !reflect.DeepEqual(group[key], item[key]) {
				t.Errorf("%s.%s = %v, want %v", name, key, group[key], item[key])
			}
		}
	}
	if !reflect.DeepEqual(order, []string{"GLOBAL", "Main", "Auto", "Balance"}) {
		t.Errorf("group order = %v", order)
	}
	for i, name := range payload.Names {
		if name == "C" && payload.Types[i] != "Trojan" {
			t.Errorf("provider proxy type = %s", payload.Types[i])
		}
	}
	nows := map[string]string{}
	for _, group := range payload.Groups {
		if now, ok := group["now"].(string); ok {
			nows[group["name"].(string)] = now
		}
	}
	groupNowsLock.Lock()
	remembered := lastGroupNows
	groupNowsLock.Unlock()
	if !reflect.DeepEqual(remembered, nows) {
		t.Errorf("remembered nows = %v, want %v", remembered, nows)
	}
}
