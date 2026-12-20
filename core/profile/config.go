package profile

import (
	"bytes"
	"core/overlay"
	"core/platform"
	"encoding/json"
	"fmt"
	"math"
	"os"
	"regexp"
	"strings"
	"sync"

	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/component/age"
	"github.com/metacubex/mihomo/config"
	_ "github.com/metacubex/mihomo/hub/executor"
	yamlv3 "go.yaml.in/yaml/v3"
)

var (
	AgeMutex      sync.Mutex
	ValidateSetup func(*SetupParams) string
	shortIDRegexp = regexp.MustCompile(`(?m)(short-id[\s\x{2028}\x{2029}]*:[\s\x{2028}\x{2029}]*)([0-9a-fA-F]+)([\s\x{2028}\x{2029}]*(?:$|[,\s#\}\x{2028}\x{2029}]))`)
)

type ValidateConfigParams struct {
	Data         string       `json:"data"`
	AgeSecretKey string       `json:"age-secret-key"`
	Setup        *SetupParams `json:"setup"`
}

type GetConfigParams struct {
	Path           string   `json:"path"`
	AgeSecretKey   string   `json:"age-secret-key"`
	DisabledGroups []string `json:"disabled-groups"`
	Snippet        bool     `json:"snippet"`
	Count          bool     `json:"count"`
	ProvidersPath  string   `json:"providers-path"`
}

type ExportConfigParams struct {
	Path            string           `json:"path"`
	AgeSecretKey    string           `json:"age-secret-key"`
	Output          string           `json:"output"`
	ExpandProviders bool             `json:"expand-providers"`
	ProvidersPath   string           `json:"providers-path"`
	Refresh         bool             `json:"refresh"`
	NodeDns         bool             `json:"node-dns"`
	Nodes           []map[string]any `json:"nodes"`
}

type SetupParams struct {
	SelectedMap    map[string]string `json:"selected-map"`
	TestURL        string            `json:"test-url"`
	ProfilePath    string            `json:"profile-path"`
	AgeSecretKey   string            `json:"age-secret-key"`
	ScriptedConfig string            `json:"scripted-config"`
	Patch          *PatchParams      `json:"patch"`
}

func DefaultSetupParams() *SetupParams {
	return &SetupParams{
		TestURL:     "https://www.gstatic.com/generate_204",
		SelectedMap: map[string]string{},
	}
}

func UnmarshalJSON(data []byte, v any) error {
	decoder := json.NewDecoder(bytes.NewReader(data))
	decoder.UseNumber()
	return decoder.Decode(v)
}

func PatchYamlShortID(data []byte) []byte {
	matches := shortIDRegexp.FindAllSubmatchIndex(data, -1)
	out := make([]byte, 0, len(data)+2*len(matches))
	last := 0
	for _, m := range matches {
		if i := m[0] - 1; i >= 0 {
			if c := data[i]; c == '_' || c >= '0' && c <= '9' || c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' {
				continue
			}
		}
		out = append(out, data[last:m[4]]...)
		out = append(out, '"')
		out = append(out, data[m[4]:m[5]]...)
		out = append(out, '"')
		last = m[5]
	}
	return append(out, data[last:]...)
}

func configSnippet(rawCfg *config.RawConfig) map[string]any {
	proxies := make([]string, 0, len(rawCfg.Proxy))
	for _, proxy := range rawCfg.Proxy {
		if name, ok := proxy["name"].(string); ok {
			proxies = append(proxies, name)
		}
	}
	return map[string]any{
		"proxies":        proxies,
		"proxy-groups":   rawCfg.ProxyGroup,
		"rules":          rawCfg.Rule,
		"rule-providers": rawCfg.RuleProvider,
		"sub-rules":      rawCfg.SubRules,
	}
}

