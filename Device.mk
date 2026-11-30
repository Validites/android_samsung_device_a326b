# Device configuration for Samsung Galaxy A32 5G (SM-A326B)

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_SHIPPING_API_LEVEL := 30

# Proprietary Samsung / MediaTek components extracted from stock.
$(call inherit-product, vendor/samsung/a32x/a32x-vendor.mk)
