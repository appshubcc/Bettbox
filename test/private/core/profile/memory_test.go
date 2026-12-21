package profile

import (
	"bytes"
	"fmt"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"sync/atomic"
	"testing"
	"time"
)

func peakHeap(fn func()) (uint64, uint64, time.Duration) {
	runtime.GC()
	var base runtime.MemStats
	runtime.ReadMemStats(&base)
	var peak atomic.Uint64
	stop := make(chan struct{})
	done := make(chan struct{})
	go func() {
		defer close(done)
		var ms runtime.MemStats
		for {
			select {
			case <-stop:
				return
			case <-time.After(5 * time.Millisecond):
				runtime.ReadMemStats(&ms)
				if ms.HeapInuse > peak.Load() {
					peak.Store(ms.HeapInuse)
				}
			}
		}
	}()
	start := time.Now()
	fn()
	elapsed := time.Since(start)
	close(stop)
	<-done
	var after runtime.MemStats
	runtime.ReadMemStats(&after)
	p := peak.Load()
	if p < base.HeapInuse {
		p = base.HeapInuse
	}
	return p - base.HeapInuse, after.TotalAlloc - base.TotalAlloc, elapsed
}

func aliasBomb(levels int) []byte {
	var b strings.Builder
	b.WriteString("a0: &a0 [x, x, x, x, x, x, x, x, x, x]\n")
	for i := 1; i < levels; i++ {
		fmt.Fprintf(&b, "a%d: &a%d [*a%d, *a%d, *a%d, *a%d, *a%d, *a%d, *a%d, *a%d, *a%d, *a%d]\n", i, i, i-1, i-1, i-1, i-1, i-1, i-1, i-1, i-1, i-1, i-1)
	}
	fmt.Fprintf(&b, "proxies:\n  - {name: a, type: ss, server: 1.1.1.1, port: 1, cipher: aes-128-gcm, password: x, extra: *a%d}\n", levels-1)
	return []byte(b.String())
}

func bigProxies(target int) []byte {
	var b bytes.Buffer
	b.WriteString("mixed-port: 7890\nproxies:\n")
	for i := 0; b.Len() < target; i++ {
		fmt.Fprintf(&b, "  - {name: 'node %d', type: ss, server: s%d.example.com, port: %d, cipher: aes-128-gcm, password: %s}\n", i, i, i%65535+1, strings.Repeat("p", 40))
	}
	b.WriteString("proxy-groups:\n  - {name: G, type: select, include-all: true}\nrules:\n  - MATCH,G\n")
	return b.Bytes()
}

func TestMeasureImportMemory(t *testing.T) {
	if os.Getenv("MEASURE_MEMORY") == "" {
		t.Skip("MEASURE_MEMORY not set")
	}
	dir := t.TempDir()
	cases := []struct {
		name   string
		data   []byte
		params ImportProfileParams
	}{
		{"alias bomb 6 levels (1e6 nodes)", aliasBomb(6), ImportProfileParams{Validate: true}},
		{"alias bomb 7 levels (1e7 nodes)", aliasBomb(7), ImportProfileParams{Validate: true}},
		{"alias bomb 9 levels (1e9 nodes)", aliasBomb(9), ImportProfileParams{Validate: true}},
		{"8 MiB proxies", bigProxies(8 << 20), ImportProfileParams{Validate: true}},
		{"60 MiB proxies gzip", fuzzCompress("gzip", bigProxies(60<<20)), ImportProfileParams{Validate: true, Decompress: true}},
		{"60 MiB proxies no validate", bigProxies(60 << 20), ImportProfileParams{}},
	}
	for _, c := range cases {
		src := filepath.Join(dir, "src")
		if err := os.WriteFile(src, c.data, 0o600); err != nil {
			t.Fatal(err)
		}
		params := c.params
		params.Source = src
		params.Output = filepath.Join(dir, "out.yaml")
		_ = os.Remove(params.Output)
		var msg string
		peak, total, elapsed := peakHeap(func() { msg = HandleImport(&params) })
		if len(msg) > 120 {
			msg = msg[:120]
		}
		t.Logf("%-32s input %8.1f MiB  peak heap %8.1f MiB  total alloc %8.1f MiB  %v  result %q", c.name, float64(len(c.data))/(1<<20), float64(peak)/(1<<20), float64(total)/(1<<20), elapsed.Round(time.Millisecond), msg)
	}
}
