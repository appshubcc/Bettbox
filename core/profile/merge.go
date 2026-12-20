package profile

import (
	"bytes"
	"cmp"
	"core/platform"
	"crypto/md5"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"maps"
	"os"
	"regexp"
	"slices"
	"sort"
	"strconv"
	"strings"

	"github.com/metacubex/mihomo/log"
	yamlv3 "go.yaml.in/yaml/v3"
)

type MergeProfilesParams struct {
	Output    string        `json:"output"`
	Members   []MergeMember `json:"members"`
	Setup     *SetupParams  `json:"setup"`
	NodesOnly bool          `json:"nodes-only"`
}

type MergeMember struct {
	Prefix string `json:"prefix"`
	Path   string `json:"path"`
}

type MergeReport struct {
	Proxies    int `json:"proxies"`
	Duplicates int `json:"duplicates"`
	Groups     int `json:"groups"`
}

type mergeInput struct {
	config map[string]any
	prefix string
}

var reservedProxyNames = map[string]bool{
	"DIRECT":      true,
	"REJECT":      true,
	"REJECT-DROP": true,
	"PASS":        true,
	"COMPATIBLE":  true,
	"GLOBAL":      true,
}

var mergeRebuiltKeys = map[string]bool{
	"proxies":        true,
	"proxy-groups":   true,
	"rule-providers": true,
	"dns":            true,
	"hosts":          true,
}

var mergeNodesKeys = []string{"proxies", "dns", "hosts"}

const mergeNodesGroup = "Proxy"

var proxyNameBlank = regexp.MustCompile(`[\r\n\t]+`)

var yamlLeadingKeys = []string{"name", "type", "server", "port"}

func HandleMerge(params *MergeProfilesParams) (string, error) {
	if len(params.Members) == 0 {
		return "", errors.New("no profiles to merge")
	}
	inputs := make([]mergeInput, 0, len(params.Members))
	var order []string
	for index, member := range params.Members {
		data, err := platform.ReadFile(member.Path)
		if err != nil {
			return "", err
		}
		var cfg map[string]any
		if err := json.Unmarshal(data, &cfg); err != nil {
			return "", err
		}
		normalizeJsonNumbers(cfg)
		if index == 0 {
			order = jsonObjectKeys(data)
		}
		if params.NodesOnly {
			cfg = pickKeys(cfg, mergeNodesKeys)
			dropUnresolvedDialers(cfg)
		}
		inputs = append(inputs, mergeInput{config: cfg, prefix: member.Prefix})
	}
	merged, report := mergeProfileConfigs(inputs)
	if params.NodesOnly {
		dropRuleSetReferences(mapValue(merged["dns"]))
		addNodesGroup(merged)
		report.Groups = 1
	}
	data, err := marshalYamlNode(orderedYamlNode(merged, order))
	if err != nil {
		return "", err
	}
	if message := commitMergedProfile(data, params); message != "" {
		return "", errors.New(message)
	}
	result, err := json.Marshal(report)
	if err != nil {
		return "", err
	}
	return string(result), nil
}

func commitMergedProfile(data []byte, params *MergeProfilesParams) string {
	if existing, err := os.ReadFile(params.Output); err == nil && bytes.Equal(existing, data) {
		return ""
	}
	if params.Setup != nil {
		return importValidatedProfile(data, params.Output, params.Setup)
	}
	if message := ValidateContent(data, ""); message != "" {
		return message
	}
	return writeProfile(params.Output, data)
}

