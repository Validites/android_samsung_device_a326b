#
# SPDX-FileCopyrightText: 2025-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

A32X_PATH := device/samsung/a32x

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

PRODUCT_SOONG_NAMESPACES += \
    $(A32X_PATH)

PRODUCT_CHARACTERISTICS := phone

# Display / Density
# TARGET_SCREEN_DENSITY is intentionally left unset so the build does not emit
# ro.sf.lcd_density itself; the stock-verified value (300) comes from vendor.prop.
# PRODUCT_AAPT_PREF_CONFIG (xhdpi) only drives the recovery UI density.
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xhdpi

PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_ENABLE_UFFD_GC := false
PRODUCT_EXTRA_VNDK_VERSIONS += 31
DEVICE_PACKAGE_OVERLAYS += $(A32X_PATH)/overlay $(A32X_PATH)/overlay-lineage

# base_vendor supplies OMX, CAS, gralloc.default and standard audio effects.
# The generated vendor product installs the Samsung and MediaTek HALs.
PRODUCT_PACKAGES += \
    NfcNci \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd \
    e2fsck \
    fsck.f2fs \
    f2fs_io \
    init_first_stage \
    ramdisk-build.prop \
    vndservicemanager \
    vndservice \
    liba32x_syna

PRODUCT_COPY_FILES += \
    $(A32X_PATH)/rootdir/fstab.mt6853:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt6853 \
    $(A32X_PATH)/rootdir/fstab.mt6853:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.mt6853 \
    $(A32X_PATH)/rootdir/ueventd.mt6853.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc \
    $(A32X_PATH)/rootdir/init.recovery.mt6853.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6853.rc \
    $(A32X_PATH)/rootdir/init.recovery.samsung.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.samsung.rc \
    $(A32X_PATH)/configs/public.libraries.txt:$(TARGET_COPY_OUT_VENDOR)/etc/public.libraries.txt

# Hardware imports must not be parsed twice by init's directory scanner.
PRODUCT_COPY_FILES += $(foreach rc,$(filter-out $(A32X_PATH)/rootdir/init.recovery.%,$(wildcard $(A32X_PATH)/rootdir/init*.rc)),\
    $(rc):$(TARGET_COPY_OUT_VENDOR)/etc/init/hw/$(notdir $(rc)))
PRODUCT_COPY_FILES += $(call find-copy-subdir-files,*.rc,$(A32X_PATH)/rootdir/services,$(TARGET_COPY_OUT_VENDOR)/etc/init)

define a32x-copy-config
$(foreach f,$(wildcard $(A32X_PATH)/configs/$(1)/$(if $(3),$(3),*)),$(f):$(TARGET_COPY_OUT_VENDOR)/etc/$(2)$(notdir $(f)))
endef
PRODUCT_COPY_FILES += \
    $(call a32x-copy-config,audio) \
    $(call a32x-copy-config,media) \
    $(call a32x-copy-config,nfc,,libnfc-sec-vendor.conf) \
    $(A32X_PATH)/configs/nfc/libnfc-nci.conf:$(TARGET_COPY_OUT_SYSTEM)/etc/libnfc-nci.conf \
    $(call a32x-copy-config,thermal,,*.xml) \
    $(call a32x-copy-config,thermal/policy,.tp/,*.conf) \
    $(call a32x-copy-config,thermal/policy,.tp/,.ht*) \
    $(call a32x-copy-config,thermal/policy,.tp/,.thermal*) \
    $(call a32x-copy-config,wifi,wifi/) \
    $(call a32x-copy-config,gps,gnss/) \
    $(call a32x-copy-config,seccomp,seccomp_policy/) \
    $(call a32x-copy-config,permissions,permissions/)

$(call inherit-product, vendor/samsung/a32x/a32x-vendor.mk)
