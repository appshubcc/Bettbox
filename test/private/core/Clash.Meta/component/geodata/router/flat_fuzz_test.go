package router

import (
	"encoding/binary"
	"os"
	"path/filepath"
	"regexp"
	"runtime/debug"
	"strings"
	"testing"
	"time"
	"unsafe"
)

func fuzzAligned(data []byte) []byte {
	backing := make([]uint64, (len(data)+7)/8+1)
	buf := unsafe.Slice((*byte)(unsafe.Pointer(&backing[0])), len(backing)*8)[:len(data)]
	copy(buf, data)
	return buf
}

func fuzzGuard(t *testing.T, d time.Duration, fn func()) {
	t.Helper()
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
		fn()
	}()
	select {
	case <-done:
		if panicked != nil {
			t.Fatalf("panic: %v\n%s", panicked, stack)
		}
	case <-time.After(d):
		t.Fatalf("timeout after %v", d)
	}
}

func domainsFromSpec(spec string) []*Domain {
	var domains []*Domain
	for _, item := range strings.Split(spec, "\n") {
		if item == "" {
			continue
		}
		var typ Domain_Type
		switch item[0] {
		case 'p':
			typ = Domain_Plain
		case 'r':
			typ = Domain_Regex
		case 'f':
			typ = Domain_Full
		default:
			typ = Domain_Domain
		}
		domains = append(domains, &Domain{Type: typ, Value: item[1:]})
	}
	return domains
}

var flatSpecSeeds = []string{
	"dexample.com\ndgoogle.cn\nffull.test.org\npkeyword\nr^ad[0-9]+\\.net$",
	"pkeyword",
	"dcom\ndnet\nfa.b.c\nr.*",
	"dxn--fiqs8s\nf测试.cn\nd*.wild\nd+.plus",
	"",
}

var flatQueryList = []string{
	"example.com", "a.example.com", "A.B.Example.COM", "notexample.com", "google.cn", "www.google.cn",
	"full.test.org", "x.full.test.org", "has-keyword.io", "ad12.net", "adx.net", "", "com", "测试.example.com",
	"测试.cn", "a.wild", "x.plus", ".", "..", "a..com", "KEYWORD", "Ad1.NET",
}

func writeFlatBytes(t *testing.T, spec string) ([]byte, []*Domain, DomainMatcher, bool) {
	domains := domainsFromSpec(spec)
	origin, err := NewSuccinctMatcherGroup(domains)
	if err != nil {
		return nil, nil, nil, false
	}
	path := filepath.Join(t.TempDir(), "m.bin")
	if err := WriteFlatMatcher(path, "cn", origin, domains); err != nil {
		t.Fatalf("write: %v", err)
	}
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	return data, domains, origin, true
}

func exerciseFlat(t *testing.T, m *flatDomainMatcher, extra []string) {
	fuzzGuard(t, 5*time.Second, func() {
		for _, q := range append(flatQueryList, extra...) {
			_ = m.ApplyDomain(q)
		}
		_ = m.Count()
	})
	if m.broken.Load() {
		logRecovered("router-recovered")
	}
}

func FuzzFlatMatcherParse(f *testing.F) {
	for _, spec := range flatSpecSeeds {
		t := &testing.T{}
		_ = t
		domains := domainsFromSpec(spec)
		origin, err := NewSuccinctMatcherGroup(domains)
		if err != nil {
			continue
		}
		dir, _ := os.MkdirTemp("", "flatseed")
		path := filepath.Join(dir, "m.bin")
		if WriteFlatMatcher(path, "cn", origin, domains) == nil {
			if data, err := os.ReadFile(path); err == nil {
				f.Add(data, "example.com")
			}
		}
		_ = os.RemoveAll(dir)
	}
	f.Fuzz(func(t *testing.T, data []byte, queries string) {
		m, err := parseFlatMatcher(fuzzAligned(data), "cn")
		if err != nil {
			return
		}
		exerciseFlat(t, m, strings.Split(queries, ","))
	})
}

