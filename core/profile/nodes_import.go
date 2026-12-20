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

var (
	invisibleChars = strings.NewReplacer("\u200b", "", "\u2060", "", "\ufeff", "", "\u00a0", " ")
	yamlKeyPrefix  = regexp.MustCompile(`^[A-Za-z][\w-]*\s*[:：]\s*`)
	shareLinkStart = regexp.MustCompile(`(?i)(?:vless|vmess|ssr?|trojan|tuic|anytls|mierus|hysteria2?|hy2)(?:\+realm)?://`)
	shareLinkGap   = regexp.MustCompile(`[ \t]+(` + shareLinkStart.String() + `)`)
	tlsLinkSchemes = []string{"vless", "vmess", "trojan", "tuic", "hysteria2", "hy2", "anytls"}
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

func convertShareLinks(text string) ([]map[string]any, error) {
	data := []byte(text)
	if decoded, err := convert.TryDecodeBase64(strings.Join(strings.Fields(text), "")); err == nil {
		data = decoded
	}
	var proxies []map[string]any
	lastErr := errors.New("no proxies found")
	for _, line := range strings.Split(shareLinkGap.ReplaceAllString(string(data), "\n$1"), "\n") {
		if loc := shareLinkStart.FindStringIndex(line); loc != nil {
			line = line[loc[0]:]
		}
		if line = strings.TrimSpace(line); line == "" {
			continue
		}
		link, query := normalizeShareLink(line)
		converted, err := convert.ConvertsV2Ray([]byte(link))
		if err != nil {
			lastErr = err
			continue
		}
		insecure := isTruthy(query.Get("insecure")) || isTruthy(query.Get("allowInsecure")) || isTruthy(query.Get("allow_insecure"))
		for _, proxy := range converted {
			if insecure {
				proxy["skip-cert-verify"] = true
			}
			opts, _ := proxy["ws-opts"].(map[string]any)
			if headers, _ := opts["headers"].(map[string]any); headers != nil && headers["Host"] == nil && query.Get("host") != "" {
				headers["Host"] = query.Get("host")
			}
		}
		proxies = append(proxies, converted...)
	}
	if len(proxies) == 0 {
		return nil, lastErr
	}
	return proxies, nil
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
