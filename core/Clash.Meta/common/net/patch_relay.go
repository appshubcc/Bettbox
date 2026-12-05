package net

import (
	"errors"
	"io"
	"sync/atomic"
	"syscall"

	"github.com/metacubex/mihomo/constant/features"

	"github.com/metacubex/sing/common"
	"github.com/metacubex/sing/common/bufio"
	E "github.com/metacubex/sing/common/exceptions"
	"github.com/metacubex/sing/common/network"
)

const (
	relaySmallSizeLowMemory   = 2 * 1024
	relayBurstSizeLowMemory   = 16 * 1024
	relayBurstBudgetLowMemory = 2 * 1024 * 1024

	relaySmallSizeStandard   = 4 * 1024
	relayBurstSizeStandard   = 32 * 1024
	relayBurstBudgetStandard = 8 * 1024 * 1024

	relayDemoteStreak = 2
)

var relayBurstsHeld atomic.Int64

func relayBurstProfile() (smallSize, burstSize int, maxBursts int64) {
	if features.WithLowMemory {
		return relaySmallSizeLowMemory, relayBurstSizeLowMemory, relayBurstBudgetLowMemory / relayBurstSizeLowMemory
	}
	return relaySmallSizeStandard, relayBurstSizeStandard, relayBurstBudgetStandard / relayBurstSizeStandard
}

func acquireRelayBurst(maxBursts int64) bool {
	for {
		held := relayBurstsHeld.Load()
		if held >= maxBursts {
			return false
		}
		if relayBurstsHeld.CompareAndSwap(held, held+1) {
			return true
		}
	}
}

func releaseRelayBurst() {
	relayBurstsHeld.Add(-1)
}

func RelayBurstCount() int64 {
	return relayBurstsHeld.Load()
}

func releaseEmptyBufferedConn(reader any) {
	for depth := 0; depth < 8 && reader != nil; depth++ {
		if buffered, ok := reader.(*BufferedConn); ok && buffered.r != nil && buffered.r.Buffered() == 0 {
			buffered.r = nil
		}
		if counter, ok := reader.(network.ReadCounter); ok {
			reader, _ = counter.UnwrapReader()
			continue
		}
		if up, ok := reader.(network.ReaderWithUpstream); !ok || !up.ReaderReplaceable() {
			return
		}
		if split, ok := reader.(network.WithUpstreamReader); ok {
			reader = split.UpstreamReader()
			continue
		}
		if up, ok := reader.(common.WithUpstream); ok {
			reader = up.Upstream()
			continue
		}
		return
	}
}

func countRelayBytes(counters []network.CountFunc, size int64) {
	for _, counter := range counters {
		counter(size)
	}
}

func RelayCopy(destination io.Writer, source io.Reader) (n int64, err error) {
	smallSize, burstSize, maxBursts := relayBurstProfile()
	return RelayCopyWithProfile(destination, source, smallSize, burstSize, maxBursts)
}

