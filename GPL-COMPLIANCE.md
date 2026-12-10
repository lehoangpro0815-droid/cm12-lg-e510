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

The kernel is built from that branch with **two patches**, both committed in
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
kernel_patches=patches/0001-mtd-msm_nand-allow-unaligned-reads.patch patches/0002-mmc-univa-drop-missing-dummy52-field.patch
kernel_patch_0001_sha256=<sha256 of patch 0001>
kernel_patch_0002_sha256=<sha256 of patch 0002>
kernel_local_changes=2
```

`kernel_local_changes=2` is expected: the only differences from the upstream
commit are the two patches above.  The artifact `kernel.patch` contains the exact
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
