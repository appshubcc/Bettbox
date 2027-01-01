package profile

import (
	"bytes"
	"cmp"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"net"
	"net/url"
	"regexp"
	"slices"
	"strconv"
	"strings"

	"github.com/metacubex/mihomo/common/convert"
	"github.com/metacubex/mihomo/common/yaml"
)

const (
	importReasonFullConfig           = "full_config"
	importReasonSubscriptionURL      = "subscription_url"
	importReasonInnerFormat          = "inner_format"
	importReasonUnsupportedScheme    = "unsupported_scheme"
	importReasonUnsupportedTransport = "unsupported_transport"
	importReasonInvalid              = "invalid_link"
	importReasonNoLinks              = "no_links"
)

type importError struct {
	Reason string
	Detail string
	err    error
}

func (e *importError) Error() string {
	switch e.Reason {
	case importReasonFullConfig:
		return "full client config"
	case importReasonSubscriptionURL:
		return "subscription url"
	case importReasonInnerFormat:
		return "internal client link format"
	case importReasonUnsupportedScheme:
		return fmt.Sprintf("unsupported share link: %s://", e.Detail)
	case importReasonUnsupportedTransport:
		return fmt.Sprintf("unsupported transport: %s", e.Detail)
	case importReasonNoLinks:
		return "no proxies found"
	}
	if e.err != nil {
		return e.err.Error()
	}
	return "invalid share link"
}

func (e *importError) Unwrap() error { return e.err }

var (
	invisibleChars   = strings.NewReplacer("\u200b", "", "\u2060", "", "\ufeff", "", "\u00a0", " ")
	yamlKeyPrefix    = regexp.MustCompile(`^[A-Za-z][\w-]*\s*[:：]\s*`)
	shareLinkStart   = regexp.MustCompile(`(?i)(?:vless|vmess|ssr?|trojan|tuic|anytls|mierus|(?:hysteria2?|hy2)(?:\+realm(?:\+http)?)?|socks5h?|socks|wireguard|wg|masque|naive\+(?:https|quic)|v2rayn|nekoray|nekobox|shadowrocket|clash|mihomo|sing-?box)://`)
	shareLinkGap     = regexp.MustCompile(`[ \t]+(` + shareLinkStart.String() + `)`)
	tlsLinkSchemes   = []string{"vless", "vmess", "trojan", "tuic", "hysteria2", "hy2", "anytls"}
	importReasonRank = map[string]int{
		importReasonFullConfig:           6,
		importReasonSubscriptionURL:      5,
		importReasonInnerFormat:          4,
		importReasonUnsupportedScheme:    3,
		importReasonUnsupportedTransport: 2,
		importReasonInvalid:              1,
		importReasonNoLinks:              0,
	}
)

func fixYamlKey(content string) string {
	match := yamlKeyPrefix.FindString(content)
	rest := content[len(match):]
	if match == "" || strings.HasPrefix(rest, ":") || strings.HasPrefix(rest, "//") {
		return content
	}
	key := strings.TrimRight(match, " \t:：")
	if rest == "" {
		return key + ":"
	}
	return key + ": " + rest
}

func rebaseYaml(text string) string {
	var lines []string
	base, list := -1, false
	for _, line := range strings.Split(text, "\n") {
		content := strings.TrimLeft(line, " \t\u3000")
		lead := line[:len(line)-len(content)]
		indent := len(lead) + strings.Count(lead, "\t") - strings.Count(lead, "\u3000")
		content = strings.TrimRight(content, " \t\r")
		if content == "" || content[0] == '#' || strings.HasPrefix(content, "```") || (lines == nil && content == "proxies:") {
			continue
		}
		head, dash := strings.CutPrefix(content+" ", "- ")
		if dash {
			content = "- " + fixYamlKey(strings.TrimSpace(head))
		} else {
			content = fixYamlKey(content)
		}
		if lines == nil || dash && list && (base < 0 || indent < base || strings.HasPrefix(content, "- name:")) {
			lines, list, base = append(lines, content), dash, -1
			continue
		}
		if base < 0 {
			base = indent
		}
		pad := max(indent-base, 0)
		if list {
			pad += 2
		}
		lines = append(lines, strings.Repeat(" ", pad)+content)
	}
	return strings.Join(lines, "\n")
}

func yamlNodeMappings(text string) ([]map[string]any, error) {
	var firstErr error
	for _, source := range []string{text, rebaseYaml(text)} {
		var decoded any
		if err := yaml.Unmarshal([]byte(source), &decoded); err != nil {
			firstErr = cmp.Or(firstErr, err)
			continue
		}
		if mappings := nodeMappings(decoded); len(mappings) > 0 {
			return mappings, nil
		}
	}
	return nil, firstErr
}

func isTruthy(value string) bool {
	ok, _ := strconv.ParseBool(value)
	return ok
}

