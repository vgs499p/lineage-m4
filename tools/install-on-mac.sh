#!/bin/bash
# Install a lineage-m4 build next to Gravity on a MacBook Air (13-inch, M4).
#
# Run it as root inside Gravity, on the Mac itself. It follows LineageOS's own
# notes for Asahi-style Macs (device/mainline/generic docs/platforms/asahi.md):
#
#   1. copies the images to <android partition>/android-j713/
#   2. makes the empty metadata/ and userdata/ folders there
#   3. copies this Mac's own firmware from Gravity's firmware folder
#      (firmware is never part of a build or release)
#   4. writes the LineageOS GRUB entries to /boot/grub*/custom.cfg
#
# It does not partition or format anything, and changes nothing outside the
# android partition and custom.cfg (an existing custom.cfg is kept as a backup).
#
# Usage: sudo tools/install-on-mac.sh <unpacked release folder> <android partition mount point> [--yes]
set -euo pipefail

src=${1:?unpacked release folder (holds android-j713/ and bootmgr-configs/)}
mp=${2:?mount point of the empty ext4 or f2fs android partition}
yes=${3:-}
dir=android-j713
say() { printf '%s\n' "$*"; }
die() { say "stop: $*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "run this as root (sudo)"
[ -f /proc/device-tree/compatible ] && grep -qa 'apple,j713' /proc/device-tree/compatible \
  || say "warning: this does not look like a MacBook Air (13-inch, M4) (apple,j713)"

# The android partition: mounted, ext4 or f2fs, not the system's own root.
mp=$(realpath "$mp")
mountpoint -q "$mp" || die "$mp is not a mount point"
fs=$(findmnt -n -o FSTYPE "$mp")
case $fs in ext4|f2fs) ;; *) die "$mp is $fs; LineageOS needs ext4 or f2fs" ;; esac
[ "$(findmnt -n -o SOURCE "$mp")" != "$(findmnt -n -o SOURCE /)" ] || die "$mp is on the same partition as Gravity's root"
free=$(df --output=avail -B1G "$mp" | tail -1)
[ "$free" -ge 8 ] || die "$mp has ${free} GB free; use at least 8 GB"

# The release: checksums first.
cd "$src"
[ -f SHA256SUMS ] && sha256sum -c --quiet SHA256SUMS || die "checksums in $src do not match"
for f in kernel ramdisk-all-combined.img system.img vendor.img vendor_dlkm.img system_dlkm.img; do
  [ -f "$dir/$f" ] || die "$src/$dir/$f is missing"
done
cfg=bootmgr-configs/single-partition/grub.cfg
[ -f "$cfg" ] || die "$src/$cfg is missing"

# This Mac's firmware, from Gravity's own firmware folder.
fw=
for d in /usr/lib/firmware/vendor /lib/firmware/vendor; do [ -d "$d" ] && { fw=$d; break; }; done
[ -n "$fw" ] || die "no firmware folder found at /usr/lib/firmware/vendor or /lib/firmware/vendor"

# GRUB: custom.cfg next to grub.cfg, which must read it (41_custom).
g=
for d in /boot/grub2 /boot/grub; do [ -f "$d/grub.cfg" ] && { g=$d; break; }; done
[ -n "$g" ] || die "no /boot/grub2/grub.cfg or /boot/grub/grub.cfg found"
grep -q 'custom.cfg' "$g/grub.cfg" || say "warning: $g/grub.cfg does not mention custom.cfg; regenerate it with grub-mkconfig (41_custom) first"

say "will copy the images and firmware ($fw) to $mp/$dir"
say "will write $g/custom.cfg$( [ -f "$g/custom.cfg" ] && echo ", keeping the old one as custom.cfg.before-lineage")"
[ "$yes" = --yes ] || { read -rp "go ahead? [y/N] " a; [ "$a" = y ] || [ "$a" = Y ] || die "nothing changed"; }

mkdir -p "$mp/$dir/metadata" "$mp/$dir/userdata"
cp -v "$dir"/kernel "$dir"/*.img "$mp/$dir/"
rm -rf "$mp/$dir/firmware" && cp -a "$fw/." "$mp/$dir/firmware/"
sync

[ -f "$g/custom.cfg" ] && [ ! -f "$g/custom.cfg.before-lineage" ] && cp -a "$g/custom.cfg" "$g/custom.cfg.before-lineage"
# As asahi.md says: find the android partition by its kernel file, and drop the
# "Mount userdata from images" entry, which does not match this layout. The two
# androidboot options asahi.md adds are already in this build's kernel cmdline.
awk -v d="$dir" '
  /^function boot_android \{/ { print; print "    search --file --no-floppy --set=root /" d "/kernel"; next }
  /^menuentry .*Mount userdata from images/ { skip = 1 }
  skip && /^\}/ { skip = 0; getline; if ($0 != "") print; next }
  !skip { print }
' "$cfg" > "$g/custom.cfg"
grep -q 'androidboot.prefer_drm_render_name=asahi' "$g/custom.cfg" || say "warning: the GRUB entries lack the asahi options; check $g/custom.cfg"

say ""
say "done. Restart, pick 'LineageOS ... - Mount userdata from subdirs' in GRUB."
say "to undo: delete $mp/$dir and $g/custom.cfg (restore custom.cfg.before-lineage if it exists)."