func mergeProfileConfigs(inputs []mergeInput) (map[string]any, MergeReport) {
	var report MergeReport
	used := map[string]bool{}
	for _, input := range inputs {
		for _, group := range mapItems(input.config["proxy-groups"]) {
			if name := stringValue(group["name"]); name != "" {
				used[name] = true
			}
		}
	}
	fingerprints := map[string]string{}
	proxies := []any{}
	proxyNames := map[string]bool{}
	groups := map[string]map[string]any{}
	var groupOrders [][]string
	ruleProviders := map[string]any{}
	hosts := map[string]any{}
	var dns map[string]any
	policy := map[string]any{}
	var proxyServers []any
	fallbacks := map[string]bool{}
	type memberFilter struct {
		mode  string
		items []any
	}
	var filters []memberFilter
	conflicts := 0

	for _, input := range inputs {
		rename := map[string]string{}
		var kept []map[string]any
		memberProxies := mapItems(input.config["proxies"])
		domains := newNodeDomainSet(memberProxies, mapValue(input.config["hosts"])).order
		for _, proxy := range memberProxies {
			original := strings.TrimSpace(stringValue(proxy["name"]))
			fingerprint := proxyFingerprint(proxy)
			if existing, ok := fingerprints[fingerprint]; ok {
				if !isGeneratedProxy(proxy) {
					report.Duplicates++
				}
				if original != "" {
					rename[original] = existing
				}
				continue
			}
			name := allocateProxyName(sanitizeProxyName(prefixProxyName(proxy, original, input.prefix)), used)
			fingerprints[fingerprint] = name
			if original != "" {
				rename[original] = name
			}
			copied := copyMap(proxy)
			copied["name"] = name
			kept = append(kept, copied)
		}
		for _, proxy := range kept {
			if dialer, ok := proxy["dialer-proxy"].(string); ok {
				if mapped, ok := rename[dialer]; ok {
					proxy["dialer-proxy"] = mapped
				}
			}
			if !isGeneratedProxy(proxy) {
				report.Proxies++
				proxyNames[stringValue(proxy["name"])] = true
			}
			proxies = append(proxies, proxy)
		}

		var order []string
		ordered := map[string]bool{}
		for _, group := range mapItems(input.config["proxy-groups"]) {
			name := stringValue(group["name"])
			if name == "" {
				continue
			}
			if !ordered[name] {
				ordered[name] = true
				order = append(order, name)
			}
			references := remapReferences(group["proxies"], rename)
			existing, ok := groups[name]
			if !ok {
				copied := copyMap(group)
				if _, has := group["proxies"]; has {
					copied["proxies"] = references
				}
				groups[name] = copied
				continue
			}
			if len(references) > 0 {
				existing["proxies"] = mergeReferences(existing["proxies"], references, proxyNames)
			}
		}
		groupOrders = append(groupOrders, order)

		for key, value := range mapValue(input.config["rule-providers"]) {
			if _, ok := ruleProviders[key]; !ok {
				ruleProviders[key] = value
			}
		}

		if memberDNS := mapValue(input.config["dns"]); memberDNS != nil {
			if dns == nil || (memberDNS["enable"] == true && dns["enable"] != true) {
				dns = copyMap(memberDNS)
			}
			servers := listValue(memberDNS["proxy-server-nameserver"])
			if len(servers) > 0 && proxyServers == nil {
				proxyServers = servers
			}
			expanded := expandNameserverPolicy(mapValue(memberDNS["proxy-server-nameserver-policy"]), domains)
			if len(servers) == 0 {
				servers = listValue(memberDNS["nameserver"])
				for key, value := range expandNameserverPolicy(mapValue(memberDNS["nameserver-policy"]), domains) {
					if !strings.Contains(key, ":") {
						expanded[key] = value
					}
				}
			}
			memberFallbacks := map[string]bool{}
			if private := privateDnsServers(policyValues(servers), listenMatcher(stringValue(memberDNS["listen"]))); len(private) > 0 {
				value := make([]any, 0, len(private))
				for _, server := range private {
					value = append(value, server)
				}
				for _, domain := range domains {
					if _, ok := expanded[domain]; !ok {
						expanded[domain] = value
						memberFallbacks[domain] = true
					}
				}
			}
			for _, key := range sortedKeys(expanded) {
				value := expanded[key]
				if existing, ok := policy[key]; ok {
					if canonicalJSON(existing) != canonicalJSON(value) {
						conflicts++
					}
					continue
				}
				policy[key] = value
				if memberFallbacks[key] {
					fallbacks[key] = true
				}
			}
			filters = append(filters, memberFilter{
				mode:  fakeIPFilterMode(memberDNS["fake-ip-filter-mode"]),
				items: listValue(memberDNS["fake-ip-filter"]),
			})
		}

		for _, key := range sortedKeys(mapValue(input.config["hosts"])) {
			value := mapValue(input.config["hosts"])[key]
			if value == nil {
				continue
			}
			if existing, ok := hosts[key]; ok {
				if canonicalJSON(existing) != canonicalJSON(value) {
					conflicts++
				}
				continue
			}
			hosts[key] = value
		}
	}
	if conflicts > 0 {
		log.Warnln("[Merge] %d conflicting dns policy or hosts entries, kept the earlier members", conflicts)
	}

	merged := map[string]any{}
	for key, value := range inputs[0].config {
		if !mergeRebuiltKeys[key] {
			merged[key] = value
		}
	}
	merged["proxies"] = proxies
	order := restoreGroupOrder(groupOrders)
	if len(order) > 0 {
		list := make([]any, 0, len(order))
		for _, name := range order {
			list = append(list, groups[name])
		}
		merged["proxy-groups"] = list
	}
	if len(ruleProviders) > 0 {
		merged["rule-providers"] = ruleProviders
	}
	if dns != nil {
		servers := listValue(dns["proxy-server-nameserver"])
		if len(servers) == 0 && proxyServers != nil {
			servers = proxyServers
			dns["proxy-server-nameserver"] = servers
		}
		if len(servers) == 0 {
			servers = listValue(dns["nameserver"])
		}
		for key := range fallbacks {
			if containsDnsServers(servers, policy[key]) {
				delete(policy, key)
			}
		}
		if len(policy) > 0 {
			dns["proxy-server-nameserver-policy"] = simplifyDomainPolicy(policy)
			if len(listValue(dns["proxy-server-nameserver"])) == 0 && len(servers) > 0 {
				dns["proxy-server-nameserver"] = servers
			}
		} else {
			delete(dns, "proxy-server-nameserver-policy")
		}
		mode := fakeIPFilterMode(dns["fake-ip-filter-mode"])
		fakeIPFilter := []any{}
		fakeIPSeen := map[string]bool{}
		for _, filter := range filters {
			if filter.mode != mode {
				continue
			}
			for _, pattern := range filter.items {
				text := fmt.Sprint(pattern)
				if !fakeIPSeen[text] {
					fakeIPSeen[text] = true
					fakeIPFilter = append(fakeIPFilter, pattern)
				}
			}
		}
		if len(fakeIPFilter) > 0 {
			dns["fake-ip-filter"] = fakeIPFilter
		}
		merged["dns"] = dns
	}
	if len(hosts) > 0 {
		merged["hosts"] = hosts
	}
	report.Groups = len(order)
	return merged, report
}

