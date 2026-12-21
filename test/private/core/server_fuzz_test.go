//go:build !cgo

package main

import (
	"bytes"
	"encoding/binary"
	"io"
	"runtime"
	"testing"
)

func FuzzReadFrame(f *testing.F) {
	f.Add([]byte{3, 0, 0, 0, 'a', 'b', 'c'})
	f.Add([]byte{0, 0, 0, 0})
	f.Add([]byte{0xff, 0xff, 0xff, 0xff})
	f.Add([]byte{0, 0, 0, 0x10, 1})
	f.Add([]byte{1, 0, 0, 0x10})
	f.Add([]byte{5, 0, 0, 0, 'a'})
	f.Add([]byte{2, 0})
	f.Fuzz(func(t *testing.T, stream []byte) {
		r := bytes.NewReader(stream)
		offset := 0
		for {
			var before, after runtime.MemStats
			runtime.ReadMemStats(&before)
			frame, err := readFrame(r)
			runtime.ReadMemStats(&after)
			remaining := len(stream) - offset
			if err != nil {
				if remaining >= 4 {
					length := binary.LittleEndian.Uint32(stream[offset:])
					if length > maxFrameLength && after.TotalAlloc-before.TotalAlloc > 1<<20 {
						t.Fatalf("allocated %d bytes before rejecting length %d", after.TotalAlloc-before.TotalAlloc, length)
					}
					if length <= maxFrameLength && int(length) <= remaining-4 {
						t.Fatalf("complete frame rejected: %v", err)
					}
				} else if remaining > 0 && err != io.ErrUnexpectedEOF {
					t.Fatalf("truncated header: unexpected error %v", err)
				} else if remaining == 0 && err != io.EOF {
					t.Fatalf("clean end: unexpected error %v", err)
				}
				return
			}
			length := int(binary.LittleEndian.Uint32(stream[offset:]))
			if length > remaining-4 || len(frame) != length || !bytes.Equal(frame, stream[offset+4:offset+4+length]) {
				t.Fatalf("frame mismatch at %d", offset)
			}
			offset += 4 + length
		}
	})
}

func FuzzFrameRoundTrip(f *testing.F) {
	f.Add([]byte("hello"), uint16(0))
	f.Add([]byte{}, uint16(1))
	f.Fuzz(func(t *testing.T, payload []byte, cut uint16) {
		var buf bytes.Buffer
		if err := writeFrame(&buf, payload); err != nil {
			t.Fatal(err)
		}
		if err := writeFrame(&buf, payload); err != nil {
			t.Fatal(err)
		}
		encoded := buf.Bytes()
		r := bytes.NewReader(encoded)
		for i := 0; i < 2; i++ {
			got, err := readFrame(r)
			if err != nil || !bytes.Equal(got, payload) {
				t.Fatalf("roundtrip %d: %v", i, err)
			}
		}
		if _, err := readFrame(r); err != io.EOF {
			t.Fatalf("expected EOF, got %v", err)
		}
		n := int(cut) % (len(encoded)/2 + 1)
		if n == len(encoded)/2 {
			return
		}
		if _, err := readFrame(bytes.NewReader(encoded[:n])); err == nil {
			t.Fatalf("truncated frame of %d/%d bytes accepted", n, len(encoded)/2)
		}
	})
}
