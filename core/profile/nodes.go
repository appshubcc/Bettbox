package profile

import (
	"core/overlay"
	"encoding/json"
	"errors"
	"regexp"
	"slices"
	"strings"

	"github.com/dlclark/regexp2"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant/features"
)

type PatchNode struct {
	ID          string         `json:"id"`
	Proxy       map[string]any `json:"proxy"`
	Dialer      string         `json:"dialer"`
	Groups      []string       `json:"groups"`
	Beside      string         `json:"beside"`
	Regions     bool           `json:"regions"`
	Landing     bool           `json:"landing"`
	AutoConnect bool           `json:"auto-connect"`
	Scripted    bool           `json:"scripted"`
	Follow      bool           `json:"follow"`
}

const (
	regionMarker      = "x-region"
	regionNodesMarker = "x-region-nodes"
	nodeMarker        = "x-node"
	frontGroupPrefix  = "x-front:"
)

func IsFrontGroup(name string) bool {
	return strings.HasPrefix(name, frontGroupPrefix)
}

func stripMarkers(raw *config.RawConfig) {
	for _, group := range raw.ProxyGroup {
		delete(group, regionMarker)
		delete(group, regionNodesMarker)
	}
	for _, proxy := range raw.Proxy {
		delete(proxy, nodeMarker)
	}
}

func prependScriptNodes(raw *config.RawConfig, nodes []map[string]any) {
	if len(nodes) == 0 {
		return
	}
	used := make(map[string]bool, len(raw.Proxy)+len(raw.ProxyGroup)+len(protectedProxyNames)+len(nodes)+1)
	for _, name := range protectedProxyNames {
		used[name] = true
	}
	used["GLOBAL"] = true
	for _, proxy := range raw.Proxy {
		if name, ok := proxy["name"].(string); ok {
			used[name] = true
		}
	}
	for _, group := range raw.ProxyGroup {
		if name, ok := groupName(group); ok {
			used[name] = true
		}
	}
	proxies := make([]map[string]any, 0, len(nodes)+len(raw.Proxy))
	for _, node := range nodes {
		name, _ := node["name"].(string)
		if name == "" {
			continue
		}
		proxy := cloneMapping(node)
		delete(proxy, "dialer-proxy")
		proxy["name"] = uniqueProxyName(name, used)
		proxy[nodeMarker] = name
		proxies = append(proxies, proxy)
	}
	raw.Proxy = append(proxies, raw.Proxy...)
}

func cloneMapping(source map[string]any) map[string]any {
	target := make(map[string]any, len(source)+1)
	for key, value := range source {
		target[key] = value
	}
	return target
}

type parseNodesResult struct {
	Proxies     []map[string]any `json:"proxies"`
	Invalid     int              `json:"invalid"`
	Error       string           `json:"error"`
	Unsupported bool             `json:"unsupported,omitempty"`
	Reason      string           `json:"reason,omitempty"`
	Detail      string           `json:"detail,omitempty"`
}

func nodeMappings(value any) []map[string]any {
	switch typed := value.(type) {
	case map[string]any:
		if proxies, ok := typed["proxies"]; ok {
			return nodeMappings(proxies)
		}
		if _, ok := typed["type"]; ok {
			return []map[string]any{typed}
		}
	case []any:
		mappings := make([]map[string]any, 0, len(typed))
		for _, item := range typed {
			if mapping, ok := item.(map[string]any); ok {
				mappings = append(mappings, mapping)
			}
		}
		return mappings
	}
	return nil
}