func fakeIPFilterMode(value any) string {
	if mode := strings.ToLower(stringValue(value)); mode != "" {
		return mode
	}
	return "blacklist"
}

func hasRuleSetReference(entry string) bool {
	entry = strings.TrimSpace(entry)
	if len(entry) >= 9 && strings.EqualFold(entry[:9], "rule-set:") {
		return true
	}
	kind, _, found := strings.Cut(entry, ",")
	return found && strings.EqualFold(strings.TrimSpace(kind), "RULE-SET")
}

func dropRuleSetReferences(dns map[string]any) {
	if dns == nil {
		return
	}
	for _, key := range []string{"nameserver-policy", "proxy-server-nameserver-policy"} {
		policy := mapValue(dns[key])
		for name := range policy {
			if hasRuleSetReference(name) {
				delete(policy, name)
			}
		}
		if policy != nil && len(policy) == 0 {
			delete(dns, key)
		}
	}
	if filter := listValue(dns["fake-ip-filter"]); filter != nil {
		kept := make([]any, 0, len(filter))
		for _, pattern := range filter {
			if !hasRuleSetReference(fmt.Sprint(pattern)) {
				kept = append(kept, pattern)
			}
		}
		dns["fake-ip-filter"] = kept
	}
}

func pickKeys(value map[string]any, keys []string) map[string]any {
	result := make(map[string]any, len(keys))
	for _, key := range keys {
		if item, ok := value[key]; ok {
			result[key] = item
		}
	}
	return result
}

func dropUnresolvedDialers(cfg map[string]any) {
	proxies := mapItems(cfg["proxies"])
	total := len(proxies)
	for count := -1; count != len(proxies); {
		count = len(proxies)
		names := make(map[string]bool, count)
		for _, proxy := range proxies {
			names[strings.TrimSpace(stringValue(proxy["name"]))] = true
		}
		proxies = slices.DeleteFunc(proxies, func(proxy map[string]any) bool {
			dialer := stringValue(proxy["dialer-proxy"])
			return dialer != "" && !names[dialer] && !reservedProxyNames[dialer]
		})
	}
	if len(proxies) == total {
		return
	}
	kept := make([]any, 0, len(proxies))
	for _, proxy := range proxies {
		kept = append(kept, proxy)
	}
	cfg["proxies"] = kept
}

