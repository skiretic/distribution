#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
# Build an Android boot image (header v2) for MediaTek LK on the Retroid
# Pocket 4 Pro, byte-identical to the rp4pro pack script (mkbootimg
# --header_version 2 --base 0 --kernel_offset 0x40080000 --ramdisk_offset
# 0x51100000 --tags_offset 0x47c80000 --dtb_offset 0x47c80000 --pagesize 2048
# --os_version 12.0.0 --os_patch_level 2023-08 --cmdline "bootopt=64S3,32N2,64N2
# buildvariant=userdebug").  POSIX sh + dd/gzip/cat/wc/printf only, so it also
# runs from the ROCKNIX initramfs (update.sh).  The id field is the mkbootimg
# SHA-1 when sha1sum exists, else zero (LK is not known to check it: UNK).
#
# usage: rp4pro-bootimg.sh KERNEL DTB OUT [RAMDISK]
#   KERNEL   arm64 Image (gzipped here) or Image.gz
#   DTB      the dtb section LK expects: our stand-in tree,
#            /usr/share/bootloader/rp4pro-lk-standin.dtt (packages/
#            rp4pro-lk-standin; an Android DT table, as the stock section)
#   RAMDISK  optional gzipped cpio; default: an empty newc cpio (ROCKNIX's
#            initramfs is built into the Image)
set -e

KERNEL="$1"; DTB="$2"; OUT="$3"; RAMDISK="$4"
[ -f "${KERNEL}" ] && [ -f "${DTB}" ] && [ -n "${OUT}" ] || {
  echo "usage: $0 KERNEL DTB OUT [RAMDISK]" >&2; exit 2; }

PAGE=2048
TMP="${OUT}.parts"
rm -rf "${TMP}"; mkdir -p "${TMP}"

# kernel: gzip unless it already is (magic 1f 8b)
if gzip -t "${KERNEL}" 2>/dev/null; then
  cp "${KERNEL}" "${TMP}/kernel"
else
  gzip -9 -n -c "${KERNEL}" > "${TMP}/kernel"
fi

if [ -n "${RAMDISK}" ]; then
  cp "${RAMDISK}" "${TMP}/ramdisk"
else
  # newc trailer only: 110-byte header + "TRAILER!!!\0", padded to 4
  { printf '070701'
    for f in 0 0 0 0 1 0 0 0 0 0 0 b 0; do printf '%08X' "0x${f}"; done
    printf 'TRAILER!!!\000\000\000\000'; } > "${TMP}/cpio"
  gzip -9 -n -c "${TMP}/cpio" > "${TMP}/ramdisk"
fi
cp "${DTB}" "${TMP}/dtb"

size() { wc -c < "$1" | tr -d ' '; }
KS=$(size "${TMP}/kernel"); RS=$(size "${TMP}/ramdisk"); DS=$(size "${TMP}/dtb")

# little-endian u32 / u64 as raw bytes
u32() { v=$1; i=0; while [ $i -lt 4 ]; do printf "\\$(printf '%03o' $((v & 255)))"; v=$((v >> 8)); i=$((i + 1)); done; }
u64() { u32 $(($1 & 0xffffffff)); u32 $(($1 >> 32)); }
zeros() { dd if=/dev/zero bs=1 count="$1" 2>/dev/null; }
pad() { n=$(( ($PAGE - $1 % $PAGE) % $PAGE )); [ $n -eq 0 ] || zeros $n; }

# mkbootimg id: sha1(kernel, u32 ks, ramdisk, u32 rs, second, u32 0,
# recovery_dtbo, u32 0, dtb, u32 ds), padded to 32 bytes
if command -v sha1sum >/dev/null 2>&1; then
  ID=$( { cat "${TMP}/kernel"; u32 ${KS}; cat "${TMP}/ramdisk"; u32 ${RS}; u32 0; u32 0; \
          cat "${TMP}/dtb"; u32 ${DS}; } | sha1sum | cut -c1-40)
else
  ID=0000000000000000000000000000000000000000
fi
idbytes() { h=$1; while [ -n "$h" ]; do b=${h%"${h#??}"}; h=${h#??}; printf "\\$(printf '%03o' 0x$b)"; done; }

CMDLINE="bootopt=64S3,32N2,64N2 buildvariant=userdebug"
OSVER=$(( ((12 << 14) | (0 << 7) | 0) << 11 | ((2023 - 2000) << 4) | 8 ))

{
  printf 'ANDROID!'
  u32 ${KS}; u32 0x40080000
  u32 ${RS}; u32 0x51100000
  u32 0; u32 0                      # second size, addr
  u32 0x47c80000                    # tags
  u32 ${PAGE}; u32 2; u32 ${OSVER}
  zeros 16                          # name
  printf '%s' "${CMDLINE}"; zeros $((512 - ${#CMDLINE}))
  idbytes ${ID}; zeros 12
  zeros 1024                        # extra cmdline
  u32 0; u64 0                      # recovery dtbo size, offset
  u32 1660                          # header size
  u32 ${DS}; u64 0x47c80000         # dtb size, addr
  pad 1660
  cat "${TMP}/kernel"; pad ${KS}
  cat "${TMP}/ramdisk"; pad ${RS}
  cat "${TMP}/dtb"; pad ${DS}
} > "${OUT}"

rm -rf "${TMP}"
echo "rp4pro-bootimg: ${OUT} kernel ${KS} ramdisk ${RS} dtb ${DS} id ${ID}"
