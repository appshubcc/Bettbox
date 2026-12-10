//go:build !unix

package trie

import (
	"io"
	"os"
	"unsafe"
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
	backing := make([]uint64, (size+7)/8)
	data := unsafe.Slice((*byte)(unsafe.Pointer(&backing[0])), int(size))
	if _, err := io.ReadFull(file, data); err != nil {
		return nil, nil, err
	}
	return data, nil, nil
}
