package profile

import (
	"bufio"
	"bytes"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"os"
	"sort"
	"testing"
	"unicode/utf8"
)

func diffFuncs() map[string]func([]byte) []byte {
	return map[string]func([]byte) []byte{"tabs": patchYamlTabs, "geodata": patchGeodataMode, "shortid": PatchYamlShortID}
}

func minimizeRunes(input []string, differs func([]string) bool) []string {
	cur := input
	for changed := true; changed; {
		changed = false
		for size := len(cur) / 2; size >= 1; size /= 2 {
			for i := 0; i+size <= len(cur); {
				cand := append(append([]string{}, cur[:i]...), cur[i+size:]...)
				if len(cand) > 0 && differs(cand) {
					cur, changed = cand, true
				} else {
					i += size
				}
			}
		}
	}
	return cur
}

func TestMinimizeRegexDiffs(t *testing.T) {
	path := os.Getenv("DIFF_INPUT")
	if path == "" {
		t.Skip("DIFF_INPUT not set")
	}
	file, err := os.Open(path)
	if err != nil {
		t.Fatal(err)
	}
	defer file.Close()
	ref := dartReference(t)
	funcs := diffFuncs()
	seen := map[string]int{}
	scanner := bufio.NewScanner(file)
	scanner.Buffer(make([]byte, 1<<20), 1<<24)
	limit := 400
	stride := 1
	if v := os.Getenv("DIFF_STRIDE"); v != "" {
		fmt.Sscan(v, &stride)
	}
	line := 0
	for scanner.Scan() && limit > 0 {
		line++
		if line%stride != 0 {
			continue
		}
		var entry struct{ Target, Input string }
		if json.Unmarshal(scanner.Bytes(), &entry) != nil {
			continue
		}
		raw, _ := base64.StdEncoding.DecodeString(entry.Input)
		fn := funcs[entry.Target]
		if fn == nil || !utf8.Valid(raw) {
			continue
		}
		var runes []string
		for _, r := range string(raw) {
			runes = append(runes, string(r))
		}
		join := func(rs []string) []byte {
			var b bytes.Buffer
			for _, r := range rs {
				b.WriteString(r)
			}
			return b.Bytes()
		}
		differs := func(rs []string) bool {
			in := join(rs)
			return !bytes.Equal(fn(in), ref.call(t, entry.Target, in))
		}
		if !differs(runes) {
			continue
		}
		limit--
		min := join(minimizeRunes(runes, differs))
		seen[fmt.Sprintf("%s\t%q\t%q\t%q", entry.Target, min, fn(min), ref.call(t, entry.Target, min))]++
	}
	keys := make([]string, 0, len(seen))
	for k := range seen {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	out, _ := os.Create(os.Getenv("DIFF_OUTPUT"))
	defer out.Close()
	for _, k := range keys {
		fmt.Fprintf(out, "%d\t%s\n", seen[k], k)
	}
}
