#!/bin/sh
# tomb-raider launcher (RP4-90 pattern, research/windows-games.md). Tests: winerun.sh TAG SECS SHOTS DIR -- this script.
GAME_DIR=/storage/winegames/tomb-raider
. ${RP4_WINE_KIT:-/usr/share/rp4pro-wine}/common.sh
# Tree unpacked before gog-unpack.py existed: no gog-launch.env, so the play task is set here.
GAME_EXE=TombRaider.exe GAME_ARCH=x32
run_game "$@"
