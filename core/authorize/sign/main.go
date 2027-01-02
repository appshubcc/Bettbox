package main

import (
	"core/authorize"
	"crypto/ed25519"
	"encoding/hex"
	"fmt"
	"os"
	"strconv"
	"strings"
)

const keyFile = "authorize/release.pub"

func keygen() error {
	public, private, err := ed25519.GenerateKey(nil)
	if err != nil {
		return err
	}
	if err := os.WriteFile(keyFile, fmt.Appendf(nil, "%x\n", public), 0o644); err != nil {
		return err
	}
	fmt.Printf("%x", private.Seed())
	return nil
}

func sign(path, build string) error {
	seed, err := hex.DecodeString(strings.TrimSpace(os.Getenv("CORE_SIGNING_KEY")))
	if err != nil || len(seed) != ed25519.SeedSize {
		return fmt.Errorf("CORE_SIGNING_KEY is invalid")
	}
	number, err := strconv.ParseUint(build, 10, 64)
	if err != nil {
		return err
	}
	core, err := os.ReadFile(path)
	if err != nil {
		return err
	}
	token := authorize.Sign(ed25519.NewKeyFromSeed(seed), number, core)
	if err := authorize.Verify(token, core); err != nil {
		return fmt.Errorf("CORE_SIGNING_KEY does not match %s: %w", keyFile, err)
	}
	fmt.Print(token)
	return nil
}

func main() {
	var err error
	switch {
	case len(os.Args) == 2 && os.Args[1] == "keygen":
		err = keygen()
	case len(os.Args) == 3:
		err = sign(os.Args[1], os.Args[2])
	default:
		err = fmt.Errorf("usage: sign keygen | sign <core> <build>")
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
