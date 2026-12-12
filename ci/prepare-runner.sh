#!/bin/bash
# Free disk on a GitHub-hosted runner and join / and /mnt into one btrfs volume at /build.
set -e
df -h / /mnt
for d in /usr/share/dotnet /usr/local/lib/android /opt/ghc /opt/hostedtoolcache /usr/local/share/boost \
         /usr/share/swift /usr/local/.ghcup /usr/local/share/powershell /usr/share/miniconda; do
  s=$(date +%s); sudo rm -rf "$d"; echo "$d $(( $(date +%s)-s ))s"
done
df -h / /mnt
set -x
sudo apt-get -qq update && sudo apt-get -qq install -y btrfs-progs btrfs-compsize >/dev/null
findmnt -D; sudo swapoff -a; sudo rm -f /mnt/swapfile /swapfile
rootdev=$(findmnt -n -o SOURCE /); mntdev=$(findmnt -n -o SOURCE /mnt || :)
echo "root on $rootdev, /mnt on ${mntdev:-(same filesystem)}"
r=$(( $(df --output=avail -B1 / | tail -1) - 22*1024**3 ))
sudo fallocate -l $r /pv-root.img
pvs=$(sudo losetup --find --show /pv-root.img)
if [ -n "$mntdev" ] && [ "$mntdev" != "$rootdev" ]; then
  m=$(( $(df --output=avail -B1 /mnt | tail -1) - 1*1024**3 ))
  sudo fallocate -l $m /mnt/pv-mnt.img
  pvs="$pvs $(sudo losetup --find --show /mnt/pv-mnt.img)"
fi
sudo pvcreate -qy $pvs </dev/null; sudo vgcreate -qy build $pvs </dev/null
sudo lvcreate -qy -W y -Z y -l 100%FREE -n src build </dev/null
# btrfs with zstd: Android source and build output compress to roughly half.
sudo mkfs.btrfs -q -f /dev/build/src
sudo mkdir /build && sudo mount -o noatime,compress=zstd:1 /dev/build/src /build && sudo chown $USER /build
# Swap on the real root filesystem, not on the loop-backed volume.
sudo fallocate -l 18G /swapfile && sudo chmod 600 /swapfile
sudo mkswap -q /swapfile && sudo swapon /swapfile
# If memory runs out, let the kernel kill the build, not the runner (so we keep the log).
for p in $(pgrep -f 'Runner\.(Listener|Worker)'); do echo -1000 | sudo tee /proc/$p/oom_score_adj >/dev/null; done
swapon --show
df -h /build; free -g
sudo apt-get -qq update
sudo apt-get -qq install -y bc bison build-essential ccache curl flex g++-multilib gcc-multilib git git-lfs gnupg \
  gperf imagemagick lib32readline-dev lib32z1-dev libelf-dev liblz4-tool libsdl1.2-dev libssl-dev libxml2 \
  libxml2-utils lzop pngcrush rsync schedtool squashfs-tools xsltproc zip zlib1g-dev python-is-python3 >/dev/null
mkdir -p ~/bin && curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo && chmod +x ~/bin/repo
echo ~/bin >> "$GITHUB_PATH"
git config --global user.name ci; git config --global user.email ci@localhost
