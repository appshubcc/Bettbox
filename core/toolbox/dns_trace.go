package toolbox

import (
	"context"
	"encoding/json"
	"net/netip"
	"strings"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/trie"
	"github.com/metacubex/mihomo/config"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/dns"
	D "github.com/miekg/dns"
)

const (
	dnsStagePolicy   = "policy"
	dnsStageMain     = "main"
	dnsStageFallback = "fallback"
)

type DnsTracePolicy struct {
	Match   string   `json:"match"`
	Servers []string `json:"servers"`
}

type DnsTraceResult struct {
	Enable         bool              `json:"enable"`
	EnhancedMode   string            `json:"enhanced-mode"`
	UseHosts       bool              `json:"use-hosts"`
	UseSystemHosts bool              `json:"use-system-hosts"`
	FakeIPRange    string            `json:"fake-ip-range"`
	FilterMode     string            `json:"filter-mode"`
	Filter         []string          `json:"filter"`
	Policies       []DnsTracePolicy  `json:"policies"`
	NameServers    []string          `json:"nameservers"`
	Fallback       []string          `json:"fallback"`
	FallbackGeoIP  string            `json:"fallback-geoip"`
	FallbackIPCIDR []string          `json:"fallback-ipcidr"`
	FallbackDomain []string          `json:"fallback-domain"`
	Domain         string            `json:"domain"`
	Hosts          []string          `json:"hosts"`
	HostsMapped    string            `json:"hosts-mapped"`
	DialHosts      []string          `json:"dial-hosts"`
	Route          string            `json:"route"`
	FakeIP         string            `json:"fake-ip"`
	Remote         bool              `json:"remote"`
	Stage          string            `json:"stage"`
	PolicyMatch    string            `json:"policy-match"`
	PolicyServers  []string          `json:"policy-servers"`
	IPs            []string          `json:"ips"`
	Elapsed        float64           `json:"elapsed"`
	ResolveError   string            `json:"resolve-error"`
	Mode           string            `json:"mode"`
	RuleIndex      int               `json:"rule-index"`
	Rule           string            `json:"rule"`
	FallbackDirect bool              `json:"fallback-direct"`
	Chains         []RouteTraceChain `json:"chains"`
	Error          string            `json:"error"`
}

func expandPolicyKeys(raw *config.RawDNS) []DnsTracePolicy {
	policies := []DnsTracePolicy{}
	if raw.NameServerPolicy == nil {
		return policies
	}
	for pair := raw.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
		servers, _ := utils.ToStringSlice(pair.Value)
		key := pair.Key
		lower := strings.ToLower(key)
		prefix := ""
		switch {
		case strings.HasPrefix(lower, "geosite:"):
			prefix, key = "geosite:", key[8:]
		case strings.HasPrefix(lower, "rule-set:"):
			prefix, key = "rule-set:", key[9:]
		}
		for _, sub := range strings.Split(key, ",") {
			policies = append(policies, DnsTracePolicy{Match: prefix + sub, Servers: servers})
		}
	}
	return policies
}

func matchDnsPolicy(policies []dns.Policy, domain string) int {
	for i := 0; i < len(policies); {
		if policies[i].Matcher != nil {
			if policies[i].Matcher.MatchDomain(domain) {
				return i
			}
			i++
			continue
		}
		tree := trie.New[int]()
		j := i
		for ; j < len(policies) && policies[j].Matcher == nil; j++ {
			_ = tree.Insert(policies[j].Domain, j)
		}
		tree.Optimize()
		if node := tree.Search(domain); node != nil {
			return node.Data()
		}
		i = j
	}
	return -1
}

func dnsTraceOverview(result *DnsTraceResult, raw *config.RawDNS) {
	result.EnhancedMode = raw.EnhancedMode.String()
	result.UseHosts = raw.UseHosts
	result.UseSystemHosts = raw.UseSystemHosts
	result.FakeIPRange = raw.FakeIPRange
	result.FilterMode = raw.FakeIPFilterMode.String()
	result.Filter = append(result.Filter, raw.FakeIPFilter...)
	result.Policies = expandPolicyKeys(raw)
	result.NameServers = append(result.NameServers, raw.NameServer...)
	result.Fallback = append(result.Fallback, raw.Fallback...)
	if len(raw.Fallback) == 0 {
		return
	}
	if raw.FallbackFilter.GeoIP {
		result.FallbackGeoIP = raw.FallbackFilter.GeoIPCode
	}
	result.FallbackIPCIDR = append(result.FallbackIPCIDR, raw.FallbackFilter.IPCIDR...)
	result.FallbackDomain = append(result.FallbackDomain, raw.FallbackFilter.Domain...)
	result.FallbackDomain = append(result.FallbackDomain, raw.FallbackFilter.GeoSite...)
}