func FuzzFlatMatcherMutate(f *testing.F) {
	for _, spec := range flatSpecSeeds {
		f.Add(spec, []byte{0, 0, 0}, "example.com")
		f.Add(spec, []byte{64, 0, 0xff, 72, 0, 1, 80, 0, 0x80, 30, 0, 2}, "a.example.com")
	}
	f.Fuzz(func(t *testing.T, spec string, mutations []byte, queries string) {
		data, _, _, ok := writeFlatBytes(t, spec)
		if !ok {
			return
		}
		buf := fuzzAligned(data)
		for len(mutations) >= 3 {
			off := int(binary.LittleEndian.Uint16(mutations)) % len(buf)
			buf[off] = mutations[2]
			mutations = mutations[3:]
		}
		m, err := parseFlatMatcher(buf, "cn")
		if err != nil {
			return
		}
		exerciseFlat(t, m, strings.Split(queries, ","))
	})
}

func naiveMatch(domains []*Domain, q string) (bool, bool) {
	lq := strings.ToLower(q)
	for _, d := range domains {
		switch d.Type {
		case Domain_Plain:
			if strings.Contains(lq, strings.ToLower(d.Value)) {
				return true, true
			}
		case Domain_Regex:
			re, err := regexp.Compile(d.Value)
			if err != nil {
				return false, false
			}
			if re.MatchString(lq) {
				return true, true
			}
		case Domain_Full:
			if lq == strings.ToLower(d.Value) {
				return true, true
			}
		case Domain_Domain:
			v := strings.ToLower(d.Value)
			if lq == v || strings.HasSuffix(lq, "."+v) {
				return true, true
			}
		}
	}
	return false, true
}

func FuzzFlatMatcherDiff(f *testing.F) {
	for _, spec := range flatSpecSeeds {
		f.Add(spec, strings.Join(flatQueryList, ","))
	}
	f.Fuzz(func(t *testing.T, spec string, queries string) {
		data, domains, origin, ok := writeFlatBytes(t, spec)
		if !ok {
			return
		}
		flat, err := parseFlatMatcher(fuzzAligned(data), "cn")
		if err != nil {
			t.Fatalf("roundtrip open failed: %v", err)
		}
		if flat.Count() != origin.Count() {
			t.Fatalf("count %d != %d", flat.Count(), origin.Count())
		}
		for _, q := range append(strings.Split(queries, ","), flatQueryList...) {
			got, want := flat.ApplyDomain(q), origin.ApplyDomain(q)
			if got != want {
				t.Fatalf("ApplyDomain(%q): flat %v origin %v", q, got, want)
			}
			if naive, valid := naiveMatch(domains, q); valid && naive != want && os.Getenv("FUZZ_DIFF_LOG") != "" {
				logNaive(spec, q, want, naive)
			}
		}
	})
}

func logRecovered(class string) {
	path := os.Getenv("FUZZ_DIFF_LOG")
	if path == "" {
		return
	}
	if info, err := os.Stat(path); err == nil && info.Size() > 50<<20 {
		return
	}
	file, err := os.OpenFile(path, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
	if err != nil {
		return
	}
	defer file.Close()
	_, _ = file.WriteString(class + "\n")
}

func logNaive(spec, q string, origin, naive bool) {
	if info, err := os.Stat(os.Getenv("FUZZ_DIFF_LOG")); err == nil && info.Size() > 50<<20 {
		return
	}
	file, err := os.OpenFile(os.Getenv("FUZZ_DIFF_LOG"), os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
	if err != nil {
		return
	}
	defer file.Close()
	_, _ = file.WriteString(strings.ReplaceAll(spec, "\n", "|") + "\t" + q + "\t" + map[bool]string{true: "origin-match", false: "origin-miss"}[origin] + "\t" + map[bool]string{true: "naive-match", false: "naive-miss"}[naive] + "\n")
}
