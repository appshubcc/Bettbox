package tun

import (
	"net/netip"
	"slices"
	"strconv"
	"testing"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	_ "github.com/metacubex/mihomo/hub/executor"
)

func parseRawProfile(t *testing.T, content string) *config.RawConfig {
	t.Helper()
	rawCfg, err := config.UnmarshalRawConfig([]byte(content))
	if err != nil {
		t.Fatal(err)
	}
	return rawCfg
}

func TestIsPublicIPv6(t *testing.T) {
	cases := []struct {
		addr string
		want bool
	}{
		{"2408:4001:f00::37", true},
		{"2001:4860:4860::8888", true},
		{"fdfe:dcba:9876::1", false},
		{"fd7a:115c:a1e0::1", false},
		{"fc00::1", false},
		{"fe80::1", false},
		{"::1", false},
		{"::ffff:1.1.1.1", false},
		{"192.168.1.7", false},
	}
	for _, item := range cases {
		if got := isPublicIPv6(netip.MustParseAddr(item.addr)); got != item.want {
			t.Errorf("isPublicIPv6(%s) = %t, want %t", item.addr, got, item.want)
		}
	}
}

func TestPrepareRawTunIPv6(t *testing.T) {
	previousAndroid, previousCheck := isAndroid, hasOutboundIPv6
	defer func() { isAndroid, hasOutboundIPv6 = previousAndroid, previousCheck }()

	cases := []struct {
		name      string
		android   bool
		ipv6      bool
		outbound  bool
		wantInet6 int
		wantFake6 string
		wantSaved int
	}{
		{"desktop ipv6 off with outbound", false, false, true, 0, "", 1},
		{"desktop ipv6 on without outbound", false, true, false, 0, "", 1},
		{"desktop ipv6 on with outbound", false, true, true, 1, "2001:2::1/48", 1},
		{"android skipped", true, true, false, 1, "2001:2::1/48", 0},
	}
	for _, item := range cases {
		t.Run(item.name, func(t *testing.T) {
			isAndroid = item.android
			var gotIface, gotDevice string
			hasOutboundIPv6 = func(interfaceName, tunDevice string) bool {
				gotIface, gotDevice = interfaceName, tunDevice
				return item.outbound
			}
			rawCfg := parseRawProfile(t, "ipv6: "+strconv.FormatBool(item.ipv6)+"\ninterface-name: Ethernet\ndns:\n  fake-ip-range6: 2001:2::1/48\ntun:\n  device: Bettbox\n")
			saved := PrepareRawIPv6(rawCfg)
			if len(rawCfg.Tun.Inet6Address) != item.wantInet6 {
				t.Errorf("inet6-address count = %d, want %d", len(rawCfg.Tun.Inet6Address), item.wantInet6)
			}
			if rawCfg.DNS.FakeIPRange6 != item.wantFake6 {
				t.Errorf("fake-ip-range6 = %q, want %q", rawCfg.DNS.FakeIPRange6, item.wantFake6)
			}
			if len(saved) != item.wantSaved {
				t.Errorf("saved count = %d, want %d", len(saved), item.wantSaved)
			}
			if !item.android && item.ipv6 && (gotIface != "Ethernet" || gotDevice != "Bettbox") {
				t.Errorf("hasOutboundIPv6 args = (%q, %q), want (Ethernet, Bettbox)", gotIface, gotDevice)
			}
		})
	}
}

func TestSyncTunInet6(t *testing.T) {
	previousHome := constant.Path.HomeDir()
	constant.SetHomeDir(t.TempDir())
	defer constant.SetHomeDir(previousHome)
	previousAndroid, previousCheck := isAndroid, hasOutboundIPv6
	defer func() { isAndroid, hasOutboundIPv6 = previousAndroid, previousCheck }()

	isAndroid = false
	outbound := false
	hasOutboundIPv6 = func(string, string) bool { return outbound }
	desired := CloneSortedPrefixes(config.DefaultRawConfig().Tun.Inet6Address)

	offCfg, err := config.ParseRawConfig(parseRawProfile(t, "ipv6: false\n"))
	if err != nil {
		t.Fatal(err)
	}
	outbound = true
	if changed := SyncInet6(offCfg, desired); changed || len(offCfg.General.Tun.Inet6Address) != 0 {
		t.Fatalf("ipv6=false should keep inet6 empty: changed=%t len=%d", changed, len(offCfg.General.Tun.Inet6Address))
	}
	offCfg.General.Tun.Inet6Address = slices.Clone(desired)
	if changed := SyncInet6(offCfg, desired); !changed || len(offCfg.General.Tun.Inet6Address) != 0 {
		t.Fatalf("ipv6=false should clear existing inet6: changed=%t len=%d", changed, len(offCfg.General.Tun.Inet6Address))
	}

	rawOn := parseRawProfile(t, "ipv6: true\n")
	outbound = false
	saved := PrepareRawIPv6(rawOn)
	onCfg, err := config.ParseRawConfig(rawOn)
	if err != nil {
		t.Fatal(err)
	}
	if len(onCfg.General.Tun.Inet6Address) != 0 {
		t.Fatalf("expected empty inet6 when outbound ipv6 is unavailable")
	}
	outbound = true
	if changed := SyncInet6(onCfg, saved); !changed || len(onCfg.General.Tun.Inet6Address) != 1 {
		t.Fatalf("expected inet6 enabled when outbound ipv6 becomes available: changed=%t len=%d", changed, len(onCfg.General.Tun.Inet6Address))
	}
	if changed := SyncInet6(onCfg, saved); changed {
		t.Fatalf("expected second sync with same state to be a no-op")
	}
	outbound = false
	if changed := SyncInet6(onCfg, saved); !changed || len(onCfg.General.Tun.Inet6Address) != 0 {
		t.Fatalf("expected inet6 cleared when outbound ipv6 becomes unavailable: changed=%t len=%d", changed, len(onCfg.General.Tun.Inet6Address))
	}
	outbound = true
	if changed := SyncInet6(onCfg, nil); changed || len(onCfg.General.Tun.Inet6Address) != 0 {
		t.Fatalf("explicit empty tun inet6 should not be overridden: changed=%t len=%d", changed, len(onCfg.General.Tun.Inet6Address))
	}
	multi := []netip.Prefix{
		netip.MustParsePrefix("fdfe:dcba:9876::5/126"),
		netip.MustParsePrefix("fdfe:dcba:9876::1/126"),
	}
	onCfg.General.Tun.Inet6Address = multi
	if changed := SyncInet6(onCfg, CloneSortedPrefixes(multi)); changed {
		t.Fatalf("unsorted equivalent inet6 slices should not trigger change")
	}
	isAndroid = true
	onCfg.General.Tun.Inet6Address = nil
	if changed := SyncInet6(onCfg, saved); changed || len(onCfg.General.Tun.Inet6Address) != 0 {
		t.Fatalf("android should skip SyncInet6")
	}
}
