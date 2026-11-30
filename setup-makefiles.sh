#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# Generates vendor/samsung/a32x makefiles from proprietary-files.txt.
set -euo pipefail

DEVICE=a32x
VENDOR=samsung
MY_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_ROOT="$(cd -- "${MY_DIR}/../../.." && pwd)"

HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [[ ! -f "${HELPER}" ]]; then
    HELPER="${ANDROID_ROOT}/vendor/lineage/build/tools/extract_utils.sh"
fi
if [[ ! -f "${HELPER}" ]]; then
    cat >&2 <<EOF
Unable to find LineageOS extract_utils.sh.
Expected this device tree at:
  <android-source-root>/device/samsung/a32x
and the helper under:
  ${ANDROID_ROOT}/tools/extract-utils/
  ${ANDROID_ROOT}/vendor/lineage/build/tools/
EOF
    exit 1
fi
source "${HELPER}"
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}" true
write_headers "a32x a326b"
write_makefiles "${MY_DIR}/proprietary-files.txt" true
write_footers
