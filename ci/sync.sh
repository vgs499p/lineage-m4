#!/bin/bash
# Shallow, trimmed LineageOS sync with the generic mainline device, patched as
# device/mainline/generic docs/patches.md asks. Usage: BRANCH=lineage-23.2 ci/sync.sh
set -e
: "${BRANCH:?}"
mkdir -p /build/lineage && cd /build/lineage
groups=default,-darwin,-mips,-notdefault
# Soong loads every Android.bp in the tree, so leaving out unused kernels,
# Qualcomm/Trusty trees and test suites lowers its memory use. (Other group
# names such as cts or tradefed also tag build/ and frameworks/, so tests go by name.)
true && groups=$groups,-kernel-platform,-qcom,-trusty
echo "groups: $groups"
repo init -q -u https://github.com/LineageOS/android.git -b "$BRANCH" --git-lfs \
  --depth=1 -g $groups --no-clone-bundle
mkdir -p .repo/local_manifests
cat > .repo/local_manifests/virt.xml <<X
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="lgh" fetch="https://github.com/LineageOS/" />
  <!-- LineageOS's generic mainline-kernel device (which supports Asahi Macs) and its dependencies. -->
  <project path="device/mainline/generic" name="android_device_mainline_generic" remote="lgh" revision="$BRANCH" />
  <project path="external/tinyhal" name="android_external_tinyhal" remote="lgh" revision="$BRANCH" />
  <project path="device/mainline/common" name="android_device_mainline_common" remote="lgh" revision="$BRANCH" />
  <project path="hardware/mainline/common" name="android_hardware_mainline_common" remote="lgh" revision="$BRANCH" />
  <project path="external/mesa" name="android_external_mesa" remote="lgh" revision="$BRANCH" />
  <project path="external/drm_hwcomposer-upstream" name="android_external_drm_hwcomposer-upstream" remote="lgh" revision="$BRANCH" />
  <project path="external/minigbm-upstream" name="android_external_minigbm-upstream" remote="lgh" revision="$BRANCH" />
  <project path="external/linux-firmware-mainline" name="android_external_linux-firmware-mainline" remote="lgh" revision="$BRANCH" />
  <project path="kernel/mainline/configs" name="android_kernel_mainline_configs" remote="lgh" revision="$BRANCH" />
  <project path="prebuilts/bootmgr" name="android_prebuilts_bootmgr" remote="lgh" revision="$BRANCH" />
</manifest>
X
if true; then
  cat > .repo/local_manifests/trim.xml <<'X'
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remove-project name="platform/cts" optional="true" />
  <remove-project name="platform/test/cts-root" optional="true" />
  <remove-project name="platform/platform_testing" optional="true" />
  <remove-project name="platform/test/catbox" optional="true" />
  <remove-project name="platform/test/dittosuite" optional="true" />
  <remove-project name="platform/test/graphics" optional="true" />
  <remove-project name="platform/test/mlts/benchmark" optional="true" />
  <remove-project name="platform/test/mlts/models" optional="true" />
  <remove-project name="platform/test/vts-testcase/hal" optional="true" />
  <remove-project name="platform/test/vts-testcase/kernel" optional="true" />
  <remove-project name="platform/test/vts-testcase/nbu" optional="true" />
  <remove-project name="platform/test/vts-testcase/performance" optional="true" />
  <remove-project name="platform/test/vts-testcase/security" optional="true" />
  <remove-project name="platform/test/vts-testcase/vndk" optional="true" />
  <remove-project name="kernel/tests" optional="true" />
  <remove-project name="platform/external/ltp" optional="true" />
  <remove-project name="platform/external/linux-kselftest" optional="true" />
  <remove-project name="device/google/cuttlefish_vmm" optional="true" />
  <remove-project name="device/google/trout" optional="true" />
  <remove-project name="LineageOS/android_device_google_car" optional="true" />
</manifest>
X
fi
ls .repo/local_manifests
start=$(date +%s)
# Fetch only first, so we can see what is big before checking anything out.
# Google's server rate-limits busy IP ranges; retry with fewer jobs and a pause.
for j in 8 4 2; do
  repo sync -n -q -c -j$j --no-tags --no-clone-bundle --optimized-fetch --force-sync && break
  echo "FETCH FAILED with -j$j, retrying"; sleep 180
