# SPDX-License-Identifier: GPL-2.0
# Retroid Pocket 4 Pro (MT6893): rp4-keys, a small static helper for the
# initramfs boot chooser (device.init).  It reads the held state of
# Vol+/Vol-/Power (EVIOCGKEY) and waits for a key press with a hard timeout;
# busybox evtest only answers "is key N held now".  Initramfs only.

PKG_NAME="rp4-keys"
PKG_VERSION="1.0"
PKG_LICENSE="GPL-2.0"
PKG_SITE=""
PKG_URL=""
PKG_DEPENDS_INIT="toolchain"
PKG_LONGDESC="Vol+/Vol-/Power key reader for the RP4 Pro initramfs boot chooser"
PKG_TOOLCHAIN="manual"

make_init() {
  ${CC} ${CFLAGS} -Wall -Wextra -static -o rp4-keys rp4-keys.c ${LDFLAGS}
  ${STRIP} rp4-keys
}

makeinstall_init() {
  mkdir -p ${INSTALL}/usr/bin
  cp rp4-keys ${INSTALL}/usr/bin/rp4-keys
  chmod 755 ${INSTALL}/usr/bin/rp4-keys
}
