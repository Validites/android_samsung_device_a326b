#!/usr/bin/env bash
# Usage: tools/analyze-stock.sh <stock-boot.img> [extracted-vendor-dir]
# Prints basic stock boot-header fields and lists HAL/init files in the vendor
# tree that are missing from proprietary-files.txt.
set -euo pipefail
BOOT="${1:?path to stock boot.img}"
VENDOR_DIR="${2:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

UNPACK="$(command -v unpack_bootimg || command -v unpack_bootimg.py || true)"
if [[ -z "$UNPACK" ]]; then
    echo "unpack_bootimg not found (use AOSP system/tools/mkbootimg/unpack_bootimg.py)" >&2
    exit 1
fi
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
"$UNPACK" --boot_img "$BOOT" --out "$OUT" --format=mkbootimg | tee "$OUT/args.txt"

echo
echo "Stock command line:"
grep -oE -- "--cmdline '[^']*'" "$OUT/args.txt" || true

echo
echo "Check the unpacker output against this device's Samsung boot format before using any offsets."

if [[ -n "$VENDOR_DIR" ]]; then
    echo; echo "== vendor/bin/hw and init rc present on stock but not in proprietary-files.txt =="
    (cd "$VENDOR_DIR" && find bin/hw etc/init lib/modules -type f 2>/dev/null | sed 's#^#vendor/#' | sort) > "$OUT/stock.txt"
    tr -d '\r' < "$HERE/proprietary-files.txt" | sed 's/[;|].*//' | sort -u > "$OUT/listed.txt"
    comm -23 "$OUT/stock.txt" "$OUT/listed.txt"
fi
