package profile

import (
	"fmt"
	"maps"
	"net/netip"
	"regexp"
	"slices"
	"sort"
	"strings"

	"github.com/metacubex/mihomo/common/orderedmap"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"golang.org/x/net/publicsuffix"
)

var publicDnsList = []string{
	"223.5.5.5", "223.6.6.6", "2400:3200::1", "2400:3200:baba::1", "alidns",
	"119.29.29.29", "119.28.28.28", "182.254.116.116", "182.254.118.118", "1.12.12.12", "120.53.53.53",
	"2402:4e00::", "2402:4e00:1::", "doh.pub", "dot.pub", "dns.pub", "dnspod",
	"114.114.114.114", "114.114.115.115", "114.114.114.119", "114.114.115.119", "114.114.114.110", "114.114.115.110",
	"180.76.76.76", "2400:da00::6666", "dns.baidu",
	"1.2.4.8", "210.2.4.8", "2001:dc7:1000::1", "cnnic",
	"101.226.4.6", "218.30.118.6", "123.125.81.6", "140.207.198.6", "2400:8800:1::6", "2400:8800:2::6",
	"doh.360", "dot.360", "dns.360",
	"180.184.1.1", "180.184.2.2",
	"117.50.11.11", "117.50.22.22", "52.80.66.66", "117.50.10.10", "52.80.52.52", "117.50.60.30", "52.80.60.30",
	"2400:7fc0:849e:200::4", "2404:c2c0:85d8:901::4", "2400:7fc0:849e:200::8", "2404:c2c0:85d8:901::8", "onedns.net",
	"101.6.6.6", "2001:da8::666", "2402:f000:1:416:101:6:6:6", "tuna.tsinghua",
	"101.101.101.101", "101.102.103.104", "2001:de4::101", "2001:de4::102", "twnic",
	"240c::6666", "240c::6644",
	"202.141.162.123", "202.141.178.13",
	"1.1.1.1", "1.0.0.1", "1.1.1.2", "1.0.0.2", "1.1.1.3", "1.0.0.3",
	"2606:4700:4700::1111", "2606:4700:4700::1001", "2606:4700:4700::1112", "2606:4700:4700::1002",
	"2606:4700:4700::1113", "2606:4700:4700::1003", "dns.cloudflare", "cloudflare-dns", "one.one.one.one",
	"8.8.8.8", "8.8.4.4", "2001:4860:4860::8888", "2001:4860:4860::8844", "2001:4860:4860::6464", "2001:4860:4860::64", "dns.google",
	"9.9.9.9", "9.9.9.10", "9.9.9.11", "149.112.112.112", "149.112.112.9", "149.112.112.10", "149.112.112.11",
	"2620:fe::fe", "2620:fe::9", "2620:fe::fe:9", "2620:fe::10", "2620:fe::fe:10", "2620:fe::11", "2620:fe::fe:11", "quad9",
	"208.67.222.222", "208.67.220.220", "208.67.222.123", "208.67.220.123",
	"2620:119:35::35", "2620:119:53::53", "2620:119:35::123", "2620:119:53::123",
	"2620:119:fc::2", "2620:119:fc::3", "2620:119:fc::4", "opendns",
	"94.140.14.14", "94.140.15.15", "94.140.14.15", "94.140.15.16", "94.140.14.140", "94.140.14.141",
	"2a10:50c0::ad1:ff", "2a10:50c0::ad2:ff", "2a10:50c0::bad1:ff", "2a10:50c0::bad2:ff", "2a10:50c0::1:ff", "2a10:50c0::2:ff", "adguard",
	"76.76.2.0", "76.76.10.0", "76.76.2.11", "2606:1a40::", "2606:1a40:1::", "2606:1a40::11", "controld",
	"76.76.19.19", "76.223.122.150",
	"185.228.168.9", "185.228.169.9", "185.228.168.10", "185.228.169.11", "185.228.168.168", "185.228.169.168",
	"2a0d:2a00:1::2", "2a0d:2a00:2::2", "2a0d:2a00:1::", "2a0d:2a00:2::", "2a0d:2a00:1::1", "2a0d:2a00:2::1", "cleanbrowsing",
	"77.88.8.8", "77.88.8.1", "77.88.8.88", "77.88.8.2", "77.88.8.7", "77.88.8.3",
	"2a02:6b8::feed:0ff", "2a02:6b8:0:1::feed:0ff", "2a02:6b8::feed:bad", "2a02:6b8:0:1::feed:bad",
	"2a02:6b8::feed:a11", "2a02:6b8:0:1::feed:a11", "yandex",
	"156.154.70.1", "156.154.71.1", "156.154.70.2", "156.154.71.2", "2610:a1:1018::1", "2610:a1:1019::1",
	"194.242.2.2", "194.242.2.3", "194.242.2.4", "194.242.2.5", "194.242.2.6", "194.242.2.9",
	"2a07:e340::2", "2a07:e340::3", "2a07:e340::4", "2a07:e340::5", "2a07:e340::6", "2a07:e340::9", "mullvad",
	"74.82.42.42", "2001:470:20::2",
	"185.222.222.222", "45.11.45.11", "2a09::", "2a11::", "dns.sb",
	"nextdns",
	"dns.apple",
}

