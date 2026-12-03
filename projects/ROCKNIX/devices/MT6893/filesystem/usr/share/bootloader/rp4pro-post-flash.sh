# SPDX-License-Identifier: GPL-2.0
# Retroid Pocket 4 Pro bring-up hook for the ROCKNIX initramfs.
#
# Inactive as shipped: the image carries it as rp4pro/post-flash.sh.debug on
# the ROCKNIX FAT partition.  To use it, copy it to /post-flash.sh on that
# partition (from the Mac, or from the init's USB mass storage recovery:
# boot with Vol- held, or "recovery" on the cmdline).  The init sources
# /flash/post-flash.sh right after mounting /flash, before SYSTEM.
#
# It binds a USB ACM gadget with the rp4pro console identity (product "RP4
# Pro mainline console", so tools/acm/*.py accept it): ttyGS0 = busybox
# shell (initramfs view), ttyGS1 = live kernel log.  ROCKNIX's usbgadget
# service takes the UDC over later in boot (network/MTP modes), which ends
# these ports; the kernel log stays in pstore (ramoops) either way.

rp4pro_acm() {
  local G=/sys/kernel/config/usb_gadget/rp4 UDC i
  mountpoint -q /sys/kernel/config || mount -t configfs configfs /sys/kernel/config 2>/dev/null
  [ -d /sys/kernel/config/usb_gadget ] || return 0
  [ -d $G ] && return 0
  i=0
  while [ $i -lt 5 ]; do
    UDC=$(ls /sys/class/udc 2>/dev/null | head -n 1)
    [ -n "$UDC" ] && break
    sleep 1; i=$((i + 1))
  done
  [ -n "$UDC" ] || return 0
  mkdir -p $G/strings/0x409 $G/configs/c.1/strings/0x409
  echo 0x1d6b > $G/idVendor
  echo 0x0104 > $G/idProduct
  echo 0x0100 > $G/bcdDevice
  echo 0x0200 > $G/bcdUSB
  echo 0xEF > $G/bDeviceClass
  echo 0x02 > $G/bDeviceSubClass
  echo 0x01 > $G/bDeviceProtocol
  echo "rp4pro-rocknix" > $G/strings/0x409/serialnumber
  echo "Retroid" > $G/strings/0x409/manufacturer
  echo "RP4 Pro mainline console" > $G/strings/0x409/product
  echo "ACM+ACM" > $G/configs/c.1/strings/0x409/configuration
  echo 500 > $G/configs/c.1/MaxPower
  mkdir -p $G/functions/acm.usb0 $G/functions/acm.gs1
  ln -s $G/functions/acm.usb0 $G/configs/c.1/
  ln -s $G/functions/acm.gs1 $G/configs/c.1/
  echo "$UDC" > $G/UDC || return 0
  echo "rp4pro: ACM console bound to $UDC" > /dev/kmsg
  setsid sh -c 'while :; do cat /dev/kmsg > /dev/ttyGS1; sleep 2; done' </dev/null >/dev/null 2>&1 &
  setsid sh -c 'while :; do sh -i </dev/ttyGS0 >/dev/ttyGS0 2>&1; sleep 1; done' </dev/null >/dev/null 2>&1 &
}

rp4pro_acm
