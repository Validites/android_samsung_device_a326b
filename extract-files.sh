#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
#
# Usage (from a configured LineageOS checkout):
#   device/samsung/a32x/extract-files.sh [path-to-extracted-vendor-dump | adb]
#
# This script needs the Android source tree's extract_utils.sh. It is not
# standalone: place this device tree at device/samsung/a32x first. The source
# argument must be an extracted vendor directory, not vendor.img itself.
# To unpack a stock vendor image on Windows, for example:
#   7z x 'D:\A32 5G work\vendor.img' -o'D:\A32 5G work\vendor-dump'
# Then pass D:/A32\ 5G\ work/vendor-dump as SRC.

set -euo pipefail

DEVICE=a32x
VENDOR=samsung
MY_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_ROOT="$(cd -- "${MY_DIR}/../../.." && pwd)"

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    sed -n '1,16p' "${BASH_SOURCE[0]}" | sed 's/^#\? //'
    exit 0
fi

HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [[ ! -f "${HELPER}" ]]; then
    HELPER="${ANDROID_ROOT}/vendor/lineage/build/tools/extract_utils.sh"
fi
if [[ ! -f "${HELPER}" ]]; then
    cat >&2 <<EOF
Unable to find LineageOS extract_utils.sh.

This device tree is currently at:
  ${MY_DIR}
The script expects it at:
  <android-source-root>/device/samsung/a32x
and looks for the helper under:
  ${ANDROID_ROOT}/tools/extract-utils/
  ${ANDROID_ROOT}/vendor/lineage/build/tools/

Move or copy this directory into a configured LineageOS checkout, then run
  device/samsung/a32x/extract-files.sh <extracted-vendor-directory>

A raw vendor.img is not an extracted directory; unpack it first with 7-Zip.
EOF
    exit 1
fi
source "${HELPER}"

KANG=
SECTION=
CLEAN_VENDOR=true
SRC=
while [[ "$#" -gt 0 ]]; do
    case "$1" in
        -n|--no-cleanup) CLEAN_VENDOR=false ;;
        -k|--kang) KANG="--kang" ;;
        -s|--section)
            if [[ "$#" -lt 2 ]]; then echo "Missing value for $1" >&2; exit 2; fi
            SECTION="$2"; shift; CLEAN_VENDOR=false ;;
        -h|--help) ;;
        *) SRC="$1" ;;
    esac
    shift
done

if [[ -z "${SRC}" ]]; then SRC=adb; fi
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}" false "${CLEAN_VENDOR}"
extract "${MY_DIR}/proprietary-files.txt" "${SRC}" ${KANG} --section "${SECTION}"
"${MY_DIR}/setup-makefiles.sh"
