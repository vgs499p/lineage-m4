# Installing lineage-m4 next to Gravity (experimental)

This is an early, untested build of LineageOS 23.2 for the MacBook Air
(13-inch, M4). It boots through Gravity's own chain (m1n1, U-Boot, GRUB) and
does not change macOS, Gravity's kernel or its boot loader. Expect problems.

What stays as it is:

- macOS and its security settings. Nothing here needs SIP turned off.
- Speaker protection. Android has no speaker client yet, so the internal
  speakers may stay silent; use headphones or Bluetooth.
- Apple firmware never leaves your Mac: the install script copies it from
  Gravity's own firmware folder onto the android partition.

## What you need

- Gravity installed and booting on the Mac.
- An empty partition of 12 GB or more, formatted ext4 or f2fs, that Gravity can
  mount. Make it with free disk space you already have. Do not shrink, move or
  delete Apple's partitions (the iBoot system container, the macOS container and the recovery container).
- The package, unpacked into one folder
  (`mkdir ~/lineage-m4-release && zstd -dc lineage-m4-j713-*.tar.zst | tar -xC ~/lineage-m4-release`).
  It holds `android-j713/` (kernel, ramdisk-all-combined.img, vendor.img,
  vendor_dlkm.img, system_dlkm.img), `bootmgr-configs/`, `gsi.txt`,
  `tools/install-on-mac.sh` and `SHA256SUMS`.
- An internet connection: the install script downloads the LineageOS 23.2
  arm64 GSI named in `gsi.txt` (about 1.5 GB) and uses it as system.img.

## Install

In Gravity, with the android partition mounted (here at `/mnt/android`):

```
cd ~/lineage-m4-release && sudo tools/install-on-mac.sh . /mnt/android
```

It checks the files, shows what it will change and asks before it does. Then
restart, and in GRUB pick **LineageOS 23.2 - Mount userdata from subdirs**.

To undo: delete `/mnt/android/android-j713` and the GRUB `custom.cfg` the
script wrote (it keeps any earlier one as `custom.cfg.before-lineage`).

## Test checklist

Write down what you see at each step, and stop at the first one that fails.

1. GRUB shows the three LineageOS entries.
2. After picking the entry, the screen shows kernel messages or a logo
   (not a black screen for more than two minutes).
3. The LineageOS boot animation appears.
4. The setup wizard or home screen appears. Note how long it took.
5. Keyboard and trackpad work.
6. Wi-Fi finds networks and connects.
7. Screen brightness changes.
8. Headphone or Bluetooth audio plays (internal speakers are expected to be silent).
9. Battery level shows and changes when charging.
10. Lid close and open: does it sleep and wake?
11. Settings > About tablet shows "MacBook Air (13-inch, M4)".
12. Back in Gravity afterwards: everything works as before.

If it stops early, boot back into Gravity and send these (they hold no keys
or passwords, but look them over before you share them):

```
ls -la /mnt/android/android-j713/ /mnt/android/android-j713/userdata
sudo ls /sys/fs/pstore/      # kernel log of the failed boot, if the Mac kept one
```

To see Android's own log, connect another computer by USB and run
`adb logcat` once the boot animation shows (userdebug builds allow adb).
