# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="valkyrie"
# 15002fc81d4 = local branch valkyrie-rp4-3: 94dd5ae235f (valkyrie-v7-img43:
# c4d27f8dd55 multiview + vertex-ID guard, merged with 592731792b9 six tiler heaps
# and no job bound on a kernel that answers GET_PARAM 0x52503401) + the RP4-3 fix:
# a tile-local in-pass barrier no longer emits a full-screen primitive-barrier
# job; the draws after it are packed as rasterization-order draws
# (PANVK_DEBUG=fb_barrier_prim restores the old path). The commit is
# on no remote, so PKG_URL does not resolve: the source is seeded into
# sources/valkyrie/ (with the .url and .sha256 stamps) from
#   git archive --format=tar --prefix=valkyrie-<sha>/ <sha> | gzip -n
# (made with macOS gzip; PKG_SHA256 is that file's). valkyrie:host must be
# rebuilt from the same tree.
PKG_VERSION="15002fc81d4d6bf931aeb4c7d1c3d4ef806d9dd1"
PKG_SHA256="4629ec93d568a726f901d62814134f21b3eecdb669068752f25f7016c3f60838"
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
