#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
# MT6893 (Retroid Pocket 4 Pro) update hook.  The ROCKNIX initramfs runs it
# (SYSTEM_ROOT=/update, BOOT_ROOT=/flash) after it replaced /flash/KERNEL and
# /flash/SYSTEM, then reboots.
#
# LK boots boot_a, never /flash/KERNEL.  boot_a itself is written by the
# initramfs (devices/MT6893/device.init, device_update_bootimg) from the
# BOOT_A image in the update tar, BEFORE KERNEL/SYSTEM, and only by a kernel
# whose UFS lock has the boot_a window (rocknix37d and later).  It exports
# RP4PRO_BOOT_A = written | same | absent.  This script never writes boot_a: it
# refreshes the device trees, rebuilds rp4pro/boot-rocknix.img (as before;
# built here without sha1sum its header id is zero, so for a USB flash use the
# build's -boot_a.img = the tar's BOOT_A) and logs.  Under an older
# initramfs (RP4PRO_BOOT_A unset: e.g. ROCKNIX 36b applying this update) boot_a
# was NOT written: it says so loudly; flash boot_a over USB before the next
# boot, or the old kernel boots this SYSTEM without its modules.

[ -z "$SYSTEM_ROOT" ] && SYSTEM_ROOT=""
[ -z "$BOOT_ROOT" ] && BOOT_ROOT="/flash"

RP=$BOOT_ROOT/rp4pro
LOG=$RP/update.log
BOOTIMG=$SYSTEM_ROOT/usr/share/bootloader/rp4pro-bootimg.sh

mount -o remount,rw $BOOT_ROOT
mkdir -p $RP
echo "update to $(grep ^VERSION= $SYSTEM_ROOT/etc/os-release 2>/dev/null)" >> $LOG

if [ -d $SYSTEM_ROOT/usr/share/bootloader/dtbs ]; then
  echo "Updating device trees..."
  mkdir -p $BOOT_ROOT/dtbs
  cp -f $SYSTEM_ROOT/usr/share/bootloader/dtbs/* $BOOT_ROOT/dtbs
fi

if [ ! -f $RP/stock-dtb ]; then
  echo "rp4pro: no $RP/stock-dtb, boot_a image not rebuilt" | tee -a $LOG
elif [ ! -f $BOOTIMG ]; then
  echo "rp4pro: no $BOOTIMG, boot_a image not rebuilt" | tee -a $LOG
else
  [ -f $RP/boot-rocknix.img ] && mv -f $RP/boot-rocknix.img $RP/boot-rocknix.prev.img
  if sh $BOOTIMG $BOOT_ROOT/KERNEL $RP/stock-dtb $RP/boot-rocknix.img >> $LOG 2>&1; then
    sha256sum $RP/boot-rocknix.img > $RP/boot-rocknix.img.sha256
    echo "rp4pro: built $RP/boot-rocknix.img" | tee -a $LOG

    case "${RP4PRO_BOOT_A}" in
      written) echo "rp4pro: boot_a was written and verified by the initramfs" | tee -a $LOG ;;
      same)    echo "rp4pro: boot_a already held this update's boot image" | tee -a $LOG ;;
      absent)  echo "rp4pro: no boot image in this update, kernel unchanged: boot_a not touched" | tee -a $LOG ;;
      *)
        MSG="rp4pro: boot_a NOT written (this initramfs predates one-step updates): flash the -boot_a.img of this build to boot_a over USB before the next boot"
        echo "" ; echo "!!! $MSG" ; echo ""
        echo "$MSG" >> $LOG
        mkdir -p /storage/rp4pro-update 2>/dev/null && echo "$MSG" >> /storage/rp4pro-update/update.log
        sleep 10
        ;;
    esac
  else
    echo "rp4pro: rp4pro-bootimg.sh failed, see $LOG" | tee -a $LOG
    [ -f $RP/boot-rocknix.prev.img ] && mv -f $RP/boot-rocknix.prev.img $RP/boot-rocknix.img
  fi
fi

# mount $BOOT_ROOT ro
sync
mount -o remount,ro $BOOT_ROOT

echo "UPDATE" > /storage/.boot.hint
