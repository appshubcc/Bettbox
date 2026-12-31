package profile

import (
	"crypto/md5"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net"
	"net/url"
	"path/filepath"
	"regexp"
	"runtime"
	"slices"
	"strconv"
	"strings"

	"github.com/dlclark/regexp2"
	"github.com/metacubex/mihomo/common/orderedmap"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/config"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/log"
)

type PatchHost struct {
	Key   string `json:"key"`
	Value any    `json:"value"`
}

type PatchRules struct {
	Rules []string `json:"rules"`
}

type PatchSharedRules struct {
	Rules    []string `json:"rules"`
	Fallback string   `json:"fallback"`
}

type PatchParams struct {
	General            json.RawMessage   `json:"general"`
	GeoXUrl            json.RawMessage   `json:"geox-url"`
	Hosts              []PatchHost       `json:"hosts"`
	OverrideDns        bool              `json:"override-dns"`
	NodeDns            bool              `json:"node-dns"`
	Dns                json.RawMessage   `json:"dns"`
	Ntp                json.RawMessage   `json:"ntp"`
	Sniffer            json.RawMessage   `json:"sniffer"`
	Experimental       json.RawMessage   `json:"experimental"`
	Tunnels            json.RawMessage   `json:"tunnels"`
	ProvidersPath      string            `json:"providers-path"`
	NodeExcludeFilter  string            `json:"node-exclude-filter"`
	HealthCheckTimeout int               `json:"health-check-timeout"`
	TestInterval       *int              `json:"test-interval"`
	TestTolerance      *int              `json:"test-tolerance"`
	OverrideRules      *PatchRules       `json:"override-rules"`
	SharedRules        *PatchSharedRules `json:"shared-rules"`
	GlobalRules        *PatchRules       `json:"global-rules"`
	DisabledGroups     []string          `json:"disabled-groups"`
	SelectGlobal       bool              `json:"select-global"`
	Nodes              []PatchNode       `json:"nodes"`
}

const defaultHealthCheckTimeout = 5000

const (
	bettboxRuleSetSuffix  = "_bettbox"
	bettboxRuleSetBaseURL = "https://cdn.jsdelivr.net/gh/appshubcc/bett-rules@meta/geo/"
)

var ruleSetReference = regexp.MustCompile(`(?i)\bRULE-SET,\s*([^,()\s]+)`)

var patchForAndroid = runtime.GOOS == "android"

var protectedProxyNames = []string{"DIRECT", "REJECT", "REJECT-DROP", "COMPATIBLE", "PASS", "PASS-RULE"}

func isRuleActionWithParams(action string) bool {
	switch action {
	case "GEOIP", "IP-ASN", "SRC-IP-ASN", "IP-CIDR", "IP-CIDR6", "IP-SUFFIX", "RULE-SET":
		return true
	default:
		return false
	}
}

func hasPatchValue(data json.RawMessage) bool {
	return len(data) > 0 && string(data) != "null"
}

const defaultGlobalUA = "ClashMetaForAndroid/2.12.33 Bettbox"