var publicDnsIps, publicDnsKeywords = func() (map[string]bool, []string) {
	ips := map[string]bool{}
	var keywords []string
	for _, item := range publicDnsList {
		if isIpAddress(item) {
			ips[canonicalIp(item)] = true
		} else {
			keywords = append(keywords, item)
		}
	}
	return ips, keywords
}()

var (
	listenPattern    = regexp.MustCompile(`^(?:\[([^\]]*)\]|([^:]*)):(\d+)$`)
	dnsServerPattern = regexp.MustCompile(`^(?:(?:udp|tcp)://)?(?:[^/?#@]*@)?(?:\[([^\]]*)\]|([^:/?#]+))(?::(\d+))?(?:[/?]|$)`)
	dnsSchemePattern = regexp.MustCompile(`^[a-z][a-z0-9+.-]*://`)
	ipv4Pattern      = regexp.MustCompile(`^\d{1,3}(\.\d{1,3}){3}$`)
)

type nodeDnsResult struct {
	Policy       *orderedmap.OrderedMap[string, any]
	PrivateDns   []string
	FakeIPFilter []string
	Hosts        map[string]any
}

type nodeDnsExport struct {
	Policy       *orderedmap.OrderedMap[string, any] `json:"proxy-server-nameserver-policy"`
	FakeIPFilter []string                            `json:"fake-ip-filter"`
	Hosts        map[string]any                      `json:"hosts"`
}

func (r nodeDnsResult) export() *nodeDnsExport {
	filter := r.FakeIPFilter
	if filter == nil {
		filter = []string{}
	}
	return &nodeDnsExport{Policy: r.Policy, FakeIPFilter: filter, Hosts: r.Hosts}
}

func isIpAddress(server string) bool {
	return ipv4Pattern.MatchString(server) || strings.Contains(server, ":")
}

func canonicalIp(value string) string {
	if addr, err := netip.ParseAddr(value); err == nil {
		return addr.String()
	}
	return value
}

func dnsHost(dns string) string {
	host := dnsSchemePattern.ReplaceAllString(dns, "")
	if index := strings.IndexAny(host, "/?#"); index >= 0 {
		host = host[:index]
	}
	host = host[strings.LastIndexByte(host, '@')+1:]
	if strings.HasPrefix(host, "[") {
		if end := strings.IndexByte(host, ']'); end > 0 {
			return host[1:end]
		}
	}
	if strings.Count(host, ":") <= 1 {
		host, _, _ = strings.Cut(host, ":")
	}
	return host
}

func isPublicDns(dns string) bool {
	value := strings.ToLower(strings.TrimSpace(dns))
	if value == "system" || strings.HasPrefix(value, "system://") ||
		strings.HasPrefix(value, "dhcp://") || strings.HasPrefix(value, "rcode://") {
		return true
	}
	host := dnsHost(value)
	if publicDnsIps[canonicalIp(host)] {
		return true
	}
	for _, keyword := range publicDnsKeywords {
		if strings.Contains(host, keyword) {
			return true
		}
	}
	return false
}

func stripDnsSuffix(dns string) string {
	prefix, suffix, found := strings.Cut(dns, "#")
	if !found {
		return dns
	}
	prefix = strings.TrimSpace(prefix)
	suffix = strings.ToLower(strings.TrimSpace(suffix))
	if strings.Contains(suffix, "direct") || strings.Contains(suffix, "直连") {
		return prefix + "#DIRECT"
	}
	return prefix
}

func isLoopbackHost(host string) bool {
	return host == "127.0.0.1" || host == "::1" || host == "localhost"
}

