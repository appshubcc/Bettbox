#!/bin/bash
set -e
ARCH=$1; TAGS=$2; OUT=$3
K=/home/claude/bettbox/core/Clash.Meta
H=/home/claude/bettbox/test/private/core/Clash.Meta/common/net/packet/patch_harness_linux_test.go
cp $H $K/common/net/packet/
trap 'rm -f $K/common/net/packet/patch_harness_linux_test.go' EXIT
cd $K && GOTOOLCHAIN=local CGO_ENABLED=0 GOARCH=$ARCH GOARM=7 go test -c -tags "$TAGS" -o $OUT ./common/net/packet
