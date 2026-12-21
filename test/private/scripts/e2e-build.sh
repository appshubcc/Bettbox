#!/bin/bash
K=/home/claude/bettbox/core/Clash.Meta
H=/home/claude/bettbox/test/private/core/Clash.Meta/adapter/outbound/patch_netns_harness_test.go
cp $H $K/adapter/outbound/ && trap 'rm -f $K/adapter/outbound/patch_netns_harness_test.go' EXIT
cd $K && GOTOOLCHAIN=local CGO_ENABLED=0 go test -c -tags with_gvisor -o /home/user/bin/outbound-e2e.test ./adapter/outbound && GOTOOLCHAIN=local CGO_ENABLED=0 go test -c -tags "no_easytier,no_tailscale,no_zerotier,no_fake_tcp,no_naive,with_low_memory" -o /home/user/bin/outbound-e2e-lite.test ./adapter/outbound && GOTOOLCHAIN=local CGO_ENABLED=0 GOARCH=386 go test -c -tags "no_easytier,no_tailscale,no_zerotier,no_fake_tcp,no_naive,with_low_memory" -o /home/user/bin/outbound-e2e-386.test ./adapter/outbound
