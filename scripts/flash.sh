#!/usr/bin/env bash
# Wait for a UF2 bootloader drive (double-tap reset) and copy firmware to it.
# Usage: scripts/flash.sh [file.uf2 ...]   (default: firmware/skeletyl_left.uf2)
# Several files are flashed in order, one bootloader entry each.
set -euo pipefail
cd "$(dirname "$0")/.."
[ $# -eq 0 ] && set -- firmware/skeletyl_left.uf2
for file in "$@"; do
  [ -f "$file" ] || { echo "missing $file" >&2; exit 1; }
  echo "Waiting for bootloader drive -> $file"
  vol=""
  for _ in $(seq 1 900); do
    for v in /Volumes/*; do [ -f "$v/INFO_UF2.TXT" ] && vol="$v" && break; done
    [ -n "$vol" ] && break; sleep 1
  done
  [ -n "$vol" ] || { echo "timeout waiting for $file" >&2; exit 1; }
  cp "$file" "$vol/" 2>/dev/null || true
  while [ -d "$vol" ]; do sleep 1; done
  echo "DONE $file"
  sleep 3
done
