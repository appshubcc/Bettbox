package convert

import (
	"encoding/base64"
	"net"
	"net/netip"
	"net/url"
	"strconv"
	"strings"
)

func decodeBase64Loose(value string) ([]byte, bool) {
	value = strings.Join(strings.Fields(value), "")
	if value == "" {
		return nil, false
	}
	trimmed := strings.TrimRight(value, "=")
	if decoded, err := TryDecodeBase64(trimmed); err == nil {
		return decoded, true
	}
	if decoded, err := TryDecodeBase64(value); err == nil {
		return decoded, true
	}
	return nil, false
}

func normalizeBase64Std(value string) string {
	cleaned := strings.ReplaceAll(value, " ", "+")
	if decoded, ok := decodeBase64Loose(cleaned); ok {
		return base64.StdEncoding.EncodeToString(decoded)
	}
	return strings.TrimSpace(value)
}

func isNumericPort(port string) bool {
	if port == "" || len(port) > 5 {
		return false
	}
	n, err := strconv.Atoi(port)
	return err == nil && n > 0 && n <= 65535
}

func hasNumericHostPort(authority string) bool {
	if slash := strings.IndexByte(authority, '/'); slash >= 0 {
		authority = authority[:slash]
	}
	_, port, err := net.SplitHostPort(authority)
	return err == nil && isNumericPort(port)
}

func splitShareLinkAuthority(line string) (scheme, userinfo, hostRest string, hasUser bool) {
	scheme, rest, _ := strings.Cut(line, "://")
	end := strings.IndexAny(rest, "?#")
	head := rest
	if end >= 0 {
		head = rest[:end]
	}
	if at := strings.LastIndexByte(head, '@'); at >= 0 {
		if slash := strings.IndexByte(head, '/'); slash >= 0 && slash < at {
			if hasNumericHostPort(head[:slash]) && !hasNumericHostPort(head[at+1:]) {
				return scheme, "", rest, false
			}
		}
		return scheme, rest[:at], rest[at+1:], true
	}
	return scheme, "", rest, false
}

func decodeShareCredentials(userinfo string) (string, string, bool) {
	if before, after, ok := strings.Cut(userinfo, ":"); ok {
		user, err1 := url.PathUnescape(before)
		pass, err2 := url.PathUnescape(after)
		if err1 == nil && err2 == nil {
			return user, pass, true
		}
	}
	unescaped, err := url.PathUnescape(userinfo)
	if err != nil {
		unescaped = userinfo
	}
	if decoded, ok := decodeBase64Loose(unescaped); ok {
		if user, pass, ok := strings.Cut(string(decoded), ":"); ok {
			return user, pass, true
		}
	}
	return unescaped, "", false
}

func normalizeSSShareLine(line string) string {
	_, userinfo, hostRest, hasUser := splitShareLinkAuthority(line)
	if !hasUser {
		end := strings.IndexAny(hostRest, "?#")
		payload, suffix := hostRest, ""
		if end >= 0 {
			payload, suffix = hostRest[:end], hostRest[end:]
		}
		payload = strings.TrimSuffix(payload, "/")
		if unescaped, err := url.PathUnescape(payload); err == nil {
			payload = unescaped
		}
		decoded, ok := decodeBase64Loose(payload)
		if !ok {
			return line
		}
		plain := string(decoded)
		at := strings.LastIndexByte(plain, '@')
		if at < 0 {
			return line
		}
		userinfo, hostRest = plain[:at], plain[at+1:]+suffix
		method, password, ok := strings.Cut(userinfo, ":")
		if !ok {
			return line
		}
		return "ss://" + url.UserPassword(method, password).String() + "@" + hostRest
	}
	method, password, ok := decodeShareCredentials(userinfo)
	if !ok {
		return line
	}
	return "ss://" + url.UserPassword(method, password).String() + "@" + hostRest
}

