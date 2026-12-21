package structure_test

import (
	"encoding/binary"
	"fmt"
	"reflect"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/common/structure"
	"github.com/metacubex/mihomo/common/structure/upstreamref"
)

type sfb struct{ data []byte }

func (f *sfb) byte() byte {
	if len(f.data) == 0 {
		return 0
	}
	b := f.data[0]
	f.data = f.data[1:]
	return b
}

func (f *sfb) intn(n int) int {
	if n <= 0 {
		return 0
	}
	if len(f.data) < 2 {
		return int(f.byte()) % n
	}
	v := binary.LittleEndian.Uint16(f.data)
	f.data = f.data[2:]
	return int(v) % n
}

func (f *sfb) str(max int) string {
	n := f.intn(max + 1)
	if n > len(f.data) {
		n = len(f.data)
	}
	s := string(f.data[:n])
	f.data = f.data[n:]
	return s
}

type target struct {
	tag     string
	replace bool
	typ     reflect.Type
}

type embedA struct {
	X string `proxy:"x"`
	Y int    `proxy:"y,omitempty"`
}

type embedB struct {
	embedA
	Z      []string          `proxy:"z"`
	Sq     embedA            `proxy:"sq,squash"`
	Remain map[string]any    `proxy:",remain"`
	Skip   string            `proxy:"-"`
	NoTag  bool
	Ptr    *embedA           `proxy:"ptr"`
	Both   embedA            `proxy:"both,remain,squash"`
	M      map[string]embedA `proxy:"m"`
}

var targets = []target{
	{"proxy", true, reflect.TypeOf(outbound.ShadowSocksOption{})},
	{"proxy", true, reflect.TypeOf(outbound.VmessOption{})},
	{"proxy", true, reflect.TypeOf(outbound.VlessOption{})},
	{"proxy", true, reflect.TypeOf(outbound.TrojanOption{})},
	{"proxy", true, reflect.TypeOf(outbound.Hysteria2Option{})},
	{"proxy", true, reflect.TypeOf(outbound.TuicOption{})},
	{"proxy", true, reflect.TypeOf(outbound.WireGuardOption{})},
	{"proxy", true, reflect.TypeOf(outbound.Socks5Option{})},
	{"proxy", true, reflect.TypeOf(outbound.HttpOption{})},
	{"proxy", true, reflect.TypeOf(outbound.AnyTLSOption{})},
	{"proxy", true, reflect.TypeOf(outbound.MieruOption{})},
	{"proxy", true, reflect.TypeOf(outbound.SshOption{})},
	{"group", false, reflect.TypeOf(outboundgroup.GroupCommonOption{})},
	{"proxy", false, reflect.TypeOf(embedB{})},
}

func collectKeys(typ reflect.Type, tag string, depth int, out map[string]reflect.Type) {
	for typ.Kind() == reflect.Pointer || typ.Kind() == reflect.Slice || typ.Kind() == reflect.Map {
		typ = typ.Elem()
	}
	if typ.Kind() != reflect.Struct || depth > 3 {
		return
	}
	for i := 0; i < typ.NumField(); i++ {
		field := typ.Field(i)
		name := strings.Split(field.Tag.Get(tag), ",")[0]
		if name == "" {
			name = field.Name
		}
		if _, ok := out[name]; !ok {
			out[name] = field.Type
		}
		collectKeys(field.Type, tag, depth+1, out)
	}
}

func randomValue(f *sfb, keys []string, depth int) any {
	switch f.intn(10) {
	case 0:
		return nil
	case 1:
		return f.intn(70000) - 100
	case 2:
		return float64(f.intn(1000)) / 4
	case 3:
		return f.byte()&1 == 1
	case 4:
		if depth > 2 {
			return f.str(8)
		}
		n := f.intn(4)
		list := make([]any, n)
		for i := range list {
			list[i] = randomValue(f, keys, depth+1)
		}
		return list
	case 5:
		if depth > 2 {
			return f.str(8)
		}
		return randomMap(f, keys, depth+1)
	case 6:
		return []string{f.str(6), f.str(6)}
	case 7:
		return map[string]string{f.str(4): f.str(4)}
	default:
		return []string{"true", "1", "0", "", "abc", "1.5", "-3", "aGVsbG8=", "443"}[f.intn(9)]
	}
}

