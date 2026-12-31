package cachefile

import (
	"os"
	"runtime/debug"

	"github.com/metacubex/bbolt"
)

func OpenDB(path string, mode os.FileMode, options *bbolt.Options) (*bbolt.DB, error) {
	if info, err := os.Stat(path); err == nil && info.Size() > 0 {
		if err = verifyDB(path, options, false, checkKeys); err != nil {
			return nil, err
		}
		if err = verifyDB(path, options, true, checkPages); err != nil {
			return nil, err
		}
	}
	return bbolt.Open(path, mode, options)
}

func verifyDB(path string, options *bbolt.Options, freelist bool, check func(tx *bbolt.Tx) error) (err error) {
	defer debug.SetPanicOnFault(debug.SetPanicOnFault(true))
	defer func() {
		if recover() != nil {
			err = bbolt.ErrInvalid
		}
	}()
	db, err := bbolt.Open(path, 0, &bbolt.Options{ReadOnly: true, PreLoadFreelist: freelist, Timeout: options.Timeout, NoStatistics: true})
	if err != nil {
		return err
	}
	defer db.Close()
	return db.View(check)
}

func checkKeys(tx *bbolt.Tx) error {
	info, err := os.Stat(tx.DB().Path())
	if err != nil {
		return err
	}
	if tx.Size() > info.Size() {
		return bbolt.ErrInvalid
	}
	return tx.ForEach(func(_ []byte, bucket *bbolt.Bucket) error {
		return bucket.ForEach(func(_, _ []byte) error { return nil })
	})
}

func checkPages(tx *bbolt.Tx) (err error) {
	for range tx.Check() {
		err = bbolt.ErrInvalid
	}
	return err
}
