#
# SPDX-License-Identifier: Apache-2.0
#
# LineageOS for the 13-inch MacBook Air (M4, J713), booted by Gravity's
# m1n1 -> U-Boot -> GRUB chain. Based on LineageOS's arm64 PC target.

# The M4 has no AArch32, so this is a 64-bit-only product.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

$(call inherit-product, device/apple/j713/device.mk)

PRODUCT_NAME := lineage_j713
PRODUCT_DEVICE := j713
PRODUCT_BRAND := Apple
PRODUCT_MANUFACTURER := Apple
PRODUCT_MODEL := MacBook Air (13-inch, M4)

PRODUCT_VENDOR_PROPERTIES += \
    ro.soc.manufacturer=Apple \
    ro.soc.model=M4
