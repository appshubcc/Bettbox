package dns

import (
	"context"
	"fmt"
	"sync"
	"sync/atomic"

	D "github.com/miekg/dns"
	"golang.org/x/exp/slices"
)

type easyTierDNSClient struct {
	name string
}

type easyTierResolverEntry struct {
	id     uint64
	client dnsClient
}

var (
	easyTierResolverID atomic.Uint64
	easyTierResolverMu sync.RWMutex
	easyTierResolvers  = map[string][]easyTierResolverEntry{}
)

var _ dnsClient = (*easyTierDNSClient)(nil)

func RegisterEasyTierDnsClient(name string, client dnsClient) func() {
	id := easyTierResolverID.Add(1)
	easyTierResolverMu.Lock()
	easyTierResolvers[name] = append(easyTierResolvers[name], easyTierResolverEntry{
		id:     id,
		client: client,
	})
	easyTierResolverMu.Unlock()

	return func() {
		easyTierResolverMu.Lock()
		entries := slices.DeleteFunc(easyTierResolvers[name], func(entry easyTierResolverEntry) bool {
			return entry.id == id
		})
		if len(entries) == 0 {
			delete(easyTierResolvers, name)
		} else {
			easyTierResolvers[name] = entries
		}
		easyTierResolverMu.Unlock()
	}
}

func newEasyTierClient(name string) *easyTierDNSClient {
	return &easyTierDNSClient{name: name}
}

func (c *easyTierDNSClient) Address() string {
	return "easytier://" + c.name
}

func (c *easyTierDNSClient) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	easyTierResolverMu.RLock()
	entries := easyTierResolvers[c.name]
	var entry easyTierResolverEntry
	if len(entries) > 0 {
		entry = entries[len(entries)-1]
	}
	easyTierResolverMu.RUnlock()
	if entry.client == nil {
		return nil, fmt.Errorf("proxy %q does not provide EasyTier DNS", c.name)
	}
	return entry.client.ExchangeContext(ctx, m)
}

func (c *easyTierDNSClient) ResetConnection() {}
