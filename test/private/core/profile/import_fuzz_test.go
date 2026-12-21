package profile

import (
	"bytes"
	"compress/flate"
	"compress/gzip"
	"compress/zlib"
	"encoding/json"
	"os"
	"path/filepath"
	"reflect"
	"runtime"
	"strings"
	"sync"
	"testing"

	"github.com/metacubex/mihomo/component/age"
)

func fuzzCompress(kind string, data []byte) []byte {
	var buffer bytes.Buffer
	var writer interface {
		Write([]byte) (int, error)
		Close() error
	}
	switch kind {
	case "gzip":
		writer, _ = gzip.NewWriterLevel(&buffer, gzip.BestCompression)
	case "zlib":
		writer, _ = zlib.NewWriterLevel(&buffer, zlib.BestCompression)
	default:
		writer, _ = flate.NewWriter(&buffer, flate.BestCompression)
	}
	_, _ = writer.Write(data)
	_ = writer.Close()
	return buffer.Bytes()
}

func bombSeeds() [][]byte {
	zeros := bytes.Repeat([]byte{'a'}, 80<<20)
	one := fuzzCompress("gzip", zeros)
	two := fuzzCompress("gzip", one)
	three := fuzzCompress("gzip", two)
	small := fuzzCompress("gzip", bytes.Repeat([]byte("proxies: []\n"), 1000))
	return [][]byte{
		one, two, three,
		fuzzCompress("gzip", fuzzCompress("zlib", small)),
		fuzzCompress("flate", small),
		fuzzCompress("zlib", fuzzCompress("gzip", small)),
		fuzzCompress("gzip", fuzzCompress("gzip", fuzzCompress("gzip", fuzzCompress("gzip", fuzzCompress("gzip", []byte("mode: rule\n")))))),
		append(fuzzCompress("gzip", []byte("a: 1\n")), fuzzCompress("gzip", []byte("b: 2\n"))...),
		[]byte("proxies: []\n"),
	}
}

var (
	bombOnce  sync.Once
	bombCache [][]byte
)

func FuzzDecompressProfile(f *testing.F) {
	bombOnce.Do(func() { bombCache = bombSeeds() })
	for i, seed := range bombCache {
		f.Add(seed, uint8(i))
	}
	f.Fuzz(func(t *testing.T, data []byte, flags uint8) {
		var encodings []string
		if flags&1 != 0 {
			encodings = append(encodings, "gzip")
		}
		if flags&2 != 0 {
			encodings = append(encodings, "Deflate")
		}
		if flags&4 != 0 {
			encodings = append(encodings, "br, x-gzip")
		}
		var before, after runtime.MemStats
		runtime.ReadMemStats(&before)
		out := decompressProfile(data, encodings)
		runtime.ReadMemStats(&after)
		if !bytes.Equal(out, data) && len(out) > maxDecompressedProfileBytes {
			t.Fatalf("decompressed %d bytes", len(out))
		}
		if alloc := after.TotalAlloc - before.TotalAlloc; alloc > 4*(maxDecompressedProfileBytes*3+uint64(len(data))) {
			t.Fatalf("allocated %d bytes for %d input bytes", alloc, len(data))
		}
	})
}

func jsonEquivalent(a, b []byte) bool {
	var x, y any
	if json.Unmarshal(bytes.TrimPrefix(a, []byte("\xef\xbb\xbf")), &x) != nil {
		return false
	}
	if json.Unmarshal(bytes.TrimPrefix(b, []byte("\xef\xbb\xbf")), &y) != nil {
		return false
	}
	return reflect.DeepEqual(x, y)
}

func FuzzImportPatches(f *testing.F) {
	addRegexSeeds(f)
	f.Add([]byte(`{"a":"http:\/\/x\/y","b":["\\\/",1]}`))
	f.Add([]byte("\xef\xbb\xbf{\"proxies\":[{\"name\":\"a\\/b\",\"type\":\"ss\"}]}"))
	f.Add([]byte(`"\/"`))
	f.Fuzz(func(t *testing.T, data []byte) {
		in := append([]byte(nil), data...)
		slash := patchJsonSlashEscapes(in)
		if !bytes.Equal(in, data) {
			t.Fatal("patchJsonSlashEscapes mutated input")
		}
		if !bytes.Equal(slash, data) && !jsonEquivalent(slash, data) {
			t.Fatalf("slash patch changed JSON meaning: %q -> %q", data, slash)
		}
		tabs := patchYamlTabs(slash)
		if bytes.IndexByte(data, '\t') < 0 && !bytes.Equal(tabs, slash) {
			t.Fatal("tab patch changed tab-free content")
		}
		_ = PatchYamlShortID(tabs)
		_ = patchGeodataMode(tabs)
		_ = replaceInvalidUTF8(data)
	})
}