func parseSocksOrHTTPShareLine(scheme, line string, names map[string]int) (map[string]any, bool) {
	_, userinfo, hostRest, hasUser := splitShareLinkAuthority(line)
	parseTarget := line
	var username, password string
	if hasUser && userinfo != "" {
		username, password, _ = decodeShareCredentials(userinfo)
		parseTarget = scheme + "://" + hostRest
	}
	link, err := url.Parse(parseTarget)
	if err != nil {
		return nil, false
	}
	if (scheme == "http" || scheme == "https") && !hasUser && ((link.Path != "" && link.Path != "/") || link.RawQuery != "") {
		return nil, false
	}
	server := link.Hostname()
	portStr := link.Port()
	if server == "" || portStr == "" {
		return nil, false
	}
	remarks := link.Fragment
	if remarks == "" {
		remarks = net.JoinHostPort(server, portStr)
	}
	proxyType := scheme
	switch scheme {
	case "socks", "socks5", "socks5h":
		proxyType = "socks5"
	case "http", "https":
		proxyType = "http"
	}
	proxy := map[string]any{
		"name":             uniqueName(names, remarks),
		"type":             proxyType,
		"server":           server,
		"port":             portStr,
		"username":         username,
		"password":         password,
		"skip-cert-verify": true,
	}
	if scheme == "https" {
		proxy["tls"] = true
	}
	return proxy, true
}

func splitCommaList(value string) []string {
	var items []string
	for _, item := range strings.Split(value, ",") {
		if item = strings.TrimSpace(item); item != "" {
			items = append(items, item)
		}
	}
	return items
}

func splitInterfaceAddresses(value string) (string, string) {
	var v4, v6 string
	for _, item := range splitCommaList(value) {
		host := item
		if before, _, ok := strings.Cut(item, "/"); ok {
			host = before
		}
		addr, err := netip.ParseAddr(strings.Trim(host, "[]"))
		if err != nil {
			continue
		}
		if addr.Is4() && v4 == "" {
			v4 = item
		} else if addr.Is6() && v6 == "" {
			v6 = item
		}
	}
	return v4, v6
}

func parseWireGuardReserved(value string) []int {
	value = strings.TrimSpace(value)
	if value == "" {
		return nil
	}
	var out []int
	for _, item := range splitCommaList(value) {
		n, err := strconv.Atoi(item)
		if err != nil || n < 0 || n > 255 {
			out = nil
			break
		}
		out = append(out, n)
	}
	if len(out) > 0 {
		return out
	}
	if decoded, ok := decodeBase64Loose(strings.ReplaceAll(value, " ", "+")); ok {
		for _, b := range decoded {
			out = append(out, int(b))
		}
	}
	return out
}

func shareNodeName(fragment, server, port string) string {
	if fragment != "" {
		return fragment
	}
	if port == "" {
		return server
	}
	return net.JoinHostPort(server, port)
}

func setShareProxyDNS(proxy map[string]any, value string) {
	if servers := splitCommaList(value); len(servers) > 0 {
		proxy["dns"] = servers
		proxy["remote-dns-resolve"] = true
	}
}

func parseTruthyParam(value string) bool {
	ok, _ := strconv.ParseBool(strings.TrimSpace(value))
	return ok
}

func isQueryInsecure(query url.Values) bool {
	return parseTruthyParam(query.Get("insecure")) ||
		parseTruthyParam(query.Get("allowInsecure")) ||
		parseTruthyParam(query.Get("allow_insecure"))
}

func parseECHOpts(value string) map[string]any {
	if strings.TrimSpace(value) == "" {
		return nil
	}
	opts := map[string]any{"enable": true}
	if !strings.Contains(value, ".") && !strings.Contains(value, "://") {
		candidate := strings.ReplaceAll(value, " ", "+")
		if decoded, ok := decodeBase64Loose(candidate); ok && len(decoded) >= 2 {
			opts["config"] = base64.StdEncoding.EncodeToString(decoded)
			return opts
		}
	}
	value = strings.TrimSpace(value)
	domain := value
	if before, _, ok := strings.Cut(value, "+"); ok {
		domain = before
	} else if before, _, ok := strings.Cut(value, " "); ok {
		domain = before
	}
	if domain = strings.TrimSpace(domain); domain != "" && !strings.Contains(domain, "://") {
		opts["query-server-name"] = domain
	}
	return opts
}