func ApplyPatch(raw *config.RawConfig, params *PatchParams) (string, error) {
	defaults := config.DefaultRawConfig()
	if err := patchGeneral(raw, params.General, defaults); err != nil {
		return "", err
	}
	restrictProfileServices(raw, defaults)
	if err := patchSection(&raw.GeoXUrl, defaults.GeoXUrl, params.GeoXUrl, "geox-url"); err != nil {
		return "", err
	}
	patchProviderPaths(raw.ProxyProvider, params.ProvidersPath, "proxies")
	patchProviderPaths(raw.RuleProvider, params.ProvidersPath, "rules")
	patchHosts(raw, params.Hosts)
	if err := patchDns(raw, params, defaults); err != nil {
		return "", err
	}
	if !raw.AllowLan {
		raw.DNS.Listen = loopbackAddress(raw.DNS.Listen)
	}
	if err := patchSection(&raw.NTP, defaults.NTP, params.Ntp, "ntp"); err != nil {
		return "", err
	}
	if patchForAndroid {
		raw.NTP.WriteToSystem = false
	}
	if err := patchSection(&raw.Sniffer, defaults.Sniffer, params.Sniffer, "sniffer"); err != nil {
		return "", err
	}
	if err := patchTunnels(raw, params.Tunnels); err != nil {
		return "", err
	}
	if err := patchSection(&raw.Experimental, defaults.Experimental, params.Experimental, "experimental"); err != nil {
		return "", err
	}
	hasFilteredEmpty := patchProxyGroups(raw, params)
	patchIntervals(raw)
	patchNodes(raw, params.Nodes)
	if hasFilteredEmpty {
		pruneFilteredEmptyGroups(raw, params)
	}
	patchProxies(raw)
	patchRules(raw, params)
	patchDisabledGroups(raw, params.DisabledGroups)
	global := ""
	if params.SelectGlobal {
		global = selectGlobalTarget(raw.ProxyGroup)
	}
	raw.ProxyGroup = filterGroups(raw.ProxyGroup, func(name string) bool {
		return name != "GLOBAL"
	})
	patchBettboxRuleSets(raw, params.ProvidersPath)
	return global, nil
}

func patchSection[T any](dst *T, fallback T, data json.RawMessage, name string) error {
	if !hasPatchValue(data) {
		return nil
	}
	*dst = fallback
	if err := yaml.Unmarshal(data, dst); err != nil {
		return fmt.Errorf("patch %s: %w", name, err)
	}
	return nil
}

func patchGeneral(raw *config.RawConfig, data json.RawMessage, defaults *config.RawConfig) error {
	if raw.GlobalUA == defaults.GlobalUA {
		raw.GlobalUA = defaultGlobalUA
	}
	if hasPatchValue(data) {
		if err := yaml.Unmarshal(data, raw); err != nil {
			return fmt.Errorf("patch general: %w", err)
		}
		var nullable struct {
			GlobalUA *string `json:"global-ua"`
		}
		if err := json.Unmarshal(data, &nullable); err == nil && nullable.GlobalUA == nil {
			raw.GlobalUA = defaultGlobalUA
		}
	}
	if strings.TrimSpace(raw.Tun.CongestionController) == "" {
		raw.Tun.CongestionController = "bbr3"
	}
	return nil
}

func patchTunnels(raw *config.RawConfig, data json.RawMessage) error {
	if !hasPatchValue(data) {
		return nil
	}
	var tunnels []LC.Tunnel
	if err := yaml.Unmarshal(data, &tunnels); err != nil {
		return fmt.Errorf("patch tunnels: %w", err)
	}
	raw.Tunnels = append(raw.Tunnels, tunnels...)
	return nil
}

