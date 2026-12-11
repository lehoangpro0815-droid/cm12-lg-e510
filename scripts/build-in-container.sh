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
  unzip xsltproc zip zlib1g-dev:i386

# build/core/definitions.mk merges static Java libraries into signapk.jar and
# dumpkey.jar with unzip.  Without it the merge is silently skipped and the
# jars fail at runtime with NoClassDefFoundError: BouncyCastleProvider.
unzip -v >/dev/null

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
  echo "kernel_patches=patches/0001-mtd-msm_nand-allow-unaligned-reads.patch patches/0002-mmc-univa-drop-missing-dummy52-field.patch patches/0003-input-univa-fix-timespec-initializers.patch patches/0004-defconfig-disable-leds-cpld.patch patches/0005-lge-ats-define-fw-rev.patch"
  for p in /patches/*.patch; do
    echo "kernel_patch_$(basename "$p" .patch | cut -d- -f1)_sha256=$(sha256sum "$p" | cut -d' ' -f1)"
  done
  echo "kernel_local_changes=$(git -C kernel/lge/msm7x27-3.0.x status --porcelain | wc -l)"
  git -C kernel/lge/msm7x27-3.0.x diff > /cm12/kernel.patch
  echo "frameworks_repo=$(git -C frameworks/base config --get remote.origin.url)"
  echo "frameworks_branch=cm-12.0"
  echo "frameworks_commit=$(git -C frameworks/base rev-parse HEAD)"
  echo "frameworks_patches=patches/frameworks/0001-settings-add-call-recording-format.patch"
  for p in /patches/frameworks/*.patch; do
    echo "frameworks_patch_$(basename "$p" .patch | cut -d- -f1)_sha256=$(sha256sum "$p" | cut -d' ' -f1)"
  done
  echo "frameworks_local_changes=$(git -C frameworks/base status --porcelain | wc -l)"
  git -C frameworks/base diff > /cm12/frameworks-base.patch
  echo "vendor_cm_repo=$(git -C vendor/cm config --get remote.origin.url)"
  echo "vendor_cm_branch=cm-12.0"
  echo "vendor_cm_commit=$(git -C vendor/cm rev-parse HEAD)"
  echo "vendor_cm_patches=patches/vendor/0001-tiny-drop-unneeded-packages.patch"
  for p in /patches/vendor/*.patch; do
    echo "vendor_cm_patch_$(basename "$p" .patch | cut -d- -f1)_sha256=$(sha256sum "$p" | cut -d' ' -f1)"
  done
  echo "vendor_cm_local_changes=$(git -C vendor/cm status --porcelain | wc -l)"
  git -C vendor/cm diff > /cm12/vendor-cm.patch
  echo "build_repo=$(git -C build config --get remote.origin.url)"
  echo "build_branch=cm-12.0"
  echo "build_commit=$(git -C build rev-parse HEAD)"
  echo "build_patches=patches/build/0001-core-drop-unneeded-packages.patch patches/build/0002-dex2oat-use-interpret-only-filter.patch"
  for p in /patches/build/*.patch; do
    echo "build_patch_$(basename "$p" .patch | cut -d- -f1)_sha256=$(sha256sum "$p" | cut -d' ' -f1)"
  done
  echo "build_local_changes=$(git -C build status --porcelain | wc -l)"
  git -C build diff > /cm12/build.patch
} > /cm12/BUILDINFO.txt

. build/envsetup.sh
lunch cm_e510-userdebug

# Only the raw boot and system images are needed: the recovery partition keeps
# the already verified ClockworkMod image, and the OTA zip/squisher step is not
# used (the images are flashed with flash_image from CWM).
#
# The 230 MiB system partition is very tight.  If make_ext4fs reports
# "failed to allocate ... out of space?", drop the largest purely optional data
# files one at a time and re-package the tree that is already built instead of
# throwing away the whole (2 hour) build.  Only files with no impact on booting
# are listed, and whatever gets dropped is recorded in SYSTEMIMAGE_TRIM.txt and
# in BUILDINFO.txt.
PRODUCT_OUT=$(get_build_var PRODUCT_OUT)
system_trim_optional=(
  system/tts
  system/lib/libpdfium.so
  system/fonts/DroidSansFallback.ttf
)
: > /cm12/SYSTEMIMAGE_TRIM.txt
set +e
make -j4 bootimage systemimage userdataimage 2>&1 | tee /tmp/build.log
build_rc=${PIPESTATUS[0]}
if [ "$build_rc" -ne 0 ] && grep -q "out of space" /tmp/build.log; then
  echo "system image overflowed; trimming optional files and re-packaging"
  i=0
  while :; do
    if make -j4 systemimage-nodeps; then break; fi
    if [ "$i" -ge "${#system_trim_optional[@]}" ]; then
      echo "system image still does not fit"
      exit 1
    fi
    item=${system_trim_optional[$i]}
    echo "dropping /$item"
    echo "/$item" >> /cm12/SYSTEMIMAGE_TRIM.txt
    rm -rf "$PRODUCT_OUT/$item"
    i=$((i + 1))
  done
  make -j4 bootimage userdataimage
elif [ "$build_rc" -ne 0 ]; then
  exit "$build_rc"
fi
set -e
test -f "$PRODUCT_OUT/system.img"
echo "systemimage_trimmed_files=$(paste -sd, /cm12/SYSTEMIMAGE_TRIM.txt)" >> /cm12/BUILDINFO.txt
