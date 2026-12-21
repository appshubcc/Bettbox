package trie

import (
	"encoding/binary"
	"strings"
	"testing"
)

func TestRegressFlatDomainSetSectionSizes(t *testing.T) {
	valid := buildFlat([]string{"a.com"})
	cases := map[string]func([]byte){
		"empty leaves":  func(b []byte) { binary.LittleEndian.PutUint64(b[0:], 0) },
		"short ranks":   func(b []byte) { binary.LittleEndian.PutUint64(b[24:], binary.LittleEndian.Uint64(b[24:])-4) },
		"empty selects": func(b []byte) { binary.LittleEndian.PutUint64(b[32:], 0) },
		"short labels":  func(b []byte) { binary.LittleEndian.PutUint64(b[16:], 1) },
	}
	for name, mutate := range cases {
		buf := fuzzAligned(valid)
		mutate(buf)
		set, _, err := DomainSetFromFlat(buf)
		if err == nil && set != nil {
			func() {
				defer func() {
					if r := recover(); r != nil {
						t.Errorf("%s: accepted and panicked: %v", name, r)
					}
				}()
				_ = set.Has("a.com")
				_ = set.Has("b.a.com")
			}()
		}
	}
	if set, _, err := DomainSetFromFlat(fuzzAligned(valid)); err != nil || !set.Has("a.com") {
		t.Fatalf("valid set rejected: %v", err)
	}
}

func TestRegressFlatDomainSetTraversalTerminates(t *testing.T) {
	valid := buildFlat([]string{"\xb0" + strings.Repeat("A", 128)})
	buf := fuzzAligned(valid)
	mutations := []byte("\x10O\xf3\x8a\xa40\xac\xaf")
	for len(mutations) >= 3 {
		buf[int(binary.LittleEndian.Uint16(mutations))%len(buf)] = mutations[2]
		mutations = mutations[3:]
	}
	set, _, err := DomainSetFromFlat(buf)
	if err != nil || set == nil {
		return
	}
	defer func() { _ = recover() }()
	set.Foreach(func(string) bool { return true })
}