func patchBettboxRuleSets(raw *config.RawConfig, providersPath string) {
	names := map[string]bool{}
	add := func(name string) {
		if strings.HasSuffix(name, bettboxRuleSetSuffix) && !strings.Contains(name, ":") {
			names[name] = true
		}
	}
	for _, rule := range raw.Rule {
		for _, match := range ruleSetReference.FindAllStringSubmatch(rule, -1) {
			add(match[1])
		}
	}
	addEntry := func(entry string) {
		const prefix = "rule-set:"
		parts := strings.Split(entry, ",")
		for i, part := range parts {
			part = strings.TrimSpace(part)
			if len(part) <= len(prefix) || !strings.EqualFold(part[:len(prefix)], prefix) {
				continue
			}
			add(part[len(prefix):])
			if i == 0 {
				for _, name := range parts[1:] {
					add(strings.TrimSpace(name))
				}
				return
			}
		}
	}
	for _, entry := range raw.DNS.FakeIPFilter {
		addEntry(entry)
		for _, match := range ruleSetReference.FindAllStringSubmatch(entry, -1) {
			add(match[1])
		}
	}
	for _, policy := range []*orderedmap.OrderedMap[string, any]{raw.DNS.NameServerPolicy, raw.DNS.ProxyServerNameserverPolicy} {
		if policy == nil {
			continue
		}
		for pair := policy.Oldest(); pair != nil; pair = pair.Next() {
			addEntry(pair.Key)
		}
	}
	if len(names) == 0 {
		return
	}
	if raw.RuleProvider == nil {
		raw.RuleProvider = make(map[string]map[string]any, len(names))
	}
	for name := range names {
		if _, exists := raw.RuleProvider[name]; exists {
			continue
		}
		tag := strings.TrimSuffix(name, bettboxRuleSetSuffix)
		kind, behavior := "geosite", "domain"
		if ip, ok := strings.CutSuffix(tag, "_ip"); ok {
			tag, kind, behavior = ip, "geoip", "ipcidr"
		}
		file := kind + "/" + tag + ".mrs"
		url := bettboxRuleSetBaseURL + file
		raw.RuleProvider[name] = map[string]any{
			"type":           "http",
			"behavior":       behavior,
			"format":         "mrs",
			"interval":       86400,
			"url":            url,
			"path":           providerFilePath(providersPath, "rules", url),
			"path-in-bundle": "geo/" + file,
		}
	}
}

func patchProviderPaths(providers map[string]map[string]any, base string, kind string) {
	moved := map[string]string{}
	for _, provider := range providers {
		if provider["type"] != "http" {
			continue
		}
		url, ok := provider["url"].(string)
		if !ok {
			continue
		}
		target := providerFilePath(base, kind, url)
		if path, ok := provider["path"].(string); ok && path != "" {
			moved[filepath.Clean(path)] = target
		}
		provider["path"] = target
	}
	for _, provider := range providers {
		if provider["type"] != "file" {
			continue
		}
		if path, ok := provider["path"].(string); ok {
			if target, exist := moved[filepath.Clean(path)]; exist {
				provider["path"] = target
			}
		}
	}
}

func providerFilePath(base string, kind string, url string) string {
	sum := md5.Sum([]byte(url))
	return filepath.Join(base, kind, hex.EncodeToString(sum[:]))
}

func patchHosts(raw *config.RawConfig, hosts []PatchHost) {
	if raw.Hosts == nil {
		raw.Hosts = make(map[string]any, len(hosts))
	}
	for _, host := range hosts {
		raw.Hosts[host.Key] = host.Value
	}
}

func restrictProfileServices(raw *config.RawConfig, defaults *config.RawConfig) {
	raw.ExternalControllerTLS = ""
	raw.ExternalControllerUnix = ""
	raw.ExternalControllerPipe = ""
	raw.ExternalDohServer = ""
	raw.ShadowSocksConfig = ""
	raw.VmessConfig = ""
	raw.TuicServer = defaults.TuicServer
	listeners := raw.Listeners[:0]
	for _, item := range raw.Listeners {
		if kind, _ := item["type"].(string); strings.EqualFold(kind, "tun") {
			continue
		}
		if !raw.AllowLan {
			item["listen"] = "127.0.0.1"
		}
		listeners = append(listeners, item)
	}
	raw.Listeners = listeners
	if raw.AllowLan {
		return
	}
	for i := range raw.Tunnels {
		raw.Tunnels[i].Address = loopbackAddress(raw.Tunnels[i].Address)
	}
}

func loopbackAddress(address string) string {
	_, port, err := net.SplitHostPort(address)
	if err != nil {
		return address
	}
	return net.JoinHostPort("127.0.0.1", port)
}

