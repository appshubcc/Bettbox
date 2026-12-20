package profile

import (
	"reflect"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/common/yaml"
	yamlv3 "go.yaml.in/yaml/v3"
)

func TestPatchYamlShortID(t *testing.T) {
	cases := map[string]string{
		"    short-id: 0123abcd\n":                    "    short-id: \"0123abcd\"\n",
		"    short-id: 1e5\n":                         "    short-id: \"1e5\"\n",
		"    short-id: 12345678 # note\n":             "    short-id: \"12345678\" # note\n",
		"    short-id:   ABCDEF\n":                    "    short-id:   \"ABCDEF\"\n",
		"reality-opts: {public-key: k, short-id: 01}": "reality-opts: {public-key: k, short-id: \"01\"}",
		"{short-id: 01, public-key: k}":               "{short-id: \"01\", public-key: k}",
		"    short-id: \"0123abcd\"\n":                "    short-id: \"0123abcd\"\n",
		"    short-id: '0123abcd'\n":                  "    short-id: '0123abcd'\n",
		"    short-id: xyz\n":                         "    short-id: xyz\n",
		"    short-id: 0123abcdxyz\n":                 "    short-id: 0123abcdxyz\n",
		"    short-id:\n":                             "    short-id:\n",
		"    short-id: 0123abcd":                      "    short-id: \"0123abcd\"",
	}
	for input, want := range cases {
		if got := string(PatchYamlShortID([]byte(input))); got != want {
			t.Errorf("PatchYamlShortID(%q) = %q, want %q", input, got, want)
		}
	}
}

func TestMarshalYamlNodeKeepingSupplementary(t *testing.T) {
	type entry struct {
		Name  string `yaml:"name"`
		Value string `yaml:"value"`
	}
	entries := []entry{
		{"🇭🇰 香港 01 ⭐", "0123"},
		{"🚀 节点选择", "true"},
		{`literal \U0001F680 text`, "line one\nline two 🚀\n"},
		{"☁️ plain \ue000", "quoted \"🚀\" \\U0001F680"},
	}
	var root yamlv3.Node
	if err := root.Encode(map[string]any{"entries": entries}); err != nil {
		t.Fatal(err)
	}
	out, err := marshalYamlNode(&root)
	if err != nil {
		t.Fatal(err)
	}
	content := string(out)
	for _, shown := range []string{"🇭🇰 香港 01 ⭐", "🚀 节点选择", "line two 🚀"} {
		if !strings.Contains(content, shown) {
			t.Fatalf("%q is escaped in: %s", shown, content)
		}
	}
	var parsed map[string][]entry
	if err := yaml.Unmarshal(out, &parsed); err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(parsed["entries"], entries) {
		t.Fatalf("entries changed: %#v", parsed["entries"])
	}
}
