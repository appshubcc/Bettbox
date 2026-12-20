//go:build android && cmfa

package dns

import (
	"sync/atomic"

	"github.com/metacubex/mihomo/component/resolver"
)

var systemResolver atomic.Pointer[[]dnsClient]

func FlushCacheWithDefaultResolver() {
	resolver.ClearCache()
	resolver.ResetConnection()
}

func UpdateSystemDNS(addr []string) {
	if len(addr) == 0 {
		systemResolver.Store(nil)
		return
	}

	ns := make([]NameServer, 0, len(addr))
	for _, d := range addr {
		ns = append(ns, NameServer{Addr: d})
	}

	clients := transform(ns, nil)
	systemResolver.Store(&clients)
}

func loadSystemResolver() []dnsClient {
	if clients := systemResolver.Load(); clients != nil {
		return *clients
	}
	return nil
}

func (c *systemClient) getDnsClients() ([]dnsClient, error) {
	return loadSystemResolver(), nil
}

func (c *systemClient) ResetConnection() {
	for _, r := range loadSystemResolver() {
		r.ResetConnection()
	}
}
