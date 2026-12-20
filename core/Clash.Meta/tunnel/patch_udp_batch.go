package tunnel

import (
	"net"
	"net/netip"

	"github.com/metacubex/mihomo/common/net/packet"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/sing/common"
	"github.com/metacubex/sing/common/network"
)

type udpDownloadRecorder interface {
	RecordDownloaded(download int64)
}

type udpUploadRecorder interface {
	RecordUploaded(upload int64)
}

func resolveUDPBatchReader(pc C.PacketConn) (packet.BatchWaitReadFrom, func(int64)) {
	var (
		onDownload func(int64)
		current    any = pc
	)
	if recorder, ok := pc.(udpDownloadRecorder); ok {
		onDownload = recorder.RecordDownloaded
		if upstream, ok := pc.(common.WithUpstream); ok {
			current = upstream.Upstream()
		}
	}
	for depth := 0; depth < 8 && current != nil; depth++ {
		if reader, ok := current.(packet.BatchWaitReadFrom); ok {
			return reader, onDownload
		}
		replaceable, ok := current.(network.ReaderWithUpstream)
		if !ok || !replaceable.ReaderReplaceable() {
			return nil, nil
		}
		var next any
		if upstream, ok := current.(common.WithUpstream); ok {
			next = upstream.Upstream()
		}
		if next == current {
			return nil, nil
		}
		current = next
	}
	return nil, nil
}

func resolveUDPBatchWriter(pc C.PacketConn) (packet.BatchWriteTo, func(int64)) {
	var (
		onUpload func(int64)
		current  any = pc
	)
	if recorder, ok := pc.(udpUploadRecorder); ok {
		onUpload = recorder.RecordUploaded
		if upstream, ok := pc.(common.WithUpstream); ok {
			current = upstream.Upstream()
		}
	}
	for depth := 0; depth < 8 && current != nil; depth++ {
		if writer, ok := current.(packet.BatchWriteTo); ok {
			return writer, onUpload
		}
		replaceable, ok := current.(network.WriterWithUpstream)
		if !ok || !replaceable.WriterReplaceable() {
			return nil, nil
		}
		var next any
		if upstream, ok := current.(common.WithUpstream); ok {
			next = upstream.Upstream()
		}
		if next == current {
			return nil, nil
		}
		current = next
	}
	return nil, nil
}

func (s *packetSender) lookupTargetAddrPort(metadata *C.Metadata) (netip.AddrPort, bool) {
	s.mappingMutex.RLock()
	targetAddr := s.mapping.lookupTarget(metadata)
	s.mappingMutex.RUnlock()
	return netip.AddrPortFrom(targetAddr.Unmap(), metadata.DstPort), targetAddr.IsValid()
}

func (s *packetSender) resolveTargetAddrPort(pc C.PacketConn, pkt C.PacketAdapter) (netip.AddrPort, bool) {
	metadata := pkt.Metadata()
	if dst, ok := s.lookupTargetAddrPort(metadata); ok {
		return dst, true
	}

	originMetadata := metadata
	cloned := metadata.Clone()

	_ = preHandleMetadata(cloned)
	cloned = cloned.Pure()
	if cloned.Host != "" {
		if err := pc.ResolveUDP(s.resolveContext(), cloned); err != nil {
			log.Warnln("[UDP] Resolve Ip error: %s", err)
			return netip.AddrPort{}, false
		}
	}
	if !cloned.DstIP.IsValid() {
		log.Warnln("[UDP] Destination ip not valid: %#v", cloned)
		return netip.AddrPort{}, false
	}
	s.AddMapping(originMetadata, cloned)
	return netip.AddrPortFrom(cloned.DstIP.Unmap(), cloned.DstPort), true
}

func (s *packetSender) processBatch(
	pc C.PacketConn,
	proxy C.WriteBackProxy,
	batch []C.PacketAdapter,
) bool {
	var (
		payloads [packet.UDPBatchWriteSize][]byte
		runPkts  [packet.UDPBatchWriteSize]C.PacketAdapter
		runLen   int
		runAddr  netip.AddrPort
		sentAny  bool
	)

	flush := func() {
		for start, size := 0, runLen; start < runLen; {
			end := start + size
			n, _ := s.batchWriter.WriteBatchTo(payloads[start:end], runAddr)
			if n > 0 {
				sentAny = true
				if s.onUpload != nil {
					var totalBytes int64
					for _, payload := range payloads[start : start+n] {
						totalBytes += int64(len(payload))
					}
					if totalBytes > 0 {
						s.onUpload(totalBytes)
					}
				}
			}
			if start += n; start < end {
				start++
				size = 1
			}
		}
		for i := 0; i < runLen; i++ {
			payloads[i] = nil
			runPkts[i].Drop()
			runPkts[i] = nil
		}
		runLen = 0
	}

	for index, pkt := range batch {
		batch[index] = nil
		if s.closedFlag.Load() {
			pkt.Drop()
			continue
		}
		if proxy != nil {
			proxy.UpdateWriteBack(pkt)
		}
		dst, ok := s.lookupTargetAddrPort(pkt.Metadata())
		if !ok {
			flush()
			if dst, ok = s.resolveTargetAddrPort(pc, pkt); !ok {
				pkt.Drop()
				continue
			}
		}
		if runLen > 0 && (dst != runAddr || runLen >= len(payloads)) {
			flush()
		}
		runAddr = dst
		payloads[runLen] = pkt.Data()
		runPkts[runLen] = pkt
		runLen++
	}
	flush()
	return sentAny
}

func handleUDPToLocalBatch(
	writeBack C.WriteBack,
	writeSingle C.WriteBackAddrPort,
	pc C.PacketConn,
	batchReader packet.BatchWaitReadFrom,
	onDownload func(int64),
	sender C.PacketSender,
	oAddrPort netip.AddrPort,
) {
	var (
		deadline udpDeadline
		batch    [packet.UDPBatchReadSize]packet.BatchPacket
	)
	for {
		deadline.refresh(pc)
		n, put, err := batchReader.WaitReadBatchFrom(batch[:])
		if err != nil {
			if put != nil {
				put()
			}
			return
		}
		if n == 0 {
			if put != nil {
				put()
			}
			continue
		}

		var (
			totalBytes int64
			writeErr   error
		)
		for i := 0; i < n; i++ {
			totalBytes += int64(len(batch[i].Data))
		}
		if onDownload != nil && totalBytes > 0 {
			onDownload(totalBytes)
		}

		for i := 0; i < n; i++ {
			from := batch[i].From
			if !from.IsValid() {
				from = oAddrPort
			}
			fromAddr := sender.RestoreReadFrom(from.Addr().Unmap()).Unmap()
			fromAddrPort := netip.AddrPortFrom(fromAddr, from.Port())

			if writeSingle != nil {
				_, writeErr = writeSingle.WriteBackAddrPort(batch[i].Data, fromAddrPort)
			} else {
				_, writeErr = writeBack.WriteBack(batch[i].Data, net.UDPAddrFromAddrPort(fromAddrPort))
			}
			if writeErr != nil {
				break
			}
		}
		if put != nil {
			put()
		}
		if writeErr != nil {
			return
		}
	}
}
