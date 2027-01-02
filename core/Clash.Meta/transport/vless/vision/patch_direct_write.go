package vision

import (
	"bytes"
	"encoding/binary"

	"github.com/metacubex/mihomo/common/buf"
	N "github.com/metacubex/mihomo/common/net"
)

func (vc *Conn) guardDirectWrite(buffers []*buf.Buffer) []*buf.Buffer {
	for i, buffer := range buffers {
		if !vc.enableXTLS || buffer.Len() <= 6 || !bytes.Equal(tlsApplicationDataStart, buffer.To(3)) {
			continue
		}
		if i+1 < len(buffers) && buffers[i+1].Byte(0) != 0x15 || i+1 == len(buffers) && endsOnRecord(buffer.Bytes()) {
			break
		}
		cutAt := buffer.Len() / 2
		for buffer.Byte(cutAt) == 0x15 {
			cutAt--
		}
		head := N.NewReadWaitOptions(nil, vc).NewBuffer()
		buf.Must(buf.Error(head.ReadFullFrom(buffer, cutAt)))
		return append(buffers[:i:i], append([]*buf.Buffer{head}, buffers[i:]...)...)
	}
	return buffers
}

func endsOnRecord(b []byte) bool {
	for len(b) >= 5 {
		n := 5 + int(binary.BigEndian.Uint16(b[3:]))
		if n > len(b) {
			return false
		}
		b = b[n:]
	}
	return len(b) == 0
}
