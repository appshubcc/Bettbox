package sing

import (
	"context"
	"errors"
	"fmt"
	"net"
	"net/netip"

	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"

	"github.com/metacubex/sing/common"
	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/network"
)

func (h *ListenerHandler) NewDirectPacketWithRejecter(ctx context.Context, key netip.AddrPort, buffer *buf.Buffer, metadata M.Metadata, writer network.NetPacketWriter, rejecter PacketRejecter) {
	cPacket := &packet{
		directWriter: writer,
		rAddr:        metadata.Source.UDPAddr(),
		buff:         buffer,
	}
	if rejecter != nil {
		cPacket.rejecter = rejecter
		cPacket.srcAddr = metadata.Source.AddrPort()
		cPacket.dstAddr = metadata.Destination.AddrPort()
		cPacket.payloadLen = buffer.Len()
	}
	if h.Type != C.TUN {
		connID := fmt.Sprintf("%s:%s", h.handlerId, key)
		cPacket.rAddr = N.NewCustomAddr(h.Type.String(), connID, cPacket.rAddr)
	}
	if conn, ok := common.Cast[localAddr](writer); ok {
		cPacket.lAddr = conn.LocalAddr()
	}
	h.handlePacket(ctx, cPacket, metadata.Source, metadata.Destination)
}

func (c *packet) writeBackAddrPortConn(conn network.NetPacketWriter, b []byte, addr netip.AddrPort) (int, error) {
	if conn == nil {
		return 0, errors.New("writeBack to closed connection")
	}
	if writer, ok := conn.(C.WriteBackAddrPort); ok {
		return writer.WriteBackAddrPort(b, addr)
	}
	return conn.WriteTo(b, net.UDPAddrFromAddrPort(addr))
}

func (c *packet) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	if c.mutex == nil {
		return c.writeBackAddrPortConn(c.directWriter, b, addr)
	}
	c.mutex.Lock()
	defer c.mutex.Unlock()
	return c.writeBackAddrPortConn(*c.writer, b, addr)
}

func (c *packet) writeBatchBackAddrPortConn(conn network.NetPacketWriter, payloads [][]byte, addr netip.AddrPort) (int, error) {
	if conn == nil {
		return 0, errors.New("writeBack to closed connection")
	}
	if writer, ok := conn.(C.WriteBatchBackAddrPort); ok {
		return writer.WriteBatchBackAddrPort(payloads, addr)
	}
	if writer, ok := conn.(C.WriteBackAddrPort); ok {
		for i, payload := range payloads {
			if _, err := writer.WriteBackAddrPort(payload, addr); err != nil {
				return i, err
			}
		}
		return len(payloads), nil
	}
	udpAddr := net.UDPAddrFromAddrPort(addr)
	for i, payload := range payloads {
		if _, err := conn.WriteTo(payload, udpAddr); err != nil {
			return i, err
		}
	}
	return len(payloads), nil
}

func (c *packet) WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (n int, err error) {
	if c.mutex == nil {
		return c.writeBatchBackAddrPortConn(c.directWriter, payloads, addr)
	}
	c.mutex.Lock()
	defer c.mutex.Unlock()
	return c.writeBatchBackAddrPortConn(*c.writer, payloads, addr)
}
