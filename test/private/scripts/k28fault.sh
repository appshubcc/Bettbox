#!/bin/bash
BIN=$1; NET=$2; PAT=$3; PFX=$4
OUTD=/mnt/project-files/linux-only-paths/logs/fault-$(basename $BIN)-$NET-$PAT
mkdir -p $OUTD
run() {
  name=$1; inject=$2
  export HARNESS_K28=1 HARNESS_NET=$NET HARNESS_PATTERN=$PAT
  if [ -n "$inject" ]; then
    injargs=""; for i in $inject; do injargs="$injargs -e inject=$i"; done
    $PFX strace -f -qq -o $OUTD/$name.strace -e trace=recvmmsg,sendmmsg,sendmsg,getsockopt $injargs $BIN -test.run TestHarnessK28Fault -test.count=1 > $OUTD/$name.out 2>&1
  else
    $PFX strace -f -qq -o $OUTD/$name.strace -e trace=recvmmsg,sendmmsg,sendmsg,getsockopt $BIN -test.run TestHarnessK28Fault -test.count=1 > $OUTD/$name.out 2>&1
  fi
  rc=$?
  res=$(grep -E '^(PASS|FAIL)$' $OUTD/$name.out | tail -1)
  last=$(grep '^STATE' $OUTD/$name.out | tail -1 | sed 's/STATE phase=B2 //')
  cnt=$(for s in recvmmsg sendmmsg sendmsg getsockopt; do printf "%s=%s " $s $(grep -c "$s(" $OUTD/$name.strace); done)
  inj=$(grep -c 'INJECTED' $OUTD/$name.strace)
  printf "%-22s rc=%s %-4s | %s | calls: %s injected=%s\n" "$name" "$rc" "$res" "$last" "$cnt" "$inj"
}
run clean ""
run recvmmsg-ENOSYS recvmmsg:error=ENOSYS
run recvmmsg-EPERM recvmmsg:error=EPERM
run sendmmsg-ENOSYS sendmmsg:error=ENOSYS
run sendmmsg-EPERM sendmmsg:error=EPERM
run getsockopt-ENOPROTOOPT getsockopt:error=ENOPROTOOPT
run sendmsg-ENOSYS-probe sendmsg:error=ENOSYS:when=1
run sendmsg-EIO-probe sendmsg:error=EIO:when=1
run sendmsg-EIO-2 sendmsg:error=EIO:when=2
run sendmsg-EIO-all sendmsg:error=EIO:when=1+
run sendmsg-ENOPROTOOPT-2 sendmsg:error=ENOPROTOOPT:when=2
run sendmsg-EOPNOTSUPP-2 sendmsg:error=EOPNOTSUPP:when=2
run sendmsg-EINVAL-2 sendmsg:error=EINVAL:when=2
run sendmsg-EINVAL-2+ sendmsg:error=EINVAL:when=2+
run sendmsg-EMSGSIZE-2 sendmsg:error=EMSGSIZE:when=2
run sendmsg-EMSGSIZE-2+ sendmsg:error=EMSGSIZE:when=2+
run nogso-sendmmsg-ENOSYS "getsockopt:error=ENOPROTOOPT sendmmsg:error=ENOSYS"
run nogso-sendmmsg-EPERM "getsockopt:error=ENOPROTOOPT sendmmsg:error=EPERM"
run all-fallback "getsockopt:error=ENOPROTOOPT sendmmsg:error=ENOSYS recvmmsg:error=ENOSYS"
