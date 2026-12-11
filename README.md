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
| `userdata.img` | `mtd9` data | 0x09f80000 (160 MiB) |
| `BUILDINFO.txt` | – | kernel/device commits, hashes |
| `images.sha256` | – | checksums |

Recovery is **not** rebuilt: the phone keeps its already verified
ClockworkMod 5.0.2.8 image in `mtd2`.  The product therefore sets
`TARGET_NO_RECOVERY`.

## Device differences vs P500

* NAND layout: system is an ext4 filesystem on `mtdblock1` (230 MiB) and data
  is ext4 on `mtdblock9` (~160 MiB); `/cache` stays yaffs2 on `mtdblock8`.
* BCM4330 Wi-Fi/BT combo (P500 has BCM4325), `wireless.ko` built from the
  3.0.x kernel.
* qt602240/mXT140 touchscreen, LG 5 MP camera, different keypad.
* Kernel cmdline uses `androidboot.hardware=univa`, matching the stock
  bootloader and the `init.univa.rc` / `ueventd.univa.rc` / `fstab.univa`
  ramdisk files.

## Known limitations

* No WebView: the tree has no classic WebView (`external/webkit`) and its
  `chromium_org` cannot be built (the v8/icu gyp sub-projects are gone
  upstream).  `build/target/product/core.mk` therefore requests `libpac` and
  `PacProcessor`, whose JNI library links libv8.  Products cannot drop
  inherited packages (`inherit-product` only appends `@inherit:` markers that
  are expanded after the product makefile ran), so CI removes the
  `PacProcessor` makefiles and the unused `chromium-libpac` makefile instead.
  Apps that need WebView, and PAC proxy support, will not work yet.
* Recovery is not part of this build; the CWM image in `mtd2` stays.
* The 230 MiB system partition is tight after dexpreopt.  The product uses
  `vendor/cm/config/tiny.mk`, `MINIMAL_FONT_FOOTPRINT` (Roboto weights become
  symlinks), and the published `patches/` drop optional packages: `Email`,
  `Exchange2`, `Calendar`, `Gallery2`, `Calculator`, `BasicDreams`, `PicoTts`,
  `PrintSpooler`, `WhisperPush`, `SoundRecorder`, `Browser`, the Pico TTS
  language packs and the `openvpn`/`mke2fs`/`tune2fs`/exfat/ntfs tools.
  `Settings`, `SystemUI`, `Mms`, `Dialer`, `Contacts`, `Camera2`, `LatinIME`,
  `Trebuchet`, `CMFileManager` and `e2fsck` stay.
* ART is prebuilt with `--compiler-filter=interpret-only`
  (`patches/build/0002-...`).  A `speed`-compiled ART image is ~180 MiB on its
  own; with interpret-only the dex code is shipped unoptimised and run by the
  interpreter, which fits the partition but makes app startup slow.
* If the image still overflows, CI drops `/system/tts`, `libpdfium.so` or
  `DroidSansFallback.ttf` (in that order) and re-packages; `SYSTEMIMAGE_TRIM.txt`
  in the artifact lists what was dropped.

## Building

The CM 12.0 tree needs its original host toolchain (gcc 4.8, OpenJDK 7), which
is why the build runs inside `ubuntu:14.04`:

```sh
repo init -u https://github.com/androidarmv6/android.git -b cm-12.0
mkdir -p .repo/local_manifests
cp manifests/local.xml .repo/local_manifests/
repo sync -c -j8
rm -rf device/lge/e510 vendor/lge/e510   # keep the copy from nesting
cp -a device/lge/e510 device/lge/e510
cp -a vendor/lge/e510 vendor/lge/e510
rm -f external/chromium_org/GypAndroid.linux-arm.mk   # header-only WebView tree
. build/envsetup.sh
lunch cm_e510-userdebug
make -j4 bootimage systemimage userdataimage
```

Or trigger the GitHub Actions workflow, which does the same thing and uploads
the images plus `BUILDINFO.txt`.

## Flashing (from ClockworkMod, over adb)

`scripts/flash-from-recovery.sh <image-dir>` pushes the images to `/sdcard`,
checks them against the real partition sizes from `/proc/mtd`, writes them
with `flash_image` and reboots.  By hand:

```sh
adb shell flash_image boot     /sdcard/boot.img
adb shell flash_image system   /sdcard/system.img
adb shell flash_image userdata /sdcard/userdata.img
adb shell reboot
```

`userdata.img` is a blank ext4 filesystem: the stock Gingerbread data
partition is yaffs2, while Android 5 requires ext4.  Flashing the image once
is enough.  Note that CWM itself only knows yaffs2 (its kernel predates the
NAND read fix), so to wipe /data later, flash `userdata.img` again rather
than using CWM's *wipe data*.

Android 5 on this NAND needs ext4 on `mtdblock`, and the vendor NAND driver
only did page-aligned ECC reads, so the kernel carries a small patch for that
(`patches/0001-mtd-msm_nand-allow-unaligned-reads.patch`) plus four fixes that
make the univa board files compile; all are listed in
[GPL-COMPLIANCE.md](GPL-COMPLIANCE.md).

## Licensing

* Kernel and GPL components: see [GPL-COMPLIANCE.md](GPL-COMPLIANCE.md).
* Device tree and build scripts: Apache-2.0 (same as the androidarmv6 trees).
* Proprietary hardware blobs in `vendor/lge/e510/proprietary` are not GPL and
  are redistributed for interoperability only.
