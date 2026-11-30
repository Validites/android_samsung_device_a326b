#!/usr/bin/env bash

# Extract proprietary files from a connected stock device or mounted firmware.
# Usage: ./extract-files.sh [ANDROID_PRODUCT_OUT]

set -euo pipefail

DEVICE=samsung/a32x
VENDOR=samsung
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -n "${1:-}" ]]; then
    ANDROID_PRODUCT_OUT="$1"
fi

if [[ -z "${ANDROID_PRODUCT_OUT:-}" ]]; then
    echo "Set ANDROID_PRODUCT_OUT or pass the product output directory." >&2
    exit 1
fi

# Use LineageOS extract_utils when sourced in the Android build environment.
if [[ -z "${ANDROID_BUILD_TOP:-}" ]]; then
    ANDROID_BUILD_TOP="$(gettop)"
fi

if [[ -f "${ANDROID_BUILD_TOP}/vendor/lineage/build/tools/extract_utils.sh" ]]; then
    source "${ANDROID_BUILD_TOP}/vendor/lineage/build/tools/extract_utils.sh"
else
    echo "Run from a configured LineageOS build tree with extract_utils available." >&2
    exit 1
fi

setup_vendor "$DEVICE" "$VENDOR" "$ANDROID_PRODUCT_OUT" "${ANDROID_BUILD_TOP}" false
extract "$SCRIPT_DIR/proprietary-files.txt" "$SRC" "$ANDROID_BUILD_TOP" false


