package cachefile

import (
	"errors"
	"net/netip"
	"sort"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/bbolt"
)

const (
	fakeipFlushInterval   = time.Second
	fakeipFlushBatchLimit = 256
)

var cacheReady atomic.Bool

type fakeipStores struct {
	fakeipMu     sync.Mutex
	fakeipClosed bool
	fakeip4      *FakeIpStore
	fakeip6      *FakeIpStore
}

type fakeipEntry struct {
	val     []byte
	deleted bool
}

type fakeipBatch struct {
	cache      *CacheFile
	bucketName []byte

	writeMu sync.Mutex

	mu             sync.RWMutex
	pending        map[string]fakeipEntry
	flushing       map[string]fakeipEntry
	timer          *time.Timer
	timerGen       uint64
	flushTriggered bool
	closed         bool
}

func newFakeipBatch(cache *CacheFile, bucketName []byte) *fakeipBatch {
	return &fakeipBatch{
		cache:      cache,
		bucketName: bucketName,
	}
}

func (c *CacheFile) getFakeIpStore(slot **FakeIpStore, bucketName []byte) *FakeIpStore {
	c.fakeipMu.Lock()
	defer c.fakeipMu.Unlock()
	if *slot == nil {
		b := newFakeipBatch(c, bucketName)
		if c.fakeipClosed {
			b.closed = true
		}
		*slot = &FakeIpStore{
			CacheFile:  c,
			bucketName: bucketName,
			batch:      b,
		}
	}
	return *slot
}

func (c *CacheFile) Flush() error {
	if c == nil {
		return nil
	}
	c.fakeipMu.Lock()
	s4, s6 := c.fakeip4, c.fakeip6
	c.fakeipMu.Unlock()

	var firstErr error
	if s4 != nil {
		if err := s4.Flush(); err != nil {
			firstErr = err
		}
	}
	if s6 != nil {
		if err := s6.Flush(); err != nil && firstErr == nil {
			firstErr = err
		}
	}
	return firstErr
}

func (c *CacheFile) closeFakeipStores() error {
	if c == nil {
		return nil
	}
	c.fakeipMu.Lock()
	c.fakeipClosed = true
	s4, s6 := c.fakeip4, c.fakeip6
	c.fakeipMu.Unlock()

	var firstErr error
	if s4 != nil {
		if err := s4.batch.close(); err != nil {
			firstErr = err
		}
	}
	if s6 != nil {
		if err := s6.batch.close(); err != nil && firstErr == nil {
			firstErr = err
		}
	}
	return firstErr
}

func FlushPendingFakeIP() {
	if !cacheReady.Load() {
		return
	}
	_ = defaultCache.Flush()
}

func (c *FakeIpStore) Flush() error {
	if c == nil || c.batch == nil {
		return nil
	}
	return c.batch.flush()
}

func (b *fakeipBatch) getByHost(host string) (ip netip.Addr, exist bool) {
	if len(host) == 0 {
		return
	}
	b.mu.RLock()
	defer b.mu.RUnlock()
	if b.closed {
		return
	}
	if e, ok := b.pending[host]; ok {
		if e.deleted {
			return
		}
		return netip.AddrFromSlice(e.val)
	}
	if e, ok := b.flushing[host]; ok {
		if e.deleted {
			return
		}
		return netip.AddrFromSlice(e.val)
	}
	db := b.cache.DB
	if db == nil {
		return
	}
	_ = db.View(func(t *bbolt.Tx) error {
		if bucket := t.Bucket(b.bucketName); bucket != nil {
			if v := bucket.Get([]byte(host)); v != nil {
				ip, exist = netip.AddrFromSlice(v)
			}
		}
		return nil
	})
	return
}

func (b *fakeipBatch) getByIP(ip netip.Addr) (host string, exist bool) {
	addr := ip.AsSlice()
	if len(addr) == 0 {
		return
	}
	key := string(addr)
	b.mu.RLock()
	defer b.mu.RUnlock()
	if b.closed {
		return
	}
	if e, ok := b.pending[key]; ok {
		if e.deleted {
			return
		}
		return string(e.val), true
	}
	if e, ok := b.flushing[key]; ok {
		if e.deleted {
			return
		}
		return string(e.val), true
	}
	db := b.cache.DB
	if db == nil {
		return
	}
	_ = db.View(func(t *bbolt.Tx) error {
		if bucket := t.Bucket(b.bucketName); bucket != nil {
			if v := bucket.Get(addr); v != nil {
				host, exist = string(v), true
			}
		}
		return nil
	})
	return
}

