package tunnel

import (
	"encoding/binary"
	"errors"
	"strings"
	"sync/atomic"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

const (
	BlockQUICOff int32 = iota
	BlockQUICAll
	BlockQUICProxy
)

const (
	quicVersion1       uint32 = 0x00000001
	quicVersion2       uint32 = 0x6b3343cf
	quicDraftMask      uint32 = 0xffffff00
	quicDraftPrefix    uint32 = 0xff000000
	quicMinInitialSize        = 1200
)

var (
	blockQUICMode  atomic.Int32
	errQUICBlocked = errors.New("QUIC blocked")
)

func SetBlockQUIC(disable bool, bypassDirect bool) {
	if !disable {
		blockQUICMode.Store(BlockQUICOff)
		return
	}
	if bypassDirect {
		blockQUICMode.Store(BlockQUICProxy)
		return
	}
	blockQUICMode.Store(BlockQUICAll)
}

func BlockQUICMode() int32 {
	return blockQUICMode.Load()
}

func IsQUICInitial(b []byte) bool {
	if len(b) < quicMinInitialSize || b[0]&0xc0 != 0xc0 {
		return false
	}
	version := binary.BigEndian.Uint32(b[1:5])
	packetType := (b[0] & 0x30) >> 4
	switch {
	case version == quicVersion1 && packetType == 0:
		return true
	case version == quicVersion2 && packetType == 1:
		return true
	case version&quicDraftMask == quicDraftPrefix && packetType == 0:
		return true
	default:
		return false
	}
}

func ShouldBlockQUIC(isQUIC bool, target C.Proxy, metadata *C.Metadata) bool {
	mode := blockQUICMode.Load()
	if mode == BlockQUICOff || !isQUIC || target == nil {
		return false
	}
	if metadata != nil && metadata.Type == C.INNER {
		return false
	}
	switch target.Type() {
	case C.Reject, C.RejectDrop, C.Dns, C.Pass, C.PassRule:
		return false
	case C.Direct, C.Compatible:
		return mode == BlockQUICAll
	default:
		return true
	}
}

func RejectBlockedQUIC(packet C.PacketAdapter, metadata *C.Metadata, rule C.Rule, proxy C.Proxy) {
	if rejector, ok := packet.(C.PacketRejector); ok {
		_ = rejector.Reject()
	}
	matched := "no rule"
	if rule != nil {
		matched = rule.RuleType().String()
		if payload := rule.Payload(); payload != "" {
			matched += "(" + payload + ")"
		}
	}
	var chain []string
	for adapter := proxy; adapter != nil; adapter = adapter.Unwrap(metadata, false) {
		chain = append(chain, adapter.Name())
	}
	log.Infoln("[UDP] %s --> %s match %s using %s: QUIC blocked",
		metadata.SourceDetail(), metadata.RemoteAddress(), matched, strings.Join(chain, "/"))
}
