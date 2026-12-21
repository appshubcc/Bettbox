package trie

import (
	"encoding/base64"
	"encoding/binary"
	"fmt"
	"os"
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

func logPanic(class string, input []byte, r any) {
	path := os.Getenv("FUZZ_DIFF_LOG")
	if path == "" {
		return
	}
	if info, err := os.Stat(path); err == nil && info.Size() > 20<<20 {
		return
	}
	file, err := os.OpenFile(path, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
	if err != nil {
		return
	}
	defer file.Close()
	_, _ = fmt.Fprintf(file, "%s\t%v\t%s\n", class, r, base64.StdEncoding.EncodeToString(input))
}

func tolerant(class string, input []byte, fn func()) {
	defer func() {
		if r := recover(); r != nil {
			logPanic(class, input, r)
		}
	}()
	fn()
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

var flatSeedDomains = [][]string{
	{"example.com", "+.google.cn", "*.wild.org", ".suffix.net", "a.b.c.d.e", "xn--fiqs8s.cn"},
	{"a.com"},
	{"+.com", "+.net", "+.org", "a.b", "*.*.c", "x"},
	{},
}

func buildFlat(domains []string) []byte {
	var builder DomainSetBuilder
	for _, d := range domains {
		_ = builder.Insert(d)
	}
	return builder.Build().AppendFlat(nil)
}

var flatQueries = []string{"", "example.com", "a.example.com", "google.cn", "www.google.cn", "x.wild.org", "wild.org", "a.suffix.net", "suffix.net", "a.b.c.d.e", "com", "测试.cn", "A.COM", ".", "..", "a..com", "*", "+"}

func exerciseSet(set *DomainSet, extra []string, input []byte) {
	tolerant("has", input, func() {
		for _, q := range flatQueries {
			_ = set.Has(q)
		}
		for _, q := range extra {
			_ = set.Has(q)
		}
	})
	tolerant("foreach", input, func() {
		n := 0
		set.Foreach(func(key string) bool {
			n++
			return n < 100000
		})
	})
}

func FuzzDomainSetFromFlat(f *testing.F) {
	for _, ds := range flatSeedDomains {
		f.Add(buildFlat(ds), strings.Join(ds, ","))
	}
	f.Add(make([]byte, flatHeaderSize), "a")
	f.Fuzz(func(t *testing.T, data []byte, queries string) {
		buf := fuzzAligned(data)
		set, n, err := DomainSetFromFlat(buf)
		if err != nil {
			return
		}
		if n < flatHeaderSize || n > len(buf) {
			t.Fatalf("consumed %d of %d", n, len(buf))
		}
		if set == nil {
			return
		}
		fuzzGuard(t, 5*time.Second, func() {
			exerciseSet(set, strings.Split(queries, ","), data)
		})
	})
}

func FuzzDomainSetFlatMutate(f *testing.F) {
	for _, ds := range flatSeedDomains {
		f.Add(strings.Join(ds, ","), []byte{0, 0, 0}, "example.com")
		f.Add(strings.Join(ds, ","), []byte{40, 0, 0xff, 48, 0, 1, 64, 0, 0x80}, "a.b.c.d.e")
	}
	f.Fuzz(func(t *testing.T, domainList string, mutations []byte, queries string) {
		valid := buildFlat(strings.Split(domainList, ","))
		buf := fuzzAligned(valid)
		if len(buf) == 0 {
			return
		}
		for len(mutations) >= 3 {
			off := int(binary.LittleEndian.Uint16(mutations)) % len(buf)
			buf[off] = mutations[2]
			mutations = mutations[3:]
		}
		set, _, err := DomainSetFromFlat(buf)
		if err != nil || set == nil {
			return
		}
		fuzzGuard(t, 5*time.Second, func() {
			exerciseSet(set, strings.Split(queries, ","), buf)
		})
	})
}

func FuzzDomainSetFlatDiff(f *testing.F) {
	for _, ds := range flatSeedDomains {
		f.Add(strings.Join(ds, ","), strings.Join(flatQueries, ","))
	}
	f.Fuzz(func(t *testing.T, domainList string, queries string) {
		var builder DomainSetBuilder
		for _, d := range strings.Split(domainList, ",") {
			_ = builder.Insert(d)
		}
		origin := builder.Build()
		flat, _, err := DomainSetFromFlat(fuzzAligned(origin.AppendFlat(nil)))
		if err != nil {
			t.Fatalf("roundtrip failed: %v", err)
		}
		if (origin == nil) != (flat == nil) {
			t.Fatalf("nil mismatch: origin %v flat %v", origin == nil, flat == nil)
		}
		for _, q := range append(strings.Split(queries, ","), flatQueries...) {
			if origin.Has(q) != flat.Has(q) {
				t.Fatalf("Has(%q): origin %v flat %v", q, origin.Has(q), flat.Has(q))
			}
		}
		if origin == nil {
			return
		}
		var a, b []string
		origin.Foreach(func(key string) bool { a = append(a, key); return true })
		flat.Foreach(func(key string) bool { b = append(b, key); return true })
		if strings.Join(a, "\n") != strings.Join(b, "\n") {
			t.Fatalf("Foreach mismatch\n%q\n%q", a, b)
		}
	})
}
