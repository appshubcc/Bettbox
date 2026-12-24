package authorize

import (
	"crypto/ed25519"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strconv"
	"syscall"

	"golang.org/x/sys/unix"
)

const (
	coreName    = "BettboxCore"
	stagingRoot = "/private/var/root"
	maxCoreSize = 256 << 20
	adminGid    = 80
)

func HandleAuthorize(target, token string) error {
	if os.Geteuid() != 0 || os.Getuid() == 0 {
		return errors.New("not running as an authorized core")
	}
	current, err := strconv.ParseUint(buildNumber, 10, 64)
	if err != nil {
		return errors.New("unknown build number")
	}
	return install(parseKeys(releaseKeys), target, token, stagingRoot, current, 0, adminGid)
}

func install(keys []ed25519.PublicKey, target, token, staging string, current uint64, uid, gid int) error {
	if filepath.Base(target) != coreName {
		return fmt.Errorf("unexpected target: %s", target)
	}
	root, err := os.OpenRoot(filepath.Dir(target))
	if err != nil {
		return err
	}
	defer root.Close()
	dir, err := root.Open(".")
	if err != nil {
		return err
	}
	defer dir.Close()
	info, err := dir.Stat()
	if err != nil {
		return err
	}
	if stat, ok := info.Sys().(*syscall.Stat_t); !ok || int(stat.Uid) != os.Getuid() {
		return errors.New("target directory is not owned by the current user")
	}

	core, err := readCore(root)
	if err != nil {
		return err
	}
	build, err := verify(keys, token, core)
	if err != nil {
		return err
	}
	if build < current {
		return fmt.Errorf("build %d is older than %d", build, current)
	}

	staged, err := os.MkdirTemp(staging, "bettbox-")
	if err != nil {
		return err
	}
	defer os.RemoveAll(staged)
	path := filepath.Join(staged, coreName)
	if err := writeCore(path, core, uid, gid); err != nil {
		return err
	}
	return unix.Renameat(unix.AT_FDCWD, path, int(dir.Fd()), coreName)
}

func readCore(root *os.Root) ([]byte, error) {
	file, err := root.OpenFile(coreName, os.O_RDONLY|syscall.O_NOFOLLOW|syscall.O_NONBLOCK, 0)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	info, err := file.Stat()
	if err != nil {
		return nil, err
	}
	if !info.Mode().IsRegular() || info.Size() > maxCoreSize {
		return nil, errors.New("unexpected core file")
	}
	return io.ReadAll(io.LimitReader(file, maxCoreSize))
}

func writeCore(path string, core []byte, uid, gid int) error {
	file, err := os.OpenFile(path, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o600)
	if err != nil {
		return err
	}
	defer file.Close()
	if err := file.Chown(uid, gid); err != nil {
		return err
	}
	if _, err := file.Write(core); err != nil {
		return err
	}
	if err := file.Chmod(os.ModeSetuid | 0o755); err != nil {
		return err
	}
	return file.Sync()
}
