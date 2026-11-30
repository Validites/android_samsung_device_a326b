# Device configuration for Samsung Galaxy A32 5G (SM-A326B)

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_SHIPPING_API_LEVEL := 30

# The stock fstab is present in both the boot ramdisk and vendor partition.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/fstab.mt6853:$(TARGET_COPY_OUT_RAMDISK)/fstab.mt6853 \
    $(LOCAL_PATH)/fstab.mt6853:$(TARGET_COPY_OUT_VENDOR)/etc/fstab.mt6853

# Dedicated recovery partition (confirmed by the PIT).
TARGET_RECOVERY_FSTAB := $(LOCAL_PATH)/fstab.mt6853

# Proprietary Samsung / MediaTek components extracted from stock.
$(call inherit-product, vendor/samsung/a32x/a32x-vendor.mk)
