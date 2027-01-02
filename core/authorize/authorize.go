package authorize

import (
	"crypto/ed25519"
	"crypto/sha256"
	_ "embed"
	"encoding/hex"
	"errors"
	"fmt"
	"strconv"
	"strings"
)

//go:embed release.pub
var releaseKeys string

var buildNumber string

func parseKeys(content string) []ed25519.PublicKey {
	var keys []ed25519.PublicKey
	for _, line := range strings.Fields(content) {
		if key, err := hex.DecodeString(line); err == nil && len(key) == ed25519.PublicKeySize {
			keys = append(keys, key)
		}
	}
	return keys
}

func message(build uint64, core []byte) []byte {
	return fmt.Appendf(nil, "bettbox-core/darwin\n%d\n%x\n", build, sha256.Sum256(core))
}

func Sign(key ed25519.PrivateKey, build uint64, core []byte) string {
	return fmt.Sprintf("%d:%x", build, ed25519.Sign(key, message(build, core)))
}

func Verify(token string, core []byte) error {
	_, err := verify(parseKeys(releaseKeys), token, core)
	return err
}

func verify(keys []ed25519.PublicKey, token string, core []byte) (uint64, error) {
	number, encoded, ok := strings.Cut(token, ":")
	if !ok {
		return 0, errors.New("malformed signature")
	}
	build, err := strconv.ParseUint(number, 10, 64)
	if err != nil {
		return 0, errors.New("malformed signature")
	}
	signature, err := hex.DecodeString(encoded)
	if err != nil {
		return 0, errors.New("malformed signature")
	}
	content := message(build, core)
	for _, key := range keys {
		if ed25519.Verify(key, content, signature) {
			return build, nil
		}
	}
	return 0, errors.New("signature mismatch")
}
