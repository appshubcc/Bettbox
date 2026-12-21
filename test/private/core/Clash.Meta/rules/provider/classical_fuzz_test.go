package provider_test

import (
	"encoding/binary"
	"fmt"
	"net/netip"
	"os"
	"strings"
	"testing"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/rules"
	"github.com/metacubex/mihomo/rules/common"
	"github.com/metacubex/mihomo/rules/provider"
)

type cfb struct{ data []byte }

func (f *cfb) byte() byte {
	if len(f.data) == 0 {
		return 0
	}
	b := f.data[0]
	f.data = f.data[1:]
	return b
}

func (f *cfb) intn(n int) int {
	if n <= 0 {
		return 0
	}
	if len(f.data) < 2 {
		return int(f.byte()) % n
	}
	v := binary.LittleEndian.Uint16(f.data)
	f.data = f.data[2:]
	return int(v) % n
}

func (f *cfb) pick(options []string) string { return options[f.intn(len(options))] }

func (f *cfb) str(max int) string {
	n := f.intn(max + 1)
	if n > len(f.data) {
		n = len(f.data)
	}
	s := string(f.data[:n])
	f.data = f.data[n:]
	return s
}

var classicalHosts = []string{"", "a.com", "A.Com", "b.a.com", "x.b.a.com", "a.com.", ".a.com", "com", "localhost", "测试.cn", "xn--0zwm56d.cn", "1.2.3.4", "::1", "a..com", "ab.com", "b.com"}

var classicalIPs = []string{"", "1.2.3.4", "1.2.3.255", "10.0.0.1", "::1", "2001:db8::1", "::ffff:1.2.3.4", "::ffff:10.0.0.1", "fe80::1%eth0", "0.0.0.0", "::", "255.255.255.255", "192.168.1.1", "64:ff9b::102:304"}

var classicalCIDRs = []string{"1.2.3.0/24", "1.2.3.4/32", "10.0.0.0/8", "0.0.0.0/0", "::/0", "2001:db8::/32", "::ffff:1.2.3.0/120", "::ffff:0:0/96", "1.2.3.4/24", "192.168.0.0/16", "::1/128", "fe80::/10", "64:ff9b::/96"}

func classicalLine(f *cfb) string {
	switch f.intn(14) {
	case 0:
		return "DOMAIN," + f.pick(classicalHosts)
	case 1:
		return "DOMAIN-SUFFIX," + f.pick(classicalHosts)
	case 2:
		return "DOMAIN-KEYWORD," + f.pick([]string{"a", "com", "b.a", "A"})
	case 3:
		return "IP-CIDR," + f.pick(classicalCIDRs)
	case 4:
		return "IP-CIDR," + f.pick(classicalCIDRs) + ",no-resolve"
	case 5:
		return "IP-CIDR6," + f.pick(classicalCIDRs)
	case 6:
		return "SRC-IP-CIDR," + f.pick(classicalCIDRs)
	case 7:
		return "SRC-IP-CIDR," + f.pick(classicalCIDRs) + ",no-resolve"
	case 8:
		return "DST-PORT," + f.pick([]string{"443", "80", "1-1024", "53/80"})
	case 9:
		return "NETWORK," + f.pick([]string{"tcp", "udp"})
	case 10:
		return "DOMAIN-WILDCARD," + f.pick([]string{"*.a.com", "a.*", "*"})
	case 11:
		return f.pick([]string{"DOMAIN", "DOMAIN-SUFFIX", "IP-CIDR", "IP-CIDR6", "SRC-IP-CIDR", "DOMAIN-KEYWORD"}) + "," + f.str(16) + f.pick([]string{"", ",no-resolve", ",src", ",x"})
	case 12:
		return "IP-SUFFIX," + f.pick([]string{"0.0.0.4/8", "::1/16"})
	default:
		return "AND,((DOMAIN-SUFFIX," + f.pick(classicalHosts) + "),(NETWORK,tcp))"
	}
}

type matchTrace struct {
	matched  bool
	resolved bool
	dst      netip.Addr
}

func runMatch(match func(*C.Metadata, C.RuleMatchHelper) bool, base C.Metadata, resolveTo netip.Addr) matchTrace {
	m := base
	trace := matchTrace{}
	helper := C.RuleMatchHelper{ResolveIP: func() {
		trace.resolved = true
		if !m.DstIP.IsValid() {
			m.DstIP = resolveTo
		}
	}}
	trace.matched = match(&m, helper)
	trace.dst = m.DstIP
	return trace
}

func FuzzClassicalDiff(f *testing.F) {
	f.Add([]byte{1, 0, 2, 0, 3, 0, 4, 0, 5, 0, 6, 0, 7, 0, 8, 0, 9, 0, 10, 0})
	f.Add([]byte{6, 0, 3, 0, 0, 0, 1, 0, 2, 0, 3, 0, 4, 0, 5, 0, 6, 0, 7, 0, 8, 0, 9, 0})
	f.Fuzz(func(t *testing.T, data []byte) {
		fb := &cfb{data: data}
		var lines []string
		for n := fb.intn(12) + 1; n > 0; n-- {
			lines = append(lines, classicalLine(fb))
		}
		strategy := provider.NewClassicalStrategy(rules.ParseRule)
		strategy.Reset()
		var refRules []C.Rule
		for _, line := range lines {
			strategy.Insert(line)
			tp, payload, target, params := common.ParseRulePayload(line, false)
			switch tp {
			case "MATCH", "RULE-SET", "SUB-RULE":
				continue
			}
			if r, err := rules.ParseRule(tp, payload, target, params, nil); err == nil {
				refRules = append(refRules, r)
			}
		}
		strategy.FinishInsert()
		if strategy.Count() != len(refRules) {
			t.Fatalf("count %d != %d", strategy.Count(), len(refRules))
		}
		ref := func(m *C.Metadata, h C.RuleMatchHelper) bool {
			for _, r := range refRules {
				if ok, _ := r.Match(m, h); ok {
					return true
				}
			}
			return false
		}
		for q := fb.intn(6) + 1; q > 0; q-- {
			base := C.Metadata{
				Host:    fb.pick(classicalHosts),
				DstPort: []uint16{80, 443, 53, 8080}[fb.intn(4)],
				NetWork: C.NetWork(fb.intn(2)),
			}
			if ip, err := netip.ParseAddr(fb.pick(classicalIPs)); err == nil {
				base.DstIP = ip
			}
			if ip, err := netip.ParseAddr(fb.pick(classicalIPs)); err == nil {
				base.SrcIP = ip
			}
			resolveTo, _ := netip.ParseAddr(fb.pick(classicalIPs))
			got := runMatch(strategy.Match, base, resolveTo)
			want := runMatch(ref, base, resolveTo)
			if got != want {
				msg := fmt.Sprintf("rules %q metadata host=%q dst=%v src=%v port=%d net=%v resolveTo=%v: indexed %+v upstream %+v", lines, base.Host, base.DstIP, base.SrcIP, base.DstPort, base.NetWork, resolveTo, got, want)
				if path := os.Getenv("FUZZ_DIFF_LOG"); path != "" {
					if file, err := os.OpenFile(path, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644); err == nil {
						_, _ = file.WriteString(strings.ReplaceAll(msg, "\n", " ") + "\n")
						_ = file.Close()
					}
					continue
				}
				t.Fatal(msg)
			}
		}
	})
}