func addNodesGroup(merged map[string]any) {
	proxies := mapItems(merged["proxies"])
	used := make(map[string]bool, len(proxies))
	members := make([]any, 0, len(proxies))
	for _, proxy := range proxies {
		name := stringValue(proxy["name"])
		used[name] = true
		members = append(members, name)
	}
	if len(members) == 0 {
		members = append(members, "DIRECT")
	}
	name := allocateProxyName(mergeNodesGroup, used)
	merged["proxy-groups"] = []any{map[string]any{"name": name, "type": "select", "proxies": members}}
	merged["rules"] = []any{"MATCH," + name}
}

func restoreGroupOrder(memberOrders [][]string) []string {
	type indexed struct {
		index int
		order []string
	}
	var orders []indexed
	for index, order := range memberOrders {
		if len(order) > 0 {
			orders = append(orders, indexed{index, order})
		}
	}
	if len(orders) == 0 {
		return nil
	}
	slices.SortStableFunc(orders, func(a, b indexed) int {
		return cmp.Compare(len(b.order), len(a.order))
	})
	result := append([]string(nil), orders[0].order...)
	placed := map[string]bool{}
	for _, name := range result {
		placed[name] = true
	}
	position := func(name string) int {
		for index, item := range result {
			if item == name {
				return index
			}
		}
		return -1
	}
	for _, entry := range orders[1:] {
		order := entry.order
		for i, name := range order {
			if placed[name] {
				continue
			}
			placed[name] = true
			insertAt := -1
			for j := i - 1; j >= 0 && insertAt == -1; j-- {
				if index := position(order[j]); index != -1 {
					insertAt = index + 1
				}
			}
			for j := i + 1; j < len(order) && insertAt == -1; j++ {
				if index := position(order[j]); index != -1 {
					insertAt = index
				}
			}
			if insertAt == -1 {
				insertAt = len(result)
			}
			result = append(result[:insertAt], append([]string{name}, result[insertAt:]...)...)
		}
	}
	return result
}

func expandNameserverPolicy(policy map[string]any, domains []string) map[string]any {
	type rule struct {
		pattern string
		value   any
	}
	result := map[string]any{}
	var rules []rule
	for _, key := range sortedKeys(policy) {
		lower := strings.ToLower(key)
		if strings.HasPrefix(lower, "geosite:") || strings.HasPrefix(lower, "rule-set:") {
			result[key] = policy[key]
			continue
		}
		for pattern := range strings.SplitSeq(key, ",") {
			pattern = strings.TrimSpace(pattern)
			if pattern == "" {
				continue
			}
			if strings.Contains(pattern, ":") {
				result[pattern] = policy[key]
				continue
			}
			rules = append(rules, rule{strings.ToLower(pattern), policy[key]})
		}
	}
	for _, domain := range domains {
		best, score := -1, -1
		for index, item := range rules {
			if value := domainPatternScore(item.pattern, domain); value > score {
				best, score = index, value
			}
		}
		if best >= 0 {
			result[domain] = rules[best].value
		}
	}
	return result
}

func domainPatternScore(pattern string, domain string) int {
	labels := strings.Count(pattern, ".") + 1
	switch {
	case pattern == domain:
		return 1000
	case strings.HasPrefix(pattern, "+."):
		suffix := pattern[2:]
		if domain == suffix || strings.HasSuffix(domain, "."+suffix) {
			return 100 + (labels-1)*2
		}
	case strings.HasPrefix(pattern, "."):
		if strings.HasSuffix(domain, pattern) {
			return 100 + (labels-1)*2
		}
	case strings.Contains(pattern, "*"):
		patternLabels := strings.Split(pattern, ".")
		domainLabels := strings.Split(domain, ".")
		if len(patternLabels) != len(domainLabels) {
			return -1
		}
		for index, label := range patternLabels {
			if label != "*" && label != domainLabels[index] {
				return -1
			}
		}
		return 100 + labels*2 - 1
	}
	return -1
}

