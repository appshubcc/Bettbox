package config

import (
	"bytes"

	"github.com/metacubex/mihomo/common/yaml"
)

const (
	splitProxiesMinBytes  = 1 << 20
	splitProxiesChunkSize = 512
)

var proxiesKey = []byte("proxies:")

func isProxiesKeyLine(line []byte) bool {
	return bytes.HasPrefix(line, proxiesKey) && (len(line) == len(proxiesKey) || line[len(proxiesKey)] == ' ' || line[len(proxiesKey)] == '\t')
}

func isYAMLSpace(line []byte, i int) bool {
	return i >= len(line) || line[i] == ' ' || line[i] == '\t'
}

func isFlowIndicator(c byte) bool {
	return c == ',' || c == '[' || c == ']' || c == '{' || c == '}'
}

func isDocumentMarker(line []byte) bool {
	return (bytes.HasPrefix(line, []byte("---")) || bytes.HasPrefix(line, []byte("..."))) && isYAMLSpace(line, 3)
}

func isBlockScalarHeader(rest []byte) bool {
	i := 0
	for i < len(rest) && (rest[i] == '+' || rest[i] == '-' || rest[i] >= '0' && rest[i] <= '9') {
		i++
	}
	tail := bytes.TrimLeft(rest[i:], " \t")
	return len(tail) == 0 || tail[0] == '#' && len(tail) < len(rest)-i
}

func lexYAMLLine(line []byte, from int) (closed bool, scalarCol int) {
	var quote byte
	flow, keyCol := 0, from
	afterClose := false
	valueStart := true
	for i := from; i < len(line); i++ {
		c := line[i]
		switch quote {
		case '"':
			if c == '\\' {
				i++
			} else if c == '"' {
				quote, afterClose = 0, true
			}
			continue
		case '\'':
			if c == '\'' {
				if i+1 < len(line) && line[i+1] == '\'' {
					i++
				} else {
					quote, afterClose = 0, true
				}
			}
			continue
		}
		if c == ' ' || c == '\t' {
			continue
		}
		if c == '#' && (i == 0 || line[i-1] == ' ' || line[i-1] == '\t') {
			break
		}
		adjacent := afterClose
		afterClose = false
		if valueStart {
			switch {
			case c == '&' || c == '!':
				for i+1 < len(line) && !isYAMLSpace(line, i+1) && (flow == 0 || !isFlowIndicator(line[i+1])) {
					i++
				}
				continue
			case c == '-' && flow == 0 && isYAMLSpace(line, i+1):
				continue
			case (c == '|' || c == '>') && flow == 0 && isBlockScalarHeader(line[i+1:]):
				return true, keyCol
			}
			valueStart = false
			if flow == 0 {
				keyCol = i
			}
			if c == '"' || c == '\'' {
				quote = c
				continue
			}
			if c == '{' || c == '[' {
				flow++
				valueStart = true
				continue
			}
		}
		if flow > 0 {
			switch c {
			case '{', '[':
				flow++
				valueStart = true
			case '}', ']':
				flow--
				afterClose = true
			case ',':
				valueStart = true
			case ':':
				valueStart = isYAMLSpace(line, i+1) || isFlowIndicator(line[i+1]) || adjacent
			}
			continue
		}
		if c == ':' && isYAMLSpace(line, i+1) {
			valueStart = true
		}
	}
	return quote == 0 && flow == 0, -1
}

func ScanProxyItems(buf []byte) (start, end int, items []int, ok bool) {
	start, end, indent, scalarCol := -1, -1, -1, -1
	leading, docStart := true, false
	if bytes.Contains(buf, []byte("\u0085")) || bytes.Contains(buf, []byte("\u2028")) || bytes.Contains(buf, []byte("\u2029")) {
		return -1, -1, nil, false
	}
	for offset := 0; offset < len(buf); {
		lineStart := offset
		line := buf[offset:]
		if next := bytes.IndexByte(line, '\n'); next >= 0 {
			line, offset = line[:next], offset+next+1
		} else {
			offset = len(buf)
		}
		line = bytes.TrimRight(line, " \t\r")
		if bytes.IndexByte(line, '\r') >= 0 {
			return -1, -1, nil, false
		}
		trimmed := bytes.TrimLeft(line, " ")
		depth := len(line) - len(trimmed)
		if scalarCol >= 0 {
			if len(trimmed) == 0 || depth > scalarCol {
				continue
			}
			scalarCol = -1
		}
		if len(trimmed) == 0 || trimmed[0] == '#' {
			continue
		}
		if trimmed[0] == '\t' {
			return -1, -1, nil, false
		}
		if depth == 0 && (line[0] == '%' || isDocumentMarker(line)) {
			if leading && !docStart && (line[0] == '%' || line[0] == '-' && len(bytes.TrimLeft(line[3:], " \t")) == 0) {
				docStart = line[0] == '-'
				continue
			}
			return -1, -1, nil, false
		}
		if leading && depth > 0 {
			return -1, -1, nil, false
		}
		leading = false
		if depth == 0 && bytes.HasPrefix(line, proxiesKey) && !isProxiesKeyLine(line) {
			return -1, -1, nil, false
		}
		if start >= 0 && end < 0 && depth == 0 && isProxiesKeyLine(line) {
			return -1, -1, nil, false
		}
		var closed bool
		if closed, scalarCol = lexYAMLLine(line, depth); !closed {
			return -1, -1, nil, false
		}
		item := trimmed[0] == '-' && isYAMLSpace(trimmed, 1)
		keyLine := !item && bytes.IndexByte(line, ':') >= 0 && bytes.IndexByte([]byte("{[]},&*!|>%@`?:-"), line[0]) < 0
		if start < 0 || end >= 0 {
			if depth == 0 && !keyLine && !item {
				return -1, -1, nil, false
			}
			if depth == 0 && isProxiesKeyLine(line) {
				if end >= 0 {
					return -1, -1, nil, false
				}
				if value := bytes.TrimLeft(line[len(proxiesKey):], " \t"); len(value) > 0 && value[0] != '#' {
					return -1, -1, nil, false
				}
				start = lineStart
			}
			continue
		}
		if indent < 0 {
			if !item {
				if depth != 0 || !keyLine {
					return -1, -1, nil, false
				}
				end = lineStart
				continue
			}
			indent = depth
		}
		if depth == indent && item {
			items = append(items, lineStart)
		} else if depth == 0 {
			if !keyLine {
				return -1, -1, nil, false
			}
			end = lineStart
		} else if depth < indent {
			return -1, -1, nil, false
		}
	}
	if start < 0 {
		return -1, -1, nil, !bytes.Contains(buf, []byte("proxies"))
	}
	if end < 0 {
		end = len(buf)
	}
	return start, end, items, true
}

func unmarshalSplitProxies(buf []byte) (*RawConfig, bool) {
	if len(buf) < splitProxiesMinBytes {
		return nil, false
	}
	start, end, items, ok := ScanProxyItems(buf)
	if !ok || len(items) == 0 || end-items[0] < splitProxiesMinBytes {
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
	for first := 0; first < len(items); first += splitProxiesChunkSize {
		chunkEnd := end
		if last := first + splitProxiesChunkSize; last < len(items) {
			chunkEnd = items[last]
		}
		want := len(items) - first
		if want > splitProxiesChunkSize {
			want = splitProxiesChunkSize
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