func normalizeShareLink(link string) (string, url.Values) {
	scheme, rest, _ := strings.Cut(link, "://")
	scheme = strings.ToLower(scheme)
	if !slices.Contains(tlsLinkSchemes, scheme) {
		return link, nil
	}
	end := strings.IndexAny(rest, "?#")
	if end < 0 {
		end = len(rest)
	}
	method := ""
	if authority := strings.TrimSuffix(rest[:end], "/"); !strings.Contains(authority, "@") {
		if unescaped, err := url.PathUnescape(authority); err == nil {
			authority = unescaped
		}
		decoded, err := convert.TryDecodeBase64(authority)
		if err != nil {
			return link, nil
		}
		if scheme == "vmess" && bytes.HasPrefix(bytes.TrimSpace(decoded), []byte("{")) {
			var payload map[string]any
			if json.Unmarshal(decoded, &payload) == nil {
				if _, ok := payload["ps"].(string); !ok {
					payload["ps"] = ""
					decoded, _ = json.Marshal(payload)
				}
			}
			return "vmess://" + base64.StdEncoding.EncodeToString(decoded), nil
		}
		at := bytes.LastIndexByte(decoded, '@')
		if at < 0 {
			return link, nil
		}
		userinfo := string(decoded[:at])
		if before, after, ok := strings.Cut(userinfo, ":"); ok {
			method, userinfo = before, after
		}
		link = scheme + "://" + userinfo + "@" + string(decoded[at+1:]) + rest[end:]
	}
	u, err := url.Parse(link)
	if err != nil {
		return link, nil
	}
	query := u.Query()
	fill := func(key, value string) {
		if query.Get(key) == "" && value != "" {
			query.Set(key, value)
		}
	}
	fill("sni", query.Get("peer"))
	if scheme == "vless" || scheme == "vmess" || scheme == "trojan" {
		obfsParam := query.Get("obfsParam")
		var headers struct{ Host string }
		if json.Unmarshal([]byte(obfsParam), &headers) == nil {
			obfsParam = headers.Host
		}
		fill("host", obfsParam)
		switch obfs := strings.ToLower(query.Get("obfs")); obfs {
		case "", "none":
		case "websocket":
			fill("type", "ws")
		case "http":
			fill("type", "tcp")
			fill("headerType", "http")
		default:
			fill("type", obfs)
		}
		if query.Get("type") == "grpc" {
			fill("serviceName", query.Get("path"))
		}
		if query.Get("pbk") != "" {
			fill("security", "reality")
		} else if isTruthy(query.Get("tls")) {
			fill("security", "tls")
		}
		if scheme == "vless" && query.Get("xtls") == "2" {
			fill("flow", "xtls-rprx-vision")
		}
		if scheme == "vmess" {
			fill("encryption", method)
		}
	}
	u.Fragment = cmp.Or(u.Fragment, query.Get("remarks"), query.Get("remark"))
	u.RawQuery = query.Encode()
	return u.String(), query
}

func moreSpecificImportError(current, next error) error {
	var a, b *importError
	if !errors.As(next, &b) {
		if current == nil {
			return next
		}
		return current
	}
	if !errors.As(current, &a) || importReasonRank[b.Reason] > importReasonRank[a.Reason] {
		return next
	}
	return current
}

func stripJSONLineComments(text string) string {
	var out strings.Builder
	out.Grow(len(text))
	inString := false
	escaped := false
	for i := 0; i < len(text); i++ {
		c := text[i]
		if inString {
			out.WriteByte(c)
			if escaped {
				escaped = false
			} else if c == '\\' {
				escaped = true
			} else if c == '"' {
				inString = false
			}
			continue
		}
		if c == '"' {
			inString = true
			out.WriteByte(c)
			continue
		}
		if c == '/' && i+1 < len(text) && text[i+1] == '/' {
			for i < len(text) && text[i] != '\n' {
				i++
			}
			if i < len(text) {
				out.WriteByte('\n')
			}
			continue
		}
		out.WriteByte(c)
	}
	return out.String()
}

func looksLikeFullConfig(text string) bool {
	trimmed := strings.TrimSpace(text)
	if strings.HasPrefix(trimmed, "```") {
		if nl := strings.IndexByte(trimmed, '\n'); nl >= 0 {
			trimmed = strings.TrimSpace(trimmed[nl+1:])
			trimmed = strings.TrimSpace(strings.TrimSuffix(trimmed, "```"))
		}
	}
	candidate := trimmed
	if !strings.HasPrefix(candidate, "{") || !json.Valid([]byte(candidate)) {
		candidate = strings.TrimSpace(stripJSONLineComments(candidate))
		if !strings.HasPrefix(candidate, "{") || !json.Valid([]byte(candidate)) {
			return false
		}
	}
	var payload map[string]any
	if json.Unmarshal([]byte(candidate), &payload) != nil {
		return false
	}
	for _, key := range []string{"outbounds", "inbounds", "routing", "outbound"} {
		if _, ok := payload[key]; ok {
			return true
		}
	}
	return false
}

