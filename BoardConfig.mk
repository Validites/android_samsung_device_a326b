#
# SPDX-FileCopyrightText: 2025-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/samsung/a32x

# Platform
TARGET_BOOTLOADER_BOARD_NAME := a32x
TARGET_BOARD_PLATFORM := mt6853
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a55

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a55

# Boot image values decoded from the stock Android v2 header.
BOARD_BOOT_HEADER_VERSION := 2
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 loop.max_part=7
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
-include $(DEVICE_PATH)/boot-offsets.mk

# Kernel (https://github.com/revx0012/android_kernel_samsung_a32_5g, 4.14.186)
# Stock kernel release and module vermagic are 4.14.186-27095505. The public
# defconfig sets CONFIG_LOCALVERSION="-27095505"; clear ambient LOCALVERSION
# so the build does not append a second suffix. CONFIG_MODVERSIONS must stay on.
TARGET_KERNEL_SOURCE := kernel/samsung/a32x
TARGET_KERNEL_CONFIG := a32x_defconfig
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
TARGET_KERNEL_CLANG_COMPILE := true
# The kernel needs Android clang r383902; add it via local manifest.
TARGET_KERNEL_CLANG_VERSION := r383902
TARGET_KERNEL_CROSS_COMPILE_PREFIX := aarch64-linux-android-
TARGET_KERNEL_ADDITIONAL_FLAGS := \
    LOCALVERSION= \
    KCFLAGS=-w \
    CONFIG_SECTION_MISMATCH_WARN_ONLY=y
TARGET_NEEDS_DTBOIMAGE := true

# Display
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1600

# Partitions: non-A/B, dynamic partitions; physical sizes are from the stock PIT
AB_OTA_UPDATER := false
TARGET_NO_RECOVERY := false
BOARD_USES_RECOVERY_AS_BOOT := false
BOARD_USES_FULL_RECOVERY_IMAGE := true
BOARD_USES_METADATA_PARTITION := true
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_FLASH_BLOCK_SIZE := 262144
-include $(DEVICE_PATH)/partition-sizes.mk
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_EXT4_SHARE_DUP_BLOCKS := true
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_ODM := odm
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/fstab.mt6853

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop

# Vendor interface (stock vendor is Android 12 / target-level 5 / first API level 30)
# Note: LineageOS 22.2 (Android 15) deprecates BOARD_VNDK_VERSION; extract-files.py
# patches *-ndk_platform.so -> *-ndk.so for current vendor libs. If building against
# a local manifest that restores prebuilts/vndk/v31, set BOARD_VNDK_VERSION := 31.
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/vintf/manifest.xml
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/vintf/compatibility_matrix.xml

# AVB
#
# Stock A326BXXSECYB5 uses SHA256_RSA4096 with Samsung's release keys. A custom
# build cannot use those keys, so this tree signs with the AOSP test RSA-2048
# key and sets the top-level vbmeta flags to 3 (verification and verity
# disabled). The bootloader must be unlocked before flashing.
#
# Stock descriptor layout (verified by parsing the stock vbmeta images):
#   vbmeta.img          chains recovery, prism and optics, and carries the
#                       com.android.build.{boot,system,vendor}.* properties.
#   vbmeta_system.img   contains hashtree descriptors for odm, product, system
#                       and vendor.
# There is no vbmeta_vendor.img in the stock AP/BL/CSC packages, even though
# the PIT reserves the partition; vendor is covered by vbmeta_system.
BOARD_AVB_ENABLE := true
BOARD_AVB_ALGORITHM := SHA256_RSA2048
BOARD_AVB_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA2048
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1
BOARD_AVB_DTBO_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_DTBO_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM := system product vendor odm
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2

# SELinux
#
# The vendor image is Android 12 / API 31, but Android 15 assigns
# BOARD_SEPOLICY_VERS from BOARD_API_LEVEL ("YYYYMM") after BoardConfig.mk is
# parsed and then marks it read-only, so a value set here is overwritten.
# Compatibility with the older vendor is handled by the platform policy
# mappings, not by changing this variable.
#
# Stock vendor CIL cannot be copied into /vendor/etc/selinux: the build
# generates those files, and the stock API 31 CIL is not compatible with the
# Android 15 platform policy. Device .te rules still need to be written from
# stock contexts/AVCs; see README.md and sepolicy/vendor/README.md.
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# Inherit the proprietary vendor blobs
-include vendor/samsung/a32x/BoardConfigVendor.mk
