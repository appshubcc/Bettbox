#!/bin/bash
BIN=$1; LABEL=$2; shift 2
for p in "ss 10.20.0.2:20001 aes-128-gcm" "ss 10.20.0.2:20005 2022-blake3-aes-128-gcm" "socks 10.20.0.2:20002 -" "trojan 10.20.0.2:20003 -" "uot 10.20.0.2:20004 -"; do
  set -- $p "$@"; mode=$1; addr=$2; cipher=$3; shift 3
  if [ -n "$VIA_RELAY" ]; then
    case $mode in trojan|uot) [ -n "$UDP_ONLY" ] && continue;; *) port=${addr##*:}; addr=10.10.0.2:$((port-13000));; esac
  fi
  [ -n "$TCP_ONLY" ] && case $mode in ss|socks) continue;; esac
  STRACE=""; [ -n "$TRACE_DIR" ] && STRACE="strace -f -qq -e trace=sendmsg,sendmmsg -o $TRACE_DIR/$LABEL-$mode-${addr##*:}.st"
  out=$(ip netns exec cli env E2E_CLIENT=$mode E2E_SERVER_ADDR=$addr E2E_CIPHER=$cipher "$@" $STRACE $BIN -test.run TestE2EClient -test.timeout 120s 2>&1)
  line=$(echo "$out" | grep '^E2E' | sed 's/^E2E //')
  res=$(echo "$out" | grep -E '^(PASS|FAIL)$' | tail -1)
  printf "%-14s %-5s %-6s %s\n" "$LABEL" "$res" "$cipher" "$line"
  echo "$out" | grep -E 'Error|panic|write:' | head -3
  if [ -n "$TRACE_DIR" ]; then f=$TRACE_DIR/$LABEL-$mode-${addr##*:}.st; printf "    syscalls: sendmsg=%s sendmsg_EIO=%s sendmsg_EINVAL=%s sendmmsg=%s\n" $(grep -c 'sendmsg(' $f) $(grep -c 'sendmsg(.*= -1 EIO' $f) $(grep -c 'sendmsg(.*= -1 EINVAL' $f) $(grep -c 'sendmmsg(' $f); fi
done
