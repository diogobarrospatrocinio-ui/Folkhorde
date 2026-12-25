#!/usr/bin/env bash
# Readability pictures of the real game (see scripts/art/scene_shots.gd).
# SHOT_SIZE=1600x740 changes the size of the picture (a phone, with --touch).
#   tools/screenshots.sh DIR [options of scene_shots.gd: --wave=8 --allies=100 --enemies=150 ...]
# Without options it takes the three pictures of Etapa 7 (waves 1, 8 and 15), in parallel.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
OUT="$(mkdir -p "$1" && cd "$1" && pwd)"
shift

shoot() {
	local command=("$GODOT" --path "$ROOT_DIR" --rendering-driver opengl3 --audio-driver Dummy --resolution "${SHOT_SIZE:-1600x900}" --fixed-fps 30 res://scenes/art/scene_shots.tscn -- "--out=$OUT" "$@")
	if [[ "$(uname -s)" == "Linux" && -z "${DISPLAY:-}" ]]; then
		command=(xvfb-run -a -s "-screen 0 ${SHOT_SIZE:-1600x900}x24" "${command[@]}")
	fi
	timeout 100 "${command[@]}" 2>&1 | grep -E "^\[shots\]|ERROR|WARNING|   at:" | grep -v "V-Sync" || true
}

if [[ $# -gt 0 ]]; then
	shoot "$@"
else
	shoot --wave=1 --allies=9 --enemies=35 --times=1,3 &
	shoot --wave=8 --allies=100 --enemies=150 --force=220 --times=1,3 &
	shoot --wave=15 --allies=100 --enemies=150 --force=500 --mirror --times=1,4 &
	wait
fi
