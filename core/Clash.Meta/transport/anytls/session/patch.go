package session

import (
	"time"

	"github.com/metacubex/mihomo/transport/anytls/skiplist"
	"github.com/metacubex/mihomo/transport/anytls/util"
)

const (
	synAckTimeout       = 3 * time.Second
	synAckBusyTimeout   = 10 * time.Second
	synAckBusyIdleLimit = 5 * time.Second
)

func (s *Session) synAckTimeout() time.Duration {
	if time.Since(s.idleSince) < synAckBusyIdleLimit {
		return synAckBusyTimeout
	}
	return synAckTimeout
}

func (c *Client) startIdleCleanup() {
	c.idleCleanupOnce.Do(func() {
		if c.disableReuse {
			return
		}
		c.idleSessionLock.Lock()
		c.idleSession = skiplist.NewSkipList[uint64, *Session]()
		c.idleSessionLock.Unlock()
		util.StartRoutine(c.die, c.idleSessionCheckInterval, c.idleCleanup)
	})
}

func (c *Client) CloseIdle() {
	c.idleSessionLock.Lock()
	if c.idleSession == nil || c.idleSession.IsEmpty() {
		c.idleSessionLock.Unlock()
		return
	}
	sessionToClose := make([]*Session, 0, c.idleSession.Len())
	c.idleSession.ForEach(func(_ uint64, session *Session) {
		sessionToClose = append(sessionToClose, session)
	})
	c.idleSession.Clear()
	c.idleSessionLock.Unlock()

	for _, session := range sessionToClose {
		session.Close()
	}
}