func parseWireGuardShareLine(line string, names map[string]int) (map[string]any, bool) {
	scheme, userinfo, hostRest, hasUser := splitShareLinkAuthority(line)
	if !hasUser || userinfo == "" {
		return nil, false
	}
	rawKey, err := url.PathUnescape(userinfo)
	if err != nil {
		rawKey = userinfo
	}
	u, err := url.Parse(scheme + "://" + hostRest)
	if err != nil || u.Hostname() == "" || u.Port() == "" {
		return nil, false
	}
	query := u.Query()
	privateKey := normalizeBase64Std(rawKey)
	publicKey := query.Get("publickey")
	if publicKey == "" {
		publicKey = query.Get("public-key")
	}
	publicKey = normalizeBase64Std(publicKey)
	if privateKey == "" || publicKey == "" {
		return nil, false
	}
	port, err := strconv.Atoi(u.Port())
	if err != nil || port <= 0 {
		return nil, false
	}
	address := query.Get("address")
	if address == "" {
		address = query.Get("ip")
	}
	v4, v6 := splitInterfaceAddresses(address)
	if v4 == "" && v6 == "" {
		return nil, false
	}
	proxy := map[string]any{
		"name":        uniqueName(names, shareNodeName(u.Fragment, u.Hostname(), u.Port())),
		"type":        "wireguard",
		"server":      u.Hostname(),
		"port":        port,
		"private-key": privateKey,
		"public-key":  publicKey,
		"udp":         true,
	}
	if v4 != "" {
		proxy["ip"] = v4
	}
	if v6 != "" {
		proxy["ipv6"] = v6
	}
	psk := query.Get("presharedkey")
	if psk == "" {
		psk = query.Get("psk")
	}
	if psk != "" {
		proxy["pre-shared-key"] = normalizeBase64Std(psk)
	}
	if reserved := parseWireGuardReserved(query.Get("reserved")); len(reserved) > 0 {
		proxy["reserved"] = reserved
	}
	if mtu, err := strconv.Atoi(query.Get("mtu")); err == nil && mtu > 0 {
		proxy["mtu"] = mtu
	}
	setShareProxyDNS(proxy, query.Get("dns"))
	return proxy, true
}

func parseNaiveShareLine(scheme, line string, names map[string]int) (map[string]any, bool) {
	_, userinfo, hostRest, hasUser := splitShareLinkAuthority(line)
	u, err := url.Parse(scheme + "://" + hostRest)
	if err != nil || u.Hostname() == "" {
		return nil, false
	}
	port := 443
	if u.Port() != "" {
		if port, err = strconv.Atoi(u.Port()); err != nil || port <= 0 {
			return nil, false
		}
	}
	protocol := "https"
	if strings.HasSuffix(scheme, "quic") {
		protocol = "quic"
	}
	var username, password string
	if hasUser && userinfo != "" {
		if before, after, ok := strings.Cut(userinfo, ":"); ok {
			username, _ = url.PathUnescape(before)
			password, _ = url.PathUnescape(after)
		} else {
			password, _ = url.PathUnescape(userinfo)
		}
	}
	query := u.Query()
	proxy := map[string]any{
		"name":     uniqueName(names, shareNodeName(u.Fragment, u.Hostname(), strconv.Itoa(port))),
		"type":     "naive",
		"server":   u.Hostname(),
		"port":     port,
		"username": username,
		"password": password,
		"protocol": protocol,
	}
	if sni := query.Get("sni"); sni != "" {
		proxy["sni"] = sni
	}
	if n, err := strconv.Atoi(query.Get("insecure-concurrency")); err == nil && n > 0 {
		proxy["insecure-concurrency"] = n
	}
	if ech := parseECHOpts(query.Get("ech")); ech != nil {
		proxy["ech-opts"] = ech
	}
	return proxy, true
}

