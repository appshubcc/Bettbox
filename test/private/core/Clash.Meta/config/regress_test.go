package config

import (
	"fmt"
	"reflect"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/common/yaml"
)

func largeProxies(prefix string) []byte {
	var b strings.Builder
	b.WriteString(prefix)
	for i := 0; b.Len() < splitProxiesMinBytes+4096; i++ {
		fmt.Fprintf(&b, "  - {name: n%d, type: ss, server: s.example.com, port: 1, cipher: aes-128-gcm, password: %s}\n", i, strings.Repeat("p", 64))
	}
	return []byte(b.String())
}

func TestRegressSplitProxiesDocumentMarkers(t *testing.T) {
	for _, prefix := range []string{
		"a: 1\n---\nproxies:\n",
		"%YAML 1.1\n---\nproxies:\n",
		"---\na: 1\n---\nproxies:\n",
		"mode: rule\n...\n---\nproxies:\n",
	} {
		buf := largeProxies(prefix)
		got, err := UnmarshalRawConfig(buf)
		if err != nil {
			t.Fatal(err)
		}
		want := DefaultRawConfig()
		if err := yaml.Unmarshal(buf, want); err != nil {
			t.Fatal(err)
		}
		if !reflect.DeepEqual(got.Proxy, want.Proxy) {
			t.Fatalf("%q: split parsed %d proxies, whole parse %d", prefix, len(got.Proxy), len(want.Proxy))
		}
	}
}

func TestRegressSplitProxiesRejectsInvalidYAML(t *testing.T) {
	for _, input := range []string{
		"proxies:\n  -\n -",
		"proxies:\n  - e: \n :\"\"\n  - s:",
		"proxies: #\xff\xff\n-",
		"proxies: #\x00\x04\n-",
		"proxies:\n-\n!",
		" --:\nproxies:\n-",
		"0: \nproxies:\n  - #00000000\n- 00:0",
		"proxies:\n - \r0",
		"\nproxies:\n  -\n{0:}",
		"&0,00\nproxies:\n-",
		"proxies:\n  - a\u2028b: 1\n",
	} {
		buf := []byte(input)
		split, ok := splitWith(buf, 1)
		if !ok {
			continue
		}
		whole := DefaultRawConfig()
		if err := yaml.Unmarshal(buf, whole); err != nil {
			t.Errorf("%q: split accepted but whole parse failed: %v", input, err)
			continue
		}
		if !reflect.DeepEqual(split.Proxy, whole.Proxy) {
			t.Errorf("%q: proxies differ: %v vs %v", input, split.Proxy, whole.Proxy)
		}
	}
}
