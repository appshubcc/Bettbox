package tls

import (
	"net"
	"strings"
	"sync"
	"sync/atomic"

	"github.com/metacubex/tls"
	utls "github.com/metacubex/utls"
)

const clientSessionCacheCapacity = 256

type clientSessionCaches struct {
	std  tls.ClientSessionCache
	utls utls.ClientSessionCache
}

var (
	sessionCaches         atomic.Pointer[clientSessionCaches]
	utlsResumableHelloIDs sync.Map
)

func init() {
	ResetClientSessionCache()
}

func ResetClientSessionCache() {
	sessionCaches.Store(&clientSessionCaches{
		std:  tls.NewLRUClientSessionCache(clientSessionCacheCapacity),
		utls: utls.NewLRUClientSessionCache(clientSessionCacheCapacity),
	})
}

type scopedClientSessionCache struct {
	base   tls.ClientSessionCache
	prefix string
}

func (s scopedClientSessionCache) Get(sessionKey string) (*tls.ClientSessionState, bool) {
	return s.base.Get(s.prefix + sessionKey)
}

func (s scopedClientSessionCache) Put(sessionKey string, cs *tls.ClientSessionState) {
	s.base.Put(s.prefix+sessionKey, cs)
}

type scopedUTLSClientSessionCache struct {
	base   utls.ClientSessionCache
	prefix string
}

func (s scopedUTLSClientSessionCache) Get(sessionKey string) (*utls.ClientSessionState, bool) {
	return s.base.Get(s.prefix + sessionKey)
}

func (s scopedUTLSClientSessionCache) Put(sessionKey string, cs *utls.ClientSessionState) {
	s.base.Put(s.prefix+sessionKey, cs)
}

func SessionCacheScope(conn net.Conn) string {
	if conn == nil {
		return ""
	}
	if addr := conn.RemoteAddr(); addr != nil {
		return addr.String()
	}
	return ""
}

func sessionCachePrefix(scopes []string, insecure, hasVerifyConn, hasVerifyPeer bool, nextProtos []string) string {
	var b strings.Builder
	for _, scope := range scopes {
		if scope != "" {
			b.WriteString(scope)
			b.WriteByte(0)
		}
	}
	if insecure {
		b.WriteByte('1')
	} else {
		b.WriteByte('0')
	}
	if hasVerifyConn {
		b.WriteByte('1')
	} else {
		b.WriteByte('0')
	}
	if hasVerifyPeer {
		b.WriteByte('1')
	} else {
		b.WriteByte('0')
	}
	b.WriteByte(0)
	for i, proto := range nextProtos {
		if i > 0 {
			b.WriteByte(',')
		}
		b.WriteString(proto)
	}
	b.WriteByte(0)
	return b.String()
}

func clientSessionCacheable(config *tls.Config) bool {
	return config != nil && config.ClientSessionCache == nil && !config.SessionTicketsDisabled && len(config.EncryptedClientHelloConfigList) == 0 && config.GetClientCertificate == nil && len(config.Certificates) == 0
}

func setClientSessionCache(config *tls.Config, scopes []string) {
	config.ClientSessionCache = scopedClientSessionCache{
		base:   sessionCaches.Load().std,
		prefix: sessionCachePrefix(scopes, config.InsecureSkipVerify, config.VerifyConnection != nil, config.VerifyPeerCertificate != nil, config.NextProtos),
	}
}

func WithClientSessionCache(config *tls.Config, scopes ...string) *tls.Config {
	if !clientSessionCacheable(config) {
		return config
	}
	cloned := config.Clone()
	setClientSessionCache(cloned, scopes)
	return cloned
}

func SetClientSessionCache(config *tls.Config, scopes ...string) {
	if clientSessionCacheable(config) {
		setClientSessionCache(config, scopes)
	}
}

func utlsResumable(id UClientHelloID) bool {
	if resumable, ok := utlsResumableHelloIDs.Load(id); ok {
		return resumable.(bool)
	}
	resumable := false
	if spec, err := utls.UTLSIdToSpec(id); err == nil {
		for _, ext := range spec.Extensions {
			if _, ok := ext.(*utls.UtlsPreSharedKeyExtension); ok {
				resumable = true
				break
			}
		}
	}
	utlsResumableHelloIDs.Store(id, resumable)
	return resumable
}

func SetUTLSClientSessionCache(config *utls.Config, id UClientHelloID, scopes ...string) {
	if config == nil || config.ClientSessionCache != nil || config.SessionTicketsDisabled || len(config.EncryptedClientHelloConfigList) > 0 || config.SessionIDGenerator != nil || config.JLSConfig != nil || config.GetClientCertificate != nil || len(config.Certificates) > 0 || !utlsResumable(id) {
		return
	}
	config.ClientSessionCache = scopedUTLSClientSessionCache{
		base:   sessionCaches.Load().utls,
		prefix: sessionCachePrefix(scopes, config.InsecureSkipVerify, config.VerifyConnection != nil, config.VerifyPeerCertificate != nil, config.NextProtos),
	}
	config.PreferSkipResumptionOnNilExtension = true
	config.OmitEmptyPsk = true
}