func (b *fakeipBatch) put(key string, val []byte) {
	if len(key) == 0 {
		return
	}
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.closed || b.cache.DB == nil {
		return
	}
	if b.pending == nil {
		b.pending = make(map[string]fakeipEntry, 16)
	}
	b.pending[key] = fakeipEntry{val: val}
	b.scheduleLocked()
}

func (b *fakeipBatch) putAllocation(ip netip.Addr, host, offsetKey string) {
	addr := ip.AsSlice()
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.closed || b.cache.DB == nil {
		return
	}
	b.delByIPLocked(addr)
	if b.pending == nil {
		b.pending = make(map[string]fakeipEntry, 16)
	}
	b.pending[string(addr)] = fakeipEntry{val: []byte(host)}
	b.pending[host] = fakeipEntry{val: addr}
	b.pending[offsetKey] = fakeipEntry{val: addr}
	b.scheduleLocked()
}

func (b *fakeipBatch) delByIP(ip netip.Addr) {
	addr := ip.AsSlice()
	if len(addr) == 0 {
		return
	}
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.closed || b.cache.DB == nil {
		return
	}
	if b.delByIPLocked(addr) {
		b.scheduleLocked()
	}
}

func (b *fakeipBatch) delByIPLocked(addr []byte) bool {
	ipKey := string(addr)
	var host string
	found := false
	if e, ok := b.pending[ipKey]; ok {
		if e.deleted {
			return false
		}
		host = string(e.val)
		found = true
	} else if e, ok := b.flushing[ipKey]; ok {
		if e.deleted {
			return false
		}
		host = string(e.val)
		found = true
	} else {
		_ = b.cache.DB.View(func(t *bbolt.Tx) error {
			if bucket := t.Bucket(b.bucketName); bucket != nil {
				if v := bucket.Get(addr); v != nil {
					host = string(v)
					found = true
				}
			}
			return nil
		})
	}

	if !found {
		return false
	}

	if b.pending == nil {
		b.pending = make(map[string]fakeipEntry, 16)
	}
	b.pending[ipKey] = fakeipEntry{deleted: true}
	if len(host) > 0 {
		b.pending[host] = fakeipEntry{deleted: true}
	}
	return true
}

func (b *fakeipBatch) clearBucket() error {
	b.writeMu.Lock()
	defer b.writeMu.Unlock()

	b.mu.Lock()
	if b.closed {
		b.mu.Unlock()
		return nil
	}
	db := b.cache.DB
	b.stopTimerLocked()
	b.pending = nil
	b.mu.Unlock()

	if db == nil {
		return nil
	}
	return db.Update(func(t *bbolt.Tx) error {
		if t.Bucket(b.bucketName) == nil {
			return nil
		}
		return t.DeleteBucket(b.bucketName)
	})
}

func (b *fakeipBatch) stopTimerLocked() {
	if b.timer != nil {
		b.timer.Stop()
		b.timer = nil
		b.timerGen++
	}
}

func (b *fakeipBatch) armTimerLocked() {
	if b.timer != nil {
		return
	}
	b.timerGen++
	gen := b.timerGen
	b.timer = time.AfterFunc(fakeipFlushInterval, func() {
		b.onTimer(gen)
	})
}

func (b *fakeipBatch) scheduleLocked() {
	if len(b.pending) >= fakeipFlushBatchLimit {
		b.stopTimerLocked()
		if !b.flushTriggered {
			b.flushTriggered = true
			go b.flushAsync()
		}
		return
	}
	if !b.flushTriggered {
		b.armTimerLocked()
	}
}

