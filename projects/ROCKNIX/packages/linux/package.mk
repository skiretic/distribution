# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2009-2016 Stephan Raue (stephan@openelec.tv)
# Copyright (C) 2017-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="linux"
PKG_LICENSE="GPL"
PKG_SITE="http://www.kernel.org"
PKG_DEPENDS_HOST="ccache:host openssl:host"
PKG_DEPENDS_TARGET="linux:host kmod:host xz:host keyutils ncurses openssl:host ${KERNEL_EXTRA_DEPENDS_TARGET}"
PKG_NEED_UNPACK="${LINUX_DEPENDS} $(get_pkg_directory initramfs) $(get_pkg_variable initramfs PKG_NEED_UNPACK)"
PKG_NEED_UNPACK+=" ${PROJECT_DIR}/${PROJECT}/bootloader ${PROJECT_DIR}/${PROJECT}/devices/${DEVICE}/bootloader"
PKG_LONGDESC="This package contains a precompiled kernel image and the modules."
PKG_IS_KERNEL_PKG="yes"
PKG_STAMP="${KERNEL_TARGET} ${KERNEL_MAKE_EXTRACMD}"

PKG_PATCH_DIRS="${LINUX} mainline ${DEVICE} default"

[[ "${DEVICE}" =~ "RK3326|RK3399|S922X|H700" ]] && PKG_PATCH_DIRS+=" rocknix-joypad"
[[ "${DEVICE}" == RK* ]] && PKG_PATCH_DIRS+=" mainline-rockchip"

