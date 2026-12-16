# SPDX-License-Identifier: GPL-2.0
# Retroid Pocket 4 Pro (MT6893): the device tree for the dtb section of the
# boot_a image (Android boot image v2), built from our own source.
#
# MediaTek LK needs a device tree in the boot image: it applies the dtbo
# partition to it and writes /chosen, /memory and the mblock nodes into it.
# Our kernel ignores that tree (it swaps in its embedded board tree at
# setup_arch() and keeps only the cell sizes, /memory, initrd and
# /chosen/atag,devinfo from it), so the tree only has to satisfy LK:
# sources/rp4pro-lk-standin.dts has the list.  It holds no vendor data and
# replaces the stock dtb section that images up to 65 took from the
# handheld's own boot_a (MT6893_STOCK_DTB, no longer used).
#
# Output: /usr/share/bootloader/rp4pro-lk-standin.dtt (dtc -@, wrapped in an
# Android DT-table container by sources/mkdtt.sh).  bootloader/release and
# bootloader/mkimage build boot_a with it (target/BOOT_A, -boot_a.img,
# rp4pro/boot-rocknix.img on the FAT), and update.sh uses it when an update
# carries no BOOT_A.  The dtbo labels it provides are those of Retroid firmware
# 1.0.0.167 (49 symbols); another firmware's dtbo may need others.

PKG_NAME="rp4pro-lk-standin"
PKG_VERSION="1.0"
PKG_LICENSE="GPL-2.0"
PKG_SITE=""
PKG_URL=""
PKG_DEPENDS_TARGET="toolchain dtc:host"
PKG_LONGDESC="LK stand-in device tree for the RP4 Pro boot image (no vendor data)"
PKG_TOOLCHAIN="manual"

make_target() {
  ${TOOLCHAIN}/bin/dtc -q -@ -I dts -O dtb -o rp4pro-lk-standin.dtb rp4pro-lk-standin.dts
  sh mkdtt.sh rp4pro-lk-standin.dtb rp4pro-lk-standin.dtt
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/bootloader
  cp rp4pro-lk-standin.dtt ${INSTALL}/usr/share/bootloader/rp4pro-lk-standin.dtt
}
