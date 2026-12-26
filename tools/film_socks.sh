#!/usr/bin/env bash
# The power of each sock in the real game (scripts/art/sock_film.gd), the socks in parallel.
#   tools/film_socks.sh DIR [--moments=1,2.5] [sock ...]      pictures (SHOT_SIZE=844x390 = a phone)
#   FILM=OUT.mp4 tools/film_socks.sh DIR [--seconds=10]        one clip with sound, 10 s per sock
# A list of moments of one sock: --moments=bebe:1.7,1.9
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
OUT="$(mkdir -p "$1" && cd "$1" && pwd)"
shift
SIZE="${SHOT_SIZE:-1688x780}"
SOCKS=()
REST=()
declare -A OWN
for arg in "$@"; do
	if [[ "$arg" == --moments=*:* ]]; then
		pair="${arg#--moments=}"
		OWN[${pair%%:*}]="--moments=${pair#*:}"
	elif [[ "$arg" == --* ]]; then REST+=("$arg"); else SOCKS+=("$arg"); fi
done
[[ ${#SOCKS[@]} -gt 0 ]] || SOCKS=(bebe jaci general ibere)

roll() {
	local sock="$1"
	local command=("$GODOT" --path "$ROOT_DIR" --rendering-driver opengl3 --audio-driver Dummy --resolution "$SIZE")
	if [[ -n "${FILM:-}" ]]; then
		command+=(--fixed-fps 30 --write-movie "$OUT/$sock.avi" res://scenes/art/sock_film.tscn -- --film)
	else
		command+=(--fixed-fps 60 res://scenes/art/sock_film.tscn --)
	fi
	xvfb-run -a -s "-screen 0 ${SIZE}x24" timeout 580 "${command[@]}" "--guardian=$sock" --touch "--out=$OUT" ${REST[@]+"${REST[@]}"} ${OWN[$sock]:-} > "$OUT/$sock.log" 2>&1 || echo "FALHOU $sock"
	grep -E "^\[film\]|ERROR|WARNING|   at:" "$OUT/$sock.log" | grep -v "V-Sync" | sort -u || true
}

for sock in "${SOCKS[@]}"; do roll "$sock" & done
wait
if [[ -n "${FILM:-}" ]]; then
	: > "$OUT/list.txt"
	for sock in "${SOCKS[@]}"; do
		ffmpeg -loglevel error -y -i "$OUT/$sock.avi" -c:v libx264 -crf 23 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 160k -ar 44100 "$OUT/$sock.mp4"
		rm "$OUT/$sock.avi"
		echo "file '$OUT/$sock.mp4'" >> "$OUT/list.txt"
	done
	ffmpeg -loglevel error -y -f concat -safe 0 -i "$OUT/list.txt" -c copy -movflags +faststart "$FILM"
	echo "VÍDEO OK: $FILM"
fi