case ${DEVICE} in
  RK3588)
    PKG_VERSION="b8e62bed74766b6c8c423a767b35495e78b64caf"
    PKG_SHA256="0e0fe5a2f108d525a044e190c3f23a4603cdbf8d54bc1cc488d6ee04b9fc5b3a"
    PKG_URL="https://github.com/armbian/linux-rockchip/archive/${PKG_VERSION}.tar.gz"
    PKG_GIT_CLONE_BRANCH="rk-6.1-rkr3"
    PKG_PATCH_DIRS="${LINUX} ${DEVICE} default"
    ;;
  H700|SM6115|SM8550|RK3566|RK3576)
    PKG_VERSION="7.3.5"
    PKG_SHA256="8f293f83d54f0b7b9be56863ebc5e4ea79d73e530b4ae55c572be97ef39f0990"
    PKG_URL="https://www.kernel.org/pub/linux/kernel/v${PKG_VERSION/.*/}.x/${PKG_NAME}-${PKG_VERSION}.tar.xz"
    PKG_PATCH_DIRS+=" 7.3"
    ;;
  S922X)
    PKG_VERSION="7.3.7"
    PKG_SHA256="c4cbb90c12f90d59e49320b9ab0b5e7b7de0c15dd56ede5bc0c81ba16b30e59d"
    PKG_URL="https://www.kernel.org/pub/linux/kernel/v${PKG_VERSION/.*/}.x/${PKG_NAME}-${PKG_VERSION}.tar.xz"
    PKG_PATCH_DIRS="${LINUX} ${DEVICE} default"
    ;;
  AMD64|SM4450|SM6450|SM8250|SM8650|SM8750)
    PKG_VERSION="7.2"
    PKG_SHA256="f9fef3d14c0df53819026f4be74459835c2a0b0dcbf5b5bbd9ea19f0829402b3"
    PKG_URL="https://www.kernel.org/pub/linux/kernel/v${PKG_VERSION/.*/}.x/${PKG_NAME}-${PKG_VERSION}.tar.xz"
    # Note that the patch dir 7.2 is automatically added as it matches the
    # version. When we move past 7.2, remember to add 7.2 to patch dirs.
    ;;
  MT6893)
    # Retroid Pocket 4 Pro.  The kernel is the local rp4pro tree (MT6891-Mainline
    # based; 7.3.4 up to image 55, 7.4-rc6 for images 56-56d, 7.4-rc7 from image 57, see below), up to
    # image 51 branch rp4pro-rocknix49 = f8e50b9333: rp4pro-next 303ec6da0
    # (Batocera image 48's kernel; it carries the UFS RO lock with the boot_a write
    # window that the initramfs uses to install the boot_a image of an update, see
    # device.init) + system suspend at spm_lvl 3 with the RO lock
    # (CONFIG_SCSI_UFS_RP4PRO_SLEEP).  The GPU overclock (5103f89f7) is reverted:
    # the GPU table and panfrost devfreq are 303ec6da0's.  On top: the RP4-19 job
    # path (panfrost: two jobs per slot of one address space + GET_PARAM
    # 0x52503401 for Valkyrie, optional hard-IRQ job completion, optional
    # submit workqueue, job latency stats in debugfs) with job_irq_hard on by
    # default (42f87efaaf) and submit_wq 0.  Image 44 (2245935f41): the UFS
    # drivers are built in (ROCKNIX can live in userdata, see device.init
    # device_select_boot) and the RO lock has TWO compiled write windows on LUN 2,
    # userdata 1927168..31231991 and boot_a 173312..189695
    # (CONFIG_SCSI_UFS_RP4PRO_USERDATA_WINDOW + _BOOTA_WINDOW).  Then cherry-picks
    # (authorship kept, RP4-52) of Yuki-init's rp4-m4u fork: 33479c6f2 (USB-C DP
    # 4-lane pin C on docks, no plane scaling on the DP path; prefer_dp_only stays
    # 0), 2e5611880 (DP hotplug/link/1440p clock), 4b8664c3d (disp PWM pin parked
    # low, backlight off with the panel), 0eec5b220 (i2c7 speaker-amp bus 100 kHz).
    # Image 45 adds DisplayPort audio (RP4-51, cherry-picks -x of rp4pro-dpaudio
    # a7b75b3fe..2122cf749): AFE TDM_DPTX back end, DPTX as an hdmi-codec, card
    # PCM 2 "Playback_HDMI" + "DP Jack", DT mediatek,dptx-codec, rp4_dp audio aids.
    # Image 46 adds the DP audio format fix (RP4-51, cherry-picks -x of
    # rp4pro-dpaudio-fmt b28062280 359c59d8e + d11ab88259): on MT6893 the HDMI
    # memif plays S32_LE as 24-bit MSB aligned (not the 32-bit mode, which gave
    # static), and Playback_HDMI offers S16_LE|S24_LE|S32_LE (dp_formats 0x444).
    # Image 47 adds the display's vblank CPU wake-latency request (RP4-52,
    # cherry-picks -x of Yuki-init's 717e06db7 + our c2163f325 f2098d7dc):
    # mediatek_drm.rp4_vblank_qos_us (default 0 = off) and rp4_vblank_qos_crtcs.
    # Image 47 is back on the SD card (ROCKNIX on the internal UFS was dropped):
    # the UFS drivers are modules again, blacklisted on the command line, and
    # only the update path binds them to write boot_a, as in images 39-43;
    # CONFIG_SCSI_UFS_RP4PRO_USERDATA_WINDOW is off, so the RO lock has the one
    # boot_a window (the two-window code of 2245935f41 stays in the source).
    # Image 49 (rp4pro-rocknix49 f8e50b9333 = rp4pro-rocknix47sd c752c38c30 +
    # two panfrost commits, RP4-59): job bits PANFROST_JD_REQ_RP4PRO_SKIP_CACHE_
    # START/END (28/29, kbase's SKIP_CACHE_*) that leave out the job slot's L2
    # clean+invalidate, GET_PARAM 0x52503402 for Valkyrie; FLUSH_MEM on unmap,
    # a cache clean before L2 power-off and before a reset while a job skipped
    # its end clean; panfrost.skip_cache_flush=0 ignores the bits; a file that
    # uses the bits runs without flush reduction.
    # Image 53 (rp4pro-rocknix53 52b69f9e60 = f8e50b9333 + cherry-pick -x of
    # rp4pro-installer 6661b2ff6, RP4-53): the UFS drivers are built in again
    # and the RO lock has the two write windows userdata + boot_a, found by GPT
    # partition name at boot (primary + backup GPT checked, set once;
    # ufshcd_core.wp_state), no compiled LBAs; ROCKNIX runs from the SD card by
    # default and can be installed into userdata (rp4pro-install-internal).
    # Image 54 (rp4pro-rocknix54 f449fac442 = 52b69f9e60 + cherry-pick -x of
    # rp4pro-ufs-perf a9dcb38c7, RP4-55): WriteBooster and clock gating may be
    # switched on under the RO lock (SCSI_UFS_RP4PRO_WB / _CLKGATE); both off
    # at boot (ufshcd_core.rp4_wb / rp4_clkgate = 0), sysfs wb_on and
    # clkgate_enable switch them at run time.
    # Image 55 (same kernel source): both ON at boot through CONFIG_CMDLINE
    # (ufshcd_core.rp4_wb=1 rp4_clkgate=1; CMDLINE_FORCE, so not the boot
    # image's cmdline); clkgate_delay_ms stays the host's 10 ms.  RP4-55: WB
    # doubles writes for ~4 GiB, the buffer drains only with clock gating.
    # Image 56 (rp4pro-rocknix56 9f149262fa = rp4pro-rocknix52c 99ae19cc90, the
    # Linux 7.4-rc6 port with the 52b PMIF and 52c DSI fixes, + cherry-pick -x of
    # 52b69f9e60 and f449fac442 + a 7.4 API fix): image 55 on 7.4-rc6.  UFS as 55:
    # built in, GPT-name windows, WB + clock gating on at boot.  The 52 notes:
    # 7.4 port of the 268 rocknix49 commits (2 mtk_wdt ones upstream in 7.4),
    # RP4-56 power-down on unbind (ufshcd_core.remove_powerdown), 52b: MT6893
    # PMIF sends each SPMI read once (7.4's read retry hung the first PMIC
    # read), 52c: the mediatek_v2 DSI ignores 7.4's per-panel bridge.  Detail:
    # rp4pro repo research/kernel-7.4-scope.md.
    # Image 56b (rp4pro-rocknix56b e14d4c41d1 = rp4pro-rocknix56 facb5575e7 (56's
    # 9f149262fa + the bt IRQ-wake fix) + panfrost audit f95f5a77a707,
    # 024d20b4ff1e, d900297227a2 + cherry-pick -x 55a78d00fb (RP4-67: the MT6893
    # probe-time reset after perfcnt init)): image 56's kernel with the GPU fixes.
    # Image 56c (rp4pro-rocknix56c 0dae9a189adf = 56b's e14d4c41d1 + bc9b6bcca860,
    # 3a889f1866a5 (cycle counter refs), 0dae9a189adf (pre-reset L2 clean under
    # the reset lock)).
    # Image 56d (rp4pro-rocknix56d f80848b6fed5 = 56c's 0dae9a189adf + f80848b6fed5
    # (RP4-78: 40-bit user GPU VA for 64-bit clients, panfrost.user_va_bits,
    # GET_PARAM 0x52503403)).
    # Image 57 (rp4pro-rocknix57 c223695ceed9 = branch rp4pro-74-v74-rc7: the 56d
    # kernel (285 commits) on v7.4-rc7 instead of v7.4-rc6, 0 conflicts; the
    # panfrost tree is identical to 56d's).
    # Image 62 (rp4pro-rocknix62 84980a4d1981 = branch rp4pro-panfrost-audit3: 57's
    # c223695ceed9 + 3 panfrost_mmu.c fixes from the RP4-72 round 3 audit:
    # a83b05579989 (same-context AS reuse left the MMU irqs masked), 62c0294c4d29
    # (addr_to_mapping took a reference on a dying mapping), 84980a4d1981 (the
    # fault path could disable an AS handed to another context)).
    # Image 63 (rp4pro-rocknix63 1b45576d7d3b = branch rp4pro-panfrost-audit4: 62's
    # 84980a4d1981 + 2 panfrost fixes from RP4-72 rounds 4/5: 0075dfaa1cc9
    # (panfrost_job_hard_stop_as() hard-stops only the checked job), 1b45576d7d3b
    # (the MMU IRQ thread no longer handles stale RAWSTAT faults of a faulty AS)).
    # Image 64 (rp4pro-rocknix64 1b45576d7d3b): the same source and tarball as 63;
    # only the config changes (desktop options + LOCALVERSION/cmdline marker), so the
    # build dir is named rp4pro-rocknix64-1b45576d7d3b.
    # Image 65 (rp4pro-rocknix65 1b45576d7d3b): image 64 + upstream next; the same
    # source, tarball and config as 64, only the LOCALVERSION/cmdline marker changes,
    # so the build dir is named rp4pro-rocknix65-1b45576d7d3b.
    # Image 66 (rp4pro-rocknix66 1b45576d7d3b): image 65 + the LK stand-in dtb in
    # boot_a (devices/MT6893/packages/rp4pro-lk-standin); kernel source, tarball and
    # config = 65 except the LOCALVERSION/cmdline marker.
    # Image 67 (rp4pro-rocknix67 1b45576d7d3b): image 66 + Valkyrie valkyrie-dxvk-merge
    # (RP4-90) + the panfrost GL FP32 FTZ patch (devices/MT6893/patches/mesa/0002);
    # kernel source, tarball and config = 66 except the LOCALVERSION/cmdline marker.
    # The board DT is linked into the Image (CONFIG_MT6893_EMBEDDED_DTB_*) and
    # replaces LK's tree in setup_arch(), so the boot_a dtb section only has to
    # satisfy LK: it is our stand-in tree (rp4pro-lk-standin), not the stock one.
    # It comes from a local tarball made with git archive (.git excluded):
    #   git -C /Volumes/rp4build/mt6891-linux archive --format=tar --prefix=linux/ 1b45576d7d3b \
    #     | gzip -n -9 > /Volumes/rp4build/rocknix63-work/linux-mt6893-rocknix63.tar.gz
    #   sha256 80622de38b9a65e8e713d6e6188eea0e5ec40953fb0db0e47584fad875cb6811
    # MT6893_KERNEL_TARBALL overrides the path; MT6893_KERNEL_VERSION names the
    # build dir (use the commit, e.g. "rp4pro-rocknix67-1b45576d7d3b").
    # ROCKNIX's generic mainline/7.3 patches are not applied: they are not needed
    # here and two of them do not apply to this tree;
    # devices/MT6893/patches/linux/*.patch still apply.
    PKG_VERSION="${MT6893_KERNEL_VERSION:-rp4pro-rocknix67-1b45576d7d3b}"
    PKG_URL="file://${MT6893_KERNEL_TARBALL:-/Volumes/rp4build/rocknix63-work/linux-mt6893-rocknix63.tar.gz}"
    PKG_SHA256=""
    PKG_PATCH_DIRS="${DEVICE}"
    # perf from this tree is untested with the ROCKNIX toolchain
    PKG_BUILD_PERF="no"
    ;;
  RK3326|SDM845)
    PKG_VERSION="7.1.2"
    PKG_SHA256="37198c93727be247c9fb5309bb86cd5e496c61e5322cd8c4eca9476bb0b5883f"
    PKG_URL="https://www.kernel.org/pub/linux/kernel/v${PKG_VERSION/.*/}.x/${PKG_NAME}-${PKG_VERSION}.tar.xz"
    PKG_PATCH_DIRS+=" 7.0"
    ;;
  RK3399)
    PKG_VERSION="6.18.54"
    PKG_SHA256="9df30b02dd8102bbd0be52556288ef6889ddbe7f1ddb96fbf847d0becf3eacac"
    PKG_URL="https://www.kernel.org/pub/linux/kernel/v${PKG_VERSION/.*/}.x/${PKG_NAME}-${PKG_VERSION}.tar.xz"
    ;;