func dnsTraceResolve(ctx context.Context, result *DnsTraceResult, cfg *config.DNS, domain string) {
	if index := matchDnsPolicy(cfg.NameServerPolicy, domain); index >= 0 {
		result.Stage = dnsStagePolicy
		if index < len(result.Policies) {
			result.PolicyMatch = result.Policies[index].Match
			result.PolicyServers = result.Policies[index].Servers
		}
	}
	if resolver.DefaultResolver == nil {
		return
	}
	msg := &D.Msg{}
	msg.SetQuestion(D.Fqdn(domain), D.TypeA)
	msg.RecursionDesired = true
	queryCtx, cancel := context.WithTimeout(ctx, 8*time.Second)
	defer cancel()
	start := time.Now()
	reply, err := resolver.DefaultResolver.ExchangeContext(queryCtx, msg)
	result.Elapsed = float64(time.Since(start).Microseconds()) / 1000
	if err != nil {
		result.ResolveError = err.Error()
	} else {
		for _, rr := range reply.Answer {
			if record, ok := rr.(*D.A); ok {
				result.IPs = append(result.IPs, record.A.String())
			}
		}
	}
	if result.Stage != "" {
		return
	}
	result.Stage = dnsStageMain
	if len(cfg.Fallback) == 0 {
		return
	}
	for _, filter := range cfg.FallbackDomainFilter {
		if filter.MatchDomain(domain) {
			result.Stage = dnsStageFallback
			return
		}
	}
	for _, value := range result.IPs {
		ip, err := netip.ParseAddr(value)
		if err != nil {
			continue
		}
		for _, filter := range cfg.FallbackIPFilter {
			if filter.MatchIp(ip) {
				result.Stage = dnsStageFallback
				return
			}
		}
	}
}

func runDnsTrace(ctx context.Context, domain string, cfg *config.Config, raw *config.RawConfig) DnsTraceResult {
	result := DnsTraceResult{
		Enable:    cfg.DNS != nil && cfg.DNS.Enable,
		RuleIndex: -1,
		Policies:  []DnsTracePolicy{},
		Chains:    []RouteTraceChain{},
	}
	if raw != nil && result.Enable {
		dnsTraceOverview(&result, &raw.DNS)
	}
	domain = strings.TrimSpace(domain)
	if domain == "" {
		return result
	}
	host, _, ok := parseRouteTarget(domain)
	if !ok || host == "" {
		result.Error = dnsQueryErrorInvalid
		return result
	}
	result.Domain = host

	trace := runRouteTrace(ctx, RouteTraceParams{Target: host, Network: "tcp", Port: 443})
	result.Mode = trace.Mode
	result.FallbackDirect = trace.FallbackDirect
	result.Chains = trace.Chains
	if matched := trace.Matched; matched != nil {
		result.RuleIndex = matched.Index
		parts := []string{matched.Type}
		if matched.Payload != "" {
			parts = append(parts, matched.Payload)
		}
		result.Rule = strings.Join(append(parts, matched.Adapter), ",")
	}
	if !result.Enable {
		return result
	}

	target := dnsHostsTarget(cfg.DNS, host)
	if target != host {
		result.HostsMapped = target
	}
	result.Route, result.Hosts = dnsQueryRoute(cfg.DNS, target)
	switch result.Route {
	case dnsRouteHosts:
		return result
	case dnsRouteFakeIP:
		if pool := cfg.DNS.FakeIPPool; pool != nil {
			result.FakeIP = pool.Lookup(target).String()
		}
		direct := false
		if n := len(trace.Chains); n > 0 {
			kind := trace.Chains[n-1].Type
			direct = kind == C.Direct.String()
			if kind == C.Reject.String() || kind == C.RejectDrop.String() {
				result.Remote = true
				return result
			}
		}
		if len(trace.HostsIPs) > 0 {
			result.DialHosts = trace.HostsIPs
			return result
		}
		if trace.ResolvedBy < 0 && !direct {
			result.Remote = true
			return result
		}
	}
	dnsTraceResolve(ctx, &result, cfg.DNS, target)
	return result
}

func HandleDnsTrace(domain string) string {
	running, current, raw := coreState()
	var result DnsTraceResult
	if !running || current == nil {
		result = DnsTraceResult{Error: dnsQueryErrorStopped, RuleIndex: -1, Policies: []DnsTracePolicy{}, Chains: []RouteTraceChain{}}
	} else {
		ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
		result = runDnsTrace(ctx, domain, current, raw)
		cancel()
	}
	data, _ := json.Marshal(result)
	return string(data)
}