func simplifyDomainPolicy(policy map[string]any) map[string]any {
	type entry struct {
		domain string
		value  any
		key    string
	}
	result := map[string]any{}
	groups := map[string][]entry{}
	var suffixes []string
	for _, domain := range sortedKeys(policy) {
		value := policy[domain]
		parts := strings.Split(domain, ".")
		if strings.HasPrefix(domain, "+.") || strings.HasPrefix(domain, ".") ||
			strings.ContainsAny(domain, "*:") || len(parts) < 3 {
			result[domain] = value
			continue
		}
		suffix := strings.Join(parts[len(parts)-2:], ".")
		if _, ok := groups[suffix]; !ok {
			suffixes = append(suffixes, suffix)
		}
		groups[suffix] = append(groups[suffix], entry{domain, value, dnsValueKey(value)})
	}
	for _, suffix := range suffixes {
		entries := groups[suffix]
		same := len(entries) >= 2
		for _, item := range entries[1:] {
			if item.key != entries[0].key {
				same = false
				break
			}
		}
		if _, taken := result["+."+suffix]; same && !taken {
			result["+."+suffix] = entries[0].value
			continue
		}
		for _, item := range entries {
			result[item.domain] = item.value
		}
	}
	return result
}

func dnsValueKey(value any) string {
	list, ok := value.([]any)
	if !ok {
		return canonicalJSON(value)
	}
	items := make([]string, 0, len(list))
	for _, item := range list {
		items = append(items, fmt.Sprint(item))
	}
	sort.Strings(items)
	return canonicalJSON(items)
}

func containsDnsServers(servers []any, value any) bool {
	set := map[string]bool{}
	for _, server := range policyValues(servers) {
		set[stripDnsSuffix(server)] = true
	}
	for _, server := range policyValues(value) {
		if !set[server] {
			return false
		}
	}
	return true
}

func isGeneratedProxy(proxy map[string]any) bool {
	switch strings.ToLower(stringValue(proxy["type"])) {
	case "direct", "reject", "rematch":
		return true
	}
	return false
}

func prefixProxyName(proxy map[string]any, original string, prefix string) string {
	if prefix == "" || original == "" || isGeneratedProxy(proxy) {
		return original
	}
	return "[ " + prefix + " ] - " + original
}

func sanitizeProxyName(name string) string {
	return strings.TrimSpace(strings.ReplaceAll(proxyNameBlank.ReplaceAllString(name, " "), ",", "，"))
}

func allocateProxyName(name string, used map[string]bool) string {
	base := name
	if base == "" {
		base = "Proxy"
	}
	if !reservedProxyNames[strings.ToUpper(base)] && !used[base] {
		used[base] = true
		return base
	}
	for index := 2; ; index++ {
		candidate := base + "-" + strconv.Itoa(index)
		if !used[candidate] {
			used[candidate] = true
			return candidate
		}
	}
}

func remapReferences(value any, rename map[string]string) []any {
	list, ok := value.([]any)
	if !ok {
		return []any{}
	}
	result := make([]any, 0, len(list))
	for _, item := range list {
		if item == nil {
			continue
		}
		name := fmt.Sprint(item)
		if mapped, ok := rename[name]; ok {
			name = mapped
		}
		result = append(result, name)
	}
	return result
}

func mergeReferences(current any, incoming []any, proxyNames map[string]bool) []any {
	existing, _ := current.([]any)
	names := make([]string, 0, len(existing))
	positions := make(map[string]int, len(existing))
	for _, item := range existing {
		name := fmt.Sprint(item)
		if _, ok := positions[name]; !ok {
			positions[name] = len(names)
			names = append(names, name)
		}
	}
	nodeStart := slices.IndexFunc(names, func(name string) bool { return proxyNames[name] })
	next := make([]int, len(incoming)+1)
	next[len(incoming)] = len(names)
	for index := len(incoming) - 1; index >= 0; index-- {
		next[index] = next[index+1]
		name := fmt.Sprint(incoming[index])
		if position, ok := positions[name]; ok {
			next[index] = position
		} else if proxyNames[name] && nodeStart >= 0 {
			next[index] = nodeStart
		}
	}
	slots := map[int][]string{}
	added := map[string]bool{}
	slot := -1
	for index, item := range incoming {
		name := fmt.Sprint(item)
		if position, ok := positions[name]; ok {
			slot = position + 1
			continue
		}
		if added[name] {
			continue
		}
		added[name] = true
		if slot < 0 {
			slot = next[index]
		}
		if proxyNames[name] {
			slot = nodeSlot(names, slot, proxyNames)
		}
		slots[slot] = append(slots[slot], name)
	}
	result := make([]any, 0, len(names)+len(added))
	for index := 0; index <= len(names); index++ {
		for _, name := range slots[index] {
			result = append(result, name)
		}
		if index < len(names) {
			result = append(result, names[index])
		}
	}
	return result
}

