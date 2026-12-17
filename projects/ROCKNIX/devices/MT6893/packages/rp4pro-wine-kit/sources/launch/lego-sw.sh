#!/bin/sh
# lego-sw launcher (RP4-90 pattern, research/windows-games.md). Tests: winerun.sh TAG SECS SHOTS DIR -- this script.
GAME_DIR=/storage/winegames/lego-sw
. ${RP4_WINE_KIT:-/usr/share/rp4pro-wine}/common.sh
# GAME_NATIVE="d3dx9_35" comes from gog-launch.env: Wine's builtin d3dx9_35 HLSL compiler renders the game all black.
# The game takes the DualSense as a DirectInput "Wireless Controller" with no default buttons and opens its control
# setup. lego-sw-Mappings.dat is that setup done once (keyed by the pad's VID/PID): sticks, face buttons, L1/R1,
# Options = start, right stick = look, d-pad = menu directions. Seed it when the prefix has none.
M="$WINEPREFIX/drive_c/users/${USER:-root}/AppData/Local/LucasArts/LEGO Star Wars - The Complete Saga"
[ -f "$M/Mappings.dat" ] || { mkdir -p "$M"; cp "$KIT/launch/lego-sw-Mappings.dat" "$M/Mappings.dat"; }
run_game "$@"
