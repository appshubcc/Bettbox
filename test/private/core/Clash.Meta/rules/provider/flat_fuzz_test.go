package provider

import (
	"encoding/binary"
	"io"
	"os"
	"path/filepath"
	"runtime/debug"
	"strings"
	"testing"
	"time"
	"unsafe"

	C "github.com/metacubex/mihomo/constant"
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

var flatRuleSeeds = []string{
	"example.com\n+.google.cn\n*.wild.org\n.suffix.net\na.b.c.d.e",
	"a.com",
	"+.com\n+.net\nx",
}

var flatRuleQueries = []string{"", "example.com", "a.example.com", "google.cn", "www.google.cn", "x.wild.org", "a.suffix.net", "suffix.net", "a.b.c.d.e", "com", "A.COM", ".", "x"}

func buildDomainStrategy(list string) *domainStrategy {
	ds := NewDomainStrategy()
	for _, line := range strings.Split(list, "\n") {
		if line != "" {
			ds.Insert(line)
		}
	}
	ds.FinishInsert()
	return ds
}

func flatStrategyBytes(t *testing.T, list string) []byte {
	ds := buildDomainStrategy(list)
	if ds.domainSet == nil {
		return nil
	}
	path := filepath.Join(t.TempDir(), "r.bin")
	if err := writeFlatDomainStrategy(path, "rs", ds); err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	return data
}

func exerciseStrategy(t *testing.T, s *flatDomainStrategy, extra []string) {
	fuzzGuard(t, 5*time.Second, func() {
		for _, q := range append(flatRuleQueries, extra...) {
			_ = s.Match(&C.Metadata{Host: q}, C.RuleMatchHelper{})
		}
		_ = s.WriteMrs(io.Discard)
	})
	if s.broken.Load() {
		if path := os.Getenv("FUZZ_DIFF_LOG"); path != "" {
			if file, err := os.OpenFile(path, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644); err == nil {
				_, _ = file.WriteString("provider-recovered\n")
				_ = file.Close()
			}
		}
	}
	fuzzGuard(t, 5*time.Second, func() {
		n := 0
		s.DumpMrs(func(key string) bool {
			n++
			return n < 100000
		})
	})
}

func FuzzFlatDomainStrategyParse(f *testing.F) {
	for _, list := range flatRuleSeeds {
		dir, _ := os.MkdirTemp("", "flatrule")
		path := filepath.Join(dir, "r.bin")
		if writeFlatDomainStrategy(path, "rs", buildDomainStrategy(list)) == nil {
			if data, err := os.ReadFile(path); err == nil {
				f.Add(data, "example.com")
			}
		}
		_ = os.RemoveAll(dir)
	}
	f.Fuzz(func(t *testing.T, data []byte, queries string) {
		s, err := parseFlatDomainStrategy(fuzzAligned(data), "rs")
		if err != nil {
			return
		}
		exerciseStrategy(t, s, strings.Split(queries, ","))
	})
}

func FuzzFlatDomainStrategyMutate(f *testing.F) {
	for _, list := range flatRuleSeeds {
		f.Add(list, []byte{0, 0, 0}, "example.com")
		f.Add(list, []byte{64, 0, 0xff, 72, 0, 1, 80, 0, 0x80, 30, 0, 2}, "a.example.com")
	}
	f.Fuzz(func(t *testing.T, list string, mutations []byte, queries string) {
		data := flatStrategyBytes(t, list)
		if len(data) == 0 {
			return
		}
		buf := fuzzAligned(data)
		for len(mutations) >= 3 {
			off := int(binary.LittleEndian.Uint16(mutations)) % len(buf)
			buf[off] = mutations[2]
			mutations = mutations[3:]
		}
		s, err := parseFlatDomainStrategy(buf, "rs")
		if err != nil {
			return
		}
		exerciseStrategy(t, s, strings.Split(queries, ","))
	})
}

func FuzzDomainCacheDiff(f *testing.F) {
	for _, list := range flatRuleSeeds {
		f.Add(list, strings.Join(flatRuleQueries, ","))
	}
	f.Fuzz(func(t *testing.T, list string, queries string) {
		origin := buildDomainStrategy(list)
		data := flatStrategyBytes(t, list)
		if data == nil {
			return
		}
		flat, err := parseFlatDomainStrategy(fuzzAligned(data), "rs")
		if err != nil {
			t.Fatalf("roundtrip open failed: %v", err)
		}
		if flat.Count() != origin.Count() {
			t.Fatalf("count %d != %d", flat.Count(), origin.Count())
		}
		for _, q := range append(strings.Split(queries, ","), flatRuleQueries...) {
			m := &C.Metadata{Host: q}
			if got, want := flat.Match(m, C.RuleMatchHelper{}), origin.Match(m, C.RuleMatchHelper{}); got != want {
				t.Fatalf("Match(%q): flat %v origin %v", q, got, want)
			}
		}
		var a, b []string
		origin.DumpMrs(func(key string) bool { a = append(a, key); return true })
		flat.DumpMrs(func(key string) bool { b = append(b, key); return true })
		if strings.Join(a, "\n") != strings.Join(b, "\n") {
			t.Fatalf("DumpMrs mismatch\n%q\n%q", a, b)
		}
	})
}
