package provider

import "testing"

func TestRegressFlatStrategyDumpMrsCorrupt(t *testing.T) {
	buf := fuzzAligned(flatStrategyBytes(t, "0"))
	buf[12832%len(buf)] = '0'
	s, err := parseFlatDomainStrategy(buf, "rs")
	if err != nil {
		return
	}
	defer func() {
		if r := recover(); r != nil {
			t.Fatalf("DumpMrs panicked on corrupt cache: %v", r)
		}
	}()
	s.DumpMrs(func(string) bool { return true })
	if !s.broken.Load() {
		t.Fatal("corrupt cache not marked broken")
	}
}
