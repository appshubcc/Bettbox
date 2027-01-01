package cachefile

import (
	"net/netip"
)

type FakeIpStore struct {
	*CacheFile
	bucketName []byte
	batch      *fakeipBatch
}

func (c *CacheFile) FakeIpStore() *FakeIpStore {
	return c.getFakeIpStore(&c.fakeip4, bucketFakeip)
}

func (c *CacheFile) FakeIpStore6() *FakeIpStore {
	return c.getFakeIpStore(&c.fakeip6, bucketFakeip6)
}

func (c *FakeIpStore) GetByHost(host string) (ip netip.Addr, exist bool) {
	if c.DB == nil {
		return
	}
	return c.batch.getByHost(host)
}

func (c *FakeIpStore) PutByHost(host string, ip netip.Addr) {
	if c.DB == nil {
		return
	}
	c.batch.put(host, ip.AsSlice())
}

func (c *FakeIpStore) GetByIP(ip netip.Addr) (host string, exist bool) {
	if c.DB == nil {
		return
	}
	return c.batch.getByIP(ip)
}

func (c *FakeIpStore) PutByIP(ip netip.Addr, host string) {
	if c.DB == nil {
		return
	}
	addr := ip.AsSlice()
	if len(addr) == 0 {
		return
	}
	c.batch.put(string(addr), []byte(host))
}

func (c *FakeIpStore) DelByIP(ip netip.Addr) {
	if c.DB == nil {
		return
	}
	c.batch.delByIP(ip)
}

func (c *FakeIpStore) PutAllocation(ip netip.Addr, host, offsetKey string) {
	if c.DB == nil {
		return
	}
	c.batch.putAllocation(ip, host, offsetKey)
}

func (c *FakeIpStore) FlushFakeIP() error {
	if c.DB == nil {
		return nil
	}
	return c.batch.clearBucket()
}
