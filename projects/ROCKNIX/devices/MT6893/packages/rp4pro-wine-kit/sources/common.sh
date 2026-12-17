# common.sh: Windows game launcher kit (RP4-90, MT6893 image; source research/windows-games.md in the rp4pro repo).
# A game script sets GAME_DIR, sources this file, sets any per-game overrides, then calls run_game "$@".
# Kit: ${RP4_WINE_KIT:-/usr/share/rp4pro-wine} (this file, launch/<slug>.sh, dxvk-3.2.1/{x32,x64}).
# Wine is not in the image yet: RP4_WINE (default /storage/winetest/wine-11.0-wow64, the image's Wine 11.0 as a
# pure-WoW64 copy) and RP4_BOX64_LIBS (default /storage/winetest/box64libs/usr/lib/box64-x86_64-linux-gnu, Box64's
# x86 libs bundle) must exist; the launcher stops with a message if they do not.
# Loaded from GAME_DIR/gog-launch.env if present (written by gog-unpack.py):
#   GAME_EXE (relative to GAME_DIR), GAME_ARGS, GAME_WORKDIR, GAME_ARCH (x32|x64),
#   GAME_NATIVE (Microsoft DLLs next to the exe that must load native, e.g. "d3dx9_35").
# Overrides: GAME_API=dxvk (default) | wined3d, DXVK_VER (default 3.2.1), WINEPREFIX (default
#   /storage/winetest/prefix-w64), any env (BOX64_*, WINE_CPU_TOPOLOGY ...), GAME_DESKTOP=WxH: run inside a Wine
#   virtual desktop of that size (fullscreen on the bare XWayland output only offers 1334x750 in landscape),
#   GAME_TESS=1: turn on Valkyrie's tessellation (PANVK_DEBUG=tess; off by default). DXVK then offers D3D11 feature
#   level 11_0 instead of 10_1. Tessellation is compute-emulated and slow (Heaven with it ~1 fps): only for a game
#   that needs FL 11_0 to start at all.
# Box64: BOX64_MMAP32=0 for Wine comes from /etc/box64.box64rc (RP4-96); rc files beat the environment, so to change
#   it use a [wine] section in /storage/.box64rc.
# Defaults applied every launch (each is a no-op once done):
#   1. Wine locale: LANG / LC_ALL default to en_US.UTF-8 (games pick their language from it; empty LANG gave
#      Tomb Raider a Czech UI).
#   2. Prefix defaults (stamp .rp4-defaults-2): winebus DisableHidraw=1 (the pad shows up as XInput, not as a raw
#      PS5 HID device); AeDebug Debugger empty and WineDbg ShowCrashDialog=0 (a crash ends the game instead of
#      waiting on a debugger: Box64 does not start winedbg).
#   3. GAME_DIR/gog-registry.reg and <slug>.reg (/storage/winegames/launch first, then the kit) imported once each,
#      again when the file changes.
#   4. DXVK DLLs next to the exe with n,b overrides, or none of them for WineD3D.
#   5. GAME_NATIVE DLLs load native first (n,b).
KIT=${RP4_WINE_KIT:-/usr/share/rp4pro-wine}
U=/storage/winegames/launch
RP4_WINE=${RP4_WINE:-/storage/winetest/wine-11.0-wow64}
RP4_BOX64_LIBS=${RP4_BOX64_LIBS:-/storage/winetest/box64libs/usr/lib/box64-x86_64-linux-gnu}
WINE=$RP4_WINE/bin/wine
if [ ! -x "$WINE" ]; then
  echo "rp4pro-wine: no Wine at $RP4_WINE (bin/wine). Wine is not in the image yet: unpack it there or set RP4_WINE." >&2
  exit 1
fi
if [ ! -d "$RP4_BOX64_LIBS" ]; then
  echo "rp4pro-wine: no Box64 x86 libs at $RP4_BOX64_LIBS. Unpack box64-bundle-x86-libs there or set RP4_BOX64_LIBS." >&2
  exit 1
fi
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/var/run/0-runtime-dir} WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1}
export DISPLAY=${DISPLAY:-:0} DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-unix:path=/var/run/0-runtime-dir/bus}
export BOX64_LD_LIBRARY_PATH=$RP4_BOX64_LIBS BOX64_LOG=${BOX64_LOG:-0} BOX64_NOBANNER=1
export WINEPREFIX=${WINEPREFIX:-/storage/winetest/prefix-w64}
export WINEDEBUG=${WINEDEBUG:--all}
export LANG=${LANG:-en_US.UTF-8} LC_ALL=${LC_ALL:-en_US.UTF-8}
GAME_SLUG=${GAME_SLUG:-$(basename "$0" .sh)}
[ -f "$GAME_DIR/gog-launch.env" ] && . "$GAME_DIR/gog-launch.env"
GAME_API=${GAME_API:-dxvk}

