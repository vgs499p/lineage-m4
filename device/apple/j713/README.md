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

Graphics: only Mesa's Apple drivers (asahi) and the llvmpipe software
renderer are built. If the kernel offers no Apple GPU render node, Android
falls back to software rendering.

The kernel carries the three Android patches LineageOS lists for mainline
kernels (USB gadget uevents and the ashmem-on-memfd shim), applied in
`kernel-android.yml`.

Not done yet: Gravity's GPU support for Android, and the beatdropd speaker
client in the audio HAL (speaker protection stays in place, so the internal
speakers may stay silent until then).

Building: `build.yml` builds the images in parts on free GitHub runners
(see the comments at its top).