func RelayCopyWithProfile(destination io.Writer, source io.Reader, smallSize, burstSize int, maxBursts int64) (n int64, err error) {
	if source == nil {
		return 0, E.New("nil reader")
	}
	if destination == nil {
		return 0, E.New("nil writer")
	}

	originSource := source
	var readCounters, writeCounters []network.CountFunc
	possibly := bufio.MaxCopyExtendedOnceTimes
	for {
		releaseEmptyBufferedConn(source)
		source, readCounters = network.UnwrapCountReader(source, readCounters)
		destination, writeCounters = network.UnwrapCountWriter(destination, writeCounters)

		if cachedSrc, isCached := source.(network.CachedReader); isCached {
			cachedBuffer := cachedSrc.ReadCached()
			if cachedBuffer != nil {
				dataLen := cachedBuffer.Len()
				_, err = destination.Write(cachedBuffer.Bytes())
				cachedBuffer.Release()
				if err != nil {
					return
				}
				n += int64(dataLen)
				countRelayBytes(readCounters, int64(dataLen))
				countRelayBytes(writeCounters, int64(dataLen))
				continue
			}
		}

		replaceableReader, isReaderPossiblyReplaceable := source.(network.ReaderPossiblyReplaceable)
		replaceableWriter, isWriterPossiblyReplaceable := destination.(network.WriterPossiblyReplaceable)
		if possibly != 0 &&
			((isReaderPossiblyReplaceable && replaceableReader.ReaderPossiblyReplaceable()) ||
				(isWriterPossiblyReplaceable && replaceableWriter.WriterPossiblyReplaceable())) {
			possibly--
			var copied int64
			copied, err = bufio.CopyExtendedOnce(destination, source, readCounters, writeCounters)
			n += copied
			if err != nil {
				if n == copied {
					err = network.ReportHandshakeFailure(originSource, err)
				}
				if errors.Is(err, io.EOF) {
					err = nil
				}
				return
			}
			continue
		}

		if _, srcSyscall := source.(syscall.Conn); srcSyscall {
			if _, dstSyscall := destination.(syscall.Conn); dstSyscall {
				var copied int64
				copied, err = bufio.CopyWithCounters(destination, source, originSource, readCounters, writeCounters)
				n += copied
				return
			}
		}
		break
	}

	extWriter := bufio.NewExtendedWriter(destination)
	extReader := bufio.NewExtendedReader(source)
	if _, hasWaiter := bufio.CreateReadWaiter(extReader); hasWaiter {
		var copied int64
		copied, err = bufio.CopyExtended(originSource, extWriter, extReader, readCounters, writeCounters)
		n += copied
		return
	}

	base := network.NewReadWaitOptions(extReader, extWriter)
	headroom := base.FrontHeadroom + base.RearHeadroom
	smallMTU := smallSize - headroom
	burstMTU := burstSize - headroom
	if base.MTU > 0 && base.MTU < burstMTU {
		burstMTU = base.MTU
	}
	if smallMTU <= 0 || burstMTU <= smallMTU {
		var copied int64
		copied, err = bufio.CopyExtendedWithPool(originSource, extWriter, extReader, readCounters, writeCounters)
		n += copied
		return
	}

	smallOpts := base
	smallOpts.MTU = smallMTU
	burstOpts := base
	burstOpts.MTU = burstMTU

	var copied int64
	copied, err = adaptiveRelayCopy(originSource, extWriter, source, readCounters, writeCounters, smallOpts, burstOpts, maxBursts)
	n += copied
	return
}

func adaptiveRelayCopy(
	originSource io.Reader,
	destination network.ExtendedWriter,
	source io.Reader,
	readCounters []network.CountFunc,
	writeCounters []network.CountFunc,
	smallOpts network.ReadWaitOptions,
	burstOpts network.ReadWaitOptions,
	maxBursts int64,
) (n int64, err error) {
	opts := smallOpts
	bursting := false
	smallReads := 0
	defer func() {
		if bursting {
			releaseRelayBurst()
		}
	}()

	var notFirstTime bool
	for {
		buffer := opts.NewBuffer()
		readN, readErr := buffer.ReadOnceFrom(source)
		if readN > 0 {
			opts.PostReturn(buffer)
			err = destination.WriteBuffer(buffer)
			if err != nil {
				buffer.Leak()
				if !notFirstTime {
					err = network.ReportHandshakeFailure(originSource, err)
				}
				return
			}
			n += int64(readN)
			countRelayBytes(readCounters, int64(readN))
			countRelayBytes(writeCounters, int64(readN))
			notFirstTime = true
			if readErr != nil {
				if !errors.Is(readErr, io.EOF) {
					err = readErr
				}
				return
			}
			if !bursting {
				if readN >= smallOpts.MTU && acquireRelayBurst(maxBursts) {
					bursting = true
					opts = burstOpts
					smallReads = 0
				}
			} else {
				if readN < smallOpts.MTU {
					smallReads++
					if smallReads >= relayDemoteStreak {
						releaseRelayBurst()
						bursting = false
						opts = smallOpts
						smallReads = 0
					}
				} else {
					smallReads = 0
				}
			}
			continue
		}

		buffer.Release()
		if readErr != nil {
			if !errors.Is(readErr, io.EOF) {
				err = readErr
			}
			return
		}
	}
}