func HandleGetConfig(params *GetConfigParams) (any, error) {
	if params.Count {
		return countProfileProxies(params.Path, params.AgeSecretKey, params.ProvidersPath)
	}
	rawCfg, err := Read(params.Path, params.AgeSecretKey)
	if err != nil {
		return nil, err
	}
	if len(params.DisabledGroups) > 0 {
		disabled := make(map[string]bool, len(params.DisabledGroups))
		for _, name := range params.DisabledGroups {
			disabled[name] = true
		}
		rawCfg.ProxyGroup = disableGroups(rawCfg.ProxyGroup, disabled)
	}
	if params.Snippet {
		return configSnippet(rawCfg), nil
	}
	return rawCfg, nil
}

func HandleExportConfig(params *ExportConfigParams) error {
	rawCfg, err := Read(params.Path, params.AgeSecretKey)
	if err != nil {
		return err
	}
	if params.ExpandProviders {
		if err := expandProxyProviders(rawCfg, expandOptions{
			ProvidersPath: params.ProvidersPath,
			AgeSecretKey:  params.AgeSecretKey,
			Refresh:       params.Refresh,
		}); err != nil {
			return err
		}
	}
	prependScriptNodes(rawCfg, params.Nodes)
	exported := struct {
		*config.RawConfig
		NodeDns *nodeDnsExport `json:"x-node-dns,omitempty"`
	}{RawConfig: rawCfg}
	if params.NodeDns {
		exported.NodeDns = deriveNodeDns(&rawCfg.DNS, rawCfg.Hosts, rawCfg.Proxy).export()
	}
	data, err := json.Marshal(exported)
	if err != nil {
		return err
	}
	return writeProfileFile(params.Output, data, false)
}

func countProfileProxies(path string, ageSecretKey string, providersPath string) (int, error) {
	buf, err := platform.ReadFile(path)
	if err != nil {
		return 0, err
	}
	buf, err = decryptProfileBytes(buf, ageSecretKey)
	if err != nil {
		return 0, err
	}
	start, end, items, scanned := config.ScanProxyItems(buf)
	if scanned && !bytes.Contains(buf, []byte("proxy-providers")) {
		return len(items), nil
	}
	if scanned && start >= 0 {
		buf = append(append(make([]byte, 0, len(buf)-(end-start)), buf[:start]...), buf[end:]...)
	}
	var cfg struct {
		Proxy         []struct{}                `yaml:"proxies"`
		ProxyProvider map[string]map[string]any `yaml:"proxy-providers"`
	}
	if err := yaml.Unmarshal(PatchYamlShortID(buf), &cfg); err != nil {
		return 0, err
	}
	count := len(cfg.Proxy)
	if scanned {
		count = len(items)
	}
	return count + countProviderProxies(cfg.ProxyProvider, expandOptions{
		ProvidersPath: providersPath,
		AgeSecretKey:  ageSecretKey,
		Offline:       true,
	}), nil
}

func decryptProfileBytes(buf []byte, ageSecretKey string) ([]byte, error) {
	if !bytes.HasPrefix(buf, []byte(age.FileHeader)) {
		return buf, nil
	}
	AgeMutex.Lock()
	defer AgeMutex.Unlock()
	if ageSecretKey != "" {
		age.SetGlobalSecretKeys(ageSecretKey)
		defer age.SetGlobalSecretKeys()
	}
	return age.DecryptBytes(buf)
}

func Read(path string, ageSecretKey string) (*config.RawConfig, error) {
	data, err := platform.ReadFile(path)
	if err != nil {
		return nil, err
	}
	return Parse(data, ageSecretKey)
}

func Parse(data []byte, ageSecretKey string) (*config.RawConfig, error) {
	AgeMutex.Lock()
	defer AgeMutex.Unlock()

	if ageSecretKey != "" {
		age.SetGlobalSecretKeys(ageSecretKey)
		defer age.SetGlobalSecretKeys()
	}
	return config.UnmarshalRawConfig(PatchYamlShortID(data))
}

