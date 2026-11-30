$(call inherit-product, $(LOCAL_PATH)/Device.mk)

PRODUCT_NAME := lineage_a32x
PRODUCT_DEVICE := a32x
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-A326B
PRODUCT_MANUFACTURER := samsung
PRODUCT_RELEASE_NAME := Galaxy A32 5G

PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceName=a32x \
    BuildFingerprint=samsung/a32xxx/a32x:12/SP1A.210812.016/A326BXXSECYB5:user/release-keys \
    DeviceProduct=a32xxx
