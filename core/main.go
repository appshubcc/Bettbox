//go:build !cgo

package main

import (
	"core/authorize"
	"fmt"
	"os"
)

func main() {
	args := os.Args
	if len(args) <= 1 {
		fmt.Println("Arguments error")
		os.Exit(1)
	}
	if len(args) == 4 && args[1] == "authorize" {
		if err := authorize.HandleAuthorize(args[2], args[3]); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	}
	startServer(args[1])
}
