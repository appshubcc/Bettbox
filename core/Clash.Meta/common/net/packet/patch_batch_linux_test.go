//go:build linux || android

package packet

import (
	"encoding/binary"
	"net"
	"net/netip"
	"testing"
	"unsafe"

	"golang.org/x/sys/unix"
)

func TestLinuxMmsghdrLayoutAndParseRawSockaddr(t *testing.T) {
	ptrSize := unsafe.Sizeof(uintptr(0))
	if ptrSize == 8 && unsafe.Sizeof(linuxMmsghdr{}) != 64 {
		t.Fatalf("64-bit linuxMmsghdr size=%d want=64", unsafe.Sizeof(linuxMmsghdr{}))
	}
	if ptrSize == 4 && unsafe.Sizeof(linuxMmsghdr{}) != 32 {
		t.Fatalf("32-bit linuxMmsghdr size=%d want=32", unsafe.Sizeof(linuxMmsghdr{}))
	}

	var sa4 unix.RawSockaddrInet4
	sa4.Family = unix.AF_INET
	sa4.Addr = [4]byte{1, 1, 1, 1}
	binary.BigEndian.PutUint16((*[2]byte)(unsafe.Pointer(&sa4.Port))[:], 5353)
	got4 := parseRawSockaddr((*unix.RawSockaddrAny)(unsafe.Pointer(&sa4)), unix.SizeofSockaddrInet4)
	if got4 != netip.MustParseAddrPort("1.1.1.1:5353") {
		t.Fatalf("got4=%v", got4)
	}

	var sa6 unix.RawSockaddrInet6
	sa6.Family = unix.AF_INET6
	sa6.Addr = [16]byte{0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff, 8, 8, 8, 8}
	binary.BigEndian.PutUint16((*[2]byte)(unsafe.Pointer(&sa6.Port))[:], 443)
	gotMapped := parseRawSockaddr((*unix.RawSockaddrAny)(unsafe.Pointer(&sa6)), unix.SizeofSockaddrInet6)
	if gotMapped != netip.MustParseAddrPort("8.8.8.8:443") {
		t.Fatalf("gotMapped=%v", gotMapped)
	}

	if invalid := parseRawSockaddr((*unix.RawSockaddrAny)(unsafe.Pointer(&sa4)), 1); invalid.IsValid() {
		t.Fatalf("expected invalid AddrPort for short namelen, got %v", invalid)
	}
}

func TestEnhanceUDPConnWaitReadBatchFromLoopback(t *testing.T) {
	srv, err := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 0})
	if err != nil {
		t.Fatalf("ListenUDP: %v", err)
	}
	defer srv.Close()

	cli, err := net.DialUDP("udp4", nil, srv.LocalAddr().(*net.UDPAddr))
	if err != nil {
		t.Fatalf("DialUDP: %v", err)
	}
	defer cli.Close()

	for i := 0; i < 4; i++ {
		if _, err := cli.Write([]byte{byte('a' + i), 'z'}); err != nil {
			t.Fatalf("Write: %v", err)
		}
	}

	ec := NewEnhancePacketConn(srv).(*enhanceUDPConn)
	var dst [UDPBatchReadSize]BatchPacket
	var received int
	for received < 4 {
		n, put, err := ec.WaitReadBatchFrom(dst[:])
		if err != nil {
			t.Fatalf("WaitReadBatchFrom: %v", err)
		}
		received += n
		if put != nil {
			put()
		}
	}
	if received != 4 {
		t.Fatalf("received=%d want=4", received)
	}
}
