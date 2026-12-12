#
# SPDX-License-Identifier: Apache-2.0
#

# Use our kernel settings instead of building a kernel from source.
MAINLINE_GENERIC_KERNEL_BOARDCONFIG_MK := device/apple/j713/kernel/board.mk

include device/mainline/generic/Generic_arm64/BoardConfig.mk

# Same hints LineageOS documents for Asahi Macs: firmware comes from the
# Mac's own firmware folder, and Mesa should use the Apple GPU node.
BOARD_KERNEL_CMDLINE += \
    androidboot.mount_firmware=only_android_dir \
    androidboot.prefer_drm_render_name=asahi
