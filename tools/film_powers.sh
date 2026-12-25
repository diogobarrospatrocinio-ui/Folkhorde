#!/usr/bin/env bash
# The 8 Truques and the 8 Badaladas in the real game, one clip each (scripts/art/power_film.gd).
#   tools/film_powers.sh DIR shots          one picture of each power
#   tools/film_powers.sh DIR film OUT.mp4   one clip of each, joined with ffmpeg
# PATCHWORKS=1 = the first guided sewing and the 7 Remendados instead of the 16 powers.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
OUT="$(mkdir -p "$1" && cd "$1" && pwd)"
MODE="$2"
CLIPS=(
	"01 ibere trick chule 5.0 2.3" "02 ibere trick elastico 4.0 1.6" "03 general trick atacar 4.5 1.8" "04 general trick trincheira 5.5 2.8"
	"05 jaci trick puxao 5.0 1.7" "06 jaci trick linha_solta 6.0 3.0" "07 bebe trick cambalhota 3.5 1.5" "08 bebe trick chupeta_bomba 5.0 2.6"
	"09 ibere chime turma_gigante 9.3 3.2" "10 general chime parada_militar 8.3 4.2" "11 jaci chime tempo_parado 7.3 3.0" "12 bebe chime birra 8.3 3.2"
	"13 ibere chime maquina_de_lavar 8.3 3.6" "14 general chime bau_virado 7.3 3.4" "15 jaci chime luz_acesa 8.3 2.6" "16 bebe chime pata_do_gato 7.3 2.7"
)
if [[ -n "${PATCHWORKS:-}" ]]; then
	CLIPS=("01 bebe lesson primeira_costura 0 6" "02 ibere patchwork sapo_bomba 6.5 3.0" "03 ibere patchwork pterodatilo 6.5 2.6" "04 ibere patchwork helicoptero 7.5 3.4"
		"05 ibere patchwork discoteca 7.0 3.0" "06 ibere patchwork rei_do_barulho 6.0 2.0" "07 ibere patchwork sapomovel 6.5 2.4" "08 ibere patchwork dino_turbo 6.5 2.4")
fi
clip() {
	local number="$1" sock="$2" kind="$3" id="$4" seconds="$5" at="$6"
	local base=("$GODOT" --path "$ROOT_DIR" --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 --fixed-fps 30)
	local args=(res://scenes/art/power_film.tscn -- "--guardian=$sock" "--$kind=$id" "--seconds=$seconds")
	if [[ "$MODE" == "shots" ]]; then
		args+=("--shot=$OUT/${number}_$id.png" "--at=$at")
	else
		base+=(--write-movie "$OUT/${number}_$id.avi")
	fi
	xvfb-run -a -s "-screen 0 1280x720x24" timeout 280 "${base[@]}" "${args[@]}" > "$OUT/$number.log" 2>&1 || echo "FALHOU $id"
	grep -E "ERROR|WARNING" "$OUT/$number.log" | grep -v "V-Sync" | sort -u | sed "s/^/$id: /" || true
	if [[ "$MODE" == "film" ]]; then
		ffmpeg -loglevel error -y -i "$OUT/${number}_$id.avi" -c:v libx264 -crf 23 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 128k -ar 44100 "$OUT/${number}_$id.mp4" && rm "$OUT/${number}_$id.avi"
	fi
}
export -f clip
export OUT MODE GODOT ROOT_DIR
printf '%s\n' "${CLIPS[@]}" | xargs -P 3 -L1 bash -c 'clip "$@"' _
if [[ "$MODE" == "film" ]]; then
	ls "$OUT"/*_*.mp4 | sed "s/.*/file '&'/" > "$OUT/list.txt"
	ffmpeg -loglevel error -y -f concat -safe 0 -i "$OUT/list.txt" -c copy -movflags +faststart "$3"
	echo "VÍDEO OK: $3"
fi
