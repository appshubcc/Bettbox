package tunnel

import (
	"context"
	"net"
	"net/netip"

	C "github.com/metacubex/mihomo/constant"
)

var canceledUDPContext = func() context.Context {
	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	return ctx
}()

type originKey struct {
	host string
	ip   netip.Addr
}

func makeOriginKey(meta *C.Metadata) originKey {
	if meta.Host != "" {
		return originKey{host: meta.Host}
	}
	return originKey{ip: meta.DstIP}
}

type addrMap[K comparable] struct {
	inlineSet bool
	inlineKey K
	inlineVal netip.Addr
	m         map[K]netip.Addr
}

func (a *addrMap[K]) put(k K, v netip.Addr) {
	if a.m == nil {
		if !a.inlineSet {
			a.inlineKey = k
			a.inlineVal = v
			a.inlineSet = true
			return
		}
		if a.inlineKey == k {
			if !a.inlineVal.IsValid() {
				a.inlineVal = v
			}
			return
		}
		a.m = make(map[K]netip.Addr, 2)
		a.m[a.inlineKey] = a.inlineVal
	}
	if cur := a.m[k]; !cur.IsValid() {
		a.m[k] = v
	}
}

func (a *addrMap[K]) get(k K) netip.Addr {
	if a.m == nil {
		if a.inlineSet && a.inlineKey == k {
			return a.inlineVal
		}
		return netip.Addr{}
	}
	return a.m[k]
}

type packetSenderMapping struct {
	originToTarget addrMap[originKey]
	targetToOrigin addrMap[netip.Addr]
}

func (m *packetSenderMapping) add(originMetadata *C.Metadata, metadata *C.Metadata) {
	m.originToTarget.put(makeOriginKey(originMetadata), metadata.DstIP)
	m.targetToOrigin.put(metadata.DstIP, originMetadata.DstIP)
}

func (m *packetSenderMapping) lookupTarget(meta *C.Metadata) netip.Addr {
	return m.originToTarget.get(makeOriginKey(meta))
}

func (m *packetSenderMapping) lookupOrigin(targetAddr netip.Addr) netip.Addr {
	if originAddr := m.targetToOrigin.get(targetAddr); originAddr.IsValid() {
		return originAddr
	}
	return targetAddr
}

func (s *packetSender) resolveContext() context.Context {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.closed {
		return canceledUDPContext
	}
	if s.ctx == nil {
		s.ctx, s.cancel = context.WithCancel(context.Background())
	}
	return s.ctx
}

func (s *packetSender) udpAddrFor(ap netip.AddrPort) *net.UDPAddr {
	if s.lastUDPAddr != nil && s.lastAddrPort == ap {
		return s.lastUDPAddr
	}
	addr := net.UDPAddrFromAddrPort(ap)
	s.lastAddrPort = ap
	s.lastUDPAddr = addr
	return addr
}
