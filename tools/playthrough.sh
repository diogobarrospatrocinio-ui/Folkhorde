#!/usr/bin/env bash
# One whole run on the screen for each sock, through the menus like a player: title,
# clothesline, starting weapon, 15 waves, level-up cards, shop (button by button), end screen
# and Card. The last check before a delivery: any error or warning in a log fails it.
#   tools/playthrough.sh [--out=DIR] [--seed=N] [--seconds=N] [sock ...]
# Socks are the paths of BuildPilot: comum general furada bebe (default: the four, in parallel).
# The robot is invincible, so that every run reaches wave 15 (this checks the game, not the
# balance). --seconds=N stops the run early (a quick test of this script, never the check).
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
OUT=""
SEED=7001
SECONDS_LIMIT=0
SOCKS=()
for arg in "$@"; do
	case "$arg" in
		--out=*) OUT="${arg#--out=}" ;;
		--seed=*) SEED="${arg#--seed=}" ;;
		--seconds=*) SECONDS_LIMIT="${arg#--seconds=}" ;;
		-*) echo "Opção desconhecida: $arg" >&2; exit 2 ;;
		*) SOCKS+=("$arg") ;;
	esac
done
[[ ${#SOCKS[@]} -gt 0 ]] || SOCKS=(comum general furada bebe)
OUT="${OUT:-$(mktemp -d)}"
mkdir -p "$OUT"

play() {
	local sock="$1" raw="$OUT/$1.raw" log="$OUT/$1.log" extra=()
	[[ "$SECONDS_LIMIT" == 0 ]] || extra=("--autoplay-seconds=$SECONDS_LIMIT")
	local command=("$GODOT" --path "$ROOT_DIR" --rendering-driver opengl3 --resolution 640x360 --fixed-fps 20)
	if [[ "$(uname -s)" == "Linux" && -z "${DISPLAY:-}" ]]; then
		command=(xvfb-run -a -s "-screen 0 640x360x24" "${command[@]}" --audio-driver Dummy)
	fi
	local code=0
	timeout 5400 "${command[@]}" res://scenes/main/title.tscn -- --autoplay --autoplay-dodge --autoplay-invincible --no-save \
		--autoplay-unlocks --autoplay-title=1 --autoplay-menu-delay=0.5 --autoplay-waves=0 --autoplay-end=6 --autoplay-report=60 \
		"--path=$sock" "--seed=$SEED" "${extra[@]}" > "$raw" 2>&1 || code=$?
	# Software OpenGL on a virtual display cannot turn V-Sync off (the machine, not the game).
	strip_ansi < "$raw" | grep -v "Could not set V-Sync mode" > "$log" || true
	[[ $code -eq 0 ]] || echo "ERROR: closed with code $code" >> "$log"
	[[ "$SECONDS_LIMIT" != 0 ]] || grep -q "^\[run\] victory=.* wave=15 " "$log" || echo "ERROR: the run did not reach the end of wave 15" >> "$log"
}

for sock in "${SOCKS[@]}"; do
	play "$sock" &
	# The first one leaves the shaders ready: two that write them at once read half a file.
	sleep 6
done
wait
bad=0
for sock in "${SOCKS[@]}"; do
	line="$(grep -oE "victory=\w+| duration=[0-9.]+| wave=[0-9]+| purchases=[0-9]+| level=[0-9]+| guardian=\w+" <<<"$(grep '^\[run\] victory' "$OUT/$sock.log" | tail -n 1)" | tr '\n' ' ' || true)"
	if scan_log "$OUT/$sock.log"; then echo "$sock: OK, zero erros e avisos. $line"; else echo "$sock: FALHOU. $line"; bad=1; fi
done
echo "Registros em $OUT"
exit "$bad"
