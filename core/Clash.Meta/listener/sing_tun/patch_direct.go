package sing_tun

import (
	"context"
	"net/netip"

	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/listener/sing"
	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/network"
)

func (h *ListenerHandler) NewDirectPacket(ctx context.Context, key netip.AddrPort, buffer *buf.Buffer, metadata M.Metadata, writer network.NetPacketWriter) {
	if h.ShouldHijackDns(metadata.Destination.AddrPort()) {
		log.Debugln("[DNS] hijack udp:%s from %s", metadata.Destination.String(), metadata.Source.String())
		var pktWriter network.PacketWriter = writer
		rwOptions := network.ReadWaitOptions{
			FrontHeadroom: network.CalculateFrontHeadroom(pktWriter),
			RearHeadroom:  network.CalculateRearHeadroom(pktWriter),
			MTU:           resolver.SafeDnsPacketSize,
		}
		go relayDnsPacket(ctx, buffer, rwOptions, metadata.Destination, nil, &pktWriter)
		return
	}
	var rejecter sing.PacketRejecter
	if h.tunIf != nil {
		rejecter = h
	}
	h.ListenerHandler.NewDirectPacketWithRejecter(ctx, key, buffer, metadata, writer, rejecter)
}

func (h *ListenerHandler) NewDirectPacketSlice(ctx context.Context, src, dst netip.AddrPort, payload []byte, writer network.NetPacketWriter) {
	if h.ShouldHijackDns(dst) {
		buffer := buf.NewSize(len(payload))
		_, _ = buffer.Write(payload)
		log.Debugln("[DNS] hijack udp:%s from %s", dst.String(), src.String())
		var pktWriter network.PacketWriter = writer
		rwOptions := network.ReadWaitOptions{
			FrontHeadroom: network.CalculateFrontHeadroom(pktWriter),
			RearHeadroom:  network.CalculateRearHeadroom(pktWriter),
			MTU:           resolver.SafeDnsPacketSize,
		}
		go relayDnsPacket(ctx, buffer, rwOptions, M.SocksaddrFromNetIP(dst), nil, &pktWriter)
		return
	}
	var rejecter sing.PacketRejecter
	if h.tunIf != nil {
		rejecter = h
	}
	h.ListenerHandler.NewDirectPacketSliceWithRejecter(ctx, src, dst, payload, writer, rejecter)
}
