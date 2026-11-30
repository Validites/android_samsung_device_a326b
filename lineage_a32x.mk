$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Device configuration
$(call inherit-product, $(LOCAL_PATH)/Device.mk)

# Lineage common
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_a32x
PRODUCT_DEVICE := a32x
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-A326B
PRODUCT_MANUFACTURER := samsung
PRODUCT_RELEASE_NAME := Galaxy A32 5G

PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceName=a32x \
    BuildFingerprint=samsung/a32xxx/a32x:13/TP1A.220624.014/A326BXXSECYB5:user/release-keys \
    DeviceProduct=a32xxx

