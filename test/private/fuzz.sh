#!/usr/bin/env bash
# Usage: fuzz.sh install|clean|build|run JOBS FUZZTIME TARGETS...
# TARGETS are pkg:Name, pkg relative to repo root (e.g. core/profile:FuzzParseNodes).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
PRIV="$ROOT/test/private"
WORK=${FUZZ_WORK:-/tmp/bettbox-fuzz}
BIN=${FUZZ_BIN:-$WORK/bin}
mkdir -p "$BIN" "$WORK/logs" "$WORK/cache" "$WORK/home"

pkgs() { (cd "$PRIV" && find core -name '*_test.go' -printf '%h\n' | sort -u); }

install() {
  for pkg in $(pkgs); do
    cp "$PRIV/$pkg"/*_test.go "$ROOT/$pkg/"
    for extra in "$PRIV/$pkg"/*.js; do [ -e "$extra" ] && cp "$extra" "$ROOT/$pkg/"; done
    if [ -d "$PRIV/$pkg/upstreamref" ]; then cp -r "$PRIV/$pkg/upstreamref" "$ROOT/$pkg/"; fi
    if [ -d "$PRIV/$pkg/testdata/fuzz" ]; then mkdir -p "$ROOT/$pkg/testdata"; cp -r "$PRIV/$pkg/testdata/fuzz" "$ROOT/$pkg/testdata/"; fi
  done
}

clean() {
  for pkg in $(pkgs); do
    for f in "$PRIV/$pkg"/*_test.go "$PRIV/$pkg"/*.js; do [ -e "$f" ] && rm -f "$ROOT/$pkg/$(basename "$f")"; done
    rm -rf "$ROOT/$pkg/upstreamref"
    if [ -d "$ROOT/$pkg/testdata/fuzz" ]; then
      mkdir -p "$PRIV/$pkg/testdata"
      cp -r "$ROOT/$pkg/testdata/fuzz" "$PRIV/$pkg/testdata/"
      rm -rf "$ROOT/$pkg/testdata/fuzz"
      rmdir "$ROOT/$pkg/testdata" 2>/dev/null || true
    fi
  done
}

tags_for() { case "$1" in core/Clash.Meta/*) echo "-tags=with_gvisor";; *) echo "";; esac; }
moddir_for() { case "$1" in core/Clash.Meta/*) echo "$ROOT/core/Clash.Meta";; *) echo "$ROOT/core";; esac; }
binname() { echo "$1" | tr '/' '_'; }

build() {
  for pkg in $(pkgs); do
    local mod rel cgo=1
    mod=$(moddir_for "$pkg"); rel=${pkg#core/}; rel=${rel#Clash.Meta/}; [ "$rel" = core ] && rel=.
    [ "$pkg" = core ] && cgo=0
    (cd "$mod" && CGO_ENABLED=$cgo go test -c -fuzz=. $(tags_for "$pkg") -o "$BIN/$(binname "$pkg").test" "./$rel")
    if [ "$cgo" = 1 ]; then
      (cd "$mod" && CGO_ENABLED=1 go test -race -c -fuzz=. $(tags_for "$pkg") -o "$BIN/$(binname "$pkg").race.test" "./$rel")
    fi
  done
}

one() {
  local spec=$1 time=$2 race=${3:-}
  local pkg=${spec%%:*} name=${spec##*:} bin suffix=""
  bin="$BIN/$(binname "$pkg").test"
  if [ -n "$race" ]; then bin="$BIN/$(binname "$pkg").race.test"; suffix=".race"; fi
  [ -x "$bin" ] || { echo "skip $spec$suffix"; return 0; }
  cd "$ROOT/$pkg"
  HOME="$WORK/home" DARTREF_JS="$ROOT/$pkg/dartref.js" FUZZ_DIFF_LOG="$WORK/logs/$name.diff.jsonl" \
    timeout --kill-after=60 $(( ${time%s} + 900 )) unshare -n "$bin" -test.run='^$' -test.fuzz="^$name\$" \
    -test.fuzztime="$time" -test.parallel=1 -test.fuzzcachedir="$WORK/cache/$name" \
    >"$WORK/logs/$name$suffix.log" 2>&1 || echo "exit $? $spec$suffix" >>"$WORK/logs/exits.txt"
}

case "${1:-}" in
  install) install ;;
  clean) clean ;;
  build) build ;;
  one) shift; one "$@" ;;
  run)
    jobs=$2 time=$3; shift 3
    printf '%s\n' "$@" | xargs -P "$jobs" -I{} "$0" one {} "$time" ;;
  race)
    jobs=$2 time=$3; shift 3
    printf '%s\n' "$@" | xargs -P "$jobs" -I{} "$0" one {} "$time" race ;;
  *) echo "usage: $0 install|clean|build|run JOBS TIME TARGETS...|race JOBS TIME TARGETS..." >&2; exit 2 ;;
esac