func listenMatcher(listen string) func(string) bool {
	match := listenPattern.FindStringSubmatch(strings.ToLower(strings.TrimSpace(listen)))
	if match == nil {
		return func(string) bool { return false }
	}
	listenHost := canonicalIp(match[1] + match[2])
	listenPort := match[3]
	anyHost := listenHost == "" || listenHost == "0.0.0.0" || listenHost == "::" || isLoopbackHost(listenHost)
	return func(dns string) bool {
		value, _, _ := strings.Cut(strings.ToLower(strings.TrimSpace(dns)), "#")
		server := dnsServerPattern.FindStringSubmatch(strings.TrimSpace(value))
		if server == nil {
			return false
		}
		port := server[3]
		if port == "" {
			port = "53"
		}
		if port != listenPort {
			return false
		}
		host := canonicalIp(server[1] + server[2])
		return host == listenHost || (isLoopbackHost(host) && anyHost)
	}
}

func policyValues(value any) []string {
	switch typed := value.(type) {
	case nil:
		return nil
	case string:
		return []string{typed}
	case []string:
		return typed
	case []any:
		values := make([]string, 0, len(typed))
		for _, item := range typed {
			if item != nil {
				values = append(values, fmt.Sprint(item))
			}
		}
		return values
	default:
		return []string{fmt.Sprint(typed)}
	}
}

func hostValue(value any) string {
	for _, item := range policyValues(value) {
		if item != "" {
			return item
		}
	}
	return ""
}

func hostSpecificity(pattern string) int {
	switch {
	case strings.HasPrefix(pattern, "+."):
		return 2
	case strings.HasPrefix(pattern, "."):
		return 1
	case strings.Contains(pattern, "*"):
		return 0
	}
	return 3
}

func splitWildcard(pattern string) []string {
	return strings.Split(pattern, ".")
}

func matchWildcard(parts []string, domain []string) bool {
	if len(parts) != len(domain) {
		return false
	}
	for index, part := range parts {
		if part != "*" && part != domain[index] {
			return false
		}
	}
	return true
}

type domainPatterns struct {
	exact map[string]string
	plus  map[string]string
	dot   map[string]string
	wild  []struct {
		parts  []string
		target string
	}
}

func newDomainPatterns() *domainPatterns {
	return &domainPatterns{exact: map[string]string{}, plus: map[string]string{}, dot: map[string]string{}}
}

func (p *domainPatterns) add(pattern string, target string) {
	pattern = strings.ToLower(strings.TrimSpace(pattern))
	switch hostSpecificity(pattern) {
	case 3:
		if _, ok := p.exact[pattern]; !ok {
			p.exact[pattern] = target
		}
	case 2:
		if _, ok := p.plus[pattern[2:]]; !ok {
			p.plus[pattern[2:]] = target
		}
	case 1:
		if _, ok := p.dot[pattern[1:]]; !ok {
			p.dot[pattern[1:]] = target
		}
	default:
		p.wild = append(p.wild, struct {
			parts  []string
			target string
		}{splitWildcard(pattern), target})
	}
}

func (p *domainPatterns) find(domain string) (string, bool) {
	if target, ok := p.exact[domain]; ok {
		return target, true
	}
	if target, ok := p.plus[domain]; ok {
		return target, true
	}
	for rest := domain; ; {
		index := strings.IndexByte(rest, '.')
		if index < 0 {
			break
		}
		rest = rest[index+1:]
		if target, ok := p.plus[rest]; ok {
			return target, true
		}
		if target, ok := p.dot[rest]; ok {
			return target, true
		}
	}
	if len(p.wild) > 0 {
		parts := strings.Split(domain, ".")
		for _, item := range p.wild {
			if matchWildcard(item.parts, parts) {
				return item.target, true
			}
		}
	}
	return "", false
}

type nodeDomainSet struct {
	order    []string
	exact    map[string]bool
	suffixes map[string]bool
	proper   map[string]bool
	wild     map[string][][]string
}

func newNodeDomainSet(proxies []map[string]any, hosts map[string]any) *nodeDomainSet {
	set := &nodeDomainSet{exact: map[string]bool{}, suffixes: map[string]bool{}, proper: map[string]bool{}}
	mapping := newDomainPatterns()
	for key, value := range hosts {
		if target := hostValue(value); target != "" {
			mapping.add(key, strings.ToLower(target))
		}
	}
	for _, proxy := range proxies {
		servers := []any{proxy["server"]}
		for _, peer := range mapItems(proxy["peers"]) {
			servers = append(servers, peer["server"])
		}
		for _, value := range servers {
			server, ok := value.(string)
			if !ok {
				continue
			}
			domain := strings.ToLower(server)
			set.add(domain)
			set.add(hostsDomainTarget(mapping, domain))
		}
	}
	return set
}

