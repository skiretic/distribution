# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present ROCKNIX (https://github.com/ROCKNIX)

PKG_NAME="valkyrie"
# 0a2f8f9fef8 = valkyrie-tess-optin: valkyrie-tess 8caca818da3 (RP4-93, 8 commits
# on 4175f80bfcb below: tessellation by compute emulation on the v9 job manager,
# after Honeykrisp; TCS as compute, libpoly's tessellator as libpan kernels,
# GS/XFB/polygon mode behind a TES; a83f804c9b5 fixes the Bifrost compiler's
# 64-bit udiv_aligned_4) + 0a2f8f9fef8: tessellation OFF by default,
# PANVK_DEBUG=tess advertises it (DXVK feature level 11_0 instead of 10_1).
# libpan's kernels must be compiled by the panfrost_compile of THIS tree (the
# udiv fix): valkyrie:host builds it and pre_configure_target puts it first in
# PATH, so valkyrie:host has to be rebuilt with every bump.
# 4175f80bfcb = valkyrie-dxvk-default: 1c043f165c2 (below) + one commit, the DXVK
# features ON by default (owner 12-16); PANVK_DEBUG=no_dxvk turns them off.
# 1c043f165c2 = valkyrie-dxvk-merge (RP4-90, DirectX via DXVK): valkyrie-dxvk
# 421ac03fa7c (= f68a1e71154 below + PANVK_DEBUG=dxvk: clip/cull distances,
# nullDescriptor, robustBufferAccess2 partial) merged with the five RP4-90
# branches: -fillvp 106f6826be3 (fillModeNonSolid via a polygon mode GS,
# multiViewport, depth bias for line/point polygons), -rob2 21069721d06
# (robustBufferAccess2: texel buffers, vertex attributes, index fetch), -xfbcull
# 19180a28031 (switch + clip/cull in the shader cache key 7ca62acd9e1, FS
# descriptor reserve), -perf cdcecfe1d58 (constant-0 VS clip distances dropped,
# early ZS for clip-test-only FS, VALK_STATS early-ZS counters), -nan
# 9e598faf728 (FP32 flush-to-zero default in pan_compiler.c, PAN_FTZ_DEFAULT=0
# reverts; VALK_NANSCRUB debug knob). In 1c043f165c2 the DXVK features are
# behind PANVK_DEBUG=dxvk; the FTZ default is shared with GL
# (devices/MT6893/patches/mesa/0002).
# f68a1e71154 = local branch valkyrie-audit2-all (RP4-72 Valkyrie audit round 2) on
# 67edf3533f5 (below), 21 fixes merged from valkyrie-audit2-merge d674e2f9c10,
# -xfb 5f474879fa9, -gs 5e2afca3f86 and valkyrie-audit2 65f4bd9adc6: render-pass
# merge hazards (memory overlap, provoking vertex, no-attachment passes, loadOp
# CLEAR), XFB/PGQ 64-bit counters, >= 2 GiB XFB buffers, count-draw/XFB/PGQ/
# statistics batch ordering, meta ops out of statistics, event waits in queue
# order (held submits, resets, syncobjs without a fence), GS buffer sizing
# overflow, GS tiler heap budget, poly heap reset per batch, capped TLS/WLS BO
# free list, gs_xfb only where GS is implemented.
# 67edf3533f5 = local branch valkyrie-61 (RP4-71 M3): valkyrie-xfb 30f6503ef74
# (on 114cf5c43f6, below: VK_EXT_transform_feedback through libpoly's GS
# emulation, passthrough GS for VS-only pipelines, XFB stream queries,
# vkCmdDrawIndirectByteCountEXT; VK_EXT_primitives_generated_query; knobs
# PANVK_DEBUG=no_xfb, no_pgq) merged with valkyrie-dic d5561fa1674 (on
# 114cf5c43f6: drawIndirectCount via a predicate kernel, pipeline statistics
# queries, inheritedQueries; 5 additive conflicts, both kept) + 6fa083760b5
# statistics count the XFB passthrough GS as no GS, d9d5f8045de statistics
# for byte-count draws, 67edf3533f5 statistics updates ordered across batches.
# 114cf5c43f6 = local branch valkyrie-60 on valkyrie-perf2 095c663800f (RP4-84
# round 2 on 7e9b2d2bf09, below: 5ce2e90c633 v9 ZS preload INTERSECT,
# 17ed0330cf7 render-pass merge, 4e56917e41a compute fold, 0d946b86529 +
# b1fd7886b8b + 095c663800f copy merge; knobs PANVK_DEBUG=zs_preload_early,
# no_rp_merge, no_copy_fold, no_copy_merge; MK8 replay +34.9 %) + merge
# valkyrie-gs2 08a2fd100ca (RP4-71 M2 on 7e9b2d2bf09: 1caa97a055f GS atomic
# counters, 7785e8d37d6 v9 multiDrawIndirect + gl_DrawID + multiview GS,
# 08a2fd100ca maxGeometryShaderInvocations 127; 2 conflicts in
# jm/panvk_vX_cmd_draw.c, perf2's jm_merge_before_draw() kept first) +
# 114cf5c43f6 merge state recorded for every draw in the batch it lands in
# (a multi-draw-indirect call split by the job limit lost the writes of its
# later commands; tools/vkbench/mergeprobe t4).
# 7e9b2d2bf09 = local branch valkyrie-perf on valkyrie-58 59a09e07693 (below),
# RP4-84 MK8 replay +8.9 %: bf8b18dfed4 lazy fragment -> vertex-stage barrier
# dependency (PANVK_DEBUG=no_lazy_vs_dep reverts), cf356ed5480 VALK_STATS=1
# per-second counters (off unless set), 556dc391982 short per-job BO lists
# (PANVK_DEBUG=full_bo_lists reverts), 34e3d2a03a7 PANVK_DEBUG=no_live_bos
# measurement knob (off unless set), 7e9b2d2bf09 reads_ordered_mem OR-ed over
# the IDVS variants (fix-1 bug).
# 59a09e07693 = local branch valkyrie-58: valkyrie-56d 72602a542e3 (below)
# + merge valkyrie-rp4-54 40043193d9d (RP4-54: every device BO listed on the
# last batch of a submit, 4f035d4215a; host-set event waits, 03a32e1b862;
# empty indirect draws as NULL jobs, 590e022ea72; live-BO handles kept to the
# submit ioctl, 5206404be1b; event fence check by export, 40043193d9d; its
# heap clamp c3c9443380c conflicted in panvk_physical_device.c and 56d's
# VA-minus-1-GB clamp was kept) + merge valkyrie-gloss d59b0037b25
# (valkyrie-tls ecf90915b67 device-shared TLS per stack class, MK8 BO leak,
# PANVK_NO_SHARED_TLS=1 reverts; 92c698ead94 colour mask widened with
# blending off, MK8 blue squares; d59b0037b25 Valhall BLEND register format
# AUTO for 32-bit outputs, MK8 race gloss, RP4-82); clean merge.
# 72602a542e3 = local branch valkyrie-56d: valkyrie-va dc1ff3d3ab4 (on
# valkyrie-56c e517fef9cb7, below: heap/budget sized from the user GPU VA the
# kernel reports, GET_PARAM 0x52503403, RP4-78) merged with valkyrie-gs
# 075ef5aeedd (the 4 GS commits after 6dc0ac5e82f: e9a20d5f326 cube-layer
# preload, fd29b00e190 workgroup memory, 5ada833237c GS vertex guard,
# 075ef5aeedd indirect GS index size); clean merge.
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
PKG_VERSION="0a2f8f9fef899026649cc840ee420eb64f90e356"
PKG_SHA256="78e0f4c56a4fb8f57bf9a3c9a56b4b97440b2cb80fdb78e8db61b2b65009814d"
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
  # RP4-93: libpan must be built by this tree's panfrost_compile (valkyrie:host),
  # never a prebuilt one; meson resolves it at setup time, so check it here.
  [ "$(command -v panfrost_compile)" = "${TOOLCHAIN}/lib/valkyrie/bin/panfrost_compile" ] ||
    die "valkyrie: panfrost_compile is $(command -v panfrost_compile), not valkyrie:host's"
  echo "valkyrie: panfrost_compile = $(command -v panfrost_compile)"
  export MESA_GIT_SHA1_OVERRIDE="${PKG_VERSION}"
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/lib ${INSTALL}/usr/share/vulkan/icd.d
  cp src/panfrost/vulkan/libvulkan_valkyrie.so ${INSTALL}/usr/lib
  cp src/panfrost/vulkan/valkyrie_icd.*.json ${INSTALL}/usr/share/vulkan/icd.d
}
