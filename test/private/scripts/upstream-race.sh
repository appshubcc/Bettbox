#!/bin/bash
while pgrep -f "baseline.sh 1" >/dev/null; do sleep 20; done
L=/mnt/project-files/linux-only-paths/logs
cd /tmp/mihomo
for set in lite std; do
  T="no_easytier,no_tailscale,no_zerotier,no_fake_tcp,no_naive,with_low_memory"; [ $set = std ] && T=with_gvisor
  CGO_ENABLED=1 GOTOOLCHAIN=local timeout 3600 go test -race -count=1 -tags "$T" ./listener/inbound/ ./transport/... > $L/upstream-$set-nocmfa-race-inbound.log 2>&1; echo "EXIT $?" >> $L/upstream-$set-nocmfa-race-inbound.log
done