esac

PKG_KERNEL_CFG_FILE=$(kernel_config_path) || die

if [ -n "${KERNEL_TOOLCHAIN}" ]; then
  PKG_DEPENDS_TARGET+=" gcc-${KERNEL_TOOLCHAIN}:host"
  HEADERS_ARCH=${TARGET_ARCH}
else
  PKG_DEPENDS_TARGET+=" toolchain"
fi

if [ "${PKG_BUILD_PERF}" != "no" ] && grep -q ^CONFIG_PERF_EVENTS= ${PKG_KERNEL_CFG_FILE}; then
  PKG_BUILD_PERF="yes"
  PKG_DEPENDS_TARGET+=" binutils elfutils libunwind zlib openssl"
fi

if [[ "${TARGET_ARCH}" =~ i*86|x86_64 ]]; then
  PKG_DEPENDS_TARGET+=" elfutils:host pciutils"
  PKG_DEPENDS_UNPACK+=" intel-ucode kernel-firmware"
fi

# Ensure that the dependencies of initramfs:target are built correctly, but
# we don't want to add initramfs:target as a direct dependency as we install
# this "manually" from within linux:target
for pkg in $(get_pkg_variable initramfs PKG_DEPENDS_TARGET); do
  ! listcontains "${PKG_DEPENDS_TARGET}" "${pkg}" && PKG_DEPENDS_TARGET+=" ${pkg}" || true
