#!/usr/bin/env bash
set -euo pipefail
if [ -z "${CORE_SIGNING_KEY:-}" ]; then
  echo "::warning::CORE_SIGNING_KEY is not set, in-app updates will ask for a password"
  exit 0
fi
build=$(sed -nE 's/^version:[[:space:]]*[^+]+\+([0-9]+).*/\1/p' pubspec.yaml)
mount=$(mktemp -d)
mkdir -p core-sigs
for dmg in dist/*.dmg; do
  hdiutil attach "$dmg" -nobrowse -readonly -quiet -mountpoint "$mount"
  cp "$mount/Bettbox.app/Contents/MacOS/BettboxCore" "$mount.core"
  hdiutil detach "$mount" -quiet -force
  token=$(cd core && go run ./authorize/sign "$mount.core" "$build")
  name=$(basename "$dmg")
  printf '%s  %s\n' "$token" "$name" > "core-sigs/$name.sig"
done