func parseMasqueShareLine(line string, names map[string]int) (map[string]any, bool) {
	scheme, userinfo, hostRest, hasUser := splitShareLinkAuthority(line)
	if !hasUser || userinfo == "" {
		return nil, false
	}
	rawKey, err := url.PathUnescape(userinfo)
	if err != nil {
		rawKey = userinfo
	}
	u, err := url.Parse(scheme + "://" + hostRest)
	if err != nil || u.Hostname() == "" || u.Port() == "" {
		return nil, false
	}
	port, err := strconv.Atoi(u.Port())
	if err != nil || port <= 0 {
		return nil, false
	}
	query := u.Query()
	publicKey := query.Get("publickey")
	if publicKey == "" {
		publicKey = query.Get("public-key")
	}
	proxy := map[string]any{
		"name":        uniqueName(names, shareNodeName(u.Fragment, u.Hostname(), u.Port())),
		"type":        "masque",
		"server":      u.Hostname(),
		"port":        port,
		"private-key": normalizeBase64Std(rawKey),
		"public-key":  normalizeBase64Std(publicKey),
		"udp":         true,
	}
	address := query.Get("address")
	if address == "" {
		address = query.Get("ip")
	}
	if v4, v6 := splitInterfaceAddresses(address); v4 != "" || v6 != "" {
		if v4 != "" {
			proxy["ip"] = v4
		}
		if v6 != "" {
			proxy["ipv6"] = v6
		}
	}
	if sni := query.Get("sni"); sni != "" {
		proxy["sni"] = sni
	}
	if uri := query.Get("uri"); uri != "" {
		proxy["uri"] = uri
	}
	if mtu, err := strconv.Atoi(query.Get("mtu")); err == nil && mtu > 0 {
		proxy["mtu"] = mtu
	}
	if isQueryInsecure(query) {
		proxy["skip-cert-verify"] = true
	}
	setShareProxyDNS(proxy, query.Get("dns"))
	return proxy, true
}

func looksLikeUUID(value string) bool {
	if len(value) != 36 {
		return false
	}
	for i, c := range value {
		switch i {
		case 8, 13, 18, 23:
			if c != '-' {
				return false
			}
		default:
			if !strings.ContainsRune("0123456789abcdefABCDEF", c) {
				return false
			}
		}
	}
	return true
}

func normalizeVShareNetwork(network string) string {
	switch strings.ToLower(network) {
	case "raw":
		return "tcp"
	case "splithttp":
		return "xhttp"
	default:
		return strings.ToLower(network)
	}
}

func stringValueAny(value any) string {
	switch v := value.(type) {
	case string:
		return v
	case float64:
		return strconv.FormatFloat(v, 'f', -1, 64)
	case bool:
		return strconv.FormatBool(v)
	default:
		return ""
	}
}

func boolValueAny(value any) bool {
	switch v := value.(type) {
	case bool:
		return v
	case string:
		return parseTruthyParam(v)
	case float64:
		return v != 0
	default:
		return false
	}
}

func cleanALPNValues(alpn any) []string {
	switch v := alpn.(type) {
	case []string:
		kept := make([]string, 0, len(v))
		for _, item := range v {
			if item = strings.TrimSpace(item); item != "" {
				kept = append(kept, item)
			}
		}
		return kept
	case string:
		return splitCommaList(v)
	default:
		return nil
	}
}

func sanitizeProxyALPN(proxy map[string]any) {
	raw, ok := proxy["alpn"]
	if !ok {
		return
	}
	kept := cleanALPNValues(raw)
	if len(kept) == 0 {
		delete(proxy, "alpn")
	} else {
		proxy["alpn"] = kept
	}
}

func buildMKCPOpts(seed, path, header string) map[string]any {
	opts := map[string]any{}
	if seed != "" {
		opts["seed"] = seed
	} else if path != "" {
		opts["seed"] = path
	}
	if header != "" && !strings.EqualFold(header, "none") {
		opts["header"] = header
	}
	if len(opts) == 0 {
		return nil
	}
	return opts
}

func applyCommonTLSCompat(query url.Values, proxy map[string]any) {
	sanitizeProxyALPN(proxy)
	if isQueryInsecure(query) {
		proxy["skip-cert-verify"] = true
	}
	if ech := parseECHOpts(query.Get("ech")); ech != nil {
		proxy["ech-opts"] = ech
	}
}

func firstQueryInt(query url.Values, keys ...string) int {
	for _, key := range keys {
		if value := strings.TrimSpace(query.Get(key)); value != "" {
			if n, err := strconv.Atoi(value); err == nil && n > 0 {
				return n
			}
		}
	}
	return 0
}

