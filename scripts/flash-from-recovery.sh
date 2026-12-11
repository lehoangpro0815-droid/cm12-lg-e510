#!/bin/bash
# Flash the CI-built images to an LG E510 (univa) from ClockworkMod recovery.
#
#   scripts/flash-from-recovery.sh out/target/product/e510 [staging-dir]
#
# The device must be booted into CWM (adb shows state "recovery").  Images are
# pushed to the staging dir on the phone (default /sdcard, needs ~450 MB free)
# and written with flash_image, which talks to the MTD layer directly.  The
# kernel image is written last, so a bad system/data image can never leave the
# phone without a bootable kernel.
set -euo pipefail

IMGDIR=${1:?usage: $0 <image-dir> [staging-dir]}
STAGE=${2:-/sdcard}

adb wait-for-device
state=$(adb get-state 2>/dev/null || true)
if [ "$state" != "recovery" ]; then
    echo "error: device is '$state', boot it into ClockworkMod recovery first" >&2
    exit 1
fi

mtd_size() {  # $1 = partition name, prints size in bytes
    local hex
    # CWM's busybox awk has no strtonum(), so fetch the hex string and let
    # bash's $((0x...)) do the conversion on the host.
    hex=$(adb shell cat /proc/mtd | tr -d '\r' |
          awk -v p="$1" '$4 == "\""p"\"" { print $2 }')
    [ -n "$hex" ] || return 0
    printf '%d\n' "$((16#$hex))"
}

# sanity: image must fit the partition it is written to
for pair in system:system userdata:userdata boot:boot; do
    img=$IMGDIR/${pair%%:*}.img
    part=${pair##*:}
    [ -f "$img" ] || { echo "error: missing $img" >&2; exit 1; }
    need=$(stat -c %s "$img")
    have=$(mtd_size "$part")
    if [ -n "$have" ] && [ "$need" -gt "$have" ]; then
        echo "error: ${img##*/} is $need bytes but /dev/mtd/$part is only $have" >&2
        exit 1
    fi
    printf '%-12s %10s bytes -> mtd/%s (%s bytes)\n' "${img##*/}" "$need" "$part" "${have:-?}"
done

for name in system userdata boot; do
    img=$IMGDIR/$name.img
    echo "==> pushing $name.img"
    adb push "$img" "$STAGE/$name.img"
    echo "==> erasing and flashing $name"
    adb shell "flash_image $name $STAGE/$name.img && sync"
    adb shell "rm -f $STAGE/$name.img"
done

echo "==> done; rebooting"
adb reboot