func patchDns(raw *config.RawConfig, params *PatchParams, defaults *config.RawConfig) error {
	original := raw.DNS
	if params.OverrideDns || !original.Enable {
		dns := defaults.DNS
		if hasPatchValue(params.Dns) {
			if err := yaml.Unmarshal(params.Dns, &dns); err != nil {
				return fmt.Errorf("patch dns: %w", err)
			}
		}
		if !params.OverrideDns {
			dns.Enable = true
		}
		if !original.Enable && len(dns.ProxyServerNameserver) > 0 {
			dns.ProxyServerNameserverPolicy = systemNameserverPolicy(dns.NameServerPolicy)
		}
		raw.DNS = dns
		if params.OverrideDns && params.NodeDns && original.Enable && dns.Enable {
			applyNodeDns(raw, &original)
		}
	}
	raw.DNS.FallbackFilter.GeoSite = []string{}
	raw.DNS.FallbackFilter.Domain = []string{}
	if !raw.IPv6 {
		raw.DNS.IPv6 = false
	}

	if !patchForAndroid {
		return nil
	}
	listen := raw.DNS.Listen
	if strings.HasSuffix(listen, ":53") {
		raw.DNS.Listen = strings.ReplaceAll(listen, ":53", ":10053")
	}
	noProviders := raw.ProxyProvider == nil && raw.RuleProvider == nil
	hasLocalNameserver := slices.ContainsFunc(raw.DNS.ProxyServerNameserver, func(nameserver string) bool {
		return strings.HasPrefix(nameserver, "127.0.0.1")
	})
	if noProviders && hasLocalNameserver && strings.HasPrefix(listen, "0.0.0.0") {
		raw.DNS.Listen = "127.0.0.1" + strings.TrimPrefix(listen, "0.0.0.0")
	}
	return nil
}

func systemNameserverPolicy(policy *orderedmap.OrderedMap[string, any]) *orderedmap.OrderedMap[string, any] {
	result := orderedmap.New[string, any]()
	for pair := policy.Oldest(); pair != nil; pair = pair.Next() {
		if servers, err := utils.ToStringSlice(pair.Value); err == nil && slices.Equal(servers, []string{"system"}) {
			result.Set(pair.Key, pair.Value)
		}
	}
	return result
}

func groupName(group map[string]any) (string, bool) {
	name, ok := group["name"].(string)
	return name, ok
}

func filterGroups(groups []map[string]any, keep func(name string) bool) []map[string]any {
	return slices.DeleteFunc(groups, func(group map[string]any) bool {
		name, ok := groupName(group)
		return ok && !keep(name)
	})
}

func excludeProxyNames(proxies []any, exclude func(string) bool) ([]any, bool) {
	first := -1
	for i, item := range proxies {
		if name, ok := item.(string); ok && exclude(name) {
			first = i
			break
		}
	}
	if first == -1 {
		return proxies, false
	}
	kept := make([]any, first, len(proxies)-1)
	copy(kept, proxies[:first])
	for _, item := range proxies[first+1:] {
		if name, ok := item.(string); ok && exclude(name) {
			continue
		}
		kept = append(kept, item)
	}
	return kept, true
}

func removeGroups(groups []map[string]any, removed map[string]bool, protected map[string]bool) []map[string]any {
	isRemoved := func(name string) bool {
		return removed[name]
	}
	for changed := true; changed; {
		changed = false
		for _, group := range groups {
			name, ok := groupName(group)
			if !ok || removed[name] {
				continue
			}
			proxies, ok := group["proxies"].([]any)
			if !ok || len(proxies) == 0 {
				continue
			}
			kept, pruned := excludeProxyNames(proxies, isRemoved)
			if !pruned {
				continue
			}
			group["proxies"] = kept
			if len(kept) == 0 && !protected[name] && !hasGroupSource(group) {
				removed[name] = true
				changed = true
			}
		}
	}
	return filterGroups(groups, func(name string) bool {
		return !removed[name]
	})
}

func disableGroups(groups []map[string]any, disabled map[string]bool) []map[string]any {
	return removeGroups(groups, disabled, nil)
}