func hostsDomainTarget(mapping *domainPatterns, domain string) string {
	target := ""
	for range 8 {
		value, ok := mapping.find(domain)
		if !ok {
			return target
		}
		if isIpAddress(value) {
			return ""
		}
		target, domain = value, value
	}
	return ""
}

func (s *nodeDomainSet) add(domain string) {
	if domain == "" || isIpAddress(domain) || s.exact[domain] {
		return
	}
	s.exact[domain] = true
	s.order = append(s.order, domain)
	s.suffixes[domain] = true
	for rest := domain; ; {
		index := strings.IndexByte(rest, '.')
		if index < 0 {
			break
		}
		rest = rest[index+1:]
		s.suffixes[rest] = true
		s.proper[rest] = true
	}
}

func (s *nodeDomainSet) matches(pattern string) bool {
	pattern = strings.ToLower(strings.TrimSpace(pattern))
	switch {
	case strings.HasPrefix(pattern, "+."):
		return s.suffixes[pattern[2:]]
	case strings.HasPrefix(pattern, "."):
		return s.proper[pattern[1:]]
	case !strings.Contains(pattern, "*"):
		return s.exact[pattern]
	}
	if s.wild == nil {
		s.wild = map[string][][]string{}
		for _, domain := range s.order {
			parts := strings.Split(domain, ".")
			for index := 0; index <= len(parts); index++ {
				key := fmt.Sprintf("%d:%s", len(parts), strings.Join(parts[index:], "."))
				s.wild[key] = append(s.wild[key], parts)
			}
		}
	}
	parts := splitWildcard(pattern)
	last := -1
	for index, part := range parts {
		if part == "*" {
			last = index
		}
	}
	key := fmt.Sprintf("%d:%s", len(parts), strings.Join(parts[last+1:], "."))
	for _, candidate := range s.wild[key] {
		if matchWildcard(parts, candidate) {
			return true
		}
	}
	return false
}

func cleanPolicyValue(value any, isListen func(string) bool) (any, bool) {
	if text, ok := value.(string); ok {
		stripped := stripDnsSuffix(text)
		return stripped, stripped != "" && !isListen(stripped)
	}
	var stripped []string
	for _, item := range policyValues(value) {
		if item = stripDnsSuffix(item); item != "" && !isListen(item) {
			stripped = append(stripped, item)
		}
	}
	return stripped, len(stripped) > 0
}

func policyValueKey(value any) string {
	values := slices.Clone(policyValues(value))
	sort.Strings(values)
	return strings.Join(values, "\n")
}

func domainSuffix(domain string) (string, bool) {
	suffix, err := publicsuffix.EffectiveTLDPlusOne(domain)
	if err != nil || suffix == domain {
		return "", false
	}
	return suffix, true
}

func privateDnsServers(servers []string, isListen func(string) bool) []string {
	var result []string
	seen := map[string]bool{}
	for _, server := range servers {
		server = stripDnsSuffix(server)
		if server == "" || seen[server] || isPublicDns(server) || isListen(server) {
			continue
		}
		seen[server] = true
		result = append(result, server)
	}
	return result
}

