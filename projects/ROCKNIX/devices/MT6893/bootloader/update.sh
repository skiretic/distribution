#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
# MT6893 (Retroid Pocket 4 Pro) update hook.  The ROCKNIX initramfs runs it
# (SYSTEM_ROOT=/update, BOOT_ROOT=/flash) after it replaced /flash/KERNEL and
# /flash/SYSTEM, then reboots.
#
# LK boots boot_a, never /flash/KERNEL, so the new kernel must be packed into
# a boot image (rp4pro-bootimg.sh, the stock dtb section kept on the FAT in
# rp4pro/stock-dtb) and written to boot_a.  Until UFS writes are proven on
# this kernel the write is opt-in: without /flash/rp4pro/write-boot_a the
# image is only prepared, and boot_a must be flashed over USB (fastboot)
# before the next boot, or the old kernel boots the new SYSTEM.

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

    BOOT_A=/dev/disk/by-partlabel/boot_a
    if [ -f $RP/write-boot_a ] && [ -b $BOOT_A ]; then
      PART=$(blockdev --getsize64 $BOOT_A 2>/dev/null)
      IMG=$(wc -c < $RP/boot-rocknix.img)
      if [ -n "$PART" ] && [ "$IMG" -le "$PART" ]; then
        echo "rp4pro: writing boot_a ($IMG of $PART bytes)" | tee -a $LOG
        dd if=$BOOT_A of=$RP/boot_a.backup.img bs=1M count=$(( (IMG + 1048575) / 1048576 )) 2>> $LOG
        dd if=$RP/boot-rocknix.img of=$BOOT_A bs=1M conv=fsync 2>> $LOG
        sync
        # read back exactly the image length (page aligned: 2048) and compare
        WANT=$(sha256sum < $RP/boot-rocknix.img | cut -d' ' -f1)
        GOT=$(dd if=$BOOT_A bs=2048 count=$((IMG / 2048)) 2>/dev/null | sha256sum | cut -d' ' -f1)
        if [ "$WANT" = "$GOT" ]; then
          echo "rp4pro: boot_a verified" | tee -a $LOG
        else
          echo "rp4pro: boot_a READBACK MISMATCH, restoring the backup" | tee -a $LOG
          dd if=$RP/boot_a.backup.img of=$BOOT_A bs=1M conv=fsync 2>> $LOG
          sync
        fi
      else
        echo "rp4pro: boot image ($IMG) larger than boot_a ($PART), not written" | tee -a $LOG
      fi
    else
      echo "rp4pro: boot_a NOT written: fastboot flash boot_a rp4pro/boot-rocknix.img before the next boot" | tee -a $LOG
    fi
  else
    echo "rp4pro: rp4pro-bootimg.sh failed, see $LOG" | tee -a $LOG
    [ -f $RP/boot-rocknix.prev.img ] && mv -f $RP/boot-rocknix.prev.img $RP/boot-rocknix.img
  fi
fi

# mount $BOOT_ROOT ro
sync
mount -o remount,ro $BOOT_ROOT

echo "UPDATE" > /storage/.boot.hint
