# SPDX-License-Identifier: GPL-2.0
# Retroid Pocket 4 Pro (MT6893): vendor firmware and per-unit data for the
# connsys Wi-Fi/BT (gen4m: WIFI_RAM_CODE_soc3_0_1a_1.bin, soc3_0_* patches,
# BT_FW.cfg, bt.cfg, mediatek/mt6893/WIFI nvram, mediatek/mt6893/BT_Addr), the
# AW87390 speaker amplifier (aw87390_acf.bin) and the text config wifi.cfg.
#
# PRIVATE: these files come from the handheld's own vendor partition
# (rp4pro tools/wifi-firmware.sh) and carry this unit's MAC addresses.  They
# are never in a repository: the build takes them from the directory named by
# MT6893_FIRMWARE_DIR (the contents of a lib/firmware dir, e.g. the one in
# the image-36 modules tarball + wifi.cfg).  Without MT6893_FIRMWARE_DIR the
# package installs nothing (the image then has no Wi-Fi/BT and a silent
# speaker amp); with the variable set, a missing directory stops the build.

PKG_NAME="mt6893-firmware"
PKG_VERSION="1.0"
PKG_LICENSE="proprietary"
PKG_SITE=""
PKG_URL=""
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="Vendor firmware for the Retroid Pocket 4 Pro (private, from MT6893_FIRMWARE_DIR)"
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  mkdir -p ${INSTALL}/$(get_full_firmware_dir)
  if [ -z "${MT6893_FIRMWARE_DIR}" ]; then
    echo "mt6893-firmware: MT6893_FIRMWARE_DIR not set: no vendor firmware installed"
    return 0
  fi
  if [ ! -f "${MT6893_FIRMWARE_DIR}/WIFI_RAM_CODE_soc3_0_1a_1.bin" ]; then
    die "mt6893-firmware: ${MT6893_FIRMWARE_DIR} has no WIFI_RAM_CODE_soc3_0_1a_1.bin"
  fi
  cp -a ${MT6893_FIRMWARE_DIR}/. ${INSTALL}/$(get_full_firmware_dir)/
}
