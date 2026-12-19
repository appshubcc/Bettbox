package packet

import "net/netip"

const (
	UDPBatchReadSize  = 32
	UDPBatchWriteSize = 64
)

type BatchPacket struct {
	Data []byte
	From netip.AddrPort
}

type BatchWaitReadFrom interface {
	WaitReadBatchFrom(dst []BatchPacket) (n int, put func(), err error)
}

type BatchWriteTo interface {
	WriteBatchTo(payloads [][]byte, addr netip.AddrPort) (n int, err error)
}
