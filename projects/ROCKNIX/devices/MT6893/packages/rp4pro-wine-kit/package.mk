# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="rp4pro-wine-kit"
PKG_VERSION="3.2.1"
PKG_SHA256="18798917339c189a6b310f7f72a52fb85bbffc3b2c947b7934b5d271e522405c"
PKG_LICENSE="zlib"
PKG_SITE="https://github.com/doitsujin/dxvk"
PKG_URL="${PKG_SITE}/releases/download/v${PKG_VERSION}/dxvk-${PKG_VERSION}.tar.gz"
PKG_SOURCE_DIR="dxvk-${PKG_VERSION}"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="MT6893: Windows game launcher kit (Box64 + Wine WoW64 + DXVK, RP4-90) and DXVK ${PKG_VERSION} x32/x64 DLLs."
PKG_TOOLCHAIN="manual"

# The kit: /usr/share/rp4pro-wine/common.sh (locale, prefix defaults, DXVK copy, DLL overrides, per-game registry,
# virtual desktop), launch/<slug>.sh per game + game-template.sh, dxvk-3.2.1/{x32,x64} (the release DLLs, PE files
# that run under Wine; nothing is compiled). Wine itself stays on /storage for now (RP4_WINE in common.sh).
makeinstall_target() {
  K=${INSTALL}/usr/share/rp4pro-wine
  mkdir -p ${K}/launch ${K}/dxvk-${PKG_VERSION}
  cp -r ${PKG_BUILD}/x32 ${PKG_BUILD}/x64 ${K}/dxvk-${PKG_VERSION}/
  cp ${PKG_DIR}/sources/common.sh ${K}/
  cp ${PKG_DIR}/sources/launch/* ${K}/launch/
  chmod 644 ${K}/common.sh ${K}/launch/* ${K}/dxvk-${PKG_VERSION}/*/*
  chmod 755 ${K}/launch/*.sh
}