func patchDisabledGroups(raw *config.RawConfig, names []string) {
	if len(names) == 0 {
		return
	}
	disabled := make(map[string]bool, len(names)*2)
	for _, name := range names {
		disabled[name] = true
	}
	raw.ProxyGroup = disableGroups(raw.ProxyGroup, disabled)
	for i, rule := range raw.Rule {
		parsed := parseRule(rule)
		if parsed.hasTarget && disabled[parsed.target] {
			parsed.target = "PASS"
			raw.Rule[i] = parsed.String()
		}
	}
	for name, rules := range raw.SubRules {
		raw.SubRules[name] = slices.DeleteFunc(rules, func(rule string) bool {
			parsed := parseRule(rule)
			return parsed.hasTarget && disabled[parsed.target]
		})
	}
	for i := range raw.Tunnels {
		if disabled[raw.Tunnels[i].Proxy] {
			raw.Tunnels[i].Proxy = ""
		}
	}
	dropDialer := func(target map[string]any) {
		if dialer, ok := target["dialer-proxy"].(string); ok && disabled[dialer] {
			delete(target, "dialer-proxy")
		}
	}
	for _, proxy := range raw.Proxy {
		dropDialer(proxy)
	}
	for _, provider := range raw.ProxyProvider {
		dropDialer(provider)
		if override, ok := provider["override"].(map[string]any); ok {
			dropDialer(override)
		}
	}
}

func hasGroupSource(group map[string]any) bool {
	if use, ok := group["use"].([]any); ok && len(use) > 0 {
		return true
	}
	return includesAllProxies(group) || group["include-all-providers"] == true
}

func includesAllProxies(group map[string]any) bool {
	return group["include-all"] == true || group["include-all-proxies"] == true
}

func combineExcludeFilter(target map[string]any, filter string) {
	if existing, ok := target["exclude-filter"].(string); ok && existing != "" {
		target["exclude-filter"] = existing + "|" + filter
		return
	}
	target["exclude-filter"] = filter
}

func patchProxyGroups(raw *config.RawConfig, params *PatchParams) bool {
	if raw.ProxyGroup == nil {
		return false
	}
	var filterRegex *regexp2.Regexp
	var shouldExclude func(string) bool
	if filter := params.NodeExcludeFilter; filter != "" {
		filterRegex, _ = utils.CompileRegexp(filter, regexp2.ECMAScript)
	}
	if filterRegex != nil {
		protected := make(map[string]bool, len(protectedProxyNames)+len(raw.ProxyGroup))
		for _, name := range protectedProxyNames {
			protected[name] = true
		}
		for _, group := range raw.ProxyGroup {
			if name, ok := groupName(group); ok {
				protected[name] = true
			}
		}
		excluded := make(map[string]bool, len(raw.Proxy))
		shouldExclude = func(name string) bool {
			if protected[name] {
				return false
			}
			if result, exist := excluded[name]; exist {
				return result
			}
			matched, _ := filterRegex.MatchString(name)
			excluded[name] = matched
			return matched
		}
		for _, provider := range raw.ProxyProvider {
			if provider == nil {
				continue
			}
			combineExcludeFilter(provider, params.NodeExcludeFilter)
		}
	}

	hasFilteredEmpty := false
	for _, group := range raw.ProxyGroup {
		if group == nil {
			continue
		}
		if filterRegex != nil {
			if group["use"] != nil || includesAllProxies(group) {
				combineExcludeFilter(group, params.NodeExcludeFilter)
			}
			if proxies, ok := group["proxies"].([]any); ok {
				filtered, removed := excludeProxyNames(proxies, shouldExclude)
				if removed {
					group["proxies"] = filtered
				}
				if len(filtered) == 0 && !hasGroupSource(group) {
					hasFilteredEmpty = true
				}
			}
		}
		if params.HealthCheckTimeout != defaultHealthCheckTimeout && group["timeout"] == nil {
			group["timeout"] = params.HealthCheckTimeout
		}
		switch tolerance := group["tolerance"].(type) {
		case float64:
			group["tolerance"] = int(tolerance)
		case string:
			if value, err := strconv.Atoi(strings.TrimSpace(tolerance)); err == nil {
				group["tolerance"] = value
			}
		}
		switch group["type"] {
		case "url-test":
			if params.TestTolerance != nil {
				group["tolerance"] = *params.TestTolerance
			}
			fallthrough
		case "fallback", "load-balance":
			if params.TestInterval != nil {
				group["interval"] = *params.TestInterval
			}
		}
	}
	return hasFilteredEmpty
}

