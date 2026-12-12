#
# SPDX-License-Identifier: Apache-2.0
#
# LineageOS for the 13-inch MacBook Air (M4, J713), booted by Gravity's
# m1n1 -> U-Boot -> GRUB chain.
#
# This is a thin layer on LineageOS's own generic arm64 target
# (device/mainline/generic, Generic_arm64), which already supports
# Asahi-style Macs. The differences: Gravity's 16K kernel, prebuilt.

# The M4 has no AArch32, so this is a 64-bit-only product.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

# Large screen, Wi-Fi only; desktop windowing comes from the tablet config.
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

TARGET_BOOTS_16K := true
$(call inherit-product, device/apple/j713/device.mk)

PRODUCT_NAME := lineage_j713
PRODUCT_DEVICE := j713
PRODUCT_BRAND := Apple
PRODUCT_MANUFACTURER := Apple
PRODUCT_MODEL := MacBook Air (13-inch, M4)
