#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/apple/j713

# Kernel: Gravity's 7.3 kernel rebuilt with Android options (kernel-android.yml).
# CI copies Image and modules to
# device/virt/kernel-virtio/gravity/arm64/16k/ before the build.
TARGET_PREBUILT_KERNEL_ARCH := arm64
TARGET_PREBUILT_KERNEL_USE := gravity
TARGET_PREBUILT_KERNEL_PAGE_SIZE := 16k

# Inherit LineageOS's virtio PC setup (GRUB, Mesa, drm_hwcomposer, minigbm,
# desktop-mode overlays, GSI-from-disk boot entries).
$(call inherit-product, device/virt/virtio-common/device-common.mk)

# 16K memory pages.
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 16384
PRODUCT_NO_BIONIC_PAGE_SIZE_MACRO := true

# Only run 64-bit apps, also when booting a GSI that ships 32-bit libraries.
PRODUCT_VENDOR_PROPERTIES += \
    ro.vendor.product.cpu.abilist=arm64-v8a \
    ro.vendor.product.cpu.abilist32= \
    ro.vendor.product.cpu.abilist64=arm64-v8a

# Speakers: Gravity's beatdropd owns the speaker PCM and keeps the kernel's
# speaker-protection lease. It runs unchanged; the audio HAL talks to it.
# (Packaging and the HAL client are not written yet.)

PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH)
