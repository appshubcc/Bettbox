package cachefile

import (
	"os"
	"runtime/debug"

	"github.com/metacubex/bbolt"
)

func OpenDB(path string, mode os.FileMode, options *bbolt.Options) (*bbolt.DB, error) {
	if info, err := os.Stat(path); err == nil && info.Size() > 0 {
		if err = verifyDB(path, info.Size(), options); err != nil {
			return nil, err
		}
	}
	return bbolt.Open(path, mode, options)
}

func verifyDB(path string, size int64, options *bbolt.Options) (err error) {
	db, err := bbolt.Open(path, 0, &bbolt.Options{ReadOnly: true, Timeout: options.Timeout, NoStatistics: true})
	if err != nil {
		return err
	}
	defer db.Close()
	defer debug.SetPanicOnFault(debug.SetPanicOnFault(true))
	defer func() {
		if recover() != nil {
			err = bbolt.ErrInvalid
		}
	}()
	return db.View(func(tx *bbolt.Tx) error {
		if tx.Size() > size {
			return bbolt.ErrInvalid
		}
		err := tx.ForEach(func(_ []byte, bucket *bbolt.Bucket) error {
			return bucket.ForEach(func(_, _ []byte) error { return nil })
		})
		if err != nil {
			return err
		}
		for range tx.Check() {
			err = bbolt.ErrInvalid
		}
		return err
	})
}
