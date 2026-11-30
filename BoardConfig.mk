LOCAL_PATH := device/samsung/a32x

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
BOARD_PREBUILT_DTBIMAGE_DIR := $(LOCAL_PATH)/prebuilt
BOARD_PREBUILT_DTBOIMAGE := $(LOCAL_PATH)/prebuilt/dtbo.img
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
-include $(LOCAL_PATH)/boot-offsets.mk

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

# Partitions: non-A/B, dynamic partitions; physical sizes are from the stock PIT
AB_OTA_UPDATER := false
TARGET_NO_RECOVERY := false
BOARD_USES_RECOVERY_AS_BOOT := false
BOARD_FLASH_BLOCK_SIZE := 262144
-include $(LOCAL_PATH)/partition-sizes.mk
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_ODM := odm
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

# Vendor interface (stock vendor is Android 12 / VNDK 31 / first API level 30)
BOARD_VNDK_VERSION := 31
PRODUCT_SHIPPING_API_LEVEL := 30
DEVICE_MANIFEST_FILE := $(LOCAL_PATH)/vintf/manifest.xml
DEVICE_MATRIX_FILE := $(LOCAL_PATH)/vintf/compatibility_matrix.xml

# AVB: disable verification so a custom ROM boots on an unlocked bootloader
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

# SELinux (matches stock vendor sepolicy version and target level)
BOARD_SEPOLICY_VERS := 31.0
BOARD_VENDOR_SEPOLICY_DIRS += $(LOCAL_PATH)/sepolicy/vendor

# Properties
TARGET_SYSTEM_PROP += $(LOCAL_PATH)/system.prop
TARGET_VENDOR_PROP += $(LOCAL_PATH)/vendor.prop

# Inherit the proprietary vendor blobs
-include vendor/samsung/a32x/BoardConfigVendor.mk







