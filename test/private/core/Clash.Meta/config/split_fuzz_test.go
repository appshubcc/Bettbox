package config

import (
	"bytes"
	"fmt"
	"os"
	"reflect"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/common/yaml"
)

func splitWith(buf []byte, chunkSize int) (*RawConfig, bool) {
	start, end, items, ok := ScanProxyItems(buf)
	if !ok || len(items) == 0 {
		return nil, false
	}
	if yaml.Unmarshal(buf[start:items[0]], new(any)) != nil {
		return nil, false
	}
	rest := make([]byte, 0, len(buf)-(end-start))
	rest = append(append(rest, buf[:start]...), buf[end:]...)
	rawCfg := DefaultRawConfig()
	if err := yaml.Unmarshal(rest, rawCfg); err != nil {
		return nil, false
	}
	proxies := make([]map[string]any, 0, len(items))
	for first := 0; first < len(items); first += chunkSize {
		chunkEnd := end
		if last := first + chunkSize; last < len(items) {
			chunkEnd = items[last]
		}
		want := len(items) - first
		if want > chunkSize {
			want = chunkSize
		}
		var chunk []map[string]any
		if err := yaml.Unmarshal(buf[items[first]:chunkEnd], &chunk); err != nil || len(chunk) != want {
			return nil, false
		}
		proxies = append(proxies, chunk...)
	}
	rawCfg.Proxy = proxies
	return rawCfg, true
}

var splitSeeds = []string{
	"mixed-port: 7890\nproxies:\n  - {name: a, type: ss, server: 1.1.1.1, port: 1}\n  - name: b\n    type: trojan\n    server: t\n    port: 2\nproxy-groups:\n  - {name: G, type: select, proxies: [a, b]}\nrules:\n  - MATCH,G\n",
	"proxies:\n- name: a\n  password: |\n    line1\n    line2\n- name: b\n  x: >-\n    folded\n# c\nmode: rule\n",
	"proxies: # comment\n  - &x {name: a}\n  - *x\n",
	"a: &anchor 1\nproxies:\n  - {name: *anchor}\n",
	"a: 1\n---\nproxies:\n  - {name: a}\n",
	"proxies:\n  - name: \"a\n    b\"\n  - name: 'c''d'\n  - {name: [x, {y: z}]}\n",
	"proxies:\n  - name: a\n    k: \"x # not comment\"\n  -   name: b\n  - name: c\n    l:\n      - 1\n      - 2\nrules: [MATCH,DIRECT]\n",
	"proxies:\n  -\n    name: a\n  - !!map {name: b}\n  - ? name\n    : c\n",
	"proxies:\r\n  - {name: a}\r\n  - {name: b}\r\n",
	"proxies:\n  - name: a\n...\nproxies: []\n",
	"%YAML 1.1\n---\nproxies:\n  - {name: a}\n",
	"proxies:\n  - name: a\n  b: 1\n",
	"x: y\nproxies:\n  - name: a\n\t- name: b\n",
}

func splitDiffLog(t *testing.T, buf []byte, msg string) {
	path := os.Getenv("FUZZ_DIFF_LOG")
	if path == "" {
		t.Fatalf("%s\ninput: %q", msg, buf)
	}
	file, err := os.OpenFile(path, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
	if err != nil {
		t.Fatal(err)
	}
	defer file.Close()
	_, _ = fmt.Fprintf(file, "%q\t%q\n", strings.ReplaceAll(msg, "\n", " "), buf)
}

func FuzzSplitProxiesDiff(f *testing.F) {
	for _, s := range splitSeeds {
		f.Add([]byte(s), uint8(1))
		f.Add([]byte(s), uint8(2))
	}
	f.Fuzz(func(t *testing.T, buf []byte, chunk uint8) {
		chunkSize := int(chunk%4) + 1
		_, _, _, _ = ScanProxyItems(buf)
		split, ok := splitWith(buf, chunkSize)
		if !ok {
			return
		}
		whole := DefaultRawConfig()
		if err := yaml.Unmarshal(buf, whole); err != nil {
			splitDiffLog(t, buf, fmt.Sprintf("split accepted but whole parse failed: %v", err))
			return
		}
		if !reflect.DeepEqual(split.Proxy, whole.Proxy) {
			splitDiffLog(t, buf, fmt.Sprintf("proxies differ: split %v whole %v", split.Proxy, whole.Proxy))
			return
		}
		split.Proxy, whole.Proxy = nil, nil
		a, _ := yaml.Marshal(split)
		b, _ := yaml.Marshal(whole)
		if !bytes.Equal(a, b) {
			splitDiffLog(t, buf, fmt.Sprintf("rest differs:\n%s\n---\n%s", a, b))
		}
	})
}

func TestSplitWithMatchesReal(t *testing.T) {
	var b strings.Builder
	b.WriteString("mode: rule\nproxies:\n")
	for i := 0; b.Len() < splitProxiesMinBytes+4096; i++ {
		fmt.Fprintf(&b, "  - {name: n%d, type: ss, server: s%d.example.com, port: %d, cipher: aes-128-gcm, password: %s}\n", i, i, i%65535+1, strings.Repeat("p", 64))
	}
	b.WriteString("rules:\n  - MATCH,DIRECT\n")
	buf := []byte(b.String())
	real, ok := unmarshalSplitProxies(buf)
	if !ok {
		t.Fatal("real split declined")
	}
	copyCfg, ok := splitWith(buf, splitProxiesChunkSize)
	if !ok || !reflect.DeepEqual(real.Proxy, copyCfg.Proxy) {
		t.Fatal("harness copy diverges from real split")
	}
}
