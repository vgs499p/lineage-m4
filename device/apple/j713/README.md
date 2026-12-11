# device/apple/j713 (draft)

LineageOS 24.0 device setup for the 13-inch MacBook Air (M4). It reuses
LineageOS's arm64 PC target (`device/virt/virtio-common`) and changes what the
Mac needs:

- 64-bit only, since the M4 cannot run 32-bit code
- 16K memory pages
- Gravity's 7.3 kernel rebuilt with Android's options (`kernel-android.yml`)

Not done yet: block-device names in fstab for the Mac's NVMe disk, GRUB's
partition lookup, Gravity's GPU driver (first boot uses software rendering),
Wi-Fi firmware paths, and the beatdropd speaker client in the audio HAL.
