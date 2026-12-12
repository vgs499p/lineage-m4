# device/apple/j713 (draft)

LineageOS 23.2 device setup for the 13-inch MacBook Air (M4). It is a thin
layer on LineageOS's own generic arm64 target (`device/mainline/generic`,
`Generic_arm64`), which already documents installing on Asahi-style Macs
(`docs/platforms/asahi.md` there). What this layer changes:

- 64-bit only, since the M4 cannot run 32-bit code
- 16K memory pages (`TARGET_BOOTS_16K`)
- Gravity's 7.3 kernel, rebuilt with Android's options (`kernel-android.yml`),
  used as a prebuilt instead of compiling a kernel inside the Android build

Firmware is never part of a build or release: on the Mac it is copied from
the installed system's own firmware folder, as LineageOS's Asahi notes say.

Not done yet: the kernel's Android memory-sharing patches (needed for
framebuffer graphics), Gravity's GPU driver (first boot uses software
rendering), and the beatdropd speaker client in the audio HAL (speaker
protection stays in place).
