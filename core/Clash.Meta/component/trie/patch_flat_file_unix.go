//go:build unix

package trie

import (
	"os"
	"syscall"
)

func MapFlatFile(path string, minSize int64) ([]byte, func(), error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, nil, err
	}
	defer file.Close()
	info, err := file.Stat()
	if err != nil {
		return nil, nil, err
	}
	size := info.Size()
	if size < minSize || size > flatFileMaxSize {
		return nil, nil, ErrInvalidFlatFile
	}
	data, err := syscall.Mmap(int(file.Fd()), 0, int(size), syscall.PROT_READ, syscall.MAP_SHARED)
	if err != nil {
		return nil, nil, err
	}
	return data, func() {
		_ = syscall.Munmap(data)
	}, nil
}