func (b *fakeipBatch) onTimer(gen uint64) {
	b.mu.Lock()
	if b.timerGen != gen {
		b.mu.Unlock()
		return
	}
	b.timer = nil
	if b.closed || len(b.pending) == 0 || b.flushTriggered {
		b.mu.Unlock()
		return
	}
	b.flushTriggered = true
	b.mu.Unlock()
	b.flushAsync()
}

func (b *fakeipBatch) flushOnce() error {
	b.mu.Lock()
	if b.closed || len(b.pending) == 0 {
		b.mu.Unlock()
		return nil
	}
	db := b.cache.DB
	if db == nil {
		b.pending = nil
		b.stopTimerLocked()
		b.mu.Unlock()
		return nil
	}
	b.stopTimerLocked()
	batch := b.pending
	b.pending = nil
	b.flushing = batch
	b.mu.Unlock()

	err := applyFakeipBatch(db, b.bucketName, batch)

	b.mu.Lock()
	b.flushing = nil
	if err != nil {
		log.Warnln("[CacheFile] write cache to %s failed: %s", db.Path(), err.Error())
		if !b.closed && !errors.Is(err, bbolt.ErrDatabaseNotOpen) {
			if b.pending == nil {
				b.pending = batch
			} else {
				for k, v := range batch {
					if _, exists := b.pending[k]; !exists {
						b.pending[k] = v
					}
				}
			}
		}
	}
	b.mu.Unlock()
	return err
}

func (b *fakeipBatch) flushAsync() {
	b.writeMu.Lock()
	defer b.writeMu.Unlock()

	for {
		err := b.flushOnce()
		b.mu.Lock()
		if b.closed || len(b.pending) == 0 {
			b.flushTriggered = false
			b.mu.Unlock()
			return
		}
		if err != nil {
			b.flushTriggered = false
			if !errors.Is(err, bbolt.ErrDatabaseNotOpen) {
				b.armTimerLocked()
			}
			b.mu.Unlock()
			return
		}
		if len(b.pending) < fakeipFlushBatchLimit {
			b.flushTriggered = false
			b.armTimerLocked()
			b.mu.Unlock()
			return
		}
		b.mu.Unlock()
	}
}

func (b *fakeipBatch) flush() error {
	b.writeMu.Lock()
	defer b.writeMu.Unlock()

	err := b.flushOnce()
	b.mu.Lock()
	if !b.closed && len(b.pending) > 0 && !b.flushTriggered && !errors.Is(err, bbolt.ErrDatabaseNotOpen) {
		b.scheduleLocked()
	}
	b.mu.Unlock()
	return err
}

func (b *fakeipBatch) close() error {
	b.writeMu.Lock()
	defer b.writeMu.Unlock()

	b.mu.Lock()
	if b.closed {
		b.mu.Unlock()
		return nil
	}
	b.closed = true
	b.stopTimerLocked()
	batch := b.pending
	b.pending = nil
	db := b.cache.DB
	b.mu.Unlock()

	if len(batch) == 0 || db == nil {
		return nil
	}
	err := applyFakeipBatch(db, b.bucketName, batch)
	if err != nil {
		log.Warnln("[CacheFile] write cache to %s failed: %s", db.Path(), err.Error())
	}
	return err
}

func applyFakeipBatch(db *bbolt.DB, bucketName []byte, batch map[string]fakeipEntry) error {
	hasPut := false
	keys := make([]string, 0, len(batch))
	for k, entry := range batch {
		if len(k) == 0 {
			continue
		}
		keys = append(keys, k)
		if !entry.deleted {
			hasPut = true
		}
	}
	if len(keys) == 0 {
		return nil
	}
	sort.Strings(keys)

	return db.Update(func(t *bbolt.Tx) error {
		var bucket *bbolt.Bucket
		var err error
		if hasPut {
			bucket, err = t.CreateBucketIfNotExists(bucketName)
			if err != nil {
				return err
			}
		} else {
			bucket = t.Bucket(bucketName)
			if bucket == nil {
				return nil
			}
		}
		for _, k := range keys {
			entry := batch[k]
			if entry.deleted {
				if err := bucket.Delete([]byte(k)); err != nil {
					return err
				}
			} else {
				if err := bucket.Put([]byte(k), entry.val); err != nil {
					return err
				}
			}
		}
		return nil
	})
}
