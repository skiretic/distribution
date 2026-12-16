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
# refreshes the device trees, stores the update's BOOT_A (still in
# /storage/.update while this runs; md5 checked again here) as
# rp4pro/boot-rocknix.img, so that file is byte-identical to the build's
# -boot_a.img and to what boot_a holds (the internal installer writes it to
# boot_a).  Only an update without BOOT_A (same kernel) rebuilds the file here
# (built without sha1sum, its header id is zero), with the stand-in tree of
# the new SYSTEM (usr/share/bootloader/rp4pro-lk-standin.dtt) as the dtb.
# rp4pro/stock-dtb (the stock dtb section that images up to 65 put on the FAT)
# is no longer used and is removed.  KERNEL.md5 / SYSTEM.md5 on
# /flash are written fresh from the KERNEL / SYSTEM now there (ROCKNIX format,
# "<md5>  target/KERNEL"; the initramfs copies only KERNEL and SYSTEM).  Under an older
# initramfs (RP4PRO_BOOT_A unset: e.g. ROCKNIX 36b applying this update) boot_a
# was NOT written: it says so loudly; flash boot_a over USB before the next
# boot, or the old kernel boots this SYSTEM without its modules.

[ -z "$SYSTEM_ROOT" ] && SYSTEM_ROOT=""
[ -z "$BOOT_ROOT" ] && BOOT_ROOT="/flash"

RP=$BOOT_ROOT/rp4pro
LOG=$RP/update.log
BOOTIMG=$SYSTEM_ROOT/usr/share/bootloader/rp4pro-bootimg.sh
DTT=$SYSTEM_ROOT/usr/share/bootloader/rp4pro-lk-standin.dtt
UPD=${RP4PRO_UPDATE_ROOT:-/storage/.update}

# The update's BOOT_A, where the initramfs left it: tar via avfs
# (.tmp/avfs/<tar>#/<name>/target), tar extracted (.tmp/<name>/target) or
# loose files in .update.  Exactly one, and its BOOT_A.md5 must match.
update_boot_a() {
  local f found= n=0
  for f in $UPD/.tmp/avfs/*/target/BOOT_A $UPD/.tmp/*/target/BOOT_A $UPD/BOOT_A; do
    [ -f "$f" ] || continue
    n=$((n + 1)); found=$f
  done
  [ $n = 1 ] || return 1
  [ -f "$found.md5" ] || return 1
  [ "$(cut -c1-32 "$found.md5")" = "$(md5sum <"$found" | cut -c1-32)" ] || return 1
  echo "$found"
}

mount -o remount,rw $BOOT_ROOT
mkdir -p $RP
echo "update to $(grep ^VERSION= $SYSTEM_ROOT/etc/os-release 2>/dev/null)" >> $LOG

if [ -d $SYSTEM_ROOT/usr/share/bootloader/dtbs ]; then
  echo "Updating device trees..."
  mkdir -p $BOOT_ROOT/dtbs
  cp -f $SYSTEM_ROOT/usr/share/bootloader/dtbs/* $BOOT_ROOT/dtbs
fi

# fresh md5s of what /flash holds now (ROCKNIX's format)
for f in KERNEL SYSTEM; do
  if [ -f $BOOT_ROOT/$f ]; then
    echo "$(md5sum <$BOOT_ROOT/$f | cut -c1-32)  target/$f" > $BOOT_ROOT/$f.md5.tmp &&
      mv -f $BOOT_ROOT/$f.md5.tmp $BOOT_ROOT/$f.md5 &&
      echo "rp4pro: $f.md5 written ($(cut -c1-32 $BOOT_ROOT/$f.md5))" >> $LOG
  fi
done

NEWIMG=$(update_boot_a)
if [ -n "$NEWIMG" ]; then
  [ -f $RP/boot-rocknix.img ] && mv -f $RP/boot-rocknix.img $RP/boot-rocknix.prev.img
  if cp $NEWIMG $RP/boot-rocknix.img.tmp && mv -f $RP/boot-rocknix.img.tmp $RP/boot-rocknix.img &&
     [ "$(md5sum <$RP/boot-rocknix.img | cut -c1-32)" = "$(cut -c1-32 $NEWIMG.md5)" ]; then
    BUILT=stored
    echo "rp4pro: stored the update's BOOT_A as $RP/boot-rocknix.img" | tee -a $LOG
  else
    rm -f $RP/boot-rocknix.img.tmp
    BUILT=failed
    echo "rp4pro: storing the update's BOOT_A failed" | tee -a $LOG
    [ -f $RP/boot-rocknix.prev.img ] && mv -f $RP/boot-rocknix.prev.img $RP/boot-rocknix.img
  fi
elif [ ! -f $DTT ]; then
  BUILT=no
  echo "rp4pro: no $DTT, boot_a image not rebuilt" | tee -a $LOG
elif [ ! -f $BOOTIMG ]; then
  BUILT=no
  echo "rp4pro: no $BOOTIMG, boot_a image not rebuilt" | tee -a $LOG
else
  [ -f $RP/boot-rocknix.img ] && mv -f $RP/boot-rocknix.img $RP/boot-rocknix.prev.img
  if sh $BOOTIMG $BOOT_ROOT/KERNEL $DTT $RP/boot-rocknix.img >> $LOG 2>&1; then
    BUILT=built
    echo "rp4pro: built $RP/boot-rocknix.img (no BOOT_A in this update)" | tee -a $LOG
  else
    BUILT=failed
    echo "rp4pro: rp4pro-bootimg.sh failed, see $LOG" | tee -a $LOG
    [ -f $RP/boot-rocknix.prev.img ] && mv -f $RP/boot-rocknix.prev.img $RP/boot-rocknix.img
  fi
fi

# images up to 65 put the stock dtb section on the FAT; nothing reads it now
if [ -f $RP/stock-dtb ]; then
  rm -f $RP/stock-dtb && echo "rp4pro: removed $RP/stock-dtb (no longer used)" | tee -a $LOG
fi

if [ "$BUILT" = stored ] || [ "$BUILT" = built ]; then
    sha256sum $RP/boot-rocknix.img > $RP/boot-rocknix.img.sha256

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
fi

# mount $BOOT_ROOT ro
sync
mount -o remount,ro $BOOT_ROOT

echo "UPDATE" > /storage/.boot.hint
