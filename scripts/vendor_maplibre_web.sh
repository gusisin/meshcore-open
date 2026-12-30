#!/usr/bin/env bash
# Download the MapLibre web runtime into web/mln so the offline map never
# requests jsDelivr. Versions match maplibre 0.5.0.
set -euo pipefail
cd "$(dirname "$0")/.."
ver=0.202612.5
dest=web/mln
mkdir -p "$dest"
fetch() {
  local name="$1"
  local url="https://registry.npmjs.org/${name}/-/${name##*/}-${ver}.tgz"
  local tmp
  tmp=$(mktemp -d)
  curl -fsSL "$url" | tar -xz -C "$tmp"
  rm -rf "$dest/${name##*/}"
  mv "$tmp/package" "$dest/${name##*/}"
  rm -rf "$tmp"
}
fetch @maplibre/native-ffi
fetch @maplibre/native-ffi-runtime-webgl
test -f "$dest/native-ffi/dist/index.js" || ls "$dest/native-ffi/dist" | head
test -f "$dest/native-ffi-runtime-webgl/maplibre_native_ffi_bg.wasm"
echo "Vendored MapLibre web runtime $ver into $dest"
