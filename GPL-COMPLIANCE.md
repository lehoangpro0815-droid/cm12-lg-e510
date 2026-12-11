# GPL compliance

This repository produces and distributes `boot.img` for the LG Optimus Hub
(E510 / `univa`).  `boot.img` contains a Linux kernel licensed under the GNU
General Public License, version 2 only (`GPL-2.0`).  This file identifies the
complete corresponding source code for every published image.

## Kernel source

| Item | Value |
|------|-------|
| Repository | https://github.com/androidarmv6/android_kernel_lge_msm7x27-3.0.x |
| Branch | `cm-12.0` |
| Local path in the build tree | `kernel/lge/msm7x27-3.0.x` |
| Defconfig | `arch/arm/configs/cyanogenmod_e510_defconfig` |
| Kernel version | Linux 3.0.x (LG/Qualcomm msm7x27 tree) |

The kernel is built from that branch with **five patches**, all committed in
this repository and applied with `git apply` by
`.github/workflows/build.yml`; no other changes are made and the defconfig is
used as-is.

* `patches/0001-mtd-msm_nand-allow-unaligned-reads.patch` teaches
  `msm_nand_read()` in `drivers/mtd/devices/msm_nand.c` to satisfy unaligned
  (mtdblock/ext4) reads by bouncing them through a page-aligned buffer;
  without it `mtdblock` returns `-EINVAL` and ext4 cannot be mounted.
* `patches/0002-mmc-univa-drop-missing-dummy52-field.patch` removes
  `.dummy52_required = 1` from
  `arch/arm/mach-msm/lge/board-univa-mmc.c`.  That field does not exist in
  this kernel's `struct mmc_platform_data` (the MSM SDCC driver sets
  `dummy_52_needed` itself for SDCC versions without AUTO_PROG_DONE), so the
  unmodified file does not compile.
* `patches/0003-input-univa-fix-timespec-initializers.patch` renames
  `.settle_time.tv.nsec` / `.poll_time.tv.nsec` to `.settle_time.tv_nsec` /
  `.poll_time.tv_nsec` in `arch/arm/mach-msm/lge/board-univa-input.c`; LG's
  board file was written against a kernel whose `struct timespec` had a nested
  `tv` field, which this tree does not have.
* `patches/0004-defconfig-disable-leds-cpld.patch` turns off
  `CONFIG_LEDS_CPLD` in `arch/arm/configs/cyanogenmod_e510_defconfig`.  That
  HTC CPLD LED driver defines a `static` `led_brightness_set()`, which clashes
  with the non-static one declared in `include/linux/leds.h`, and no msm7x27
  board uses it.
* `patches/0005-lge-ats-define-fw-rev.patch` defines `int fw_rev` in
  `arch/arm/mach-msm/lge/lge_ats_cmd.c`; the factory AT-command layer only
  declares it, so the kernel fails to link without it.

## Other build-time patches

The userspace tree is Apache-2.0 / BSD, not GPL, but its patches are published
for reproducibility as well:

* `patches/frameworks/0001-settings-add-call-recording-format.patch` adds
  `Settings.System.CALL_RECORDING_FORMAT` to
  `frameworks/base/core/java/android/provider/Settings.java`.  The
  `androidarmv6` frameworks/base fork predates that CM setting, while the
  CyanogenMod Telephony and Dialer apps reference it, so `TeleService` does
  not compile without it.
* `patches/vendor/0001-tiny-drop-unneeded-packages.patch` removes optional
  packages (`BasicDreams`, `Launcher3`, live wallpapers, `CMUpdater`,
  `HwaSettings`, `PermissionsManager`) and the filesystem/`openvpn` tools
  (`openvpn`, `mke2fs`, `tune2fs`, exfat and ntfs tools) from
  `vendor/cm/config/tiny.mk`; together with using `tiny.mk` instead of
  `mini.mk`, this keeps the system image inside the E510's 230 MiB partition.
  `e2fsck`, `bash`, `lsof`, `Trebuchet` and `CMFileManager` are kept.
* `patches/vendor/0002-telephony-drop-whisperpush-soundrecorder.patch` removes
  `WhisperPush` (the discontinued CM encrypted-SMS service) and
  `SoundRecorder` from `vendor/cm/config/telephony.mk`.
* `patches/build/0001-core-drop-unneeded-packages.patch` removes `BasicDreams`,
  `Browser`, `Calculator`, `Calendar`, `Email`, `Exchange2`, `PicoTts` and
  `PrintSpooler` from `build/target/product/core.mk`, `Gallery2` from
  `build/target/product/generic_no_telephony.mk`, and the Pico TTS language
  packs (which land in `/system/tts`, ~6 MiB) from
  `build/target/product/full_base.mk`.  `device/lge/msm7x27-common` inherits
  `full_base_telephony.mk`, so those AOSP packages are always built; after
  dexpreopt `Email` and `Exchange2` alone take ~20 MiB, which is what makes
  the image overflow the E510's 230 MiB system partition.  `Browser` (and
  `HTMLViewer`) cannot work on this build anyway because there is no WebView
  package.
* `patches/build/0002-dex2oat-use-interpret-only-filter.patch` adds
  `--compiler-filter=interpret-only` to the `dex2oat` invocations in
  `build/core/dex_preopt_libart.mk` (app odex) and
  `build/core/dex_preopt_libart_boot.mk` (boot.oat/boot.art).  With the
  default `speed` filter the prebuilt ART image and odex files alone occupy
  ~180 MiB, far more than the whole system partition; `interpret-only` keeps
  the dex code and runs it in the interpreter, so the prebuilt files are small
  enough to fit and the system still boots.  This is a size/performance
  trade-off, not a functional change.

