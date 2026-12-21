package profile

import (
	"bytes"
	"testing"
	"unicode/utf8"
)

var regexDiffSeeds = []string{
	"proxies:\n\t- name: \"a\tb\"\n \t  server: x\n",
	"a\r\tb \tc  \td",
	"\t\n\t",
	"key: a\tb",
	"geodata-mode: true\nmode: rule\n",
	"GEODATA-MODE : 'TRUE' # c\r\nx: y",
	"a: b\n\n  geodata-mode:\n  \"true\"\n",
	"x geodata-mode: true\n",
	"geodata-mode: true\rgeodata-mode: true",
	"geodata-mode:\u00a0true\u2028geodata-mode:\ufefftrue\u2029",
	"geodata-mode: trueish\n\v\fgeodata-mode: \"TRUE\"",
	"reality-opts:\n  short-id: 0123abcd\n",
	"reality-opts: {public-key: x, short-id: 1234}",
	"short-id: 00ff # c\nshort-id: \"ab\"\nshort-id: 'cd'\nshort-id: [ab]",
	"xshort-id: 12\n-short-id: 34\nshort-id:\u00a056\nshort-id: 78\u2028",
	"short-id:\n  abcdef\nshort-id: 12,short-id: 34}",
	"short-id: 1\vshort-id: 2\u3000",
	"short-id: 12\r\nshort-id: 0x12\n",
}

func addRegexSeeds(f *testing.F) {
	for _, s := range regexDiffSeeds {
		f.Add([]byte(s))
	}
}

func diffAgainstDart(t *testing.T, op string, input []byte, goFn func([]byte) []byte) {
	if !utf8.Valid(input) {
		input = replaceInvalidUTF8(input)
	}
	cp := append([]byte(nil), input...)
	got := goFn(cp)
	if !bytes.Equal(cp, input) {
		t.Fatalf("%s mutated its input", op)
	}
	want := dartReference(t).call(t, op, input)
	if !bytes.Equal(got, want) {
		reportDiff(t, op, input, "%s mismatch\ninput: %q\ngo:    %q\ndart:  %q", op, input, got, want)
	}
}

func FuzzPatchYamlTabsDiff(f *testing.F) {
	addRegexSeeds(f)
	f.Fuzz(func(t *testing.T, data []byte) {
		diffAgainstDart(t, "tabs", data, patchYamlTabs)
	})
}

func FuzzPatchGeodataModeDiff(f *testing.F) {
	addRegexSeeds(f)
	f.Fuzz(func(t *testing.T, data []byte) {
		diffAgainstDart(t, "geodata", data, patchGeodataMode)
	})
}

func FuzzPatchYamlShortIDDiff(f *testing.F) {
	addRegexSeeds(f)
	f.Fuzz(func(t *testing.T, data []byte) {
		diffAgainstDart(t, "shortid", data, PatchYamlShortID)
	})
}
