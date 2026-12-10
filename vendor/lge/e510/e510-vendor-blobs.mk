# Proprietary files extracted from the LG E510 (Android 2.3.6).
#
# These blobs are not GPL software; they are redistributed for
# interoperability with the LG E510 hardware, as is customary for CyanogenMod
# device trees.  The Linux kernel and the GPL-covered components are built
# from source -- see GPL-COMPLIANCE.md in the repository root.

# -------------------------------------------------------------------
# PREBUILT LIBRARIES NEEDED TO BUILD THE OPEN-SOURCE CAMERA HAL
# -------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    vendor/lge/e510/proprietary/lib/libmmipl.so:obj/lib/libmmipl.so \
    vendor/lge/e510/proprietary/lib/libmmjpeg.so:obj/lib/libmmjpeg.so \
    vendor/lge/e510/proprietary/lib/libcamera.so:obj/lib/libcamera.so \
    vendor/lge/e510/proprietary/lib/liboemcamera.so:obj/lib/liboemcamera.so

# -------------------------------------------------------------------
# RUNTIME FILES
# -------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    vendor/lge/e510/proprietary/bin/ami304d:system/bin/ami304d \
    vendor/lge/e510/proprietary/bin/BCM4330B1_002.001.003.0337.0338.hcd:system/bin/BCM4330B1_002.001.003.0337.0338.hcd \
    vendor/lge/e510/proprietary/bin/BCM4330B1_002.001.003.0337.0338.hcd:system/etc/firmware/BCM4330B1_002.001.003.0337.0338.hcd \
    vendor/lge/e510/proprietary/bin/bcmtool:system/bin/bcmtool \
    vendor/lge/e510/proprietary/bin/btld:system/bin/btld \
    vendor/lge/e510/proprietary/bin/qmuxd:system/bin/qmuxd \
    vendor/lge/e510/proprietary/etc/firmware/wlan/cfg.dat:system/etc/firmware/wlan/cfg.dat \
    vendor/lge/e510/proprietary/etc/firmware/wlan/qcom_fw.bin:system/etc/firmware/wlan/qcom_fw.bin \
    vendor/lge/e510/proprietary/etc/flex/flex.xml:system/etc/flex/flex.xml \
    vendor/lge/e510/proprietary/etc/wl/rtecdc-apsta.bin:system/etc/wl/rtecdc-apsta.bin \
    vendor/lge/e510/proprietary/etc/wl/rtecdc.bin:system/etc/wl/rtecdc.bin \
    vendor/lge/e510/proprietary/etc/wl/rtecdc-mfgtest.bin:system/etc/wl/rtecdc-mfgtest.bin \
    vendor/lge/e510/proprietary/lib/hw/sensors.univa.so:system/lib/hw/sensors.univa.so \
    vendor/lge/e510/proprietary/lib/libaudioeq.so:system/lib/libaudioeq.so \
    vendor/lge/e510/proprietary/lib/libauth.so:system/lib/libauth.so \
    vendor/lge/e510/proprietary/lib/libbcmwl.so:system/lib/libbcmwl.so \
    vendor/lge/e510/proprietary/lib/libcamera.so:system/lib/libcamera.so \
    vendor/lge/e510/proprietary/lib/libcm.so:system/lib/libcm.so \
    vendor/lge/e510/proprietary/lib/libdiag.so:system/lib/libdiag.so \
    vendor/lge/e510/proprietary/lib/libdsm.so:system/lib/libdsm.so \
    vendor/lge/e510/proprietary/lib/libdsnet.so:system/lib/libdsnet.so \
    vendor/lge/e510/proprietary/lib/libdsprofile.so:system/lib/libdsprofile.so \
    vendor/lge/e510/proprietary/lib/libdssock.so:system/lib/libdssock.so \
    vendor/lge/e510/proprietary/lib/libdss.so:system/lib/libdss.so \
    vendor/lge/e510/proprietary/lib/libdsutils.so:system/lib/libdsutils.so \
    vendor/lge/e510/proprietary/lib/libgsdi_exp.so:system/lib/libgsdi_exp.so \
    vendor/lge/e510/proprietary/lib/libgstk_exp.so:system/lib/libgstk_exp.so \
    vendor/lge/e510/proprietary/lib/libidl.so:system/lib/libidl.so \
    vendor/lge/e510/proprietary/lib/liblgdrm.so:system/lib/liblgdrm.so \
    vendor/lge/e510/proprietary/lib/liblgeat.so:system/lib/liblgeat.so \
    vendor/lge/e510/proprietary/lib/liblgerft.so:system/lib/liblgerft.so \
    vendor/lge/e510/proprietary/lib/liblge_security.so:system/lib/liblge_security.so \
    vendor/lge/e510/proprietary/lib/libmmgsdilib.so:system/lib/libmmgsdilib.so \
    vendor/lge/e510/proprietary/lib/libmmipl.so:system/lib/libmmipl.so \
    vendor/lge/e510/proprietary/lib/libmmjpeg.so:system/lib/libmmjpeg.so \
    vendor/lge/e510/proprietary/lib/libnetmgr.so:system/lib/libnetmgr.so \
    vendor/lge/e510/proprietary/lib/libnv.so:system/lib/libnv.so \
    vendor/lge/e510/proprietary/lib/liboemcamera.so:system/lib/liboemcamera.so \
    vendor/lge/e510/proprietary/lib/liboem_rapi.so:system/lib/liboem_rapi.so \
    vendor/lge/e510/proprietary/lib/liboncrpc.so:system/lib/liboncrpc.so \
    vendor/lge/e510/proprietary/lib/libpbmlib.so:system/lib/libpbmlib.so \
    vendor/lge/e510/proprietary/lib/libqmiservices.so:system/lib/libqmiservices.so \
    vendor/lge/e510/proprietary/lib/libqmi.so:system/lib/libqmi.so \
    vendor/lge/e510/proprietary/lib/libqueue.so:system/lib/libqueue.so \
    vendor/lge/e510/proprietary/lib/libril-qc-1.so:system/lib/libril-qc-1.so \
    vendor/lge/e510/proprietary/lib/libril-qc-qmi-1.so:system/lib/libril-qc-qmi-1.so \
    vendor/lge/e510/proprietary/lib/libril-qcril-hook-oem.so:system/lib/libril-qcril-hook-oem.so \
    vendor/lge/e510/proprietary/lib/libril.so:system/lib/libril.so \
    vendor/lge/e510/proprietary/lib/libwms.so:system/lib/libwms.so \
    vendor/lge/e510/proprietary/lib/libwmsts.so:system/lib/libwmsts.so
