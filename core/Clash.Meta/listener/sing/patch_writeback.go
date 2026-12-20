package sing

import (
	"context"
	"errors"
	"fmt"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"

	"github.com/metacubex/mihomo/adapter/inbound"
	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"

	"github.com/metacubex/sing/common"
	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/network"
)

const directSourceCacheSize = 1024

type directUDPSource struct {
	addr      netip.AddrPort
	dst       netip.AddrPort
	rAddr     net.Addr
	dstAddr   net.Addr
	key       string
	writeBack *directWriteBack
}

type directUDPSourceCache struct {
	slots [directSourceCacheSize]atomic.Pointer[directUDPSource]
}

func newDirectUDPSourceCache() *directUDPSourceCache {
	return &directUDPSourceCache{}
}

func hashAddrPort(ap netip.AddrPort) uint32 {
	addr := ap.Addr().Unmap()
	var h uint32 = 2166136261
	if addr.Is4() {
		b := addr.As4()
		h = (h ^ uint32(b[0])) * 16777619
		h = (h ^ uint32(b[1])) * 16777619
		h = (h ^ uint32(b[2])) * 16777619
		h = (h ^ uint32(b[3])) * 16777619
	} else {
		b := addr.As16()
		for i := 0; i < 16; i += 4 {
			v := uint32(b[i])<<24 | uint32(b[i+1])<<16 | uint32(b[i+2])<<8 | uint32(b[i+3])
			h = (h ^ v) * 16777619
		}
	}
	h = (h ^ uint32(ap.Port())) * 16777619
	return h
}

func (c *directUDPSourceCache) lookupOrStore(ap, dst netip.AddrPort, writer network.NetPacketWriter, buildRAddr func() net.Addr) *directUDPSource {
	ap = netip.AddrPortFrom(ap.Addr().Unmap(), ap.Port())
	dst = netip.AddrPortFrom(dst.Addr().Unmap(), dst.Port())
	idx := hashAddrPort(ap) & (directSourceCacheSize - 1)
	if entry := c.slots[idx].Load(); entry != nil && entry.addr == ap {
		sameDst, sameWriter := entry.dst == dst, entry.writeBack.writer == writer
		if sameDst && sameWriter {
			return entry
		}
		updated := *entry
		if !sameDst {
			updated.dst = dst
			updated.dstAddr = net.UDPAddrFromAddrPort(dst)
		}
		if !sameWriter {
			updated.writeBack = &directWriteBack{writer: writer}
		}
		c.slots[idx].Store(&updated)
		return &updated
	}
	rAddr := buildRAddr()
	var keyBuf [len("[ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff]:65535")]byte
	key := string(ap.AppendTo(keyBuf[:0]))
	entry := &directUDPSource{
		addr:      ap,
		dst:       dst,
		rAddr:     rAddr,
		dstAddr:   net.UDPAddrFromAddrPort(dst),
		key:       key,
		writeBack: &directWriteBack{writer: writer},
	}
	c.slots[idx].Store(entry)
	return entry
}

// directWriteBack is a stable, non-pooled WriteBack target stored inside
// nat.WriteBackProxy so transient pooled *packet instances never escape.
type directWriteBack struct {
	writer network.NetPacketWriter
}

func (w *directWriteBack) WriteBack(b []byte, addr net.Addr) (int, error) {
	if addr == nil {
		return 0, errors.New("address is invalid")
	}
	if w.writer == nil {
		return 0, errors.New("writeBack to closed connection")
	}
	return w.writer.WriteTo(b, addr)
}

func (w *directWriteBack) WriteBackAddrPort(b []byte, addr netip.AddrPort) (int, error) {
	if w.writer == nil {
		return 0, errors.New("writeBack to closed connection")
	}
	return C.WriteBackAddrPortVia(w.writer, (network.NetPacketWriter).WriteTo, b, addr)
}

// directPacket is the pooled TUN fast-path packet type with an inline 2 KB
// buffer for zero-alloc slice copies. Keeping inlineBuf on directPacket rather
// than packet keeps slow-path &packet{} allocations at their original ~200 B size.
type directPacket struct {
	packet
	rawData   []byte
	cachedKey string
	wbTarget  C.WriteBack
	pooled    bool
	inlineBuf [2048]byte
}

var directPacketPool = sync.Pool{
	New: func() any {
		return &directPacket{}
	},
}

func (c *directPacket) Data() []byte {
	if c.buff != nil {
		return c.buff.Bytes()
	}
	return c.rawData
}

func (c *directPacket) PacketKey() string {
	return c.cachedKey
}

func (c *directPacket) WriteBackTarget() C.WriteBack {
	return c.wbTarget
}

func (c *directPacket) DetachPool() {
	c.pooled = false
}

