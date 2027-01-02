package vision

import (
	"bytes"

	N "github.com/metacubex/mihomo/common/net"
)

type directFrameReader struct {
	N.ExtendedReader
	input *bytes.Reader
}

func (vc *Conn) guardDirectRead() {
	if vc.readLastCommand == commandPaddingDirect && vc.input != nil {
		vc.ExtendedReader = &directFrameReader{vc.ExtendedReader, vc.input}
	}
}

func (r *directFrameReader) Read(p []byte) (n int, err error) {
	if r.input.Len() == 0 {
		n, err = r.ExtendedReader.Read(p[:1])
	}
	if err == nil {
		m, _ := r.input.Read(p[n:])
		n += m
	}
	return
}
