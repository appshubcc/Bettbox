package sing_tun

import (
	"bytes"
	"encoding/binary"
	"net/netip"
	"syscall"
	"testing"

	tun "github.com/metacubex/sing-tun"
)

func TestBuildICMPUnreachableIPv4(t *testing.T) {
	src := netip.MustParseAddrPort("198.18.0.1:54321")
	dst := netip.MustParseAddrPort("198.18.0.2:443")
	pkt := buildICMPUnreachableIPv4(0, src, dst, 100)

	if len(pkt) != 56 {
		t.Fatalf("expected 56 bytes, got %d", len(pkt))
	}
	if pkt[0] != 0x45 {
		t.Errorf("expected IPv4 version 4, got 0x%x", pkt[0])
	}
	if pkt[9] != 1 {
		t.Errorf("expected protocol ICMP(1), got %d", pkt[9])
	}
	if pkt[20] != 3 || pkt[21] != 3 {
		t.Errorf("expected ICMP type 3 code 3, got type %d code %d", pkt[20], pkt[21])
	}
	if binary.BigEndian.Uint16(pkt[48:50]) != 54321 {
		t.Errorf("expected orig src port 54321, got %d", binary.BigEndian.Uint16(pkt[48:50]))
	}
	if binary.BigEndian.Uint16(pkt[50:52]) != 443 {
		t.Errorf("expected orig dst port 443, got %d", binary.BigEndian.Uint16(pkt[50:52]))
	}
	if c := checksum(0, pkt[:20]); c != 0 {
		t.Errorf("ip checksum verification failed, got 0x%x", c)
	}
	if c := checksum(0, pkt[20:56]); c != 0 {
		t.Errorf("icmp checksum verification failed, got 0x%x", c)
	}
}

func TestBuildICMPUnreachableIPv6(t *testing.T) {
	src := netip.MustParseAddrPort("[fd00::1]:54321")
	dst := netip.MustParseAddrPort("[fd00::2]:443")
	pkt := buildICMPUnreachableIPv6(0, src, dst, 100)

	if len(pkt) != 96 {
		t.Fatalf("expected 96 bytes, got %d", len(pkt))
	}
	if pkt[0] != 0x60 {
		t.Errorf("expected IPv6 version 6, got 0x%x", pkt[0])
	}
	if pkt[6] != 58 {
		t.Errorf("expected next header ICMPv6(58), got %d", pkt[6])
	}
	if pkt[40] != 1 || pkt[41] != 4 {
		t.Errorf("expected ICMPv6 type 1 code 4, got type %d code %d", pkt[40], pkt[41])
	}
	if binary.BigEndian.Uint16(pkt[88:90]) != 54321 {
		t.Errorf("expected orig src port 54321, got %d", binary.BigEndian.Uint16(pkt[88:90]))
	}
	if binary.BigEndian.Uint16(pkt[90:92]) != 443 {
		t.Errorf("expected orig dst port 443, got %d", binary.BigEndian.Uint16(pkt[90:92]))
	}
}

func TestSendICMPUnreachable(t *testing.T) {
	var buf bytes.Buffer
	src := netip.MustParseAddrPort("198.18.0.1:12345")
	dst := netip.MustParseAddrPort("198.18.0.2:443")
	err := sendICMPUnreachable(&buf, src, dst, 64)
	if err != nil {
		t.Fatal(err)
	}
	if buf.Len() != tun.PacketOffset+56 {
		t.Fatalf("expected %d bytes written, got %d", tun.PacketOffset+56, buf.Len())
	}
	pkt := buf.Bytes()
	if tun.PacketOffset == 4 && !bytes.Equal(pkt[:4], []byte{0, 0, 0, syscall.AF_INET}) {
		t.Errorf("expected AF_INET header, got %v", pkt[:4])
	}
	if pkt[tun.PacketOffset] != 0x45 {
		t.Errorf("expected IPv4 packet after header, got 0x%x", pkt[tun.PacketOffset])
	}
}

func TestSendICMPUnreachableIPv6Header(t *testing.T) {
	var buf bytes.Buffer
	src := netip.MustParseAddrPort("[fd00::1]:12345")
	dst := netip.MustParseAddrPort("[fd00::2]:443")
	if err := sendICMPUnreachable(&buf, src, dst, 64); err != nil {
		t.Fatal(err)
	}
	pkt := buf.Bytes()
	if len(pkt) != tun.PacketOffset+96 {
		t.Fatalf("expected %d bytes written, got %d", tun.PacketOffset+96, len(pkt))
	}
	if tun.PacketOffset == 4 && !bytes.Equal(pkt[:4], []byte{0, 0, 0, syscall.AF_INET6}) {
		t.Errorf("expected AF_INET6 header, got %v", pkt[:4])
	}
	if pkt[tun.PacketOffset] != 0x60 {
		t.Errorf("expected IPv6 packet after header, got 0x%x", pkt[tun.PacketOffset])
	}
}

type headroomWriter struct {
	bytes.Buffer
}

func (w *headroomWriter) FrontHeadroom() int {
	return 10
}

func TestSendICMPUnreachableFrontHeadroom(t *testing.T) {
	var w headroomWriter
	src := netip.MustParseAddrPort("198.18.0.1:12345")
	dst := netip.MustParseAddrPort("198.18.0.2:443")
	if err := sendICMPUnreachable(&w, src, dst, 64); err != nil {
		t.Fatal(err)
	}
	pkt := w.Bytes()
	offset := 10 + tun.PacketOffset
	if len(pkt) != offset+56 {
		t.Fatalf("expected %d bytes written, got %d", offset+56, len(pkt))
	}
	if !bytes.Equal(pkt[:10], make([]byte, 10)) {
		t.Errorf("expected zeroed headroom, got %v", pkt[:10])
	}
	if pkt[offset] != 0x45 {
		t.Errorf("expected IPv4 packet at offset %d, got 0x%x", offset, pkt[offset])
	}
	if c := checksum(0, pkt[offset:offset+20]); c != 0 {
		t.Errorf("ip checksum verification failed, got 0x%x", c)
	}
}
