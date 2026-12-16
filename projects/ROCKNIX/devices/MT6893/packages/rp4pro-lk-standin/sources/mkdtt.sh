#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
# Wrap one FDT in an Android DT-table container (the format MediaTek LK
# expects in the dtb section of the boot image):
#   dt_table_header (8 x be32): magic 0xd7b7ab1e, total_size, header_size 32,
#     dt_entry_size 32, dt_entry_count 1, dt_entries_offset 32, page_size 2048,
#     version 0
#   dt_table_entry  (8 x be32): dt_size, dt_offset 64, id 0, rev 0, custom[4] 0
#   then the FDT.
# Same bytes as the rp4pro tools/standin-dtb/build-standin.sh wrapper.
# POSIX sh + printf/cat/wc only.
#
# usage: mkdtt.sh IN.dtb OUT.dtt
set -e
IN="$1"; OUT="$2"
[ -f "${IN}" ] && [ -n "${OUT}" ] || { echo "usage: $0 IN.dtb OUT.dtt" >&2; exit 2; }
[ "$(od -An -tx1 -N4 "${IN}" | tr -d ' \n')" = "d00dfeed" ] || { echo "mkdtt: ${IN} is not an FDT" >&2; exit 1; }

be32() { v=$1; for s in 24 16 8 0; do printf "\\$(printf '%03o' $(((v >> s) & 255)))"; done; }

DS=$(wc -c < "${IN}" | tr -d ' ')
{
  be32 0xd7b7ab1e; be32 $((64 + DS)); be32 32; be32 32; be32 1; be32 32; be32 2048; be32 0
  be32 ${DS}; be32 64; be32 0; be32 0; be32 0; be32 0; be32 0; be32 0
  cat "${IN}"
} > "${OUT}"
