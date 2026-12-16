package updater

import (
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/metacubex/mihomo/log"
)

func TestAutoDownloadUISkipsEmptyURL(t *testing.T) {
	dir := filepath.Join(t.TempDir(), "ui")
	u := NewUiUpdater(dir, "", "")
	if !u.autoDownloadUI {
		t.Fatal("expected autoDownloadUI to be set when external-ui is given")
	}

	sub := log.Subscribe()
	defer log.UnSubscribe(sub)

	u.AutoDownloadUI()

	timeout := time.After(200 * time.Millisecond)
	for {
		select {
		case event := <-sub:
			if event.LogLevel == log.ERROR {
				t.Fatalf("unexpected error log: %s", event.Payload)
			}
		case <-timeout:
			if _, err := os.Stat(dir); !os.IsNotExist(err) {
				t.Fatalf("expected ui dir to stay absent, got err=%v", err)
			}
			return
		}
	}
}
