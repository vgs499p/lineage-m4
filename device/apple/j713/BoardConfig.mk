#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/apple/j713

TARGET_BOOT_MANAGER ?= grub

include device/virt/virtio-common/BoardConfigCommon.mk

# Arch: 64-bit only (no AArch32 on the M4).
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_2ND_ARCH :=

TARGET_BOOTS_16K := true

# GRUB (same EFI binaries as LineageOS's arm64 PC target).
TARGET_GRUB_ARCH := arm64-efi
TARGET_GRUB_HOST_PREBUILT_TAG := linux-arm64
TARGET_GRUB_BOOT_EFI_PREBUILT := device/virt/virtio_arm64/bootmgr/grub/prebuilt/boot/BOOTAA64.EFI
TARGET_GRUB_INSTALL_EFI_PREBUILT := device/virt/virtio_arm64/bootmgr/grub/prebuilt/install/BOOTAA64.EFI

BOARD_KERNEL_IMAGE_NAME := Image
TARGET_KERNEL_ARCH := arm64
# Gravity's U-Boot provides the J713 device tree; serial is not used.
BOARD_LINUX_SERIAL_DEVICE := tty0

BOARD_VENDOR_SEPOLICY_DIRS += \
    device/virt/virtio_arm64/sepolicy/vendor
