#
# SPDX-FileCopyrightText: 2025-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

PRODUCT_CHARACTERISTICS := phone

# Display / Density
# TARGET_SCREEN_DENSITY is intentionally left unset so the build does not emit
# ro.sf.lcd_density itself; the stock-verified value (300) comes from vendor.prop.
# PRODUCT_AAPT_PREF_CONFIG (xhdpi) only drives the recovery UI density.
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

# Dynamic partitions & Shipping API
PRODUCT_USE_DYNAMIC_PARTITIONS := true
# The Galaxy A32 5G launched with Android 11 (SDK 30) and stock still reports
# ro.product.first_api_level=30. MT6853 is not qualified for a vendor freeze,
# so BOARD_SHIPPING_API_LEVEL (ro.board.first_api_level) must stay unset and
# PRODUCT_SHIPPING_VENDOR_API_LEVEL is deliberately left unset as well: init
# then derives ro.vendor.api_level=30 from ro.product.first_api_level, which is
# the documented value for a non-GRF chipset. The stock vendor blobs were built
# at API 31 (ro.vendor.build.version.sdk=31), but ro.vndk.version is not shipped
# because VNDK was removed in Android 15.
PRODUCT_SHIPPING_API_LEVEL := 30

# Overlays
# No device overlays are required yet. The stock vendor RROs are deliberately
# not copied: they target Samsung framework resources that do not exist in
# LineageOS, and AOSP/Lineage already ships the framework overlays it needs.

# Boot & Recovery fstab / init (stock fstab.mt6853 is in both boot ramdisk and vendor)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/fstab.mt6853:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt6853 \
    $(LOCAL_PATH)/fstab.mt6853:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.mt6853 \
    $(LOCAL_PATH)/recovery/root/init.recovery.mt6853.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6853.rc \
    $(LOCAL_PATH)/recovery/root/init.recovery.samsung.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.samsung.rc

# Core system / recovery / vendor daemon packages
PRODUCT_PACKAGES += \
    NfcNci \
    fastbootd \
    vndservicemanager

# Vendor-variant AOSP/HIDL/AIDL libraries required by prebuilt stock vendor ELFs
# (verified via readelf -d against stock vendor/bin/* and vendor/lib*/*)
PRODUCT_PACKAGES += \
    android.hardware.audio.common@2.0.vendor \
    android.hardware.common-V2-ndk.vendor \
    android.hardware.graphics.allocator@2.0.vendor \
    android.hardware.graphics.allocator@3.0.vendor \
    android.hardware.graphics.allocator@4.0.vendor \
    android.hardware.graphics.bufferqueue@1.0.vendor \
    android.hardware.graphics.bufferqueue@2.0.vendor \
    android.hardware.graphics.common-V2-ndk.vendor \
    android.hardware.graphics.common@1.0.vendor \
    android.hardware.graphics.common@1.1.vendor \
    android.hardware.graphics.common@1.2.vendor \
    android.hardware.graphics.mapper@2.0.vendor \
    android.hardware.graphics.mapper@2.1.vendor \
    android.hardware.graphics.mapper@3.0.vendor \
    android.hardware.graphics.mapper@4.0.vendor \
    android.hardware.keymaster-V3-ndk.vendor \
    android.hardware.light-V1-ndk.vendor \
    android.hardware.media.bufferpool@2.0.vendor \
    android.hardware.media.omx@1.0.vendor \
    android.hardware.media@1.0.vendor \
    android.hardware.memtrack@1.0.vendor \
    android.hardware.power-V2-ndk.vendor \
    android.hardware.renderscript@1.0.vendor \
    android.hardware.soundtrigger@2.0-core.vendor \
    android.hardware.soundtrigger@2.0.vendor \
    android.hardware.vibrator-V2-ndk.vendor \
    android.hidl.memory.token@1.0.vendor \
    android.hidl.memory@1.0.vendor \
    android.hidl.safe_union@1.0.vendor \
    android.hidl.token@1.0-utils.vendor \
    android.system.keystore2-V1-ndk.vendor \
    android.system.suspend@1.0.vendor \
    libaudioutils.vendor \
    libbase.vendor \
    libbinder.vendor \
    libcamera_metadata.vendor \
    libcodec2.vendor \
    libcrypto.vendor \
    libcurl.vendor \
    libcutils.vendor \
    libdmabufheap.vendor \
    libdumpstateutil.vendor \
    libexif.vendor \
    libexpat.vendor \
    libfmq.vendor \
    libgralloctypes.vendor \
    libhardware.vendor \
    libhardware_legacy.vendor \
    libhidlbase.vendor \
    libhidlmemory.vendor \
    libion.vendor \
    libjpeg.vendor \
    libjsoncpp.vendor \
    libmedia_helper.vendor \
    libmedia_omx.vendor \
    libminijail.vendor \
    libnetutils.vendor \
    libnl.vendor \
    libpng.vendor \
    libpower.vendor \
    libprocessgroup.vendor \
    libsqlite.vendor \
    libssl.vendor \
    libstagefright_bufferqueue_helper.vendor \
    libstagefright_foundation.vendor \
    libsysutils.vendor \
    libtinyalsa.vendor \
    libtinyxml2.vendor \
    libui.vendor \
    libunwindstack.vendor \
    libutils.vendor \
    libutilscallstack.vendor \
    libwifi-system-iface.vendor \
    libxml2.vendor \
    libziparchive.vendor

# Proprietary Samsung / MediaTek components extracted from stock.
$(call inherit-product, vendor/samsung/a32x/a32x-vendor.mk)
