#
# SPDX-License-Identifier: Apache-2.0
#

# Use our kernel settings instead of building a kernel from source.
MAINLINE_GENERIC_KERNEL_BOARDCONFIG_MK := device/apple/j713/kernel/board.mk

# Prebuilt Gravity kernel. These must be set before the generic board config,
# which includes mainline_common's prebuilt-kernel rules first. CI unpacks the
# kernel, its modules (flat *.ko) and boot_modules.mk into j713-kernel/.
TARGET_PREBUILT_KERNEL := device/apple/j713-kernel/Image
TARGET_KERNEL_MIXED_MODE := false
# BOOT_KERNEL_MODULES: modules for the first-stage ramdisk, listed by
# device/mainline/generic's boot_kernel_modules_finder.sh at build time.
-include device/apple/j713-kernel/boot_modules.mk

include device/mainline/generic/Generic_arm64/BoardConfig.mk

# Same hints LineageOS documents for Asahi Macs: firmware comes from the
# Mac's own firmware folder, and Mesa should use the Apple GPU node.
BOARD_KERNEL_CMDLINE += \
    androidboot.mount_firmware=only_android_dir \
    androidboot.prefer_drm_render_name=asahi

# Graphics (Mesa): build only the Apple GPU drivers. LineageOS 23.2's Mesa
# Android makefile has no Vulkan library name for asahi, imagination or
# nouveau, so the generic list defines "vulkan." more than once. Mesa 25.3
# installs the Apple Vulkan driver as libvulkan_asahi.so.
BOARD_MESA3D_GALLIUM_DRIVERS := asahi llvmpipe softpipe
BOARD_MESA3D_VULKAN_DRIVERS := asahi
MESA_VK_LIB_SUFFIX_asahi := asahi

# The generic module load lists name a few modules (tun, uinput, ...) that
# this kernel has built in. Soong refuses to load modules it cannot find, so
# keep only the names our prebuilt kernel ships as modules.
BOARD_VENDOR_KERNEL_MODULES_LOAD := \
    $(filter $(notdir $(BOARD_VENDOR_KERNEL_MODULES)),$(BOARD_VENDOR_KERNEL_MODULES_LOAD))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := \
    $(filter $(notdir $(BOARD_VENDOR_RAMDISK_KERNEL_MODULES)),$(BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD))
