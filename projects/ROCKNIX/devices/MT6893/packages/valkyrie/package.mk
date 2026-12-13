# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="valkyrie"
# e517fef9cb7 = local branch valkyrie-56c: valkyrie-gs 6dc0ac5e82f (on
# valkyrie-vstores on 10be7e57439: a4a33b751ef vertexPipelineStoresAndAtomics
# (RP4-71), b141939f5f1 + 6dc0ac5e82f geometry shaders on the v9 job manager)
# merged with valkyrie-audit d580a6b4a49 (below; clean merge).
# d580a6b4a49 = local branch valkyrie-audit: 10be7e57439 (below) + 5 audit
# fixes: a6cceb85c3a push descriptor storage sized in hardware descriptors,
# 89f6cdbf8ee flush the immutable samplers written at set allocation,
# f9e9d455c14 constant store runs in one block and off booleans, 07af3cdfe58
# v9 base-instance attribute mask recomputed on stride changes, d580a6b4a49
# query views counted only inside a render pass.
# 10be7e57439 = local branch valkyrie-rp4-59c: 15002fc81d4 (below) + 385f59587f3
# (memory budget query reuses MemAvailable for 100 ms) + RP4-59: on a kernel
# that answers GET_PARAM 0x52503402, fragment jobs inside one vkQueueSubmit skip
# the job slot's L2 clean+invalidate (start: all but the first fragment job;
# end: all jobs but the last one submitted; vertex/tiler chains keep their
# start flush) and a CACHE_FLUSH job invalidates the shader-core caches in
# front of each fragment job (1d81feee384, 69935e90588, 10be7e57439).
# PANVK_DEBUG=flush_every_job turns it off.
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
PKG_VERSION="e517fef9cb7bc6a91e664adbfaaf7e9b1b30114b"
PKG_SHA256="6e633a57f4c04e068fa79700a926873c8b7634c576e5e3b09223dbcd729f95ff"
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
