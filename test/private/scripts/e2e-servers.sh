#!/bin/bash
BIN=$1
pkill -f 'TestE2EServer' 2>/dev/null; pkill -f udpimpair 2>/dev/null; sleep 0.3
start() { ip netns exec srv env E2E_SERVER=$1 E2E_LISTEN=10.20.0.2:$2 E2E_CIPHER=$3 $BIN -test.run TestE2EServer -test.timeout 0 > /tmp/e2e-srv-$2.log 2>&1 & }
start ss 20001 aes-128-gcm; start ss2022 20005 -
start socks 20002; start trojan 20003; start uot 20004
sleep 1
