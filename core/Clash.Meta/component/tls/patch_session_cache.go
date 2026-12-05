package tls

import (
	"net"
	"strings"

	"github.com/metacubex/tls"
	utls "github.com/metacubex/utls"
)

const clientSessionCacheCapacity = 256

var (
	clientSessionCache     = tls.NewLRUClientSessionCache(clientSessionCacheCapacity)
	utlsClientSessionCache = utls.NewLRUClientSessionCache(clientSessionCacheCapacity)
)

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

func WithClientSessionCache(config *tls.Config, scopes ...string) *tls.Config {
	if config == nil || config.ClientSessionCache != nil || config.SessionTicketsDisabled || len(config.EncryptedClientHelloConfigList) > 0 || config.GetClientCertificate != nil || len(config.Certificates) > 0 {
		return config
	}
	cloned := config.Clone()
	cloned.ClientSessionCache = scopedClientSessionCache{
		base:   clientSessionCache,
		prefix: sessionCachePrefix(scopes, cloned.InsecureSkipVerify, cloned.VerifyConnection != nil, cloned.VerifyPeerCertificate != nil, cloned.NextProtos),
	}
	return cloned
}

func WithUTLSClientSessionCache(config *utls.Config, scopes ...string) *utls.Config {
	if config == nil || config.ClientSessionCache != nil || config.SessionTicketsDisabled || len(config.EncryptedClientHelloConfigList) > 0 || config.SessionIDGenerator != nil || config.JLSConfig != nil || config.GetClientCertificate != nil || len(config.Certificates) > 0 {
		return config
	}
	cloned := config.Clone()
	cloned.ClientSessionCache = scopedUTLSClientSessionCache{
		base:   utlsClientSessionCache,
		prefix: sessionCachePrefix(scopes, cloned.InsecureSkipVerify, cloned.VerifyConnection != nil, cloned.VerifyPeerCertificate != nil, cloned.NextProtos),
	}
	cloned.PreferSkipResumptionOnNilExtension = true
	cloned.OmitEmptyPsk = true
	return cloned
}