func parseNodes(text string) ([]map[string]any, int, error) {
	text = invisibleChars.Replace(text)
	if strings.TrimSpace(text) == "" {
		return nil, 0, errors.New("empty content")
	}
	mappings, yamlErr := yamlNodeMappings(text)
	skipped := 0
	if len(mappings) == 0 {
		converted, skippedLines, err := convertShareLinks(text)
		if err != nil {
			var importErr *importError
			specific := errors.As(err, &importErr) && importErr.Reason != importReasonInvalid && importErr.Reason != importReasonNoLinks
			if yamlErr != nil && !specific && !strings.Contains(text, "://") {
				return nil, 0, yamlErr
			}
			return nil, 0, err
		}
		mappings = converted
		skipped = skippedLines
	}
	valid := make([]map[string]any, 0, len(mappings))
	var lastErr error
	for _, mapping := range mappings {
		if !ensureNodeName(mapping) {
			lastErr = errors.New("missing name")
			continue
		}
		delete(mapping, "dialer-proxy")
		if overlay.IsProxy(mapping) {
			if kind, _ := mapping["type"].(string); !outbound.OverlaySupported(kind) {
				lastErr = overlay.ErrUnsupported
				continue
			}
			delete(mapping, "state-dir")
			if err := overlay.Probe(mapping); err != nil {
				lastErr = err
				continue
			}
			valid = append(valid, mapping)
			continue
		}
		if err := checkUnsupportedProxy(mapping); err != nil {
			lastErr = moreSpecificImportError(lastErr, err)
			continue
		}
		proxy, err := adapter.ParseProxy(mapping)
		if err != nil {
			lastErr = moreSpecificImportError(lastErr, err)
			continue
		}
		_ = proxy.Close()
		valid = append(valid, mapping)
	}
	if len(valid) == 0 {
		if lastErr == nil {
			lastErr = errors.New("no proxies found")
		}
		return nil, len(mappings) + skipped, lastErr
	}
	return valid, len(mappings) - len(valid) + skipped, nil
}

func checkUnsupportedProxy(mapping map[string]any) error {
	kind, _ := mapping["type"].(string)
	kind = strings.ToLower(kind)
	network, _ := mapping["network"].(string)
	network = strings.ToLower(network)
	switch kind {
	case "naive":
		if features.NoNaive {
			return &importError{Reason: importReasonUnsupportedTransport, Detail: "naive"}
		}
	case "vmess":
		if network == "xhttp" || network == "quic" {
			return &importError{Reason: importReasonUnsupportedTransport, Detail: "vmess+" + network}
		}
	case "vless":
		switch network {
		case "kcp", "mkcp":
			return &importError{Reason: importReasonUnsupportedTransport, Detail: "vless+kcp"}
		case "quic":
			return &importError{Reason: importReasonUnsupportedTransport, Detail: "vless+quic"}
		}
	case "trojan":
		switch network {
		case "", "tcp", "ws", "grpc":
		default:
			return &importError{Reason: importReasonUnsupportedTransport, Detail: "trojan+" + network}
		}
	case "hysteria2":
		if obfs, _ := mapping["obfs"].(string); obfs != "" {
			switch strings.ToLower(obfs) {
			case "none", "salamander", "gecko", "webrtc":
			default:
				return &importError{Reason: importReasonUnsupportedTransport, Detail: "hysteria2 obfs " + strings.ToLower(obfs)}
			}
		}
	}
	return nil
}

func HandleParseNodes(text string) string {
	result := parseNodesResult{}
	proxies, invalid, err := parseNodes(text)
	result.Proxies = proxies
	result.Invalid = invalid
	if err != nil {
		result.Error = err.Error()
		result.Unsupported = errors.Is(err, overlay.ErrUnsupported)
		var importErr *importError
		if errors.As(err, &importErr) && importErr.Reason != importReasonInvalid {
			result.Reason = importErr.Reason
			result.Detail = importErr.Detail
		}
	}
	data, err := json.Marshal(result)
	if err != nil {
		data, _ = json.Marshal(parseNodesResult{Error: err.Error()})
	}
	return string(data)
}

func groupMembers(group map[string]any) []string {
	items, _ := group["proxies"].([]any)
	members := make([]string, 0, len(items))
	for _, item := range items {
		if name, ok := item.(string); ok {
			members = append(members, name)
		}
	}
	return members
}

func providerDialers(group map[string]any, providers map[string]map[string]any) []string {
	all := group["include-all"] == true || group["include-all-providers"] == true
	use, _ := group["use"].([]any)
	var names []string
	for name, provider := range providers {
		if !all && !slices.Contains(use, any(name)) {
			continue
		}
		override, _ := provider["override"].(map[string]any)
		for _, value := range []any{provider["dialer-proxy"], override["dialer-proxy"]} {
			if dialer, ok := value.(string); ok {
				names = append(names, dialer)
			}
		}
	}
	return names
}