func patchIntervals(raw *config.RawConfig) {
	dropNegative := func(target map[string]any) {
		if strings.HasPrefix(fmt.Sprint(target["interval"]), "-") {
			delete(target, "interval")
		}
	}
	for _, group := range raw.ProxyGroup {
		dropNegative(group)
	}
	for _, provider := range raw.ProxyProvider {
		if healthCheck, ok := provider["health-check"].(map[string]any); ok {
			dropNegative(healthCheck)
		}
	}
}

func referencedGroups(raw *config.RawConfig, params *PatchParams) map[string]bool {
	referenced := map[string]bool{}
	addName := func(value any) {
		if name, ok := value.(string); ok && name != "" {
			referenced[name] = true
		}
	}
	addRules := func(rules []string) {
		for _, rule := range rules {
			parsed := parseRule(rule)
			if parsed.hasTarget {
				addName(parsed.target)
			}
		}
	}
	addRules(raw.Rule)
	for _, sub := range raw.SubRules {
		addRules(sub)
	}
	if params.OverrideRules != nil {
		addRules(params.OverrideRules.Rules)
	}
	for _, proxy := range raw.Proxy {
		addName(proxy["dialer-proxy"])
	}
	for _, tunnel := range raw.Tunnels {
		addName(tunnel.Proxy)
	}
	for _, listener := range raw.Listeners {
		addName(listener["proxy"])
	}
	for _, provider := range raw.ProxyProvider {
		addName(provider["proxy"])
		addName(provider["dialer-proxy"])
		if override, ok := provider["override"].(map[string]any); ok {
			addName(override["dialer-proxy"])
		}
	}
	for _, provider := range raw.RuleProvider {
		addName(provider["proxy"])
	}
	addName(raw.NTP.DialerProxy)
	addServers := func(servers []string) {
		for _, server := range servers {
			if !strings.Contains(server, "://") {
				server = "udp://" + server
			}
			u, err := url.Parse(server)
			if err != nil {
				continue
			}
			for _, part := range strings.Split(u.Fragment, "&") {
				if part != "" && !strings.Contains(part, "=") {
					referenced[part] = true
				}
			}
		}
	}
	addPolicy := func(policy *orderedmap.OrderedMap[string, any]) {
		if policy == nil {
			return
		}
		for pair := policy.Oldest(); pair != nil; pair = pair.Next() {
			if pair.Value == nil {
				continue
			}
			if servers, err := utils.ToStringSlice(pair.Value); err == nil {
				addServers(servers)
			}
		}
	}
	dns := &raw.DNS
	addServers(dns.NameServer)
	addServers(dns.Fallback)
	addServers(dns.DefaultNameserver)
	addServers(dns.ProxyServerNameserver)
	addServers(dns.DirectNameServer)
	addPolicy(dns.NameServerPolicy)
	addPolicy(dns.ProxyServerNameserverPolicy)
	return referenced
}