func (c *directPacket) Drop() {
	if c.buff != nil {
		c.buff.Release()
		c.buff = nil
	}
	if !c.pooled {
		return
	}
	c.packet = packet{}
	c.rawData = nil
	c.cachedKey = ""
	c.wbTarget = nil
	c.pooled = false
	directPacketPool.Put(c)
}

func (h *ListenerHandler) dispatchDirectPacket(ctx context.Context, srcAP, dstAP netip.AddrPort, payload []byte, writer network.NetPacketWriter, rejecter PacketRejecter) {
	cached := h.sourceCache.lookupOrStore(srcAP, dstAP, writer, func() net.Addr {
		return net.UDPAddrFromAddrPort(netip.AddrPortFrom(srcAP.Addr().Unmap(), srcAP.Port()))
	})

	cPacket := directPacketPool.Get().(*directPacket)
	cPacket.directWriter = writer
	cPacket.rAddr = cached.rAddr
	payloadLen := len(payload)
	if payloadLen <= len(cPacket.inlineBuf) {
		copy(cPacket.inlineBuf[:payloadLen], payload)
		cPacket.rawData = cPacket.inlineBuf[:payloadLen]
		cPacket.buff = nil
	} else {
		b := buf.NewSize(payloadLen)
		_, _ = b.Write(payload)
		cPacket.buff = b
		cPacket.rawData = nil
	}
	cPacket.cachedKey = cached.key
	cPacket.wbTarget = cached.writeBack
	cPacket.pooled = true
	if rejecter != nil {
		cPacket.rejecter = rejecter
		cPacket.srcAddr = srcAP
		cPacket.dstAddr = dstAP
		cPacket.payloadLen = payloadLen
	}
	if conn, ok := common.Cast[localAddr](writer); ok {
		cPacket.lAddr = conn.LocalAddr()
	}

	cMetadata := &C.Metadata{
		NetWork:    C.UDP,
		Type:       h.Type,
		RawSrcAddr: cached.rAddr,
		RawDstAddr: cached.dstAddr,
		SrcIP:      srcAP.Addr().Unmap(),
		SrcPort:    srcAP.Port(),
		DstIP:      dstAP.Addr().Unmap(),
		DstPort:    dstAP.Port(),
	}
	if cPacket.lAddr != nil {
		inbound.ApplyAdditions(cMetadata, inbound.WithInAddr(cPacket.lAddr))
	}
	if len(h.Additions) > 0 {
		inbound.ApplyAdditions(cMetadata, h.Additions...)
	}
	if ctxAdd := getAdditions(ctx); len(ctxAdd) > 0 {
		inbound.ApplyAdditions(cMetadata, ctxAdd...)
	}

	h.Tunnel.HandleUDPPacket(cPacket, cMetadata)
}

func (h *ListenerHandler) NewDirectPacketSliceWithRejecter(ctx context.Context, srcAP, dstAP netip.AddrPort, payload []byte, writer network.NetPacketWriter, rejecter PacketRejecter) {
	if h.Type == C.TUN && h.sourceCache != nil {
		h.dispatchDirectPacket(ctx, srcAP, dstAP, payload, writer, rejecter)
		return
	}

	b := buf.NewSize(len(payload))
	_, _ = b.Write(payload)
	src := M.SocksaddrFromNetIP(srcAP)
	dst := M.SocksaddrFromNetIP(dstAP)
	cPacket := &packet{
		directWriter: writer,
		rAddr:        src.UDPAddr(),
		buff:         b,
	}
	if rejecter != nil {
		cPacket.rejecter = rejecter
		cPacket.srcAddr = srcAP
		cPacket.dstAddr = dstAP
		cPacket.payloadLen = b.Len()
	}
	if h.Type != C.TUN {
		connID := fmt.Sprintf("%s:%s", h.handlerId, srcAP)
		cPacket.rAddr = N.NewCustomAddr(h.Type.String(), connID, cPacket.rAddr)
	}
	if conn, ok := common.Cast[localAddr](writer); ok {
		cPacket.lAddr = conn.LocalAddr()
	}
	h.handlePacket(ctx, cPacket, src, dst)
}

func (c *packet) writeBackAddrPortConn(conn network.NetPacketWriter, b []byte, addr netip.AddrPort) (int, error) {
	if conn == nil {
		return 0, errors.New("writeBack to closed connection")
	}
	return C.WriteBackAddrPortVia(conn, (network.NetPacketWriter).WriteTo, b, addr)
}

func (c *packet) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	if c.mutex == nil {
		return c.writeBackAddrPortConn(c.directWriter, b, addr)
	}
	c.mutex.Lock()
	defer c.mutex.Unlock()
	return c.writeBackAddrPortConn(*c.writer, b, addr)
}