func dialerReach(dialer string, groups map[string]map[string]any, dialers map[string]string, providers map[string]map[string]any) map[string]bool {
	reached := map[string]bool{}
	queue := []string{dialer}
	visit := func(name string) {
		if name != "" && !reached[name] {
			reached[name] = true
			queue = append(queue, name)
		}
	}
	reached[dialer] = true
	for len(queue) > 0 {
		name := queue[0]
		queue = queue[1:]
		group, isGroup := groups[name]
		if !isGroup {
			visit(dialers[name])
			continue
		}
		for _, member := range groupMembers(group) {
			visit(member)
		}
		if includesAllProxies(group) {
			for _, target := range dialers {
				visit(target)
			}
		}
		for _, target := range providerDialers(group, providers) {
			visit(target)
		}
	}
	return reached
}

func groupHasMember(group map[string]any, names ...string) bool {
	for _, member := range groupMembers(group) {
		for _, name := range names {
			if member == name {
				return true
			}
		}
	}
	return false
}

func leadingMembersEnd(members []any, groups map[string]map[string]any, isNode map[string]bool) int {
	for index, member := range members {
		name, _ := member.(string)
		if _, ok := groups[name]; !ok && !isNode[name] && !slices.Contains(protectedProxyNames, name) {
			return index
		}
	}
	return len(members)
}

func matchesGroupFilter(group map[string]any, name string) bool {
	filter, _ := group["filter"].(string)
	if filter == "" {
		return true
	}
	for _, part := range strings.Split(filter, "`") {
		reg, err := utils.CompileRegexp(part, regexp2.None)
		if err != nil {
			continue
		}
		if ok, _ := reg.MatchString(name); ok {
			return true
		}
	}
	return false
}

func isSelectGroup(group map[string]any) bool {
	kind, _ := group["type"].(string)
	return strings.EqualFold(kind, "select")
}

func PatchNodes(raw *config.RawConfig, nodes []PatchNode) {
	patchNodes(raw, nodes)
}

