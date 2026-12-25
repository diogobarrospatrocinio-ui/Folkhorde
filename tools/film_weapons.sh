#!/usr/bin/env bash
# The weapons in the real game (scripts/art/weapon_film.gd).
#   tools/film_weapons.sh DIR --set=tesoura:4 --set=cabide:1,geleca:2 [--moments=0.05,0.3 ...]
#     pictures: one process per group of three sets, in parallel (SHOT_SIZE=844x390 = a phone)
#   FILM=OUT.mp4 tools/film_weapons.sh DIR --seconds=2.5 --set=... --set=...
#     one clip with sound, every set after the other
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
OUT="$(mkdir -p "$1" && cd "$1" && pwd)"
shift
SIZE="${SHOT_SIZE:-1688x780}"
SETS=()
REST=()
for arg in "$@"; do
	if [[ "$arg" == --set=* ]]; then SETS+=("$arg"); else REST+=("$arg"); fi
done

roll() {
	local name="$1"
	shift
	local command=("$GODOT" --path "$ROOT_DIR" --rendering-driver opengl3 --audio-driver Dummy --resolution "$SIZE")
	if [[ -n "${FILM:-}" ]]; then
		command+=(--fixed-fps 30 --write-movie "$OUT/$name.avi" res://scenes/art/weapon_film.tscn -- --film)
	else
		command+=(--fixed-fps 60 res://scenes/art/weapon_film.tscn --)
	fi
	xvfb-run -a -s "-screen 0 ${SIZE}x24" timeout 280 "${command[@]}" "--out=$OUT" "${REST[@]}" "$@" > "$OUT/$name.log" 2>&1 || echo "FALHOU $name"
	grep -E "^\[film\]|ERROR|WARNING|   at:" "$OUT/$name.log" | grep -v "V-Sync" | sort -u || true
}

GROUPS_OF=$(( (${#SETS[@]} + 3) / 4 ))
number=0
for ((k = 0; k < ${#SETS[@]}; k += GROUPS_OF)); do
	number=$((number + 1))
	roll "part$number" "${SETS[@]:k:GROUPS_OF}" &
done
wait
if [[ -n "${FILM:-}" ]]; then
	: > "$OUT/list.txt"
	for ((k = 1; k <= number; k++)); do
		ffmpeg -loglevel error -y -i "$OUT/part$k.avi" -c:v libx264 -crf 23 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 160k -ar 44100 "$OUT/part$k.mp4"
		rm "$OUT/part$k.avi"
		echo "file '$OUT/part$k.mp4'" >> "$OUT/list.txt"
	done
	ffmpeg -loglevel error -y -f concat -safe 0 -i "$OUT/list.txt" -c copy -movflags +faststart "$FILM"
	echo "VÍDEO OK: $FILM"
fi
