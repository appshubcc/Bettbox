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
	PrependRules       []string          `json:"prepend-rules"`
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

var ruleActionsWithParams = map[string]bool{
	"GEOIP": true, "IP-ASN": true, "SRC-IP-ASN": true, "IP-CIDR": true,
	"IP-CIDR6": true, "IP-SUFFIX": true, "RULE-SET": true,
}

func isRuleActionWithParams(action string) bool {
	switch action {
	case "GEOIP", "IP-ASN", "SRC-IP-ASN", "IP-CIDR", "IP-CIDR6", "IP-SUFFIX", "RULE-SET":
		return true
	default:
		return ruleActionsWithParams[action]
	}
}

func hasPatchValue(data json.RawMessage) bool {
	return len(data) > 0 && string(data) != "null"
}

const defaultGlobalUA = "ClashMetaForAndroid/2.12.33 Bettbox"

func ApplyPatch(raw *config.RawConfig, params *PatchParams) (string, error) {
	defaults := config.DefaultRawConfig()
	if raw.GlobalUA == defaults.GlobalUA {
		raw.GlobalUA = defaultGlobalUA
	}
	if hasPatchValue(params.General) {
		if err := yaml.Unmarshal(params.General, raw); err != nil {
			return "", fmt.Errorf("patch general: %w", err)
		}
		var nullable struct {
			GlobalUA *string `json:"global-ua"`
		}
		if err := json.Unmarshal(params.General, &nullable); err == nil && nullable.GlobalUA == nil {
			raw.GlobalUA = defaultGlobalUA
		}
	}
	if strings.TrimSpace(raw.Tun.CongestionController) == "" {
		raw.Tun.CongestionController = "bbr3"
	}
	restrictProfileServices(raw, defaults)
	if hasPatchValue(params.GeoXUrl) {
		raw.GeoXUrl = defaults.GeoXUrl
		if err := yaml.Unmarshal(params.GeoXUrl, &raw.GeoXUrl); err != nil {
			return "", fmt.Errorf("patch geox-url: %w", err)
		}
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
	if hasPatchValue(params.Ntp) {
		raw.NTP = defaults.NTP
		if err := yaml.Unmarshal(params.Ntp, &raw.NTP); err != nil {
			return "", fmt.Errorf("patch ntp: %w", err)
		}
	}
	if patchForAndroid {
		raw.NTP.WriteToSystem = false
	}
	if hasPatchValue(params.Sniffer) {
		raw.Sniffer = defaults.Sniffer
		if err := yaml.Unmarshal(params.Sniffer, &raw.Sniffer); err != nil {
			return "", fmt.Errorf("patch sniffer: %w", err)
		}
	}
	if hasPatchValue(params.Tunnels) {
		var tunnels []LC.Tunnel
		if err := yaml.Unmarshal(params.Tunnels, &tunnels); err != nil {
			return "", fmt.Errorf("patch tunnels: %w", err)
		}
		raw.Tunnels = append(raw.Tunnels, tunnels...)
	}
	if hasPatchValue(params.Experimental) {
		raw.Experimental = defaults.Experimental
		if err := yaml.Unmarshal(params.Experimental, &raw.Experimental); err != nil {
			return "", fmt.Errorf("patch experimental: %w", err)
		}
	}
	hasFilteredEmpty := patchProxyGroups(raw, params)
	patchNodes(raw, params.Nodes)
	if hasFilteredEmpty {
		pruneFilteredEmptyGroups(raw, params)
	}

	patchProxies(raw)

	rules := raw.Rule
	overrideSlice := resolveOverrideRules(raw, params.OverrideRules)
	sharedSlice := resolveSharedRules(raw, params.SharedRules)
	if len(params.PrependRules) > 0 || len(overrideSlice) > 0 || len(sharedSlice) > 0 {
		merged := make([]string, 0, len(params.PrependRules)+len(overrideSlice)+len(sharedSlice)+len(rules))
		merged = append(merged, params.PrependRules...)
		merged = append(merged, overrideSlice...)
		merged = append(merged, sharedSlice...)
		merged = append(merged, rules...)
		rules = merged
	}

	if len(params.DisabledGroups) > 0 {
		disabled := make(map[string]bool, len(params.DisabledGroups)*2)
		for _, name := range params.DisabledGroups {
			disabled[name] = true
		}
		raw.ProxyGroup = disableGroups(raw.ProxyGroup, disabled)
		for i, rule := range rules {
			parsed := parseRule(rule)
			if parsed.hasTarget && disabled[parsed.target] {
				parsed.target = "PASS"
				rules[i] = parsed.String()
			}
		}
	}

	global := ""
	if params.SelectGlobal {
		global = selectGlobalTarget(raw.ProxyGroup, rules)
	}
	raw.ProxyGroup = filterGroups(raw.ProxyGroup, func(name string) bool {
		return name != "GLOBAL"
	})
	raw.Rule = rules
	patchBettboxRuleSets(raw, params.ProvidersPath)
	return global, nil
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
	if len(providers) == 0 {
		return
	}
	for _, provider := range providers {
		if provider["type"] != "http" {
			continue
		}
		url, ok := provider["url"].(string)
		if !ok {
			continue
		}
		provider["path"] = providerFilePath(base, kind, url)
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
	hasLocalNameserver := false
	for _, nameserver := range raw.DNS.ProxyServerNameserver {
		if strings.HasPrefix(nameserver, "127.0.0.1") {
			hasLocalNameserver = true
			break
		}
	}
	if noProviders && hasLocalNameserver && strings.HasPrefix(listen, "0.0.0.0") {
		raw.DNS.Listen = "127.0.0.1" + strings.TrimPrefix(listen, "0.0.0.0")
	}
	return nil
}

func groupName(group map[string]any) (string, bool) {
	name, ok := group["name"].(string)
	return name, ok
}

func filterGroups(groups []map[string]any, keep func(name string) bool) []map[string]any {
	filtered := groups[:0]
	for _, group := range groups {
		if name, ok := groupName(group); ok && !keep(name) {
			continue
		}
		filtered = append(filtered, group)
	}
	return filtered
}

func disableGroups(groups []map[string]any, disabled map[string]bool) []map[string]any {
	for changed := true; changed; {
		changed = false
		for _, group := range groups {
			name, ok := groupName(group)
			if !ok || disabled[name] {
				continue
			}
			proxies, ok := group["proxies"].([]any)
			if !ok || len(proxies) == 0 {
				continue
			}
			firstDisabled := -1
			for i, proxy := range proxies {
				if value, ok := proxy.(string); ok && disabled[value] {
					firstDisabled = i
					break
				}
			}
			if firstDisabled == -1 {
				continue
			}
			kept := make([]any, firstDisabled, len(proxies)-1)
			copy(kept, proxies[:firstDisabled])
			for _, proxy := range proxies[firstDisabled+1:] {
				if value, ok := proxy.(string); ok && disabled[value] {
					continue
				}
				kept = append(kept, proxy)
			}
			group["proxies"] = kept
			if len(kept) == 0 && !hasGroupSource(group) {
				disabled[name] = true
				changed = true
			}
		}
	}
	return filterGroups(groups, func(name string) bool {
		return !disabled[name]
	})
}

func hasGroupSource(group map[string]any) bool {
	if use, ok := group["use"].([]any); ok && len(use) > 0 {
		return true
	}
	if value, ok := group["include-all"].(bool); ok && value {
		return true
	}
	if value, ok := group["include-all-proxies"].(bool); ok && value {
		return true
	}
	if value, ok := group["include-all-providers"].(bool); ok && value {
		return true
	}
	return false
}

func includesAllProxies(group map[string]any) bool {
	if value, ok := group["include-all"].(bool); ok && value {
		return true
	}
	value, ok := group["include-all-proxies"].(bool)
	return ok && value
}

func combineExcludeFilter(target map[string]any, filter string) {
	if existing, ok := target["exclude-filter"].(string); ok && existing != "" {
		target["exclude-filter"] = existing + "|" + filter
		return
	}
	target["exclude-filter"] = filter
}

func patchProxyGroups(raw *config.RawConfig, params *PatchParams) bool {
	hasFilteredEmpty := false
	filter := params.NodeExcludeFilter
	if raw.ProxyGroup != nil && (filter != "" || params.HealthCheckTimeout != defaultHealthCheckTimeout) {
		var filterRegex *regexp2.Regexp
		if filter != "" {
			filterRegex, _ = utils.CompileRegexp(filter, regexp2.ECMAScript)
		}
		var protected map[string]bool
		var excluded map[string]bool
		if filterRegex != nil {
			protected = make(map[string]bool, len(protectedProxyNames)+len(raw.ProxyGroup))
			for _, name := range protectedProxyNames {
				protected[name] = true
			}
			for _, group := range raw.ProxyGroup {
				if name, ok := groupName(group); ok {
					protected[name] = true
				}
			}
			excluded = make(map[string]bool, len(raw.Proxy))
		}
		isExcluded := func(name string) bool {
			if result, exist := excluded[name]; exist {
				return result
			}
			matched, _ := filterRegex.MatchString(name)
			excluded[name] = matched
			return matched
		}
		for _, group := range raw.ProxyGroup {
			if group == nil {
				continue
			}
			use, hasUse := group["use"]
			hasUse = hasUse && use != nil
			if filterRegex != nil && (hasUse || includesAllProxies(group)) {
				combineExcludeFilter(group, filter)
			}
			if proxies, ok := group["proxies"].([]any); ok && filterRegex != nil {
				firstExcluded := -1
				for i, item := range proxies {
					if name, isString := item.(string); isString && !protected[name] && isExcluded(name) {
						firstExcluded = i
						break
					}
				}
				var filtered []any
				if firstExcluded == -1 {
					filtered = proxies
				} else {
					filtered = make([]any, firstExcluded, len(proxies))
					copy(filtered, proxies[:firstExcluded])
					for _, item := range proxies[firstExcluded+1:] {
						if name, isString := item.(string); isString && !protected[name] && isExcluded(name) {
							continue
						}
						filtered = append(filtered, item)
					}
				}
				if len(filtered) == 0 && !hasGroupSource(group) {
					hasFilteredEmpty = true
				}
				group["proxies"] = filtered
			}
			if params.HealthCheckTimeout != defaultHealthCheckTimeout {
				if timeout, exist := group["timeout"]; !exist || timeout == nil {
					group["timeout"] = params.HealthCheckTimeout
				}
			}
		}
		if filterRegex != nil {
			for _, provider := range raw.ProxyProvider {
				if provider == nil {
					continue
				}
				combineExcludeFilter(provider, filter)
			}
		}
	}

	for _, group := range raw.ProxyGroup {
		if group == nil {
			continue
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

func referencedGroups(raw *config.RawConfig, params *PatchParams) map[string]bool {
	referenced := map[string]bool{}
	addRules := func(rules []string) {
		for _, rule := range rules {
			parsed := parseRule(rule)
			if parsed.hasTarget && parsed.target != "" {
				referenced[parsed.target] = true
			}
		}
	}
	addRules(raw.Rule)
	for _, sub := range raw.SubRules {
		addRules(sub)
	}
	addRules(params.PrependRules)
	if params.OverrideRules != nil {
		addRules(params.OverrideRules.Rules)
	}
	for _, proxy := range raw.Proxy {
		if dialer, ok := proxy["dialer-proxy"].(string); ok && dialer != "" {
			referenced[dialer] = true
		}
	}
	for _, tunnel := range raw.Tunnels {
		if tunnel.Proxy != "" {
			referenced[tunnel.Proxy] = true
		}
	}
	for _, listener := range raw.Listeners {
		if proxy, ok := listener["proxy"].(string); ok && proxy != "" {
			referenced[proxy] = true
		}
	}
	addName := func(value any) {
		if name, ok := value.(string); ok && name != "" {
			referenced[name] = true
		}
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
		for changed := true; changed; {
			changed = false
			for _, group := range raw.ProxyGroup {
				name, ok := groupName(group)
				if !ok || removed[name] {
					continue
				}
				proxies, ok := group["proxies"].([]any)
				if !ok || len(proxies) == 0 {
					continue
				}
				firstRemoved := -1
				for i, proxy := range proxies {
					if value, ok := proxy.(string); ok && removed[value] {
						firstRemoved = i
						break
					}
				}
				if firstRemoved == -1 {
					continue
				}
				kept := make([]any, firstRemoved, len(proxies)-1)
				copy(kept, proxies[:firstRemoved])
				for _, proxy := range proxies[firstRemoved+1:] {
					if value, ok := proxy.(string); ok && removed[value] {
						continue
					}
					kept = append(kept, proxy)
				}
				group["proxies"] = kept
				if len(kept) == 0 && !referenced[name] && !hasGroupSource(group) {
					removed[name] = true
					changed = true
				}
			}
		}
		raw.ProxyGroup = filterGroups(raw.ProxyGroup, func(name string) bool {
			return !removed[name]
		})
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
		proxyType := ""
		if value, exist := proxy["type"]; exist && value != nil {
			if s, ok := value.(string); ok {
				proxyType = s
			} else {
				proxyType = fmt.Sprint(value)
			}
		}
		isTls := proxy["tls"] == true
		supportFingerprint := strings.EqualFold(proxyType, "trojan") ||
			strings.EqualFold(proxyType, "anytls") ||
			(isTls && (strings.EqualFold(proxyType, "vmess") || strings.EqualFold(proxyType, "vless")))
		if supportFingerprint {
			if value, exist := proxy["client-fingerprint"]; !exist || value == nil {
				proxy["client-fingerprint"] = fingerprint
			}
		}
		realityOpts, ok := proxy["reality-opts"].(map[string]any)
		if !ok {
			continue
		}
		switch shortId := realityOpts["short-id"].(type) {
		case int:
			realityOpts["short-id"] = strconv.Itoa(shortId)
		case int64:
			realityOpts["short-id"] = strconv.FormatInt(shortId, 10)
		case uint64:
			realityOpts["short-id"] = strconv.FormatUint(shortId, 10)
		}
	}
}

func selectGlobalTarget(groups []map[string]any, rules []string) string {
	for _, group := range groups {
		name, ok := groupName(group)
		if ok && name != "GLOBAL" && name != "DIRECT" && name != "REJECT" {
			return name
		}
	}
	names := make(map[string]bool, len(groups))
	for _, group := range groups {
		value, exist := group["name"]
		if !exist || value == nil {
			continue
		}
		var name string
		if s, ok := value.(string); ok {
			name = s
		} else {
			name = fmt.Sprint(value)
		}
		if name != "GLOBAL" && name != "DIRECT" && name != "REJECT" {
			names[name] = true
		}
	}
	if len(names) == 0 {
		return ""
	}
	for _, rule := range rules {
		trimmed := strings.TrimSpace(rule)
		if !strings.HasPrefix(trimmed, "MATCH") {
			continue
		}
		parsed := parseRule(trimmed)
		if parsed.action == "MATCH" && parsed.hasTarget && parsed.target != "" &&
			parsed.target != "DIRECT" && parsed.target != "REJECT" && names[parsed.target] {
			return parsed.target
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
		if name, ok := group["name"].(string); ok && name != "GLOBAL" {
			targets[name] = true
		}
	}
	return targets
}

func hasRuleSource(raw *config.RawConfig, rule parsedRule) bool {
	switch rule.action {
	case "SUB-RULE":
		_, ok := raw.SubRules[rule.subRule]
		return ok
	case "RULE-SET":
		_, ok := raw.RuleProvider[rule.content]
		return ok
	default:
		return true
	}
}

func resolveOverrideRules(raw *config.RawConfig, override *PatchRules) []string {
	if override == nil || len(override.Rules) == 0 {
		return nil
	}
	targets := ruleTargets(raw)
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

func resolveSharedRules(raw *config.RawConfig, shared *PatchSharedRules) []string {
	if shared == nil || len(shared.Rules) == 0 {
		return nil
	}
	targets := ruleTargets(raw)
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
		if strings.HasSuffix(raw, ",no-resolve") {
			rule.noResolve = true
			raw = strings.TrimSpace(raw[:len(raw)-len(",no-resolve")])
		} else if strings.HasSuffix(raw, ",src") {
			rule.src = true
			raw = strings.TrimSpace(raw[:len(raw)-len(",src")])
		} else {
			break
		}
	}
	firstComma := strings.IndexByte(raw, ',')
	if firstComma == -1 {
		rule.action = raw
		return rule
	}
	rule.action = strings.TrimSpace(raw[:firstComma])
	rest := strings.TrimSpace(raw[firstComma+1:])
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
