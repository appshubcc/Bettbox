package vmess

import (
	"io"

	"github.com/gobwas/ws"
	"github.com/gobwas/ws/wsutil"
)

func boundedControlFrameHandler(handler wsutil.FrameHandlerFunc) wsutil.FrameHandlerFunc {
	return func(header ws.Header, reader io.Reader) error {
		if header.Length > ws.MaxControlFramePayloadSize {
			return ws.ErrProtocolControlPayloadOverflow
		}
		if !header.Fin {
			return ws.ErrProtocolControlNotFinal
		}
		return handler(header, reader)
	}
}
