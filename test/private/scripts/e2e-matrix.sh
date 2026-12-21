#!/bin/bash
BIN=$1; TAG=$2
R=/home/user/scripts/e2e-run.sh
TD=/mnt/project-files/linux-only-paths/logs/e2e-$TAG; mkdir -p $TD
mtu() { ip -n cli link set cli0 mtu $1; ip -n mid link set m0 mtu $1; ip -n mid link set m1 mtu $1; ip -n srv link set srv0 mtu $1; }
/home/user/scripts/e2e-servers.sh $BIN
echo "### $TAG"
for pat in mixed train; do TRACE_DIR=$TD $R $BIN clean-$pat E2E_ORDER=1 E2E_PATTERN=$pat; done
mtu 1280; for pat in big train; do TRACE_DIR=$TD $R $BIN mtu1280-$pat E2E_ORDER=1 E2E_PATTERN=$pat; done; mtu 1500
mtu 9000; TRACE_DIR=$TD $R $BIN mtu9000 E2E_ORDER=1 E2E_PATTERN=mixed; mtu 1500
ip netns exec cli ethtool -K cli0 tx off >/dev/null 2>&1; TRACE_DIR=$TD $R $BIN txoff E2E_ORDER=1 E2E_PATTERN=train; ip netns exec cli ethtool -K cli0 tx on >/dev/null 2>&1
for p in 20001 20005 20002; do ip netns exec mid /home/user/bin/udpimpair -listen 10.10.0.2:$((p-13000)) -target 10.20.0.2:$p -loss 0.05 -dup 0.03 -jitter 3ms -reorder 0.05 -delay 2ms & done; sleep 0.5
VIA_RELAY=1 UDP_ONLY=1 $R $BIN udp-impair E2E_MAX_LOSS=15 E2E_PATTERN=mixed
pkill -f udpimpair
ip netns exec mid nft add table ip imp
ip netns exec mid nft add chain ip imp f '{ type filter hook forward priority 0; }'
ip netns exec mid nft add rule ip imp f meta l4proto tcp numgen random mod 100 lt 3 drop
ip netns exec mid nft add rule ip imp f meta l4proto tcp numgen random mod 100 lt 3 dup to 10.20.0.2 device m1
TCP_ONLY=1 $R $BIN tcp-loss-dup E2E_ORDER=1 E2E_PATTERN=mixed E2E_COUNT=4000
ip netns exec mid nft delete table ip imp