func pruneFilteredEmptyGroups(raw *config.RawConfig, params *PatchParams) {
	referenced := referencedGroups(raw, params)
	removed := map[string]bool{}
	for _, group := range raw.ProxyGroup {
		name, ok := groupName(group)
		if !ok || referenced[name] || hasGroupSource(group) {
			continue
		}
		if proxies, ok := group["proxies"].([]any); ok && len(proxies) == 0 {
			removed[name] = true
		}
	}
	if len(removed) > 0 {
		raw.ProxyGroup = removeGroups(raw.ProxyGroup, removed, referenced)
	}
	for _, group := range raw.ProxyGroup {
		if group == nil || hasGroupSource(group) {
			continue
		}
		if proxies, ok := group["proxies"].([]any); ok && len(proxies) == 0 {
			group["proxies"] = []any{"DIRECT"}
		}
	}
}

func patchProxies(raw *config.RawConfig) {
	fingerprint := raw.GlobalClientFingerprint
	for _, proxy := range raw.Proxy {
		if proxy == nil {
			continue
		}
		proxyType, _ := proxy["type"].(string)
		isTls := proxy["tls"] == true
		supportFingerprint := strings.EqualFold(proxyType, "trojan") ||
			strings.EqualFold(proxyType, "anytls") ||
			(isTls && (strings.EqualFold(proxyType, "vmess") || strings.EqualFold(proxyType, "vless")))
		if supportFingerprint && proxy["client-fingerprint"] == nil {
			proxy["client-fingerprint"] = fingerprint
		}
		realityOpts, ok := proxy["reality-opts"].(map[string]any)
		if !ok {
			continue
		}
		switch shortId := realityOpts["short-id"].(type) {
		case int, int64, uint64:
			realityOpts["short-id"] = fmt.Sprint(shortId)
		}
	}
}

func selectGlobalTarget(groups []map[string]any) string {
	for _, group := range groups {
		name, ok := groupName(group)
		if ok && name != "GLOBAL" && name != "DIRECT" && name != "REJECT" {
			return name
		}
	}
	return ""
}

func ruleTargets(raw *config.RawConfig) map[string]bool {
	targets := make(map[string]bool, len(protectedProxyNames)+len(raw.Proxy)+len(raw.ProxyGroup))
	for _, name := range protectedProxyNames {
		targets[name] = true
	}
	for _, proxy := range raw.Proxy {
		if name, ok := proxy["name"].(string); ok {
			targets[name] = true
		}
	}
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok && name != "GLOBAL" {
			targets[name] = true
		}
	}
	return targets
}

var nestedRuleSet = regexp.MustCompile(`(?i)\(\s*RULE-SET\s*,\s*([^,)]+)`)

func hasRuleSource(raw *config.RawConfig, rule parsedRule) bool {
	switch rule.action {
	case "SUB-RULE":
		if _, ok := raw.SubRules[rule.subRule]; !ok {
			return false
		}
	case "RULE-SET":
		_, ok := raw.RuleProvider[rule.content]
		return ok
	}
	for _, match := range nestedRuleSet.FindAllStringSubmatch(rule.content, -1) {
		if _, ok := raw.RuleProvider[strings.TrimSpace(match[1])]; !ok {
			return false
		}
	}
	return true
}

func patchRules(raw *config.RawConfig, params *PatchParams) {
	hasOverride := params.OverrideRules != nil && len(params.OverrideRules.Rules) > 0
	hasShared := params.SharedRules != nil && len(params.SharedRules.Rules) > 0
	hasGlobal := params.GlobalRules != nil && len(params.GlobalRules.Rules) > 0
	if !hasOverride && !hasShared && !hasGlobal {
		return
	}
	targets := ruleTargets(raw)
	var overrideRules []string
	if hasOverride {
		overrideRules = resolveOverrideRules(raw, params.OverrideRules, targets)
	}
	var sharedRules []string
	if hasShared {
		sharedRules = resolveSharedRules(raw, params.SharedRules, targets)
	}
	var globalRules []string
	if hasGlobal {
		globalRules = resolveGlobalRules(raw, params.GlobalRules, targets)
	}
	raw.Rule = slices.Concat(overrideRules, sharedRules, globalRules, raw.Rule)
}