func nodeSlot(names []string, slot int, proxyNames map[string]bool) int {
	start := slot
	if slot == 0 || !proxyNames[names[slot-1]] {
		for start < len(names) && !proxyNames[names[start]] {
			start++
		}
	}
	if start == len(names) {
		for index := slot - 1; index >= 0; index-- {
			if proxyNames[names[index]] {
				return index + 1
			}
		}
		return slot
	}
	for start < len(names) && proxyNames[names[start]] {
		start++
	}
	return start
}

func proxyFingerprint(proxy map[string]any) string {
	content := copyMap(proxy)
	delete(content, "name")
	sum := md5.Sum([]byte(canonicalJSON(content)))
	return hex.EncodeToString(sum[:])
}

func canonicalJSON(value any) string {
	data, err := json.Marshal(value)
	if err != nil {
		return fmt.Sprint(value)
	}
	return string(data)
}

func jsonObjectKeys(data []byte) []string {
	decoder := json.NewDecoder(bytes.NewReader(data))
	if token, err := decoder.Token(); err != nil || token != json.Delim('{') {
		return nil
	}
	var keys []string
	for decoder.More() {
		token, err := decoder.Token()
		if err != nil {
			return keys
		}
		key, ok := token.(string)
		if !ok {
			return keys
		}
		keys = append(keys, key)
		var skip json.RawMessage
		if err := decoder.Decode(&skip); err != nil {
			return keys
		}
	}
	return keys
}

func orderedYamlNode(value any, order []string) *yamlv3.Node {
	switch typed := value.(type) {
	case map[string]any:
		node := &yamlv3.Node{Kind: yamlv3.MappingNode}
		if order == nil {
			order = yamlLeadingKeys
		}
		for _, key := range orderedKeys(typed, order) {
			keyNode := &yamlv3.Node{}
			_ = keyNode.Encode(key)
			node.Content = append(node.Content, keyNode, orderedYamlNode(typed[key], nil))
		}
		return node
	case []any:
		node := &yamlv3.Node{Kind: yamlv3.SequenceNode}
		for _, item := range typed {
			node.Content = append(node.Content, orderedYamlNode(item, nil))
		}
		return node
	}
	node := &yamlv3.Node{}
	if err := node.Encode(value); err != nil {
		_ = node.Encode(nil)
	}
	return node
}

func orderedKeys(value map[string]any, leading []string) []string {
	keys := make([]string, 0, len(value))
	taken := map[string]bool{}
	for _, key := range leading {
		if _, ok := value[key]; ok && !taken[key] {
			taken[key] = true
			keys = append(keys, key)
		}
	}
	for _, key := range sortedKeys(value) {
		if !taken[key] {
			keys = append(keys, key)
		}
	}
	return keys
}

func sortedKeys(value map[string]any) []string {
	keys := make([]string, 0, len(value))
	for key := range value {
		keys = append(keys, key)
	}
	sort.Strings(keys)
	return keys
}

func copyMap(value map[string]any) map[string]any {
	result := make(map[string]any, len(value))
	maps.Copy(result, value)
	return result
}

func mapValue(value any) map[string]any {
	result, _ := value.(map[string]any)
	return result
}

func listValue(value any) []any {
	result, _ := value.([]any)
	return result
}

func mapItems(value any) []map[string]any {
	var result []map[string]any
	for _, item := range listValue(value) {
		if mapping, ok := item.(map[string]any); ok {
			result = append(result, mapping)
		}
	}
	return result
}

func stringValue(value any) string {
	text, _ := value.(string)
	return text
}