func deriveNodeDns(dns *config.RawDNS, hosts map[string]any, proxies []map[string]any) nodeDnsResult {
	result := nodeDnsResult{Policy: orderedmap.New[string, any](), Hosts: map[string]any{}}
	isListen := listenMatcher(dns.Listen)
	domains := newNodeDomainSet(proxies, hosts)

	result.PrivateDns = privateDnsServers(slices.Concat(dns.NameServer, dns.ProxyServerNameserver), isListen)

	merged := orderedmap.New[string, any]()
	explicit := map[string]bool{}
	for _, policy := range []*orderedmap.OrderedMap[string, any]{dns.NameServerPolicy, dns.ProxyServerNameserverPolicy} {
		if policy == nil {
			continue
		}
		for pair := policy.Oldest(); pair != nil; pair = pair.Next() {
			for pattern := range strings.SplitSeq(pair.Key, ",") {
				if pattern = strings.ToLower(strings.TrimSpace(pattern)); pattern != "" {
					merged.Set(pattern, pair.Value)
					explicit[pattern] = policy == dns.ProxyServerNameserverPolicy && !strings.Contains(pattern, ":")
				}
			}
		}
	}

	assigned := map[string]any{}
	covered := newDomainPatterns()
	for pair := merged.Oldest(); pair != nil; pair = pair.Next() {
		if pair.Value == nil || (!explicit[pair.Key] && !domains.matches(pair.Key)) {
			continue
		}
		value, ok := cleanPolicyValue(pair.Value, isListen)
		if !ok {
			continue
		}
		if hostSpecificity(pair.Key) == 3 {
			assigned[pair.Key] = value
			continue
		}
		covered.add(pair.Key, pair.Key)
		result.Policy.Set(pair.Key, value)
	}
	for _, domain := range domains.order {
		if _, ok := assigned[domain]; ok {
			continue
		}
		if _, ok := covered.find(domain); ok {
			continue
		}
		if len(result.PrivateDns) > 0 {
			assigned[domain] = result.PrivateDns
		}
	}

	type group struct {
		domains []string
		key     string
		mixed   bool
		total   int
	}
	groups := map[string]*group{}
	for _, domain := range domains.order {
		suffix, ok := domainSuffix(domain)
		if !ok {
			continue
		}
		item := groups[suffix]
		if item == nil {
			item = &group{}
			groups[suffix] = item
		}
		item.total++
		value, ok := assigned[domain]
		if !ok {
			item.mixed = true
			continue
		}
		key := policyValueKey(value)
		if len(item.domains) > 0 && key != item.key {
			item.mixed = true
		}
		item.key = key
		item.domains = append(item.domains, domain)
	}
	for suffix, item := range groups {
		if item.mixed || len(item.domains) < 2 || item.total != len(item.domains) {
			continue
		}
		if value, ok := assigned[suffix]; ok {
			if policyValueKey(value) != item.key {
				continue
			}
		} else if domains.exact[suffix] {
			continue
		}
		if _, taken := result.Policy.Get("+." + suffix); taken {
			continue
		}
		if _, taken := result.Policy.Get("." + suffix); taken {
			continue
		}
		assigned["+."+suffix] = assigned[item.domains[0]]
		delete(assigned, suffix)
		for _, domain := range item.domains {
			delete(assigned, domain)
		}
	}
	for _, key := range slices.Sorted(maps.Keys(assigned)) {
		result.Policy.Set(key, assigned[key])
	}

	for _, pattern := range dns.FakeIPFilter {
		if domains.matches(pattern) {
			result.FakeIPFilter = append(result.FakeIPFilter, pattern)
		}
	}
	keys := slices.Sorted(maps.Keys(hosts))
	patterns := newDomainPatterns()
	var pending []string
	for _, key := range keys {
		value := hostValue(hosts[key])
		if value == "" {
			continue
		}
		patterns.add(key, key)
		if domains.matches(key) {
			result.Hosts[key] = hosts[key]
			pending = append(pending, value)
		}
	}
	for len(pending) > 0 {
		target := strings.ToLower(pending[len(pending)-1])
		pending = pending[:len(pending)-1]
		if isIpAddress(target) {
			continue
		}
		key, ok := patterns.find(target)
		if _, kept := result.Hosts[key]; !ok || kept {
			continue
		}
		result.Hosts[key] = hosts[key]
		pending = append(pending, hostValue(hosts[key]))
	}
	return result
}

func applyNodeDns(raw *config.RawConfig, original *config.RawDNS) {
	result := deriveNodeDns(original, raw.Hosts, raw.Proxy)
	if len(raw.ProxyProvider) > 0 && len(result.PrivateDns) > 0 {
		raw.DNS.ProxyServerNameserver = result.PrivateDns
	}
	if result.Policy.Len() > 0 {
		policy := raw.DNS.ProxyServerNameserverPolicy
		if policy == nil {
			policy = orderedmap.New[string, any]()
			raw.DNS.ProxyServerNameserverPolicy = policy
		}
		for pair := result.Policy.Oldest(); pair != nil; pair = pair.Next() {
			if _, exists := policy.Get(pair.Key); !exists {
				policy.Set(pair.Key, pair.Value)
			}
		}
		if len(raw.DNS.ProxyServerNameserver) == 0 {
			raw.DNS.ProxyServerNameserver = slices.Clone(raw.DNS.NameServer)
		}
	}
	if len(result.FakeIPFilter) > 0 && raw.DNS.FakeIPFilterMode == C.FilterBlackList {
		raw.DNS.FakeIPFilter = append(slices.Clone(raw.DNS.FakeIPFilter), result.FakeIPFilter...)
	}
	if len(result.PrivateDns) > 0 || result.Policy.Len() > 0 || len(result.FakeIPFilter) > 0 {
		log.Infoln("[APP] node dns: private %v, policies %d, fake-ip filters %d",
			result.PrivateDns, result.Policy.Len(), len(result.FakeIPFilter))
	}
}
