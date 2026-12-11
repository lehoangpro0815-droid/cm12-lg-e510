#
# Board configuration for the LG Optimus Hub (E510 / univa).
#
# The hardware is almost identical to the LG Optimus One (P500 / thunderg):
# MSM7627 (ARMv6, no NEON), Adreno 200, 512 MB RAM.  The E510 differs in the
# NAND layout (a larger system partition), the BCM4330 Wi-Fi/BT combo, the
# qt602240 touchscreen and the camera sensor, so it reuses the androidarmv6
# msm7x27 common trees and only overrides what is different.
#

-include vendor/lge/e510/BoardConfigVendor.mk
-include device/lge/msm7x27-common/BoardConfigCommon.mk

TARGET_BOOTLOADER_BOARD_NAME := univa
TARGET_OTA_ASSERT_DEVICE := univa,e510

# The stock bootloader/init use androidboot.hardware=univa, and the RAMDISK
# init files are init.univa.rc / ueventd.univa.rc / fstab.univa.
BOARD_KERNEL_CMDLINE := mem=471M console=ttyMSM2,115200n8 androidboot.hardware=univa no_console_suspend

# Kernel built from source (kernel/lge/msm7x27-3.0.x, GPLv2).  See
# GPL-COMPLIANCE.md for the exact upstream repository, branch and commit.
TARGET_KERNEL_CONFIG := cyanogenmod_e510_defconfig

# Real NAND partitions (/proc/mtd):
#   mtd0 boot     0x00440000
#   mtd1 system   0x0e600000   (230 MiB)
#   mtd2 recovery 0x00500000
#   mtd8 cache    0x04000000
#   mtd9 userdata 0x09f80000

# This device keeps CWM 5.0.2.8 on the recovery partition and only CM12's
# boot/system/userdata images are installed, so do not build a CM recovery.
# Besides being unused, building it drags in ota_keys (dumpkey.jar) and the
# recovery-from-boot patch that the system image size check depends on.
TARGET_NO_RECOVERY := true

# make_ext4fs (system/extras/ext4_utils) parses -l with strtoull(..., 10), so
# these must be decimal.  Hex values are shown in the comment for reference.
BOARD_BOOTIMAGE_PARTITION_SIZE     := 4456448      # 0x00440000
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 5242880      # 0x00500000
BOARD_SYSTEMIMAGE_PARTITION_SIZE   := 241172480    # 0x0e600000 (230 MiB)
BOARD_USERDATAIMAGE_PARTITION_SIZE := 167247872    # 0x09f80000 (159.5 MiB)
BOARD_CACHEIMAGE_PARTITION_SIZE    := 67108864     # 0x04000000
BOARD_FLASH_BLOCK_SIZE             := 0

TARGET_USERIMAGES_USE_EXT4 := true

# Publish raw ext4 images: they are installed with CWM's flash_image, which
# writes the file byte for byte to the MTD partition.  The default sparse
# ("-s") image cannot be flashed that way.
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := true

# We install the system image ourselves (raw ext4 on mtdblock1), so the CM
# "squisher" PNG optimiser is not needed and only makes the build fragile.
TARGET_SYSTEMIMAGE_USE_SQUISHER := false

# Font footprint.  msm7x27-common already sets SMALLER_FONT_FOOTPRINT (drops
# the 2.5 MiB Motoya Myanmar font and uses the subset DroidSansFallback);
# MINIMAL_FONT_FOOTPRINT turns the extra Roboto weights into symlinks of
# Roboto-Regular/Bold/Italic/BoldItalic, which frees another ~3 MiB on the
# 230 MiB system partition.  Both flags are handled by
# frameworks/base/data/fonts/Android.mk.
MINIMAL_FONT_FOOTPRINT := true

# Camera: 5 MP sensor on the E510.
TARGET_CAMERA_SENSOR_MP_SIZE := 5
BOARD_CAMERA_USE_GETBUFFERINFO := true
BOARD_USE_NASTY_PTHREAD_CREATE_HACK := true

# Wi-Fi: BCM4330 (the kernel driver is drivers/net/wireless/bcm4330 and is
# built as wireless.ko, exactly like the stock E510 module).
BOARD_WLAN_DEVICE := bcm4330
WIFI_DRIVER_MODULE_PATH := "/system/lib/modules/wireless.ko"
WIFI_DRIVER_MODULE_NAME := "wireless"
WIFI_DRIVER_MODULE_ARG  := "firmware_path=/etc/wl/rtecdc.bin nvram_path=/etc/wl/nvram.txt config_path=/data/misc/wifi/config"
WIFI_DRIVER_FW_PATH_STA  := "/system/etc/wl/rtecdc.bin"
WIFI_DRIVER_FW_PATH_AP   := "/system/etc/wl/rtecdc-apsta.bin"
WIFI_DRIVER_FW_PATH_P2P  := "/system/etc/wl/rtecdc.bin"
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := WEXT
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_wext
BOARD_WEXT_NO_COMBO_SCAN := true
BOARD_HAVE_BLUETOOTH_BCM := true

# QRCT / GPS AMSS version used by the E510 firmware.
BOARD_VENDOR_QCOM_GPS_LOC_API_HARDWARE := default
BOARD_VENDOR_QCOM_GPS_LOC_API_AMSS_VERSION := 50000

# Bluetooth firmware patch file name (BCM4330).
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := device/lge/e510/bluetooth
