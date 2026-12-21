#!/bin/bash
BIN=$1; LABEL=$2; PLAIN=$3
pkill -f TestRelayNetns 2>/dev/null; sleep 0.3
ip netns exec srv env RELAY_ROLE=server RELAY_LISTEN=10.20.0.2:9200 $BIN -test.run TestRelayNetnsServer -test.timeout 0 > /tmp/relay-srv.log 2>&1 &
ip netns exec mid env RELAY_ROLE=relay RELAY_LISTEN=10.10.0.2:9100 RELAY_STATS=10.10.0.2:9101 RELAY_UPSTREAM=10.20.0.2:9200 $PLAIN $RELAY_PFX $BIN -test.run TestRelayNetnsRelay -test.timeout 0 > /tmp/relay-mid.log 2>&1 &
sleep 1
out=$(ip netns exec cli env RELAY_ROLE=client RELAY_ADDR=10.10.0.2:9100 RELAY_STATS=10.10.0.2:9101 $BIN -test.run TestRelayNetnsClient -test.v -test.timeout 300s 2>&1)
echo "== $LABEL"; echo "$out" | grep -E '^(before|after)|--- |^(PASS|FAIL)$|mismatch|err=|after reset' | sed 's/^/  /'
pkill -f TestRelayNetns