done

if [ "${DEVICE}" = "RK3326" -o "${DEVICE}" = "RK3566" ]; then
  PKG_DEPENDS_UNPACK+=" generic-dsi"
elif [ "${DEVICE}" = "SM8250" -o "${DEVICE}" = "H700" -o "${DEVICE}" = "SM8650" -o "${DEVICE}" = "SM8750" -o "${DEVICE}" = "SDM845" ]; then
  PKG_DEPENDS_UNPACK+=" kernel-firmware"
fi

# SM8650/SM8750 build device-specific firmware blobs into the kernel, so the
# extra-firmware package must be unpacked before the kernel is built.
if [ "${DEVICE}" = "SM8650" -o "${DEVICE}" = "SM8750" ]; then
  PKG_DEPENDS_UNPACK+=" extra-firmware"
fi

# A built-in cfg80211 needs regulatory.db inside the kernel image (see
# pre_make_target), so unpack wireless-regdb before the kernel is built.
if grep -q '^CONFIG_CFG80211=y' ${PKG_KERNEL_CFG_FILE}; then
  PKG_DEPENDS_UNPACK+=" wireless-regdb"
fi

post_patch() {
  # linux was already built and its build dir autoremoved - prepare it again for kernel packages
  if [ -d ${PKG_INSTALL}/.image ]; then
    cp -p ${PKG_INSTALL}/.image/.config ${PKG_BUILD}
    kernel_make -C ${PKG_BUILD} prepare

    # restore the required Module.symvers from an earlier build
    cp -p ${PKG_INSTALL}/.image/Module.symvers ${PKG_BUILD}
  fi

  if [ "${DEVICE}" = "RK3326" -o "${DEVICE}" = "RK3566" -o "${DEVICE}" = "RK3576" ]; then
    cp -v $(get_pkg_directory generic-dsi)/sources/panel-generic-dsi.c ${PKG_BUILD}/drivers/gpu/drm/panel/
    echo "obj-y" += panel-generic-dsi.o >> ${PKG_BUILD}/drivers/gpu/drm/panel/Makefile
  fi

  DTS_SOURCE_DIR="${PROJECT_DIR}/${PROJECT}/devices/${DEVICE}/linux/dts"
  if [ -d "${DTS_SOURCE_DIR}" ]; then
    rsync -av "${DTS_SOURCE_DIR}/" ${PKG_BUILD}/arch/arm64/boot/dts/
  fi
}

