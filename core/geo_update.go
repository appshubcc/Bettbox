package main

import (
	"context"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"time"

	"github.com/metacubex/http"
	"github.com/metacubex/mihomo/component/geodata"
	mihomoHttp "github.com/metacubex/mihomo/component/http"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/oschwald/maxminddb-golang"
)

const geoDownloadTimeout = 90 * time.Second

func downloadGeoBytes(url string) ([]byte, error) {
	ctx, cancel := context.WithTimeout(context.Background(), geoDownloadTimeout)
	defer cancel()
	resp, err := mihomoHttp.HttpRequest(ctx, url, http.MethodGet, nil, nil)
	if err != nil {
		return nil, err
	}
	defer resp.Body.Close()

	return io.ReadAll(resp.Body)
}

func writeGeoTempFile(data []byte, path string) (string, error) {
	f, err := os.CreateTemp(filepath.Dir(path), filepath.Base(path)+".*")
	if err != nil {
		return "", err
	}
	tmp := f.Name()
	_, err = f.Write(data)
	if err == nil {
		err = f.Chmod(0o644)
	}
	if err == nil {
		err = f.Sync()
	}
	if closeErr := f.Close(); err == nil {
		err = closeErr
	}
	if err != nil {
		_ = os.Remove(tmp)
		return "", err
	}
	return tmp, nil
}

func replaceGeoFile(data []byte, path string, replace func(write func() error) error) error {
	tmp, err := writeGeoTempFile(data, path)
	if err != nil {
		return err
	}
	if err = replace(func() error { return os.Rename(tmp, path) }); err != nil {
		_ = os.Remove(tmp)
	}
	return err
}

func updateMMDBWithPath(path string) error {
	data, err := downloadGeoBytes(geodata.MmdbUrl())
	if err != nil {
		return fmt.Errorf("can't download MMDB database file: %w", err)
	}
	instance, err := maxminddb.FromBytes(data)
	if err != nil {
		return fmt.Errorf("invalid MMDB database file: %s", err)
	}
	_ = instance.Close()

	if err = replaceGeoFile(data, path, mmdb.ReplaceIP); err != nil {
		return fmt.Errorf("can't save MMDB database file: %w", err)
	}
	return nil
}

func updateASNWithPath(path string) error {
	data, err := downloadGeoBytes(geodata.ASNUrl())
	if err != nil {
		return fmt.Errorf("can't download ASN database file: %w", err)
	}
	instance, err := maxminddb.FromBytes(data)
	if err != nil {
		return fmt.Errorf("invalid ASN database file: %s", err)
	}
	_ = instance.Close()

	if err = replaceGeoFile(data, path, mmdb.ReplaceASN); err != nil {
		return fmt.Errorf("can't save ASN database file: %w", err)
	}
	return nil
}

func updateGeoSiteWithPath(path string) error {
	geoLoader, err := geodata.GetGeoDataLoader("standard")
	if err != nil {
		return err
	}
	data, err := downloadGeoBytes(geodata.GeoSiteUrl())
	if err != nil {
		return fmt.Errorf("can't download GeoSite database file: %w", err)
	}
	if _, err = geoLoader.LoadSiteByBytes(data, "cn"); err != nil {
		return fmt.Errorf("invalid GeoSite database file: %s", err)
	}

	if err = replaceGeoFile(data, path, func(write func() error) error { return write() }); err != nil {
		return fmt.Errorf("can't save GeoSite database file: %w", err)
	}
	return nil
}