func LoadPatched(params *SetupParams) (*config.RawConfig, string, error) {
	var rawCfg *config.RawConfig
	var err error
	if params.ScriptedConfig != "" {
		defer os.Remove(params.ScriptedConfig)
		var data []byte
		data, err = platform.ReadFile(params.ScriptedConfig)
		if err != nil {
			return nil, "", err
		}
		rawCfg, err = decodeScriptedConfig(data)
	} else {
		rawCfg, err = Read(params.ProfilePath, params.AgeSecretKey)
	}
	if err != nil {
		return nil, "", err
	}
	if params.Patch == nil {
		return rawCfg, "", nil
	}
	global, err := ApplyPatch(rawCfg, params.Patch)
	if err != nil {
		return nil, "", err
	}
	return rawCfg, global, nil
}

func validateSetupFallback(params *SetupParams) string {
	rawCfg, _, err := LoadPatched(params)
	if err != nil {
		return err.Error()
	}
	cfg, err := config.ParseRawConfig(rawCfg)
	if err != nil {
		return err.Error()
	}
	overlay.CloseAll(cfg.Proxies, cfg.Providers)
	return ""
}

func decodeScriptedConfig(data []byte) (*config.RawConfig, error) {
	rawCfg := config.DefaultRawConfig()
	scripted := struct {
		*config.RawConfig
		Rules []string `json:"rules"`
	}{RawConfig: rawCfg}
	if err := json.Unmarshal(data, &scripted); err != nil {
		return config.UnmarshalRawConfig(data)
	}
	if scripted.Rules != nil {
		rawCfg.Rule = scripted.Rules
	}
	for _, item := range rawCfg.Proxy {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.ProxyGroup {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.Listeners {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.ProxyProvider {
		normalizeJsonNumbers(item)
	}
	for _, item := range rawCfg.RuleProvider {
		normalizeJsonNumbers(item)
	}
	normalizeJsonNumbers(rawCfg.Hosts)
	return rawCfg, nil
}

func normalizeJsonNumbers(value any) any {
	switch typed := value.(type) {
	case float64:
		if typed == math.Trunc(typed) && math.Abs(typed) < 1<<53 {
			return int(typed)
		}
	case map[string]any:
		for key, item := range typed {
			typed[key] = normalizeJsonNumbers(item)
		}
	case []any:
		for index, item := range typed {
			typed[index] = normalizeJsonNumbers(item)
		}
	}
	return value
}

func HandleGetRuntimeConfig(params *SetupParams) (string, error) {
	scripted := params.ScriptedConfig != ""
	path := params.ProfilePath
	if scripted {
		path = params.ScriptedConfig
	}
	source, err := platform.ReadFile(path)
	if err != nil {
		return "", err
	}
	var before *config.RawConfig
	if scripted {
		before, err = decodeScriptedConfig(source)
	} else {
		source = PatchYamlShortID(source)
		before, err = Parse(source, params.AgeSecretKey)
	}
	if err != nil {
		return "", err
	}
	after, _, err := LoadPatched(params)
	if err != nil {
		return "", err
	}
	var forced map[string]json.RawMessage
	if params.Patch != nil && hasPatchValue(params.Patch.General) {
		_ = json.Unmarshal(params.Patch.General, &forced)
	}
	root, err := buildRuntimeConfigNode(source, before, after, forced)
	if err != nil {
		return "", err
	}
	out, err := marshalYamlNode(root)
	if err != nil {
		return "", err
	}
	return string(out), nil
}

func walkYamlScalars(node *yamlv3.Node, visit func(*yamlv3.Node)) {
	if node.Kind == yamlv3.ScalarNode {
		visit(node)
	}
	for _, child := range node.Content {
		walkYamlScalars(child, visit)
	}
}

func encodeYamlNode(root *yamlv3.Node) ([]byte, error) {
	var restore []string
	type replacedKey struct {
		mapping *yamlv3.Node
		index   int
		key     *yamlv3.Node
	}
	var replaced []replacedKey
	defer func() {
		for _, item := range replaced {
			item.mapping.Content[item.index] = item.key
		}
	}()
	prefix := "__bettbox_key_"
	walkYamlScalars(root, func(node *yamlv3.Node) {
		for strings.Contains(node.Value, prefix) {
			prefix += "_"
		}
	})
	var replaceLongKeys func(node *yamlv3.Node) error
	replaceLongKeys = func(node *yamlv3.Node) error {
		if node.Kind == yamlv3.MappingNode {
			for i := 0; i+1 < len(node.Content); i += 2 {
				key := node.Content[i]
				if key.Kind != yamlv3.ScalarNode || len(key.Value) <= 128 {
					continue
				}
				rendered, err := encodeYamlScalar(key)
				if err != nil {
					return err
				}
				if strings.Contains(rendered, "\n") {
					continue
				}
				placeholder := fmt.Sprintf("%s%d__", prefix, len(restore)/2)
				restore = append(restore, placeholder, rendered)
				replaced = append(replaced, replacedKey{node, i, key})
				node.Content[i] = &yamlv3.Node{
					Kind:  yamlv3.ScalarNode,
					Tag:   "!!str",
					Value: placeholder,
				}
			}
		}
		for _, child := range node.Content {
			if err := replaceLongKeys(child); err != nil {
				return err
			}
		}
		return nil
	}
	if err := replaceLongKeys(root); err != nil {
		return nil, err
	}
	out, err := encodeYamlDocument(root)
	if err != nil || len(restore) == 0 {
		return out, err
	}
	return []byte(strings.NewReplacer(restore...).Replace(string(out))), nil
}

func encodeYamlScalar(node *yamlv3.Node) (string, error) {
	out, err := encodeYamlDocument(node)
	if err != nil {
		return "", err
	}
	return strings.TrimSuffix(string(out), "\n"), nil
}

func encodeYamlDocument(root *yamlv3.Node) ([]byte, error) {
	var out strings.Builder
	encoder := yamlv3.NewEncoder(&out)
	encoder.SetIndent(2)
	if err := encoder.Encode(root); err != nil {
		return nil, err
	}
	if err := encoder.Close(); err != nil {
		return nil, err
	}
	return []byte(out.String()), nil
}

func marshalYamlNode(root *yamlv3.Node) ([]byte, error) {
	const privateUseStart, privateUseEnd = rune(0xE000), rune(0xF8FF)
	used := map[rune]bool{}
	placeholders := map[rune]rune{}
	walkYamlScalars(root, func(node *yamlv3.Node) {
		for _, char := range node.Value {
			if char >= privateUseStart && char <= privateUseEnd {
				used[char] = true
			} else if char > 0xFFFF {
				placeholders[char] = 0
			}
		}
	})
	if len(placeholders) == 0 {
		return encodeYamlNode(root)
	}
	next := privateUseStart
	restore := make([]string, 0, len(placeholders)*2)
	for char := range placeholders {
		for used[next] {
			next++
		}
		if next > privateUseEnd {
			return encodeYamlNode(root)
		}
		placeholders[char] = next
		restore = append(restore, string(next), string(char))
		next++
	}
	originals := map[*yamlv3.Node]string{}
	defer func() {
		for node, value := range originals {
			node.Value = value
		}
	}()
	walkYamlScalars(root, func(node *yamlv3.Node) {
		if _, ok := originals[node]; !ok {
			originals[node] = node.Value
		}
		node.Value = strings.Map(func(char rune) rune {
			if placeholder, ok := placeholders[char]; ok {
				return placeholder
			}
			return char
		}, node.Value)
	})
	out, err := encodeYamlNode(root)
	if err != nil {
		return nil, err
	}
	return []byte(strings.NewReplacer(restore...).Replace(string(out))), nil
}
