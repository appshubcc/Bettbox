package profile

import (
	"bufio"
	"encoding/base64"
	"encoding/binary"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"runtime/debug"
	"sync"
	"testing"
	"time"

	"core/overlay"

	"github.com/metacubex/mihomo/config"
)

type fuzzBytes struct {
	data []byte
}

func (f *fuzzBytes) byte() byte {
	if len(f.data) == 0 {
		return 0
	}
	b := f.data[0]
	f.data = f.data[1:]
	return b
}

func (f *fuzzBytes) bool() bool { return f.byte()&1 == 1 }

func (f *fuzzBytes) intn(n int) int {
	if n <= 0 {
		return 0
	}
	if len(f.data) < 2 {
		return int(f.byte()) % n
	}
	v := binary.LittleEndian.Uint16(f.data)
	f.data = f.data[2:]
	return int(v) % n
}

func (f *fuzzBytes) str(max int) string {
	n := f.intn(max + 1)
	if n > len(f.data) {
		n = len(f.data)
	}
	s := string(f.data[:n])
	f.data = f.data[n:]
	return s
}

func (f *fuzzBytes) pick(options []string) string {
	if len(options) == 0 {
		return ""
	}
	return options[f.intn(len(options))]
}

func withTimeout(t *testing.T, d time.Duration, fn func()) {
	t.Helper()
	done := make(chan struct{})
	var panicked any
	var stack []byte
	go func() {
		defer close(done)
		defer func() {
			if panicked = recover(); panicked != nil {
				stack = debug.Stack()
			}
		}()
		fn()
	}()
	select {
	case <-done:
		if panicked != nil {
			t.Fatalf("panic: %v\n%s", panicked, stack)
		}
	case <-time.After(d):
		buf := make([]byte, 1<<20)
		t.Fatalf("timeout after %v\n%s", d, buf[:runtime.Stack(buf, true)])
	}
}

type dartRef struct {
	mu  sync.Mutex
	in  *json.Encoder
	out *bufio.Reader
}

var (
	dartRefOnce sync.Once
	dartRefInst *dartRef
	dartRefErr  error
)

func dartReference(t *testing.T) *dartRef {
	dartRefOnce.Do(func() {
		script := os.Getenv("DARTREF_JS")
		if script == "" {
			script, _ = filepath.Abs("dartref.js")
		}
		cmd := exec.Command("node", script)
		stdin, err := cmd.StdinPipe()
		if err != nil {
			dartRefErr = err
			return
		}
		stdout, err := cmd.StdoutPipe()
		if err != nil {
			dartRefErr = err
			return
		}
		cmd.Stderr = os.Stderr
		if err := cmd.Start(); err != nil {
			dartRefErr = err
			return
		}
		dartRefInst = &dartRef{in: json.NewEncoder(stdin), out: bufio.NewReaderSize(stdout, 1<<20)}
	})
	if dartRefErr != nil {
		t.Fatalf("node reference: %v", dartRefErr)
	}
	return dartRefInst
}

func (r *dartRef) call(t *testing.T, op string, input []byte) []byte {
	r.mu.Lock()
	defer r.mu.Unlock()
	if err := r.in.Encode(map[string]string{"op": op, "b64": base64.StdEncoding.EncodeToString(input)}); err != nil {
		t.Fatalf("node write: %v", err)
	}
	line, err := r.out.ReadBytes('\n')
	if err != nil {
		t.Fatalf("node read: %v", err)
	}
	var resp struct{ B64 string }
	if err := json.Unmarshal(line, &resp); err != nil {
		t.Fatalf("node decode: %v %q", err, line)
	}
	out, err := base64.StdEncoding.DecodeString(resp.B64)
	if err != nil {
		t.Fatal(err)
	}
	return out
}

const importTimeout = 60 * time.Second

var (
	diffLogMu    sync.Mutex
	diffLogCount int
	diffLogSeen  = map[string]bool{}
)

func reportDiff(t *testing.T, target string, input []byte, format string, args ...any) {
	t.Helper()
	path := os.Getenv("FUZZ_DIFF_LOG")
	msg := fmt.Sprintf(format, args...)
	if path == "" {
		t.Fatal(msg)
	}
	diffLogMu.Lock()
	defer diffLogMu.Unlock()
	key := target + "\x00" + string(input)
	if diffLogSeen[key] || diffLogCount >= 20000 {
		return
	}
	diffLogSeen[key] = true
	diffLogCount++
	file, err := os.OpenFile(path, os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
	if err != nil {
		t.Fatal(err)
	}
	defer file.Close()
	line, _ := json.Marshal(map[string]string{"target": target, "msg": msg, "input": base64.StdEncoding.EncodeToString(input)})
	_, _ = file.Write(append(line, '\n'))
}

func closeConfig(cfg *config.Config) {
	overlay.CloseAll(cfg.Proxies, cfg.Providers)
}
