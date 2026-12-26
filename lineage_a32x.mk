#
# SPDX-FileCopyrightText: 2025-2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit device configuration
$(call inherit-product, device/samsung/a32x/device.mk)

# Inherit some common Lineage stuff
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

PRODUCT_NAME := lineage_a32x
PRODUCT_DEVICE := a32x
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-A326B
PRODUCT_MANUFACTURER := samsung
PRODUCT_RELEASE_NAME := Galaxy A32 5G

PRODUCT_GMS_CLIENTID_BASE := android-samsung-ss

PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceName=a32x \
    BuildFingerprint=samsung/a32xxx/a32x:13/TP1A.220624.014/A326BXXSECYB5:user/release-keys \
    DeviceProduct=a32xxx
