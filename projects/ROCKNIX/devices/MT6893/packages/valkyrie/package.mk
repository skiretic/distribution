# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="valkyrie"
PKG_VERSION="3d2be7f9d95ec0ced781d3b46fe5297f2b80cceb"
PKG_SHA256="82ddbfa9f1075e78eba7faee765063c95e8f1e53edb31390803d0cca722b5257"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/skiretic/valkyrie"
PKG_URL="${PKG_SITE}/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_HOST="toolchain:host expat:host libclc:host libdrm:host llvm:host Mako:host pyyaml:host spirv-tools:host"
PKG_DEPENDS_TARGET="toolchain expat libdrm zstd Mako:host pyyaml:host valkyrie:host wayland wayland-protocols libxcb libX11 libXext libXfixes libXrandr libxshmfence ${VULKAN}"
PKG_LONGDESC="Valkyrie: Mesa's PanVK with Valhall v9 job-manager support (Mali-G77), as its own Vulkan driver."
PKG_TOOLCHAIN="meson"

PKG_MESON_OPTS_HOST="-Dglvnd=disabled \
                     -Dgallium-drivers= \
                     -Dvulkan-drivers= \
                     -Dplatforms= \
                     -Dglx=disabled \
                     -Dshared-llvm=disabled \
                     -Dtools=panfrost \
                     -Dvideo-codecs= \
                     -Dbuild-tests=false \
                     -Dmesa-clc=enabled \
                     -Dinstall-mesa-clc=true \
                     -Dprecomp-compiler=enabled \
                     -Dinstall-precomp-compiler=true \
                     -Dpanfrost-rust=false"

PKG_MESON_OPTS_TARGET="-Dc_link_args=-lgcc \
                       -Dcpp_link_args=-lgcc \
                       -Dvulkan-drivers=panfrost \
                       -Dgallium-drivers= \
                       -Dplatforms=wayland,x11 \
                       -Dopengl=false \
                       -Degl=disabled \
                       -Dgbm=disabled \
                       -Dgles1=disabled \
                       -Dgles2=disabled \
                       -Dglx=disabled \
                       -Dglvnd=disabled \
                       -Dllvm=disabled \
                       -Dmesa-clc=system \
                       -Dprecomp-compiler=system \
                       -Dmicrosoft-clc=disabled \
                       -Dpanfrost-rust=false \
                       -Dgallium-va=disabled \
                       -Dvalgrind=disabled \
                       -Dlibunwind=disabled \
                       -Dlmsensors=disabled \
                       -Dzstd=enabled \
                       -Dbuild-tests=false"

makeinstall_host() {
  mkdir -p ${TOOLCHAIN}/lib/valkyrie/bin
  cp src/compiler/clc/mesa_clc src/compiler/spirv/vtn_bindgen2 src/panfrost/clc/panfrost_compile ${TOOLCHAIN}/lib/valkyrie/bin
}

pre_configure_target() {
  export PATH="${TOOLCHAIN}/lib/valkyrie/bin:${PATH}"
  export MESA_GIT_SHA1_OVERRIDE="${PKG_VERSION}"
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib ${INSTALL}/usr/share/vulkan/icd.d
  cp src/panfrost/vulkan/libvulkan_valkyrie.so ${INSTALL}/usr/lib
  cp src/panfrost/vulkan/valkyrie_icd.*.json ${INSTALL}/usr/share/vulkan/icd.d
}
