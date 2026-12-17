package packet

import "net/netip"

const UDPBatchReadSize = 16

type BatchPacket struct {
	Data []byte
	From netip.AddrPort
}

type BatchWaitReadFrom interface {
	WaitReadBatchFrom(dst []BatchPacket) (n int, put func(), err error)
}
