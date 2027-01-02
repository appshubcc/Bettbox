package tunnel

import (
	"strings"
	"sync"
	"syscall"
	"time"

	"github.com/metacubex/mihomo/component/iface"
)

const noInterfaceLogsPerSecond = 10

var noInterfaceLog struct {
	sync.Mutex
	start time.Time
	count int
}

func shouldLogDialErr(message string) bool {
	if !strings.Contains(message, iface.ErrIfaceNotFound.Error()) && !strings.Contains(message, syscall.ENODEV.Error()) {
		return true
	}
	noInterfaceLog.Lock()
	defer noInterfaceLog.Unlock()
	if now := time.Now(); now.Sub(noInterfaceLog.start) >= time.Second {
		noInterfaceLog.start = now
		noInterfaceLog.count = 0
	}
	if noInterfaceLog.count >= noInterfaceLogsPerSecond {
		return false
	}
	noInterfaceLog.count++
	return true
}