`BUILDINFO.txt` records the frameworks/base, vendor/cm and build repositories,
commits, patch lists and hashes, and `frameworks-base.patch`,
`vendor-cm.patch` and `build.patch` are uploaded next to `kernel.patch`.

### Exact commit

The exact commit used for an image is not hard-coded here (it changes whenever
the upstream branch moves).  Every CI run publishes a `BUILDINFO.txt` next to
the images containing:

```
kernel_repo=...
kernel_branch=cm-12.0
kernel_commit=<full 40-character SHA-1>
kernel_defconfig=arch/arm/configs/cyanogenmod_e510_defconfig
kernel_defconfig_sha256=<sha256 of the defconfig>
kernel_patches=patches/0001-mtd-msm_nand-allow-unaligned-reads.patch patches/0002-mmc-univa-drop-missing-dummy52-field.patch patches/0003-input-univa-fix-timespec-initializers.patch patches/0004-defconfig-disable-leds-cpld.patch patches/0005-lge-ats-define-fw-rev.patch
kernel_patch_0001_sha256=<sha256 of patch 0001>
kernel_patch_0002_sha256=<sha256 of patch 0002>
kernel_patch_0003_sha256=<sha256 of patch 0003>
kernel_patch_0004_sha256=<sha256 of patch 0004>
kernel_patch_0005_sha256=<sha256 of patch 0005>
kernel_local_changes=5
frameworks_repo=https://github.com/androidarmv6/android_frameworks_base
frameworks_branch=cm-12.0
frameworks_commit=<full 40-character SHA-1>
frameworks_patches=patches/frameworks/0001-settings-add-call-recording-format.patch
frameworks_patch_0001_sha256=<sha256 of the frameworks patch>
frameworks_local_changes=1
vendor_cm_repo=https://github.com/androidarmv6/android_vendor_cm
vendor_cm_branch=cm-12.0
vendor_cm_commit=<full 40-character SHA-1>
vendor_cm_patches=patches/vendor/0001-tiny-drop-unneeded-packages.patch
vendor_cm_patch_0001_sha256=<sha256 of the vendor patch>
vendor_cm_local_changes=1
build_repo=https://github.com/androidarmv6/android_build
build_branch=cm-12.0
build_commit=<full 40-character SHA-1>
build_patches=patches/build/0001-core-drop-unneeded-packages.patch patches/build/0002-dex2oat-use-interpret-only-filter.patch
build_patch_0001_sha256=<sha256 of the build package-trim patch>
build_patch_0002_sha256=<sha256 of the dex2oat filter patch>
build_local_changes=1
```

`kernel_local_changes=5` is expected: the only differences from the upstream
commit are the five patches above.  The artifact `kernel.patch` contains the exact
`git diff` of the kernel tree for that build, so the released binary can be
reproduced from the upstream commit plus that diff.

To reproduce:

```sh
git clone https://github.com/androidarmv6/android_kernel_lge_msm7x27-3.0.x
cd android_kernel_lge_msm7x27-3.0.x
git checkout <kernel_commit from BUILDINFO.txt>
git apply <kernel.patch from BUILDINFO.txt artifact>
make O=out ARCH=arm cyanogenmod_e510_defconfig
make O=out ARCH=arm CROSS_COMPILE=arm-eabi- -j4 zImage modules
```

## Android userspace source

`system.img` is built from the `androidarmv6` CM 12.0 manifest:

* Manifest: https://github.com/androidarmv6/android (`cm-12.0`)
* Local manifest used by CI: `manifests/local.xml` in this repository
* Device tree: `device/lge/e510` in this repository
* Shared trees from `androidarmv6`:
  `device/lge/msm7x27-common`, `device/qcom/msm7x27`,
  `vendor/lge`, `vendor/qcom/msm7x27`

The AOSP/CM userspace is Apache-2.0 and other free licences; the GPL-covered
parts relevant to the boot image are the kernel and the `wireless.ko` module
built from the same kernel tree.

## Build scripts

* `.github/workflows/build.yml` – CI entry point
* `scripts/build-in-container.sh` – the exact commands used inside `ubuntu:14.04`
* `scripts/verify-images.py` – image size / header checks

If `make_ext4fs` reports that the system image does not fit, the build script
drops the following files from the already built tree, in this order, until the
image fits, and re-packages it with `make systemimage-nodeps`:

1. `/system/tts` (Pico TTS language packs; already dropped by
   `patches/build/0001-...` on current builds)
2. `/system/lib/libpdfium.so` (PDF rendering only; no PDF viewer is shipped)
3. `/system/fonts/DroidSansFallback.ttf` (CJK fallback glyphs)

Nothing else is removed, the device still boots, and `SYSTEMIMAGE_TRIM.txt` in
the artifact plus the `systemimage_trimmed_files=` line in `BUILDINFO.txt`
record exactly which of these files is missing from a published image.

The CI build records the commit of the device tree repository as
`device_tree_commit` in `BUILDINFO.txt`, so the build scripts and device
configuration used for an image can be retrieved with
`git checkout <device_tree_commit>`.

## Proprietary files (not GPL)

`vendor/lge/e510/proprietary` contains binary blobs extracted from the stock
LG E510 Android 2.3.6 firmware (RIL, camera, sensors, Wi-Fi/BT firmware,
DSP/OMX).  These are **not** GPL software; they are redistributed for
interoperability with the hardware, as is customary for community device
trees.  They are not linked into the kernel.

## Contact

Source for every published image is available at the URLs above and is
reproducible with the scripts in this repository.  If a specific image must be
matched, use the `kernel_commit` and `device_tree_commit` values from its
`BUILDINFO.txt`.