done
echo "fetch took $(( ($(date +%s)-start)/60 )) min"; df -h /build
echo "== git objects: total and 40 largest projects"
du -sh .repo/project-objects .repo/projects 2>/dev/null
du -s --block-size=1M .repo/project-objects/* .repo/project-objects/*/* 2>/dev/null | sort -rn | head -60
echo "== LFS objects"
du -s --block-size=1M .repo/project-objects/*/lfs .repo/project-objects/*/*/lfs .repo/project-objects/*/*/*/lfs 2>/dev/null | sort -rn | head -20
repo sync -l -q -j8 || { echo CHECKOUT FAILED; df -h /build; sudo compsize -x /build | head -5; du -s --block-size=1G * 2>/dev/null | sort -rn | head -20; exit 1; }
echo "== after checkout"; df -h /build; sudo compsize -x /build | head -5
# Patches LineageOS's generic device asks for (device/mainline/generic docs/patches.md).
git -C external/boringssl am -q "$PWD"/device/mainline/generic/.patches/external/boringssl/*.patch
rp=lineage/scripts/repopick/repopick.py; [ -f $rp ] || rp=vendor/lineage/build/tools/repopick.py
python3 $rp 442536 471113 471112 471111 || echo "REPOPICK FAILED (changes may already be merged)"
# Mesa: docs/patches.md points at an open change chain on LineageOS Gerrit.
# Always list it; check out its top only when MESA_CHAIN=true.
q='https://review.lineageos.org/changes/?q=project:LineageOS/android_external_mesa+owner:me.cafebabe@gmail.com+status:open+branch:'"$BRANCH"'&o=CURRENT_REVISION&o=CURRENT_COMMIT'
curl -fsS "$q" | tail -c +5 > /tmp/mesa-chain.json || echo '[]' > /tmp/mesa-chain.json
python3 - <<'P' > /tmp/mesa-top.txt
import json
cs = json.load(open('/tmp/mesa-chain.json'))
for c in cs: print('mesa change', c['_number'], c['subject'][:80], file=__import__('sys').stderr)
# The chain's top is the change no other open change is based on.
revs = {c['current_revision']: c for c in cs}
parents = set()
for c in cs:
    r = c['revisions'][c['current_revision']]
    parents.update(p['commit'] for p in r.get('commit', {}).get('parents', []))
tops = [c for c in cs if c['current_revision'] not in parents]
if len(tops) == 1:
    t = tops[0]; print(t['_number'], t['revisions'][t['current_revision']]['ref'])
P
cat /tmp/mesa-top.txt
if [ "${MESA_CHAIN:-false}" = true ] && [ -s /tmp/mesa-top.txt ]; then
  read -r num ref < /tmp/mesa-top.txt
  git -C external/mesa fetch -q --depth=40 https://review.lineageos.org/LineageOS/android_external_mesa "$ref"
  git -C external/mesa checkout -q FETCH_HEAD && echo "mesa at change $num"
fi
# The build does not need git history; dropping the objects frees ~31 GB.
rm -rf .repo/project-objects .repo/projects; echo "== git objects removed"; df -h /build
# Use the freed space for more swap: Soong's analysis passed 34 GB last time.
sudo btrfs filesystem mkswapfile --size 26G /build/swapfile && sudo swapon /build/swapfile && swapon --show
# Our 64-bit-only M4 Air product, a layer on Generic_arm64.
mkdir -p device/apple && cp -r "$GITHUB_WORKSPACE/m4/device/apple/j713" device/apple/
# Analysis only: a placeholder where CI puts the Gravity kernel for real builds.
mkdir -p device/apple/j713-kernel && touch device/apple/j713-kernel/Image
echo "sync took $(( ($(date +%s)-start)/60 )) min"
du -s --block-size=1G * 2>/dev/null | sort -rn | head -20
du -sh .repo . 2>/dev/null; df -h /build
