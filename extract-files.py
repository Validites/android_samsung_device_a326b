#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2024-2025 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/samsung/a32x',
]


def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'vendor' else None


# libuuid is shipped as a proprietary prebuilt, but its module must be named
# libuuid_vendor (stem libuuid, via MODULE_SUFFIX=_vendor in
# proprietary-files.txt): a module literally named libuuid would collide with
# the AOSP Rust libuuid crate, and Android 15's e2fsprogs module is
# libext2_uuid (SONAME libext2_uuid.so), which cannot satisfy the stock
# libuuid.so DT_NEEDED of tzdaemon/tzts_daemon. Dependents therefore get the
# libuuid_vendor dep name while the installed file stays libuuid.so.


lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'libuuid',
    ): lib_fixup_vendor_suffix,
}

blob_fixups: blob_fixups_user_type = {
    (
        'vendor/bin/factory',
        'vendor/bin/hw/vendor.samsung.hardware.light-service',
        'vendor/lib64/vendor.samsung.hardware.light-V1-ndk_platform.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.light-V1-ndk_platform.so',
            'android.hardware.light-V1-ndk.so',
        ),
    (
        'vendor/bin/hw/vendor.mediatek.hardware.mtkpower@1.0-service',
        'vendor/lib64/android.hardware.power-service-mediatek.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.power-V2-ndk_platform.so',
            'android.hardware.power-V2-ndk.so',
        ),
    (
        'vendor/bin/hw/vendor.samsung.hardware.biometrics.face-service',
        'vendor/lib/android.hardware.biometrics.face-V1-ndk_platform.so',
        'vendor/lib64/android.hardware.biometrics.face-V1-ndk_platform.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.common-V2-ndk_platform.so',
            'android.hardware.common-V2-ndk.so',
        )
        .replace_needed(
            'android.hardware.keymaster-V3-ndk_platform.so',
            'android.hardware.keymaster-V3-ndk.so',
        ),
    (
        'vendor/bin/vendor.samsung.hardware.security.hdcp.wifidisplay-service',
        'vendor/lib64/vendor.samsung.hardware.security.hdcp.wifidisplay-V2-ndk_platform.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.common-V2-ndk_platform.so',
            'android.hardware.common-V2-ndk.so',
        ),
    (
        'vendor/lib/libFaceService.so',
        'vendor/lib64/libFaceService.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.graphics.common-V2-ndk_platform.so',
            'android.hardware.graphics.common-V2-ndk.so',
        ),
    (
        'vendor/bin/hw/vendor.samsung.hardware.vibrator-service',
        'vendor/lib64/vendor.samsung.hardware.vibrator-V5-ndk_platform.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.vibrator-V2-ndk_platform.so',
            'android.hardware.vibrator-V2-ndk.so',
        ),
    'vendor/lib64/libkeystore-engine-wifi-hidl.so': blob_fixup()
        .replace_needed(
            'android.system.keystore2-V1-ndk_platform.so',
            'android.system.keystore2-V1-ndk.so',
        ),
}  # fmt: skip

module = ExtractUtilsModule(
    'a32x',
    'samsung',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
