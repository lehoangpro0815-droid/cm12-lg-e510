# CyanogenMod 12 (Android 5.0.2) for the LG Optimus Hub (E510 / univa)

# Inherit the device configuration.
$(call inherit-product, device/lge/e510/e510.mk)

TARGET_SCREEN_HEIGHT := 480
TARGET_SCREEN_WIDTH := 320
TARGET_BOOTANIMATION_HALF_RES := true

# Small CM product: the E510 only has a 230 MiB system partition.
$(call inherit-product, vendor/cm/config/mini.mk)

# No usable in-tree WebView provider on this tree: cm-12.0 has no
# external/webkit (classic libwebcore) and its chromium_org cannot be built
# because the v8/icu gyp sub-projects are gone upstream.  build/target/product
# /core.mk still requests libpac and the PacProcessor service (whose JNI
# library links libv8 through libpac), so drop the whole stack instead of
# failing the build.  Apps that need WebView or a PAC proxy will not work yet.
PRODUCT_PACKAGES := $(filter-out \
    PacProcessor libjni_pacprocessor \
    libpac libwebcore libv8 libwebviewchromium \
    libwebviewchromium_plat_support,$(PRODUCT_PACKAGES))

ifneq ($(E510_DEBUG_PKGS),)
$(info E510_DEBUG libpac=[$(filter libpac,$(PRODUCT_PACKAGES))] \
    libjni_pacprocessor=[$(filter libjni_pacprocessor,$(PRODUCT_PACKAGES))] \
    PacProcessor=[$(filter PacProcessor,$(PRODUCT_PACKAGES))] \
    count=$(words $(PRODUCT_PACKAGES)))
endif

# Overrides
PRODUCT_NAME := cm_e510
PRODUCT_BRAND := lge
PRODUCT_DEVICE := e510
PRODUCT_MODEL := LG-E510
PRODUCT_MANUFACTURER := LGE
PRODUCT_CHARACTERISTICS := phone

PRODUCT_RELEASE_NAME := OptimusHub
PRODUCT_VERSION_DEVICE_SPECIFIC :=

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_NAME=lge_e510 \
    BUILD_FINGERPRINT="lge/univa_esa-xx/univa:2.3.6/GINGERBREAD/V10a:user/release-keys" \
    PRIVATE_BUILD_DESC="univa_esa-xx-user 2.3.6 GINGERBREAD V10a release-keys"