func randomMap(f *sfb, keys []string, depth int) map[string]any {
	m := map[string]any{}
	folded := map[string]bool{}
	for n := f.intn(12); n > 0; n-- {
		key := keys[f.intn(len(keys))]
		if f.intn(8) == 0 {
			key = strings.ReplaceAll(key, "-", "_")
		}
		if f.intn(16) == 0 {
			key = strings.ToUpper(key)
		}
		norm := strings.ToLower(strings.ReplaceAll(key, "_", "-"))
		if folded[norm] {
			continue
		}
		folded[norm] = true
		m[key] = randomValue(f, keys, depth)
	}
	return m
}

func guarded(fn func() error) (err error) {
	defer func() {
		if r := recover(); r != nil {
			err = fmt.Errorf("panic: %v", r)
		}
	}()
	return fn()
}

func decodeBoth(tg target, m map[string]any) (reflect.Value, error, reflect.Value, error) {
	gotVal := reflect.New(tg.typ)
	wantVal := reflect.New(tg.typ)
	var gotErr, wantErr error
	if tg.replace {
		gotErr = guarded(func() error {
			return structure.NewDecoder(structure.Option{TagName: tg.tag, WeaklyTypedInput: true, KeyReplacer: structure.DefaultKeyReplacer}).Decode(m, gotVal.Interface())
		})
		wantErr = guarded(func() error {
			return upstreamref.NewDecoder(upstreamref.Option{TagName: tg.tag, WeaklyTypedInput: true, KeyReplacer: upstreamref.DefaultKeyReplacer}).Decode(m, wantVal.Interface())
		})
	} else {
		gotErr = guarded(func() error {
			return structure.NewDecoder(structure.Option{TagName: tg.tag, WeaklyTypedInput: true}).Decode(m, gotVal.Interface())
		})
		wantErr = guarded(func() error {
			return upstreamref.NewDecoder(upstreamref.Option{TagName: tg.tag, WeaklyTypedInput: true}).Decode(m, wantVal.Interface())
		})
	}
	return gotVal, gotErr, wantVal, wantErr
}

func FuzzFieldCacheDiff(f *testing.F) {
	for i := range targets {
		f.Add([]byte{byte(i), 0, 5, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16})
		f.Add([]byte{byte(i), 0, 11, 0, 9, 0, 9, 0, 3, 0, 4, 0, 5, 0, 8, 0, 2, 0})
	}
	f.Fuzz(func(t *testing.T, data []byte) {
		fb := &sfb{data: data}
		tg := targets[fb.intn(len(targets))]
		keyTypes := map[string]reflect.Type{}
		collectKeys(tg.typ, tg.tag, 0, keyTypes)
		keys := make([]string, 0, len(keyTypes))
		for k := range keyTypes {
			keys = append(keys, k)
		}
		if len(keys) == 0 {
			return
		}
		sortStrings(keys)
		m := randomMap(fb, keys, 0)
		gotVal, gotErr, wantVal, wantErr := decodeBoth(tg, m)
		if errKey(gotErr) != errKey(wantErr) {
			t.Fatalf("%v: error mismatch for %v\npatched:  %v\nupstream: %v", tg.typ, m, gotErr, wantErr)
		}
		if gotErr == nil && !reflect.DeepEqual(gotVal.Interface(), wantVal.Interface()) {
			t.Fatalf("%v: result mismatch for %v\npatched:  %+v\nupstream: %+v", tg.typ, m, gotVal.Elem().Interface(), wantVal.Elem().Interface())
		}
	})
}

func sortStrings(s []string) {
	for i := 1; i < len(s); i++ {
		for j := i; j > 0 && s[j] < s[j-1]; j-- {
			s[j], s[j-1] = s[j-1], s[j]
		}
	}
}

func errKey(err error) string {
	if err == nil {
		return ""
	}
	parts := strings.Split(err.Error(), ",")
	sortStrings(parts)
	return strings.Join(parts, ",")
}