make_init() {
 : # reuse make_target()
}

makeinstall_init() {
  :
}

make_host() {
  :
}

makeinstall_host() {
  make \
    ARCH=${HEADERS_ARCH:-${TARGET_KERNEL_ARCH}} \
    HOSTCC="${TOOLCHAIN}/bin/host-gcc" \
    HOSTCXX="${TOOLCHAIN}/bin/host-g++" \
    HOSTCFLAGS="${HOST_CFLAGS}" \
    HOSTCXXFLAGS="${HOST_CXXFLAGS}" \
    HOSTLDFLAGS="${HOST_LDFLAGS}" \
    INSTALL_HDR_PATH=dest \
    headers_install
  mkdir -p ${SYSROOT_PREFIX}/usr/include
    cp -R dest/include/* ${SYSROOT_PREFIX}/usr/include
}

pre_make_target() {
  ( cd ${ROOT}
    rm -rf ${BUILD}/initramfs
    rm -f ${STAMPS_INSTALL}/initramfs/install_target ${STAMPS_INSTALL}/*/install_init
    ${SCRIPTS}/install initramfs
  )
  pkg_lock_status "ACTIVE" "linux:target" "build"

  cp ${PKG_KERNEL_CFG_FILE} ${PKG_BUILD}/.config

  # set initramfs source
  ${PKG_BUILD}/scripts/config --set-str CONFIG_INITRAMFS_SOURCE "$(kernel_initramfs_confs) ${BUILD}/initramfs"

  # set default hostname based on ${DISTRONAME}
  ${PKG_BUILD}/scripts/config --set-str CONFIG_DEFAULT_HOSTNAME "${DISTRONAME}"

  # disable swap support if not enabled
  if [ ! "${SWAP_SUPPORT}" = yes ]; then
    ${PKG_BUILD}/scripts/config --disable CONFIG_SWAP
  fi

  # disable nfs support if not enabled
  if [ "${NFS_SUPPORT}" = no ]; then
    ${PKG_BUILD}/scripts/config --disable CONFIG_NFS_FS
  fi

  # disable cifs support if not enabled
  if [ ! "${SAMBA_SUPPORT}" = yes ]; then
    ${PKG_BUILD}/scripts/config --disable CONFIG_CIFS
  fi

  # disable iscsi support if not enabled
  if [ ! "${ISCSI_SUPPORT}" = yes ]; then
    ${PKG_BUILD}/scripts/config --disable CONFIG_SCSI_ISCSI_ATTRS
    ${PKG_BUILD}/scripts/config --disable CONFIG_ISCSI_TCP
    ${PKG_BUILD}/scripts/config --disable CONFIG_ISCSI_BOOT_SYSFS
    ${PKG_BUILD}/scripts/config --disable CONFIG_ISCSI_IBFT_FIND
    ${PKG_BUILD}/scripts/config --disable CONFIG_ISCSI_IBFT
  fi

  # disable lima/panfrost if libmali is configured
  if [ "${OPENGLES}" = "libmali" ]; then
    ${PKG_BUILD}/scripts/config --disable CONFIG_DRM_LIMA
    ${PKG_BUILD}/scripts/config --disable CONFIG_DRM_PANFROST
  fi

  # disable wireguard support if not enabled
  if [ ! "${WIREGUARD_SUPPORT}" = yes ]; then
    ${PKG_BUILD}/scripts/config --disable CONFIG_WIREGUARD
  fi

  if [[ "${TARGET_ARCH}" =~ i*86|x86_64 ]]; then
    # copy some extra firmware to linux tree
    mkdir -p ${PKG_BUILD}/external-firmware
      cp -a $(get_build_dir kernel-firmware)/.copied-firmware/{amdgpu,amd-ucode,i915,radeon,e100,rtl_nic} ${PKG_BUILD}/external-firmware

    cp -a $(get_build_dir intel-ucode)/intel-ucode ${PKG_BUILD}/external-firmware

    FW_LIST="$(find ${PKG_BUILD}/external-firmware \( -type f -o -type l \) \( -iname '*.bin' -o -iname '*.fw' -o -path '*/intel-ucode/*' \) | sed 's|.*external-firmware/||' | sort | xargs)"

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE "${FW_LIST}"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  elif [ "${TARGET_ARCH}" = "aarch64" -a "${DEVICE}" = "SM8250" ]; then
    mkdir -p ${PKG_BUILD}/external-firmware/qcom/sm8250
    mkdir -p ${PKG_BUILD}/external-firmware/qcom/vpu-1.0
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/a650_gmu.bin ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/a650_sqe.fw ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8250/a650_zap.mbn ${PKG_BUILD}/external-firmware/qcom/sm8250
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8250/adsp.mbn ${PKG_BUILD}/external-firmware/qcom/sm8250
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8250/cdsp.mbn ${PKG_BUILD}/external-firmware/qcom/sm8250
      cp $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8250/Thundercomm/RB5/* $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8250/
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8250/slpi.mbn ${PKG_BUILD}/external-firmware/qcom/sm8250

    FW_LIST="$(find ${PKG_BUILD}/external-firmware -type f | sed 's|.*external-firmware/||' | sort | xargs)"

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE "${FW_LIST}"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  elif [ "${TARGET_ARCH}" = "aarch64" -a "${DEVICE}" = "SDM845" ]; then
    mkdir -p ${PKG_BUILD}/external-firmware/qcom/sdm845
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/a630_gmu.bin ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/a630_sqe.fw ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sdm845/a630_zap.mbn ${PKG_BUILD}/external-firmware/qcom/sdm845
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sdm845/mba.mbn ${PKG_BUILD}/external-firmware/qcom/sdm845
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sdm845/modem.mbn ${PKG_BUILD}/external-firmware/qcom/sdm845
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sdm845/adsp.mbn ${PKG_BUILD}/external-firmware/qcom/sdm845
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sdm845/cdsp.mbn ${PKG_BUILD}/external-firmware/qcom/sdm845

    FW_LIST="$(find ${PKG_BUILD}/external-firmware -type f | sed 's|.*external-firmware/||' | sort | xargs)"

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE "${FW_LIST}"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  elif [ "${TARGET_ARCH}" = "aarch64" -a "${DEVICE}" = "H700" ]; then
    mkdir -p ${PKG_BUILD}/external-firmware/rtl_bt
    mkdir -p ${PKG_BUILD}/external-firmware/rtw88
    mkdir -p ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/rtl_bt/rtl8821cs_config.bin ${PKG_BUILD}/external-firmware/rtl_bt
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/rtl_bt/rtl8821cs_fw.bin ${PKG_BUILD}/external-firmware/rtl_bt
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/rtw88/rtw8821c_fw.bin ${PKG_BUILD}/external-firmware/rtw88
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg28xx-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg34xx-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg34xx-sp-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg34xx-sp-v2-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg35xx-plus-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg35xx-plus-rev6-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg35xx-sp-v2-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg40xx-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rg40xx-v2-panel.panel ${PKG_BUILD}/external-firmware/panels
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/panels/anbernic,rgcubexx-panel.panel ${PKG_BUILD}/external-firmware/panels

    FW_LIST="$(find ${PKG_BUILD}/external-firmware -type f | sed 's|.*external-firmware/||' | sort | xargs)"

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE "${FW_LIST}"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  elif [ "${TARGET_ARCH}" = "aarch64" -a "${DEVICE}" = "SM8650" ]; then
    mkdir -p ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/gen70900_aqe.fw ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/gen70900_sqe.fw ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/gmu_gen70900.bin ${PKG_BUILD}/external-firmware/qcom
    mkdir -p ${PKG_BUILD}/external-firmware/qcom/sm8650/ayaneo/ps2
      cp -Lv $(get_build_dir extra-firmware)/SM8650/qcom/sm8650/ayaneo/ps2/gen70900_zap.mbn ${PKG_BUILD}/external-firmware/qcom/sm8650/ayaneo/ps2

    FW_LIST="$(find ${PKG_BUILD}/external-firmware -type f | sed 's|.*external-firmware/||' | sort | xargs)"

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE "${FW_LIST}"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  elif [ "${TARGET_ARCH}" = "aarch64" -a "${DEVICE}" = "SM8750" ]; then
    mkdir -p ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/gen80000_aqe.fw ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/gen80000_sqe.fw ${PKG_BUILD}/external-firmware/qcom
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/gen80000_gmu.bin ${PKG_BUILD}/external-firmware/qcom

    mkdir -p ${PKG_BUILD}/external-firmware/qcom/sm8750
      cp -Lv $(get_build_dir kernel-firmware)/.copied-firmware/qcom/sm8750/gen80000_zap.mbn ${PKG_BUILD}/external-firmware/qcom/sm8750

    # KONKR Pocket FIT Elite: AW88261 speaker-amp ACF (vendor cal/profile blob,
    # extracted from the stock Android image). The aw88261 driver requests the
    # blob; the amp nodes point at it with firmware-name. Built-in so the codec
    # probe never depends on the rootfs firmware overlay.
    mkdir -p ${PKG_BUILD}/external-firmware/qcom/sm8750/konkr/pfe
      cp -Lv $(get_build_dir extra-firmware)/SM8750/qcom/sm8750/konkr/pfe/aw88261_acf.bin ${PKG_BUILD}/external-firmware/qcom/sm8750/konkr/pfe

    # KONKR Pocket FIT Elite: QUAT-MI2S audio topology (the AYN tplg with its
    # MI2S backend retargeted SECONDARY->QUATERNARY — the konkr's speaker amps
    # are on QUATERNARY MI2S). Built-in firmware is searched before the rootfs,
    # so this also overrides any stale copy in the SYSTEM overlay.
      cp -Lv $(get_build_dir extra-firmware)/SM8750/qcom/sm8750/SM8750-KONKR-tplg.bin ${PKG_BUILD}/external-firmware/qcom/sm8750

    FW_LIST="$(find ${PKG_BUILD}/external-firmware -type f | sed 's|.*external-firmware/||' | sort | xargs)"

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE "${FW_LIST}"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  fi

  # cfg80211 requests regulatory.db as soon as it initialises. Built in (=y on
  # every device but AMD64) that is during kernel init, while /usr/lib/firmware
  # is still a dangling symlink to the kernel-overlay tmpfs that
  # kernel-overlays-setup only populates later (scripts/image) - so the request
  # fails with -ENOENT, the failure is cached, and the radio stays in domain 00
  # with 5 GHz no-IR. Build the db into the kernel instead. The .p7s signature
  # goes with it because CONFIG_CFG80211_REQUIRE_SIGNED_REGDB is set. Appends to
  # whatever the per-device blocks above already listed (~7 KB in the image).
  if grep -q '^CONFIG_CFG80211=y' ${PKG_BUILD}/.config; then
    mkdir -p ${PKG_BUILD}/external-firmware
      cp -Lv $(get_build_dir wireless-regdb)/regulatory.db ${PKG_BUILD}/external-firmware
      cp -Lv $(get_build_dir wireless-regdb)/regulatory.db.p7s ${PKG_BUILD}/external-firmware

    FW_LIST="$(${PKG_BUILD}/scripts/config --state CONFIG_EXTRA_FIRMWARE)"
    [ "${FW_LIST}" = "undef" ] && FW_LIST=""

    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE \
      "$(echo ${FW_LIST} regulatory.db regulatory.db.p7s | xargs)"
    ${PKG_BUILD}/scripts/config --set-str CONFIG_EXTRA_FIRMWARE_DIR "external-firmware"
  fi

  kernel_make listnewconfig
  if [ "${INTERACTIVE_CONFIG}" = "yes" ]; then
    # manually answer .config changes
    kernel_make oldconfig
  elif [ "${INTERACTIVE_CONFIG}" = "menuconfig" ]; then
    # manually answer .config changes
    kernel_make menuconfig
  else
    # accept default answers for .config changes
    yes "" | kernel_make oldconfig > /dev/null
  fi

  if [ -f "${DISTRO_DIR}/${DISTRO}/kernel_options" ]; then
    while read OPTION; do
      [ -z "${OPTION}" -o -n "$(echo "${OPTION}" | grep '^#')" ] && continue

      if [ "${OPTION##*=}" == "n" -a "$(${PKG_BUILD}/scripts/config --state ${OPTION%%=*})" == "undef" ]; then
        continue
      fi

      if [ "$(${PKG_BUILD}/scripts/config --state ${OPTION%%=*})" != "$(echo ${OPTION##*=} | tr -d '"')" ]; then
        MISSING_KERNEL_OPTIONS+="\t${OPTION}\n"
      fi
    done < ${DISTRO_DIR}/${DISTRO}/kernel_options

    if [ -n "${MISSING_KERNEL_OPTIONS}" ]; then
      print_color CLR_WARNING "LINUX: kernel options not correct: \n${MISSING_KERNEL_OPTIONS%%}\nPlease run ./tools/check_kernel_config\n"
    fi
  fi
}

make_target() {
  DTC_FLAGS=-@ kernel_make ${KERNEL_TARGET} ${KERNEL_MAKE_EXTRACMD} modules

  if [ "${PKG_BUILD_PERF}" = "yes" ]; then
    ( cd tools/perf

      # arch specific perf build args
      case "${TARGET_ARCH}" in
        x86_64|i*86)
          PERF_BUILD_ARGS="ARCH=x86"
          ;;
        aarch64)
          PERF_BUILD_ARGS="ARCH=arm64"
          ;;
        *)
          PERF_BUILD_ARGS="ARCH=${TARGET_ARCH}"
          ;;
      esac

      [[ "${DEVICE}" != "RK3588" ]] && export BUILD_BPF_SKEL=0

      WERROR=0 \
      NO_LIBPERL=1 \
      NO_LIBPYTHON=1 \
      NO_SLANG=1 \
      NO_GTK2=1 \
      NO_LIBNUMA=1 \
      NO_LIBAUDIT=1 \
      NO_LIBTRACEEVENT=1 \
      NO_LZMA=1 \
      NO_SDT=1 \
      NO_LIBDEBUGINFOD=1 \
      NO_JVMTI=1 \
      NO_LIBLLVM=1 \
      NO_LIBPFM4=1 \
      NO_LIBBABELTRACE=1 \
      NO_CAPSTONE=1 \
      NO_RUST=1 \
      CROSS_COMPILE="${TARGET_PREFIX}" \
      JOBS="${CONCURRENCY_MAKE_LEVEL}" \
      EXTRA_CFLAGS="-g -O2 -Wno-error=discarded-qualifiers" \
        make ${PERF_BUILD_ARGS}
      mkdir -p ${INSTALL}/usr/bin
        cp perf ${INSTALL}/usr/bin
    )
  fi
}

makeinstall_target() {
  mkdir -p ${INSTALL}/.image
  cp -p arch/${TARGET_KERNEL_ARCH}/boot/${KERNEL_TARGET} System.map .config Module.symvers ${INSTALL}/.image/

  kernel_make INSTALL_MOD_PATH=${INSTALL}/$(get_kernel_overlay_dir) modules_install
  rm -f ${INSTALL}/$(get_kernel_overlay_dir)/lib/modules/*/build
  rm -f ${INSTALL}/$(get_kernel_overlay_dir)/lib/modules/*/source

  if [ "${BOOTLOADER}" = "arm-efi" ]; then
    mkdir -p ${INSTALL}/usr/share/bootloader/dtbs
    for dtb in arch/${TARGET_KERNEL_ARCH}/boot/dts/**/*.dtb; do
      if [ -f ${dtb} ]; then
        cp -v ${dtb} ${INSTALL}/usr/share/bootloader/dtbs
      fi
    done
  fi

  if [ "${BOOTLOADER}" = "u-boot" ]; then
    mkdir -p ${INSTALL}/usr/share/bootloader
    for dtb in arch/${TARGET_KERNEL_ARCH}/boot/dts/**/*.dtb; do
      if [ -f ${dtb} ]; then
        if [ "${DEVICE}" = "H700" -o "${DEVICE}" = "RK3326" -o "${DEVICE}" = "RK3399" -o "${DEVICE}" = "RK3566" -o "${DEVICE}" = "RK3576" -o "${DEVICE}" = "RK3588" ]; then
          mkdir -p ${INSTALL}/usr/share/bootloader/device_trees
          cp -v ${dtb} ${INSTALL}/usr/share/bootloader/device_trees
        else
          cp -v ${dtb} ${INSTALL}/usr/share/bootloader
        fi
      fi
    done
  fi
}
