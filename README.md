# CyanogenMod 12 (Android 5.0.2) for the LG E510 "Optimus Hub"

Community bring-up of CM 12.0 for the LG Optimus Hub (`univa`, MSM7627,
ARMv6).  The device shares most of its hardware with the LG Optimus One
(P500), so it reuses the `androidarmv6` msm7x27 trees.

## What is built

CI builds and publishes only the raw images that are flashed onto the phone:

| Artifact | Partition | Size |
|----------|-----------|------|
| `boot.img` | `mtd0` boot | 0x00440000 (4.25 MiB) |
| `system.img` | `mtd1` system | 0x0e600000 (230 MiB) |
| `BUILDINFO.txt` | – | kernel/device commits, hashes |
| `images.sha256` | – | checksums |

Recovery is **not** rebuilt: the phone keeps its already verified
ClockworkMod 5.0.2.8 image in `mtd2`.  That is why the product sets
`TARGET_NO_SEPARATE_RECOVERY`.

## Device differences vs P500

* NAND layout: system is an ext4 filesystem on `mtdblock1` (230 MiB) and data
  is ext4 on `mtdblock9` (~160 MiB); `/cache` stays yaffs2 on `mtdblock8`.
* BCM4330 Wi-Fi/BT combo (P500 has BCM4325), `wireless.ko` built from the
  3.0.x kernel.
* qt602240/mXT140 touchscreen, LG 5 MP camera, different keypad.
* Kernel cmdline uses `androidboot.hardware=univa`, matching the stock
  bootloader and the `init.univa.rc` / `ueventd.univa.rc` / `fstab.univa`
  ramdisk files.

## Building

The CM 12.0 tree needs its original host toolchain (gcc 4.8, OpenJDK 7), which
is why the build runs inside `ubuntu:14.04`:

```sh
repo init -u https://github.com/androidarmv6/android.git -b cm-12.0
mkdir -p .repo/local_manifests
cp manifests/local.xml .repo/local_manifests/
repo sync -c -j8
rsync -a --exclude .git device/lge/e510 device/lge/
rsync -a --exclude .git vendor/lge/e510 vendor/lge/
. build/envsetup.sh
lunch cm_e510-userdebug
make -j4 bootimage systemimage
```

Or trigger the GitHub Actions workflow, which does the same thing and uploads
the images plus `BUILDINFO.txt`.

## Flashing (from ClockworkMod, over adb)

```sh
adb shell flash_image boot  /data/local/tmp/boot.img
adb shell flash_image system /data/local/tmp/system.img
adb shell reboot
```

The ext4 data partition must be formatted once (CWM: *mounts and storage →
format /data*), because the stock Gingerbread data partition is yaffs2.

## Licensing

* Kernel and GPL components: see [GPL-COMPLIANCE.md](GPL-COMPLIANCE.md).
* Device tree and build scripts: Apache-2.0 (same as the androidarmv6 trees).
* Proprietary hardware blobs in `vendor/lge/e510/proprietary` are not GPL and
  are redistributed for interoperability only.
