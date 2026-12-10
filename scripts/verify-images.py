#!/usr/bin/env python3
"""Sanity-check the E510 boot.img and system.img before they are published.

Checks the Android boot image header, the ext4 superblock magic, and that the
images fit the real NAND partitions (boot 0x00440000, system 0x0e600000).
"""
import os
import struct
import sys

BOOT_MAGIC = b"ANDROID!"
EXT4_MAGIC = b"\x53\xef"  # at offset 0x438 in the superblock


def fail(msg):
    print("FAIL: " + msg)
    sys.exit(1)


def check_boot(path, limit):
    size = os.path.getsize(path)
    with open(path, "rb") as f:
        data = f.read(4096)
    if data[:8] != BOOT_MAGIC:
        fail("%s: missing ANDROID! magic" % path)
    kernel_size, ramdisk_size = struct.unpack("<II", data[8:16])
    page_size = struct.unpack("<I", data[36:40])[0]
    if page_size not in (2048, 4096, 8192, 16384):
        fail("%s: bad page size %d" % (path, page_size))
    if size > limit:
        fail("%s: %d bytes does not fit the %d byte boot partition" % (path, size, limit))
    print("boot.img  size=%d (limit %d) kernel=%d ramdisk=%d page=%d" %
          (size, limit, kernel_size, ramdisk_size, page_size))


def check_system(path, limit, label="system.img"):
    size = os.path.getsize(path)
    with open(path, "rb") as f:
        f.seek(0x438)
        magic = f.read(2)
    if magic != EXT4_MAGIC:
        fail("%s: missing ext4 superblock magic" % path)
    if size > limit:
        fail("%s: %d bytes does not fit the %d byte system partition" % (path, size, limit))
    print("%s size=%d (limit %d) ext4=ok" % (label, size, limit))


def main():
    out = sys.argv[1]
    check_boot(os.path.join(out, "boot.img"), 0x00440000)
    check_system(os.path.join(out, "system.img"), 0x0e600000)
    check_system(os.path.join(out, "userdata.img"), 0x09f80000, "userdata.img")


if __name__ == "__main__":
    main()
