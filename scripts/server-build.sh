#!/usr/bin/env bash
# The sync server (server/) for every system a release ships it for, into
# build/server/. Usage: scripts/server-build.sh <version>
set -euo pipefail
cd "$(dirname "$0")/../server"
version="${1:?the version}"
out=../build/server
rm -rf "$out" && mkdir -p "$out"
for target in linux/amd64 linux/arm64 windows/amd64 darwin/amd64 darwin/arm64; do
  os="${target%/*}" arch="${target#*/}"
  name="niman-server-$version-${os/darwin/macos}-${arch/amd64/x64}"
  [ "$os" = windows ] && name="$name.exe"
  CGO_ENABLED=0 GOOS="$os" GOARCH="$arch" \
    go build -trimpath -ldflags "-s -w -X main.version=$version" -o "$out/$name" .
done
ls -lh "$out"
