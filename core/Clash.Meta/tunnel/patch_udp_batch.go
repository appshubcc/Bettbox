package tunnel

import (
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

func (s *packetSender) resolveTargetAddrPort(pc C.PacketConn, pkt C.PacketAdapter) (netip.AddrPort, bool) {
	metadata := pkt.Metadata()

	s.mappingMutex.RLock()
	targetAddr := s.mapping.lookupTarget(metadata)
	s.mappingMutex.RUnlock()

	if targetAddr.IsValid() {
		return netip.AddrPortFrom(targetAddr.Unmap(), metadata.DstPort), true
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
		if runLen == 0 {
			return
		}
		n, err := s.batchWriter.WriteBatchTo(payloads[:runLen], runAddr)
		if n > 0 {
			sentAny = true
			if s.onUpload != nil {
				var totalBytes int64
				for i := 0; i < n; i++ {
					totalBytes += int64(len(payloads[i]))
				}
				if totalBytes > 0 {
					s.onUpload(totalBytes)
				}
			}
		}
		_ = err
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
		dst, ok := s.resolveTargetAddrPort(pc, pkt)
		if !ok {
			pkt.Drop()
			continue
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

func flushUDPBatchRun(
	writeBatch C.WriteBatchBackAddrPort,
	writeSingle C.WriteBackAddrPort,
	payloads [][]byte,
	addr netip.AddrPort,
) error {
	if len(payloads) == 0 {
		return nil
	}
	if len(payloads) == 1 && writeSingle != nil {
		_, err := writeSingle.WriteBackAddrPort(payloads[0], addr)
		return err
	}
	_, err := writeBatch.WriteBatchBackAddrPort(payloads, addr)
	return err
}

func handleUDPToLocalBatch(
	writeBatch C.WriteBatchBackAddrPort,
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
		payloads [packet.UDPBatchReadSize][]byte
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
			runLen     int
			runAddr    netip.AddrPort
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

			if runLen > 0 && fromAddrPort != runAddr {
				if writeErr = flushUDPBatchRun(writeBatch, writeSingle, payloads[:runLen], runAddr); writeErr != nil {
					break
				}
				runLen = 0
			}
			runAddr = fromAddrPort
			payloads[runLen] = batch[i].Data
			runLen++
		}
		if writeErr == nil && runLen > 0 {
			writeErr = flushUDPBatchRun(writeBatch, writeSingle, payloads[:runLen], runAddr)
		}
		if put != nil {
			put()
		}
		if writeErr != nil {
			return
		}
	}
}
