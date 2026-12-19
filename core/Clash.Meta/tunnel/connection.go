package tunnel

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"
	"time"

	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/common/net/packet"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

type packetSender struct {
	ctx        context.Context
	cancel     context.CancelFunc
	closedFlag atomic.Bool

	mu           sync.Mutex
	pc           C.PacketConn
	proxy        C.WriteBackProxy
	batchWriter  packet.BatchWriteTo
	onUpload     func(int64)
	queue        []C.PacketAdapter
	draining     bool
	closed       bool
	deadline     udpDeadline
	lastAddrPort netip.AddrPort
	lastUDPAddr  *net.UDPAddr

	mapping      packetSenderMapping
	mappingMutex sync.RWMutex
}

func newPacketSender() C.PacketSender {
	return &packetSender{}
}

func (s *packetSender) AddMapping(originMetadata *C.Metadata, metadata *C.Metadata) {
	s.mappingMutex.Lock()
	s.mapping.add(originMetadata, metadata)
	s.mappingMutex.Unlock()
}

func (s *packetSender) RestoreReadFrom(addr netip.Addr) netip.Addr {
	s.mappingMutex.RLock()
	originAddr := s.mapping.lookupOrigin(addr)
	s.mappingMutex.RUnlock()
	return originAddr
}

type udpDeadline struct {
	last time.Time
}

func (d *udpDeadline) refresh(pc C.PacketConn) {
	now := time.Now()
	if !d.last.IsZero() {
		if elapsed := now.Sub(d.last); elapsed >= 0 && elapsed < time.Second {
			return
		}
	}
	d.last = now
	_ = pc.SetReadDeadline(now.Add(udpTimeout))
}

func (s *packetSender) processPacket(pc C.PacketConn, packet C.PacketAdapter) bool {
	defer packet.Drop()
	metadata := packet.Metadata()

	var addr *net.UDPAddr

	s.mappingMutex.RLock()
	targetAddr := s.mapping.lookupTarget(metadata)
	s.mappingMutex.RUnlock()

	if targetAddr.IsValid() {
		addr = s.udpAddrFor(netip.AddrPortFrom(targetAddr, metadata.DstPort))
	}

	if addr == nil {
		originMetadata := metadata
		metadata = metadata.Clone()

		_ = preHandleMetadata(metadata)
		metadata = metadata.Pure()
		if metadata.Host != "" {
			if err := pc.ResolveUDP(s.resolveContext(), metadata); err != nil {
				log.Warnln("[UDP] Resolve Ip error: %s", err)
				return false
			}
		}

		if !metadata.DstIP.IsValid() {
			log.Warnln("[UDP] Destination ip not valid: %#v", metadata)
			return false
		}
		s.AddMapping(originMetadata, metadata)
		addr = s.udpAddrFor(netip.AddrPortFrom(metadata.DstIP, metadata.DstPort))
	}
	return handleUDPToRemote(packet, pc, addr) == nil
}

func (s *packetSender) Process(pc C.PacketConn, proxy C.WriteBackProxy) {
	batchWriter, onUpload := resolveUDPBatchWriter(pc)
	s.mu.Lock()
	s.pc, s.proxy = pc, proxy
	s.batchWriter, s.onUpload = batchWriter, onUpload
	start := !s.closed && !s.draining && len(s.queue) != 0
	s.draining = s.draining || start
	s.mu.Unlock()
	if start {
		s.drain()
	}
}

func (s *packetSender) drain() {
	var spare []C.PacketAdapter
	for {
		s.mu.Lock()
		batch, pc, proxy := s.queue, s.pc, s.proxy
		if s.closed || len(batch) == 0 {
			if !s.closed && cap(spare) <= 64 {
				s.queue = spare[:0]
			} else {
				s.queue = nil
			}
			s.draining = false
			s.mu.Unlock()
			return
		}
		s.queue = spare
		s.mu.Unlock()
		var sent bool
		if s.batchWriter != nil && len(batch) >= 2 {
			sent = s.processBatch(pc, proxy, batch)
		} else {
			for index, pkt := range batch {
				batch[index] = nil
				if s.closedFlag.Load() {
					pkt.Drop()
					continue
				}
				if proxy != nil {
					proxy.UpdateWriteBack(pkt)
				}
				if s.processPacket(pc, pkt) {
					sent = true
				}
			}
		}
		if sent && !s.closedFlag.Load() {
			s.deadline.refresh(pc)
		}
		spare = batch[:0]
	}
}