_wineq() { box64 "$WINE" "$@" >/dev/null 2>&1; }
_winpath() { echo "Z:$1" | tr / '\\'; }

prefix_defaults() {
  S=$WINEPREFIX/.rp4-defaults-2
  [ -f "$S" ] && return 0
  A='Software\Microsoft\Windows NT\CurrentVersion\AeDebug'
  _wineq reg add 'HKLM\System\CurrentControlSet\Services\winebus' /v DisableHidraw /t REG_DWORD /d 1 /f &&
  _wineq reg add "HKLM\\$A" /v Debugger /t REG_SZ /d '' /f &&
  _wineq reg add "HKLM\\$A" /v Auto /t REG_SZ /d 0 /f &&
  _wineq reg add "HKLM\\Software\\Wow6432Node\\Microsoft\\Windows NT\\CurrentVersion\\AeDebug" /v Debugger /t REG_SZ /d '' /f &&
  _wineq reg add 'HKCU\Software\Wine\WineDbg' /v ShowCrashDialog /t REG_DWORD /d 0 /f &&
  touch "$S"
}

_import_once() {  # _import_once REGFILE STAMP: regedit the file unless the stamp is newer
  [ -f "$1" ] || return 0
  [ -f "$2" ] && [ ! "$1" -nt "$2" ] && return 0
  echo "importing $1"; _wineq regedit /S "$(_winpath "$1")" && touch "$2"
}

game_registry() {
  _import_once "$GAME_DIR/gog-registry.reg" "$GAME_DIR/.gog-registry.done"     # from goggame-*.script
  R="$U/$GAME_SLUG.reg"; [ -f "$R" ] || R="$KIT/launch/$GAME_SLUG.reg"
  _import_once "$R" "$WINEPREFIX/.rp4-$GAME_SLUG-reg.done"                       # per-game Wine settings
}

_dxvk_on() {  # _dxvk_on VER ARCH DIR: copy DXVK's DLLs next to the exe, list them in DIR/.dxvk
  src=$KIT/dxvk-$1/$2; [ -d "$src" ] || src=/storage/winetest/dxvk-$1/$2
  [ -d "$src" ] || { echo "rp4pro-wine: no DXVK $1 $2 in $KIT or /storage/winetest" >&2; return 1; }
  for f in "$src"/*.dll; do cp "$f" "$3/" && basename "$f" >> "$3/.dxvk"; done
  echo "dxvk $1 $2 -> $3"
}

_dxvk_off() {
  [ -f "$1/.dxvk" ] || return 0
  for f in $(cat "$1/.dxvk"); do rm -f "$1/$f"; done; rm -f "$1/.dxvk"
}

dxvk_setup() {
  D=$(dirname "$GAME_DIR/$GAME_EXE")
  case $GAME_API in
  dxvk)
    if [ ! -f "$D/.dxvk" ]; then
      case $GAME_ARCH in x32|x64) ;; *) echo "GAME_ARCH unknown: set x32 or x64"; return 1;; esac
      _dxvk_on "${DXVK_VER:-3.2.1}" "$GAME_ARCH" "$D" || return 1
    fi
    O="mscoree,mshtml=;d3d8,d3d9,d3d10core,d3d11,dxgi=n,b";;
  wined3d)
    _dxvk_off "$D"
    O="mscoree,mshtml=;d3d8,d3d9,d3d10core,d3d11,dxgi=b";;
  esac
  for n in $GAME_NATIVE; do O="$O;$n=n,b"; done
  export WINEDLLOVERRIDES="$O"
}

run_game() {
  [ -n "$GAME_EXE" ] || { echo "GAME_EXE not set"; return 1; }
  [ -d "$GAME_DIR" ] || { echo "rp4pro-wine: game not found at $GAME_DIR" >&2; return 1; }
  prefix_defaults; game_registry; dxvk_setup || return 1
  [ "${GAME_TESS:-0}" = 1 ] && export PANVK_DEBUG="${PANVK_DEBUG:+$PANVK_DEBUG,}tess"
  cd "$GAME_DIR/${GAME_WORKDIR:-$(dirname "$GAME_EXE")}" || return 1
  echo "launch $GAME_EXE $GAME_ARGS $* api=$GAME_API arch=$GAME_ARCH tess=${GAME_TESS:-0} LANG=$LANG wine=$RP4_WINE"
  if [ -n "$GAME_DESKTOP" ]; then
    exec box64 "$WINE" explorer /desktop=$GAME_SLUG,$GAME_DESKTOP "$GAME_DIR/$GAME_EXE" $GAME_ARGS "$@"
  fi
  exec box64 "$WINE" "$GAME_DIR/$GAME_EXE" $GAME_ARGS "$@"
}
