# LG Optimus Hub (E510 / univa) product configuration.

$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)

# GPS configuration is provided by device/lge/msm7x27-common/device.mk
# (configs/gps.conf); do not inherit device/common/gps/gps_us_supl.mk here,
# its PRODUCT_COPY_FILES := would clobber the list.

# Proprietary files (RIL, camera, sensors, Wi-Fi/BT firmware...).
$(call inherit-product, vendor/lge/e510/e510-vendor.mk)
$(call inherit-product, vendor/lge/msm7x27-common/msm7x27-common-vendor-blobs.mk)

# Key layouts.  The shared device/lge/msm7x27-common/device.mk already copies
# AudioFilter.csv, audio_policy.conf, media_profiles.xml, nvram.txt and
# wpa_supplicant.conf, so they are not duplicated here.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/univa_keypad.kl:system/usr/keylayout/univa_keypad.kl \
    $(LOCAL_PATH)/configs/qt602240_ts_input.kl:system/usr/keylayout/qt602240_ts_input.kl

# Init / fstab for univa (ro.hardware=univa)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init.univa.rc:root/init.univa.rc \
    $(LOCAL_PATH)/ueventd.univa.rc:root/ueventd.univa.rc \
    $(LOCAL_PATH)/fstab.univa:root/fstab.univa

# Hardware feature permissions are inherited from
# device/lge/msm7x27-common/device.mk and device/qcom/msm7x27/msm7x27.mk
# (camera autofocus, compass, accelerometer, proximity, Wi-Fi, GPS, telephony,
# multitouch, USB accessory); they must not be copied twice.

# Device properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=160 \
    ro.opengles.version=131072 \
    ro.product.qcomdevice=msm7627_surf \
    rild.libpath=/system/lib/libril-qc-1.so \
    rild.libargs=-d /dev/smd0 \
    ro.telephony.call_ring.multiple=false \
    ro.telephony.call_ring.delay=3000 \
    ro.telephony.default_network=0 \
    ro.telephony.ril.v3=signalstrength,skipbrokendatacall,facilitylock,datacall,icccardstatus,1 \
    mobiledata.interfaces=rmnet0,rmnet1,rmnet2 \
    ro.bt.bdaddr_path=/data/misc/bd_addr \
    wifi.ap.interface=wl0.1

# Inherit the common msm7x27 product configuration (HALs, HAL properties...).
$(call inherit-product, device/lge/msm7x27-common/device.mk)

# Device-specific packages built from source.
PRODUCT_PACKAGES += \
    hwaddrs \
    libOmxCore

# The androidarmv6 cm-12.0 manifest leaves external/webkit disabled, so the
# classic WebView package "libwebcore" requested by
# device/qcom/msm7x27/msm7x27.mk cannot be built.  Drop it for the bring-up;
# WebView support is a later item.
PRODUCT_PACKAGES := $(filter-out libwebcore,$(PRODUCT_PACKAGES))

PRODUCT_AAPT_PREF_CONFIG := mdpi
$(call inherit-product, device/mdpi-common/mdpi.mk)

PRODUCT_BUILD_PROP_OVERRIDES += BUILD_UTC_DATE=0
