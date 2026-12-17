#!/bin/sh
# @SLUG@ launcher (RP4-90 pattern, research/windows-games.md). Tests: winerun.sh TAG SECS SHOTS DIR -- this script.
GAME_DIR=/storage/winegames/@SLUG@
. ${RP4_WINE_KIT:-/usr/share/rp4pro-wine}/common.sh
# Per-game overrides go here, each with the reason, e.g.:
# GAME_API=wined3d
# GAME_TESS=1   # only if the game needs D3D11 feature level 11_0 (tessellation, compute-emulated, slow)
run_game "$@"