func patchNodes(raw *config.RawConfig, nodes []PatchNode) {
	defer stripMarkers(raw)
	if len(nodes) == 0 {
		return
	}
	used := make(map[string]bool, len(raw.Proxy)+len(raw.ProxyGroup)+len(protectedProxyNames)+len(nodes))
	for _, name := range protectedProxyNames {
		used[name] = true
	}
	used["GLOBAL"] = true
	dialers := map[string]string{}
	proxyNames := make(map[string]bool, len(raw.Proxy)+len(nodes))
	marked := map[string][]map[string]any{}
	for _, proxy := range raw.Proxy {
		name, ok := proxy["name"].(string)
		if !ok {
			continue
		}
		used[name] = true
		proxyNames[name] = true
		if original, ok := proxy[nodeMarker].(string); ok {
			marked[original] = append(marked[original], proxy)
		}
		if dialer, ok := proxy["dialer-proxy"].(string); ok && dialer != "" {
			dialers[name] = dialer
		}
	}
	groups := make(map[string]map[string]any, len(raw.ProxyGroup))
	regionOf := map[string]string{}
	regionGroups := map[string][]string{}
	nodeRegions := map[string][]string{}
	for _, group := range raw.ProxyGroup {
		name, ok := groupName(group)
		if !ok {
			continue
		}
		used[name] = true
		groups[name] = group
		region, _ := group[regionMarker].(string)
		if region == "" {
			continue
		}
		regionOf[name] = region
		regionGroups[region] = append(regionGroups[region], name)
		if !isSelectGroup(group) {
			continue
		}
		members, _ := group[regionNodesMarker].([]any)
		for _, member := range members {
			if node, ok := member.(string); ok {
				nodeRegions[node] = append(nodeRegions[node], name)
			}
		}
	}
	names := make([]string, len(nodes))
	existing := make([]map[string]any, len(nodes))
	renamed := make(map[string]string, len(nodes))
	for index, node := range nodes {
		name, _ := node.Proxy["name"].(string)
		if name == "" {
			continue
		}
		if node.Scripted {
			candidates := marked[name]
			if len(candidates) == 0 {
				continue
			}
			existing[index] = candidates[0]
			marked[name] = candidates[1:]
			names[index], _ = existing[index]["name"].(string)
		} else {
			names[index] = uniqueProxyName(name, used)
		}
		if _, ok := renamed[name]; !ok {
			renamed[name] = names[index]
		}
	}
	isNode := make(map[string]bool, len(nodes))
	for _, name := range names {
		isNode[name] = true
	}
	frontGroups := map[string]string{}
	providerFront := func(front string) string {
		if name, ok := frontGroups[front]; ok {
			return name
		}
		name := uniqueProxyName(frontGroupPrefix+front, used)
		group := map[string]any{
			"name":                  name,
			"type":                  "select",
			"hidden":                true,
			"include-all-providers": true,
			"filter":                "^" + strings.ReplaceAll(regexp.QuoteMeta(front), "`", `\x60`) + "$",
			"empty-fallback":        "REJECT",
		}
		raw.ProxyGroup = append(raw.ProxyGroup, group)
		groups[name] = group
		frontGroups[front] = name
		return name
	}
	for index, node := range nodes {
		name := names[index]
		if name == "" {
			continue
		}
		original, _ := node.Proxy["name"].(string)
		proxy := existing[index]
		scripted := proxy != nil
		if !scripted {
			proxy = cloneMapping(node.Proxy)
			proxy["name"] = name
			delete(proxy, "dialer-proxy")
			if overlay.IsProxy(proxy) {
				delete(proxy, "state-dir")
				if dir, ok := overlay.StateDir(node.ID); ok {
					proxy["state-dir"] = dir
				}
			}
		}
		dialer := ""
		if node.Dialer != "" {
			_, isGroup := groups[node.Dialer]
			switch {
			case isGroup || proxyNames[node.Dialer]:
				dialer = node.Dialer
			case renamed[node.Dialer] != "":
				dialer = renamed[node.Dialer]
			case len(raw.ProxyProvider) > 0:
				dialer = providerFront(node.Dialer)
			default:
				dialer = "REJECT"
			}
		}
		var blocked map[string]bool
		if dialer != "" {
			blocked = dialerReach(dialer, groups, dialers, raw.ProxyProvider)
			if blocked[name] {
				dialer = ""
				blocked = nil
			}
		}
		if dialer != "" {
			proxy["dialer-proxy"] = dialer
			dialers[name] = dialer
		}
		targets := map[string]bool{}
		for _, target := range node.Groups {
			if _, ok := groups[target]; ok && !blocked[target] {
				targets[target] = true
			}
		}
		if node.Beside != "" {
			for current, candidate := range groups {
				if blocked[current] || !isSelectGroup(candidate) {
					continue
				}
				if groupHasMember(candidate, node.Beside) && !groupHasMember(candidate, "REJECT", "REJECT-DROP") {
					targets[current] = true
				}
			}
		}
		if node.Regions {
			for _, current := range nodeRegions[original] {
				if !blocked[current] {
					targets[current] = true
				}
			}
		}
		if !node.Landing {
			for current := range targets {
				region := regionOf[current]
				if region == "" || !isSelectGroup(groups[current]) {
					continue
				}
				for _, peer := range regionGroups[region] {
					if !blocked[peer] {
						targets[peer] = true
					}
				}
			}
		}
		isOverlay := overlay.IsProxy(proxy)
		exclude := "^" + regexp.QuoteMeta(name) + "$"
		for _, group := range raw.ProxyGroup {
			current, ok := groupName(group)
			if !ok {
				continue
			}
			includeAll := includesAllProxies(group)
			switch {
			case scripted && (includeAll || groupHasMember(group, name)):
			case targets[current] && !includeAll:
				members, _ := group["proxies"].([]any)
				index := len(members)
				if isSelectGroup(group) {
					index = leadingMembersEnd(members, groups, isNode)
				}
				group["proxies"] = slices.Insert(members, index, any(name))
			case targets[current] && isSelectGroup(group) && matchesGroupFilter(group, name):
				members, _ := group["proxies"].([]any)
				group["proxies"] = slices.Insert(members, leadingMembersEnd(members, groups, isNode), any(name))
			case node.Follow && includeAll && (!isOverlay || isSelectGroup(group)):
			case !targets[current] && includeAll:
				combineExcludeFilter(group, exclude)
			}
		}
		proxyNames[name] = true
		if !scripted {
			raw.Proxy = append(raw.Proxy, proxy)
		}
	}
}
