package trie

import (
	"errors"
	"os"
	"path/filepath"
	"strings"
	"time"
)

const (
	flatFileMaxSize   = 1 << 30
	flatFileTmpSuffix = ".tmp"
	flatFileTmpMaxAge = time.Hour
)

var ErrInvalidFlatFile = errors.New("invalid flat file")

func WriteFlatFileAtomic(path string, buf []byte) error {
	file, err := os.CreateTemp(filepath.Dir(path), filepath.Base(path)+".*"+flatFileTmpSuffix)
	if err != nil {
		return err
	}
	tmp := file.Name()
	_, err = file.Write(buf)
	if err == nil {
		err = file.Sync()
	}
	if closeErr := file.Close(); err == nil {
		err = closeErr
	}
	if err == nil {
		err = os.Rename(tmp, path)
	}
	if err != nil {
		_ = os.Remove(tmp)
	}
	return err
}

func PruneFlatTempFile(dir string, entry os.DirEntry) bool {
	if !strings.HasSuffix(entry.Name(), flatFileTmpSuffix) {
		return false
	}
	if info, err := entry.Info(); err == nil && time.Since(info.ModTime()) > flatFileTmpMaxAge {
		_ = os.Remove(filepath.Join(dir, entry.Name()))
	}
	return true
}
