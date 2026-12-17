#!/bin/sh
# flatout launcher (RP4-90 pattern, research/windows-games.md). Tests: winerun.sh TAG SECS SHOTS DIR -- this script.
GAME_DIR=/storage/winegames/flatout/app
. ${RP4_WINE_KIT:-/usr/share/rp4pro-wine}/common.sh
# FlatOut clamps its 1024x768 DXT1 splash/menu images to the screen height; 750 is not a multiple of 4, so
# CreateTexture fails and the game dereferences the NULL texture (crash at 004F15C2). The bare XWayland output only
# offers 1334x750 in landscape, so run in a virtual desktop and pick 1280x720 in the game's settings dialog.
GAME_DESKTOP=1334x750
run_game "$@"
