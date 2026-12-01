//go:build windows

package toolbox

import (
	"context"
	"encoding/binary"
	"net"
	"net/netip"
	"time"
	"unsafe"

	"github.com/metacubex/mihomo/component/dialer"
	"golang.org/x/sys/windows"
)

const (
	traceIPDestNetUnreachable  = 11002
	traceIPDestHostUnreachable = 11003
	traceIPDestProtUnreachable = 11004
	traceIPDestPortUnreachable = 11005
	traceIPTTLExpiredReassem   = 11014
)

type traceOptionInformation struct {
	ttl         uint8
	tos         uint8
	flags       uint8
	optionsSize uint8
	optionsData uintptr
}

type traceEchoProber struct {
	dst     netip.Addr
	source  uint32
	payload []byte
}

func traceIPStatus(code uint32) string {
	switch code {
	case localPingIPSuccess:
		return traceStatusReply
	case localPingIPTTLExpired, traceIPTTLExpiredReassem:
		return traceStatusHop
	case traceIPDestNetUnreachable, traceIPDestHostUnreachable, traceIPDestProtUnreachable, traceIPDestPortUnreachable:
		return traceStatusUnreachable
	}
	return traceStatusLost
}

func (p *traceEchoProber) probe(ctx context.Context, ttl, _ int) traceReply {
	timeout := tracerouteWait
	if deadline, ok := ctx.Deadline(); ok {
		timeout = time.Until(deadline)
	}
	if timeout <= 0 || ctx.Err() != nil {
		return traceReply{status: traceStatusLost}
	}
	handle, _, _ := localPingIcmpCreateFile.Call()
	if handle == uintptr(windows.InvalidHandle) {
		return traceReply{status: traceStatusLost}
	}
	defer localPingIcmpClose.Call(handle)
	options := traceOptionInformation{ttl: uint8(ttl)}
	buffer := make([]byte, 64+len(p.payload)+8+64)
	dst := p.dst.As4()
	start := time.Now()
	count, _, _ := localPingIcmpSendEcho.Call(
		handle, 0, 0, 0,
		uintptr(p.source),
		uintptr(binary.LittleEndian.Uint32(dst[:])),
		uintptr(unsafe.Pointer(&p.payload[0])),
		uintptr(len(p.payload)),
		uintptr(unsafe.Pointer(&options)),
		uintptr(unsafe.Pointer(&buffer[0])),
		uintptr(len(buffer)),
		uintptr(max(1, timeout.Milliseconds())),
	)
	end := time.Now()
	if count == 0 {
		return traceReply{status: traceStatusLost}
	}
	reply := traceReply{
		status: traceIPStatus(binary.LittleEndian.Uint32(buffer[4:8])),
		from:   netip.AddrFrom4([4]byte(buffer[0:4])),
	}
	if reply.status != traceStatusLost {
		reply.rtt = localPingMillis(end.Sub(start))
	}
	return reply
}

func (p *traceEchoProber) close() {}

func newTraceProber(dst netip.Addr) (traceProber, error) {
	if dst.Is4() {
		if err := localPingIcmpSendEcho.Find(); err != nil {
			return nil, err
		}
		return &traceEchoProber{dst: dst, source: localPingSourceAddress(), payload: localPingPayload(traceroutePayload)}, nil
	}
	config := net.ListenConfig{Control: dialer.ICMPControl(dst)}
	conn, err := config.ListenPacket(context.Background(), "ip6:ipv6-icmp", "::")
	if err != nil {
		return nil, err
	}
	target := &net.IPAddr{IP: dst.AsSlice(), Zone: dst.Zone()}
	return newTraceSocket(conn, dst, target, true, false), nil
}