func applyVmessJSONCompat(values map[string]any, vmess map[string]any) {
	sanitizeProxyALPN(vmess)
	tlsEnabled, _ := vmess["tls"].(bool)
	if fp := stringValueAny(values["fp"]); fp != "" && tlsEnabled {
		if _, ok := vmess["client-fingerprint"]; !ok {
			vmess["client-fingerprint"] = fp
		}
	}
	if boolValueAny(values["insecure"]) || boolValueAny(values["allowInsecure"]) || boolValueAny(values["allow_insecure"]) {
		vmess["skip-cert-verify"] = true
	}
	if pcs := stringValueAny(values["pcs"]); pcs != "" {
		vmess["fingerprint"] = pcs
	}
	if ech := parseECHOpts(stringValueAny(values["ech"])); ech != nil {
		vmess["ech-opts"] = ech
	}
	if network, _ := vmess["network"].(string); network == "kcp" || network == "mkcp" {
		if opts := buildMKCPOpts(stringValueAny(values["seed"]), stringValueAny(values["path"]), stringValueAny(values["type"])); opts != nil {
			vmess["mkcp-opts"] = opts
		}
	}
}

func applyVShareCompat(query url.Values, scheme string, proxy map[string]any) {
	applyCommonTLSCompat(query, proxy)
	if scheme == "vmess" {
		if network, _ := proxy["network"].(string); network == "kcp" || network == "mkcp" {
			if opts := buildMKCPOpts(query.Get("seed"), query.Get("path"), query.Get("headerType")); opts != nil {
				proxy["mkcp-opts"] = opts
			}
		}
	}
}

func applyTrojanCompat(query url.Values, trojan map[string]any) {
	applyCommonTLSCompat(query, trojan)
	if host := query.Get("host"); host != "" {
		if wsOpts, ok := trojan["ws-opts"].(map[string]any); ok {
			if headers, ok := wsOpts["headers"].(map[string]any); ok && headers["Host"] == nil {
				headers["Host"] = host
			}
		}
	}
	if pbk := query.Get("pbk"); pbk != "" {
		realityOpts := map[string]any{
			"public-key": pbk,
			"short-id":   query.Get("sid"),
		}
		if value := query.Get("support-x25519mlkem768"); value != "" {
			if enabled, err := strconv.ParseBool(value); err == nil {
				realityOpts["support-x25519mlkem768"] = enabled
			}
		}
		trojan["reality-opts"] = realityOpts
	}
}

func applyHysteria2Compat(scheme string, query url.Values, hysteria2 map[string]any) {
	applyCommonTLSCompat(query, hysteria2)
	if _, ok := hysteria2["ports"]; !ok {
		if mport := strings.ReplaceAll(strings.TrimSpace(query.Get("mport")), ":", "-"); mport != "" {
			hysteria2["ports"] = mport
		}
	}
	if n := firstQueryInt(query, "obfs-min-packet-size", "minPacketSize"); n > 0 {
		hysteria2["obfs-min-packet-size"] = n
	}
	if n := firstQueryInt(query, "obfs-max-packet-size", "maxPacketSize"); n > 0 {
		hysteria2["obfs-max-packet-size"] = n
	}
	if strings.HasSuffix(scheme, "+http") {
		if realm, ok := hysteria2["realm-opts"].(map[string]any); ok {
			if serverURL, ok := realm["server-url"].(string); ok {
				realm["server-url"] = "http://" + strings.TrimPrefix(serverURL, "https://")
			}
		}
	}
}

func applyTuicCompat(query url.Values, tuic map[string]any) {
	applyCommonTLSCompat(query, tuic)
	if token, _ := tuic["token"].(string); token != "" {
		if id, password, ok := strings.Cut(token, ":"); ok && looksLikeUUID(id) {
			delete(tuic, "token")
			tuic["uuid"] = id
			tuic["password"] = password
		}
	}
}

func applyAnyTLSCompat(query url.Values, anytls map[string]any) {
	applyCommonTLSCompat(query, anytls)
}
