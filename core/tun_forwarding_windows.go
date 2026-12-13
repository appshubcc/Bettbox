//go:build windows

package main

import (
	"net"
	"unsafe"

	"github.com/metacubex/mihomo/log"
	"golang.org/x/sys/windows"
)

var (
	procGetIpInterfaceEntry = windows.NewLazySystemDLL("iphlpapi.dll").NewProc("GetIpInterfaceEntry")
	tunForwardingInterface  string
)

func ipv4ForwardingEnabled(index int) bool {
	row := windows.MibIpInterfaceRow{Family: windows.AF_INET, InterfaceIndex: uint32(index)}
	ret, _, _ := procGetIpInterfaceEntry.Call(uintptr(unsafe.Pointer(&row)))
	return ret == 0 && row.ForwardingEnabled != 0
}

func checkTunForwarding() {
	runLock.Lock()
	active := isRunning && currentConfig != nil && currentConfig.General.Tun.Enable && currentConfig.General.Tun.AutoRoute
	var interfaceName string
	if active {
		interfaceName = currentConfig.General.Interface
	}
	runLock.Unlock()

	var name string
	if active {
		var index int
		if interfaceName != "" {
			if iface, err := net.InterfaceByName(interfaceName); err == nil {
				index, name = iface.Index, iface.Name
			}
		} else if monitor := ipv6IfaceMonitor.Load(); monitor != nil {
			if iface := (*monitor).DefaultInterface(); iface != nil {
				index, name = iface.Index, iface.Name
			}
		}
		if name != "" && !ipv4ForwardingEnabled(index) {
			name = ""
		}
	}
	if name == tunForwardingInterface {
		return
	}
	tunForwardingInterface = name
	if name == "" {
		return
	}
	log.Warnln("[TUN] IPv4 forwarding is enabled on %s, outbound IPv4 may loop back into TUN", name)
	sendMessage(Message{Type: TunForwardingMessage, Data: name})
}