func resolveGlobalRules(raw *config.RawConfig, global *PatchRules, targets map[string]bool) []string {
	match := "DIRECT"
	for _, value := range slices.Backward(raw.Rule) {
		if rule := parseRule(value); rule.action == "MATCH" && (rule.target == "GLOBAL" || targets[rule.target]) {
			match = rule.target
			break
		}
	}
	rules := make([]string, 0, len(global.Rules))
	for _, value := range global.Rules {
		if rule := parseRule(value); rule.hasTarget && rule.target == "MATCH" {
			rule.target = match
			value = rule.String()
		}
		rules = append(rules, value)
	}
	return resolveOverrideRules(raw, &PatchRules{Rules: rules}, targets)
}

func resolveOverrideRules(raw *config.RawConfig, override *PatchRules, targets map[string]bool) []string {
	rules := make([]string, 0, len(override.Rules))
	for _, value := range override.Rules {
		rule := parseRule(value)
		if !hasRuleSource(raw, rule) || (rule.hasTarget && rule.target != "GLOBAL" && !targets[rule.target]) {
			log.Warnln("[APP] skip invalid override rule: %s", value)
			continue
		}
		rules = append(rules, value)
	}
	return rules
}

func resolveSharedRules(raw *config.RawConfig, shared *PatchSharedRules, targets map[string]bool) []string {
	rules := make([]string, 0, len(shared.Rules))
	for _, value := range shared.Rules {
		rule := parseRule(value)
		if !hasRuleSource(raw, rule) {
			continue
		}
		if rule.hasTarget && !targets[rule.target] {
			if !targets[shared.Fallback] {
				continue
			}
			log.Warnln("[APP] fallback shared rule target %s -> %s: %s", rule.target, shared.Fallback, value)
			rule.target = shared.Fallback
			value = rule.String()
		}
		rules = append(rules, value)
	}
	return rules
}

type parsedRule struct {
	action    string
	content   string
	target    string
	hasTarget bool
	subRule   string
	noResolve bool
	src       bool
}

func parseRule(value string) parsedRule {
	raw := strings.TrimSpace(value)
	rule := parsedRule{}
	for {
		comma := strings.LastIndexByte(raw, ',')
		param := strings.TrimSpace(raw[comma+1:])
		if comma == -1 || (param != "no-resolve" && param != "src") {
			break
		}
		rule.noResolve = rule.noResolve || param == "no-resolve"
		rule.src = rule.src || param == "src"
		raw = strings.TrimSpace(raw[:comma])
	}
	action, rest, found := strings.Cut(raw, ",")
	if !found {
		rule.action = raw
		return rule
	}
	rule.action = strings.TrimSpace(action)
	rest = strings.TrimSpace(rest)
	if rule.action == "MATCH" {
		rule.target = rest
		rule.hasTarget = true
		return rule
	}
	lastComma := strings.LastIndexByte(rest, ',')
	if lastComma == -1 {
		rule.content = rest
		return rule
	}
	rule.content = strings.TrimSpace(rest[:lastComma])
	target := strings.TrimSpace(rest[lastComma+1:])
	if rule.action == "SUB-RULE" {
		rule.subRule = target
	} else {
		rule.target = target
		rule.hasTarget = true
	}
	return rule
}

func (r parsedRule) String() string {
	if r.action == "MATCH" {
		if r.target != "" {
			return r.action + "," + r.target
		}
		return r.action
	}
	var parts [5]string
	n := 1
	parts[0] = r.action
	if r.content != "" {
		parts[n] = r.content
		n++
	}
	target := r.target
	if r.action == "SUB-RULE" {
		target = r.subRule
	}
	if target != "" {
		parts[n] = target
		n++
	}
	if isRuleActionWithParams(r.action) {
		if r.src {
			parts[n] = "src"
			n++
		}
		if r.noResolve {
			parts[n] = "no-resolve"
			n++
		}
	}
	return strings.Join(parts[:n], ",")
}