func (s *packetSender) Send(packet C.PacketAdapter) {
	var single [1]C.PacketAdapter
	single[0] = packet
	s.SendBatch(single[:])
}

func (s *packetSender) SendBatch(packets []C.PacketAdapter) {
	if len(packets) == 0 {
		return
	}
	s.mu.Lock()
	if s.closed {
		s.mu.Unlock()
		for _, pkt := range packets {
			pkt.Drop()
		}
		return
	}
	avail := udpSenderCapacity() - len(s.queue)
	if avail <= 0 {
		s.mu.Unlock()
		for _, pkt := range packets {
			pkt.Drop()
		}
		return
	}
	accepted := packets
	var dropped []C.PacketAdapter
	if len(packets) > avail {
		accepted = packets[:avail]
		dropped = packets[avail:]
	}
	s.queue = append(s.queue, accepted...)
	start := s.pc != nil && !s.draining
	s.draining = s.draining || start
	s.mu.Unlock()
	for _, pkt := range dropped {
		pkt.Drop()
	}
	if start {
		N.GoAsync(s.drain)
	}
}

func (s *packetSender) Close() {
	s.closedFlag.Store(true)
	s.mu.Lock()
	cancel := s.cancel
	s.cancel = nil
	queue := s.queue
	s.queue, s.closed = nil, true
	s.mu.Unlock()
	if cancel != nil {
		cancel()
	}
	for _, packet := range queue {
		packet.Drop()
	}
}

func (s *packetSender) DoSniff(metadata *C.Metadata) error { return nil }

func handleUDPToRemote(packet C.UDPPacket, pc C.PacketConn, addr *net.UDPAddr) error {
	if addr == nil {
		return errors.New("udp addr invalid")
	}

	if _, err := pc.WriteTo(packet.Data(), addr); err != nil {
		return err
	}

	return nil
}

func handleUDPToLocal(writeBack C.WriteBack, pc C.PacketConn, sender C.PacketSender, key string, oAddrPort netip.AddrPort) {
	defer func() {
		sender.Close()
		_ = pc.Close()
		closeAllLocalCoon(key)
		natTable.Delete(key)
	}()

	var deadline udpDeadline
	writeBackAddrPort, _ := writeBack.(C.WriteBackAddrPort)
	if writeBatchBack, ok := writeBack.(C.WriteBatchBackAddrPort); ok {
		if batchReader, onDownload := resolveUDPBatchReader(pc); batchReader != nil {
			handleUDPToLocalBatch(writeBatchBack, writeBackAddrPort, pc, batchReader, onDownload, sender, oAddrPort)
			return
		}
	}
	for {
		deadline.refresh(pc)
		data, put, from, err := pc.WaitReadFrom()
		if err != nil {
			return
		}

		fromUDPAddr, isUDPAddr := from.(*net.UDPAddr)
		if !isUDPAddr {
			fromUDPAddr = net.UDPAddrFromAddrPort(oAddrPort) // oAddrPort was Unmapped
			log.Warnln("server return a [%T](%s) which isn't a *net.UDPAddr, force replace to (%s), this may be caused by a wrongly implemented server", from, from, oAddrPort)
		} else if fromUDPAddr == nil {
			fromUDPAddr = net.UDPAddrFromAddrPort(oAddrPort) // oAddrPort was Unmapped
			log.Warnln("server return a nil *net.UDPAddr, force replace to (%s), this may be caused by a wrongly implemented server", oAddrPort)
		}

		fromAddrPort := fromUDPAddr.AddrPort()
		fromAddr := fromAddrPort.Addr().Unmap()

		// restore DestinationNAT
		fromAddr = sender.RestoreReadFrom(fromAddr).Unmap()

		fromAddrPort = netip.AddrPortFrom(fromAddr, fromAddrPort.Port())

		if writeBackAddrPort != nil {
			_, err = writeBackAddrPort.WriteBackAddrPort(data, fromAddrPort)
		} else {
			_, err = writeBack.WriteBack(data, net.UDPAddrFromAddrPort(fromAddrPort))
		}
		if put != nil {
			put()
		}
		if err != nil {
			return
		}
	}
}

func closeAllLocalCoon(lAddr string) {
	natTable.RangeForLocalConn(lAddr, func(key string, value *net.UDPConn) bool {
		conn := value

		conn.Close()
		log.Debugln("Closing TProxy local conn... lAddr=%s rAddr=%s", lAddr, key)
		return true
	})
}

func handleSocket(inbound, outbound net.Conn) {
	N.Relay(inbound, outbound)
}
