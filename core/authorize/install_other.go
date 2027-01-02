//go:build !darwin

package authorize

import "errors"

func HandleAuthorize(target, token string) error {
	return errors.New("unsupported platform")
}