var (
	ageOnce   sync.Once
	ageSecret string
	agePublic string
)

func ageKeys(t *testing.T) (string, string) {
	ageOnce.Do(func() {
		ageSecret, agePublic, _ = age.GenX25519KeyPair()
	})
	if ageSecret == "" {
		t.Fatal("no age key")
	}
	return ageSecret, agePublic
}

func FuzzDecryptProfile(f *testing.F) {
	secret, public, _ := age.GenX25519KeyPair()
	ageOnce.Do(func() { ageSecret, agePublic = secret, public })
	for _, plain := range []string{"proxies: []\n", "mode: rule\nproxies:\n  - {name: a, type: ss, server: 1.1.1.1, port: 1, cipher: aes-128-gcm, password: x}\n", "\xff\xfe bad utf8"} {
		if enc, err := age.EncryptBytes([]byte(plain), agePublic); err == nil {
			f.Add(enc)
		}
	}
	f.Add([]byte(age.FileHeader + "\n\n" + strings.Repeat("A", 64) + "\n-----END AGE ENCRYPTED FILE-----\n"))
	f.Fuzz(func(t *testing.T, data []byte) {
		secret, _ := ageKeys(t)
		out := decryptProfile(data, secret)
		if out != nil && len(out) > 3*len(data) {
			t.Fatalf("decrypted %d bytes from %d", len(out), len(data))
		}
		if out != nil && !bytesValidUTF8(out) {
			t.Fatal("decrypted output is not valid UTF-8")
		}
		if out, err := parseProviderContent(data, secret); err == nil && out == nil {
			t.Fatal("nil proxies without error")
		}
	})
}

func bytesValidUTF8(b []byte) bool {
	return bytes.Equal(replaceInvalidUTF8(b), b)
}

func importSeeds(f *testing.F) {
	for _, path := range []string{"../Clash.Meta/docs/config.yaml"} {
		if data, err := os.ReadFile(path); err == nil {
			f.Add(data, uint8(0))
			f.Add(fuzzCompress("gzip", data), uint8(1))
		}
	}
	f.Add([]byte("mixed-port: 7890\nproxies:\n\t- {name: a, type: ss, server: 1.1.1.1, port: 8388, cipher: aes-128-gcm, password: x}\nproxy-groups:\n  - {name: G, type: select, proxies: [a]}\nrules:\n  - MATCH,G\n"), uint8(0))
	f.Add([]byte("geodata-mode: true\nrules:\n  - GEOIP,CN,DIRECT\n  - MATCH,DIRECT\n"), uint8(0))
	f.Add([]byte(`{"proxies":[{"name":"a","type":"vless","server":"x.com","port":443,"uuid":"b831381d-6324-4d53-ad4f-8cda48b30811","reality-opts":{"public-key":"SbVKOEMjK0sIlbwg4akyBg5mL5KZwwB-ed4eEE7YnRc"}}],"path":"http:\/\/a"}`), uint8(2))
	f.Add([]byte("proxies:\n  - name: v\n    type: vless\n    server: 1.1.1.1\n    port: 443\n    uuid: b831381d-6324-4d53-ad4f-8cda48b30811\n    tls: true\n    reality-opts: {public-key: SbVKOEMjK0sIlbwg4akyBg5mL5KZwwB-ed4eEE7YnRc, short-id: 0123}\n"), uint8(0))
}

func FuzzHandleImport(f *testing.F) {
	importSeeds(f)
	dir := f.TempDir()
	f.Fuzz(func(t *testing.T, data []byte, flags uint8) {
		source := filepath.Join(dir, "source")
		output := filepath.Join(dir, "output.yaml")
		_ = os.Remove(output)
		if err := os.WriteFile(source, data, 0o600); err != nil {
			t.Fatal(err)
		}
		params := &ImportProfileParams{
			Source:     source,
			Output:     output,
			Decompress: flags&1 != 0,
			Validate:   flags&2 == 0,
		}
		if flags&4 != 0 {
			params.Encodings = []string{"deflate"}
		}
		var before, after runtime.MemStats
		runtime.ReadMemStats(&before)
		withTimeout(t, importTimeout, func() {
			_ = HandleImport(params)
		})
		runtime.ReadMemStats(&after)
		if alloc := after.TotalAlloc - before.TotalAlloc; alloc > 2<<30 {
			t.Fatalf("import allocated %d bytes for %d input bytes", alloc, len(data))
		}
	})
}
