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

type packetSenderMapping struct {
	inlineFwdSet    bool
	inlineFwdHost   string
	inlineFwdIP     netip.Addr
	inlineFwdTarget netip.Addr

	inlineRevSet    bool
	inlineRevTarget netip.Addr
	inlineRevOrigin netip.Addr

	originToTarget map[string]netip.Addr
	targetToOrigin map[netip.Addr]netip.Addr
}

func (m *packetSenderMapping) matchInlineOrigin(meta *C.Metadata) bool {
	if m.inlineFwdHost != "" {
		return meta.Host == m.inlineFwdHost
	}
	return meta.Host == "" && meta.DstIP == m.inlineFwdIP
}

func (m *packetSenderMapping) inlineOriginKey() string {
	if m.inlineFwdHost != "" {
		return m.inlineFwdHost
	}
	if m.inlineFwdIP.IsValid() {
		return m.inlineFwdIP.String()
	}
	return "<nil>"
}

func (m *packetSenderMapping) add(originMetadata *C.Metadata, metadata *C.Metadata) {
	originAddr := originMetadata.DstIP
	targetAddr := metadata.DstIP

	if m.originToTarget == nil {
		if !m.inlineFwdSet {
			if originMetadata.Host != "" {
				m.inlineFwdHost = originMetadata.Host
			} else {
				m.inlineFwdIP = originMetadata.DstIP
			}
			m.inlineFwdTarget = targetAddr
			m.inlineFwdSet = true
		} else if m.matchInlineOrigin(originMetadata) {
			if !m.inlineFwdTarget.IsValid() {
				m.inlineFwdTarget = targetAddr
			}
		} else {
			m.originToTarget = make(map[string]netip.Addr, 2)
			m.originToTarget[m.inlineOriginKey()] = m.inlineFwdTarget
			originKey := originMetadata.String()
			if addr := m.originToTarget[originKey]; !addr.IsValid() {
				m.originToTarget[originKey] = targetAddr
			}
		}
	} else {
		originKey := originMetadata.String()
		if addr := m.originToTarget[originKey]; !addr.IsValid() {
			m.originToTarget[originKey] = targetAddr
		}
	}

	if m.targetToOrigin == nil {
		if !m.inlineRevSet {
			m.inlineRevTarget = targetAddr
			m.inlineRevOrigin = originAddr
			m.inlineRevSet = true
		} else if m.inlineRevTarget == targetAddr {
			if !m.inlineRevOrigin.IsValid() {
				m.inlineRevOrigin = originAddr
			}
		} else {
			m.targetToOrigin = make(map[netip.Addr]netip.Addr, 2)
			m.targetToOrigin[m.inlineRevTarget] = m.inlineRevOrigin
			if addr := m.targetToOrigin[targetAddr]; !addr.IsValid() {
				m.targetToOrigin[targetAddr] = originAddr
			}
		}
	} else {
		if addr := m.targetToOrigin[targetAddr]; !addr.IsValid() {
			m.targetToOrigin[targetAddr] = originAddr
		}
	}
}

func (m *packetSenderMapping) lookupTarget(meta *C.Metadata) netip.Addr {
	if m.originToTarget == nil {
		if m.inlineFwdSet && m.matchInlineOrigin(meta) {
			return m.inlineFwdTarget
		}
		return netip.Addr{}
	}
	return m.originToTarget[meta.String()]
}

func (m *packetSenderMapping) lookupOrigin(targetAddr netip.Addr) netip.Addr {
	if m.targetToOrigin == nil {
		if m.inlineRevSet && m.inlineRevTarget == targetAddr && m.inlineRevOrigin.IsValid() {
			return m.inlineRevOrigin
		}
		return targetAddr
	}
	if originAddr := m.targetToOrigin[targetAddr]; originAddr.IsValid() {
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
