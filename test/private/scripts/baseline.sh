#!/bin/bash
RACE=$1; WHICH=$2
LOG=/mnt/project-files/linux-only-paths/logs
LITE="no_easytier,no_tailscale,no_zerotier,no_fake_tcp,no_naive,with_low_memory"
STD="with_gvisor"
export GOTOOLCHAIN=local
for set in lite std; do
  if [ $set = lite ]; then T=$LITE; else T=$STD; fi
  for c in nocmfa cmfa; do
    TT=$T; [ $c = cmfa ] && TT="$T,cmfa"
    if [ $RACE = 1 ]; then CG=1; RF=-race; sfx=race; else CG=0; RF=; sfx=norace; fi
    case $WHICH in
      bettbox) D=/home/claude/bettbox/core/Clash.Meta;;
      upstream) D=/tmp/mihomo;;
      host) D=/home/claude/bettbox/core;;
    esac
    f=$LOG/$WHICH-$set-$c-$sfx.log
    start=$(date +%s)
    (cd $D && CGO_ENABLED=$CG timeout 3600 go test $RF -count=1 -tags "$TT" ./... > $f 2>&1; echo "EXIT $? $(( $(date +%s)-start ))s" >> $f)
    echo "$(tail -1 $f) $f"
  done
done