func isInnerFormatScheme(scheme string) bool {
	switch scheme {
	case "v2rayn", "nekoray", "nekobox", "shadowrocket":
		return true
	}
	return false
}

func isSubscriptionURL(scheme, link string) bool {
	switch scheme {
	case "clash", "mihomo", "sing-box", "singbox":
		return true
	case "http", "https":
		u, err := url.Parse(link)
		if err != nil || u.Hostname() == "" {
			return false
		}
		if u.Port() == "" {
			return true
		}
		return u.User == nil && ((u.Path != "" && u.Path != "/") || u.RawQuery != "")
	}
	return false
}

func supportedShareScheme(scheme string) bool {
	switch scheme {
	case "hysteria", "hysteria2", "hy2", "hysteria2+realm", "hy2+realm", "hysteria2+realm+http", "hy2+realm+http",
		"tuic", "trojan", "vless", "vmess", "ss", "ssr", "socks", "socks5", "socks5h", "http", "https",
		"anytls", "mierus", "wireguard", "wg", "naive+https", "naive+quic", "masque", "tsubasa":
		return true
	}
	return false
}

func isSchemeByte(c byte) bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '+' || c == '-' || c == '.'
}

func extractShareScheme(line string) (string, string, bool) {
	idx := strings.Index(line, "://")
	if idx <= 0 {
		return "", line, false
	}
	start := idx
	for start > 0 && isSchemeByte(line[start-1]) {
		start--
	}
	if start == idx {
		return "", line, false
	}
	first := line[start]
	if !((first >= 'a' && first <= 'z') || (first >= 'A' && first <= 'Z')) {
		return "", line, false
	}
	return strings.ToLower(line[start:idx]), line[start:], true
}

func convertShareLine(line string) ([]map[string]any, bool, error) {
	scheme, extracted, ok := extractShareScheme(line)
	if !ok {
		return nil, false, &importError{Reason: importReasonNoLinks}
	}
	countable := extracted == line || (scheme != "http" && scheme != "https")
	if isSubscriptionURL(scheme, extracted) {
		return nil, countable, &importError{Reason: importReasonSubscriptionURL}
	}
	if isInnerFormatScheme(scheme) {
		return nil, countable, &importError{Reason: importReasonInnerFormat}
	}
	link, query := normalizeShareLink(extracted)
	if scheme == "trojan" && query != nil {
		if network := strings.ToLower(query.Get("type")); (network == "" || network == "tcp" || network == "raw") && strings.EqualFold(query.Get("headerType"), "http") {
			return nil, countable, &importError{Reason: importReasonUnsupportedTransport, Detail: "trojan+tcp-http"}
		}
	}
	converted, err := convert.ConvertsV2Ray([]byte(link))
	if err != nil {
		if !supportedShareScheme(scheme) {
			return nil, countable, &importError{Reason: importReasonUnsupportedScheme, Detail: scheme}
		}
		return nil, countable, &importError{Reason: importReasonInvalid, err: err}
	}
	return converted, countable, nil
}

func convertShareLinks(text string) ([]map[string]any, int, error) {
	if looksLikeFullConfig(text) {
		return nil, 0, &importError{Reason: importReasonFullConfig}
	}
	data := []byte(text)
	if decoded, err := convert.TryDecodeBase64(strings.Join(strings.Fields(text), "")); err == nil {
		data = decoded
	}
	var proxies []map[string]any
	var lastErr error
	skipped := 0
	for _, line := range strings.Split(shareLinkGap.ReplaceAllString(string(data), "\n$1"), "\n") {
		if loc := shareLinkStart.FindStringIndex(line); loc != nil {
			line = line[loc[0]:]
		}
		if line = strings.TrimSpace(line); line == "" {
			continue
		}
		converted, countable, err := convertShareLine(line)
		if err != nil {
			if countable {
				skipped++
			}
			lastErr = moreSpecificImportError(lastErr, err)
			continue
		}
		proxies = append(proxies, converted...)
	}
	if len(proxies) == 0 {
		if lastErr == nil {
			lastErr = errors.New("no proxies found")
		}
		return nil, skipped, lastErr
	}
	return proxies, skipped, nil
}

func ensureNodeName(mapping map[string]any) bool {
	if name, _ := mapping["name"].(string); strings.TrimSpace(name) != "" {
		return true
	}
	server, _ := mapping["server"].(string)
	if server = strings.TrimSpace(server); server == "" {
		return false
	}
	mapping["name"] = server
	if port := mapping["port"]; port != nil && port != "" {
		mapping["name"] = net.JoinHostPort(server, fmt.Sprint(port))
	}
	return true
}
