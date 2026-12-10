#!/bin/bash
# Runs inside an ubuntu:14.04 container (see .github/workflows/build.yml).
# CM 12.0 (2015) needs its original host toolchain: gcc 4.8 and OpenJDK 7.
set -exo pipefail

export DEBIAN_FRONTEND=noninteractive
export LC_ALL=C

# archive.ubuntu.com still carries the trusty pockets; old-releases.ubuntu.com
# no longer does, so do not switch this to old-releases. Signatures are skipped
# (trusted=yes) because the 14.04 image ships a very old apt keyring.
cat > /etc/apt/sources.list <<'SOURCES'
deb [trusted=yes] http://archive.ubuntu.com/ubuntu trusty main universe restricted multiverse
deb [trusted=yes] http://archive.ubuntu.com/ubuntu trusty-updates main universe restricted multiverse
deb [trusted=yes] http://archive.ubuntu.com/ubuntu trusty-security main universe restricted multiverse
SOURCES

dpkg --add-architecture i386
apt-get -o Acquire::Check-Valid-Until=false -o Acquire::Retries=3 update
apt-get install -y --no-install-recommends \
  bison build-essential curl flex g++-multilib gcc-multilib git-core gnupg \
  gperf lib32ncurses5-dev lib32readline-gplv2-dev lib32z1-dev libc6-dev-i386 \
  libesd0-dev libncurses5-dev libsdl1.2-dev libwxgtk2.8-dev libxml2-utils \
  lzop openjdk-7-jdk pngcrush python-markdown schedtool squashfs-tools \
  xsltproc zip zlib1g-dev:i386

export JAVA_HOME=/usr/lib/jvm/java-7-openjdk-amd64
export ANDROID_JAVA_HOME="$JAVA_HOME"
export PATH="$JAVA_HOME/bin:$PATH"

cd /cm12

# The device tree must sit exactly at device/lge/e510: product_config.mk looks
# for device/*/e510/cm.mk when CM_BUILD=e510, and Build/make picks up
# device/*/*/vendorsetup.sh from the top of the tree.
ls -la device/lge
test -f device/lge/e510/cm.mk
test -f vendor/lge/e510/e510-vendor.mk
test ! -d device/lge/e510/e510

# Record what is actually being built for the GPL buildinfo artifact.
{
  echo "android_branch=cm-12.0"
  echo "android_manifest_commit=$(git -C .repo/manifests rev-parse HEAD)"
  echo "kernel_repo=$(git -C kernel/lge/msm7x27-3.0.x config --get remote.origin.url)"
  echo "kernel_branch=cm-12.0"
  echo "kernel_commit=$(git -C kernel/lge/msm7x27-3.0.x rev-parse HEAD)"
  echo "kernel_defconfig=arch/arm/configs/cyanogenmod_e510_defconfig"
  echo "kernel_defconfig_sha256=$(sha256sum kernel/lge/msm7x27-3.0.x/arch/arm/configs/cyanogenmod_e510_defconfig | cut -d' ' -f1)"
  echo "kernel_patch=patches/0001-mtd-msm_nand-allow-unaligned-reads.patch"
  echo "kernel_patch_sha256=$(sha256sum /patches/0001-mtd-msm_nand-allow-unaligned-reads.patch | cut -d' ' -f1)"
  echo "kernel_local_changes=$(git -C kernel/lge/msm7x27-3.0.x status --porcelain | wc -l)"
  git -C kernel/lge/msm7x27-3.0.x diff > /cm12/kernel.patch
} > /cm12/BUILDINFO.txt

. build/envsetup.sh
lunch cm_e510-userdebug

# --- temporary build diagnostics (remove once the image builds) -------------
echo "=== makefiles referencing libpac / v8_tools_gyp ==="
grep -rn --include=Android.mk --include=*.mk -E "libpac|v8_tools_gyp" \
    build device vendor frameworks packages external/chromium-libpac 2>/dev/null | head -20 || true
echo "=== resolved PRODUCT_PACKAGES for cm_e510 ==="
make dump-products 2>/dev/null \
    | sed -n '/^==== cm_e510 ====/,/^--------/p' \
    | grep -E "PRODUCT_PACKAGES" | tr ' ' '\n' | grep -E "libpac|v8|webview|webcore" || true
echo "=== end diagnostics ==="
# ---------------------------------------------------------------------------

# Only the raw boot and system images are needed: the recovery partition keeps
# the already verified ClockworkMod image, and the OTA zip/squisher step is not
# used (the images are flashed with flash_image from CWM).
make -j4 bootimage systemimage userdataimage
