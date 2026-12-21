package profile

import (
	"testing"

	"github.com/metacubex/mihomo/config"
)

func TestRegressProviderOverrideNonStringName(t *testing.T) {
	raw := config.DefaultRawConfig()
	raw.ProxyProvider = map[string]map[string]any{"p": {
		"type":     "inline",
		"payload":  []any{map[string]any{"name": "a", "type": "ss", "server": "1.1.1.1", "port": 1, "cipher": "aes-128-gcm", "password": "x"}},
		"override": map[string]any{"override-expr": []any{".name = 1"}},
	}}
	if err := expandProxyProviders(raw, expandOptions{ProvidersPath: t.TempDir(), Offline: true}); err == nil {
		t.Fatal("expected error for non-string proxy name")
	}
}

func TestRegressShortIDBoundaryAndSeparators(t *testing.T) {
	cases := map[string]string{
		"xshort-id: 12\n":               "xshort-id: 12\n",
		"my_short-id: 12\n":             "my_short-id: 12\n",
		"-short-id: 34\n":               "-short-id: \"34\"\n",
		"short-id: 78\u2028x: 1":        "short-id: \"78\"\u2028x: 1",
		"short-id:\u2029 9\u2029":       "short-id:\u2029 \"9\"\u2029",
		"short-id: 0123abcd # c\n":      "short-id: \"0123abcd\" # c\n",
		"{short-id: 12,short-id: 34}\n": "{short-id: \"12\",short-id: \"34\"}\n",
	}
	for input, want := range cases {
		if got := string(PatchYamlShortID([]byte(input))); got != want {
			t.Errorf("%q: got %q want %q", input, got, want)
		}
	}
}

func TestRegressMieruShareIPv6Server(t *testing.T) {
	link := proxyShareLink(map[string]any{"name": "m", "type": "mieru", "server": "2001:db8::1", "port": 8443, "transport": "TCP", "username": "u", "password": "p"})
	proxies, _, err := convertShareLine(link)
	if err != nil || len(proxies) != 1 {
		t.Fatalf("%s: %v", link, err)
	}
	if server := proxies[0]["server"]; server != "2001:db8::1" {
		t.Fatalf("%s: server %v", link, server)
	}
}
