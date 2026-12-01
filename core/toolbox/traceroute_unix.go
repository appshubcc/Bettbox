//go:build !windows

package toolbox

import (
	"net/netip"
	"runtime"
)

func newTraceProber(dst netip.Addr) (traceProber, error) {
	conn, target, dgram, err := openLocalICMP(dst)
	if err != nil {
		return nil, err
	}
	linuxDgram := dgram && (runtime.GOOS == "linux" || runtime.GOOS == "android")
	return newTraceSocket(conn, dst, target, !linuxDgram, linuxDgram), nil
}
