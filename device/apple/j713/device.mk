#
# SPDX-License-Identifier: Apache-2.0
#

TARGET_DEVICE_PATH := device/apple/j713

# Kernel: Gravity's 7.3 kernel rebuilt with Android options
# (.github/workflows/kernel-android.yml). CI unpacks Image and the
# modules (flat, *.ko) into device/apple/j713-kernel/ before the build.
TARGET_PREBUILT_KERNEL := device/apple/j713-kernel/Image
TARGET_KERNEL_MIXED_MODE := false

# Inherit LineageOS's generic mainline-kernel device.
$(call inherit-product, device/mainline/generic/device.mk)

# Audio (same generic tinyhal config as Generic_arm64). Speakers stay
# behind Gravity's beatdropd and the kernel's speaker-protection lock.
PRODUCT_COPY_FILES += \
    device/mainline/generic/configs/audio/audio.generic.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio.j713.xml

# A 23.2 GSI still ships 32-bit libraries; tell it to run 64-bit apps only.
PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.product.cpu.abilist=arm64-v8a \
    ro.vendor.product.cpu.abilist32= \
    ro.vendor.product.cpu.abilist64=arm64-v8a \
    ro.soc.manufacturer=Apple \
    ro.soc.model=M4
