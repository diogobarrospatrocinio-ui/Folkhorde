#!/usr/bin/env bash
# Renders the pictures of the proof (one Godot at a time) and joins them in imagens/.
# Needs Python with Pillow; without a display it uses xvfb-run.
#   scenes/prova_brinquedos/gerar_imagens.sh            the five pictures
#   scenes/prova_brinquedos/gerar_imagens.sh --modelos  rebuilds the models first
set -euo pipefail
cd "$(dirname "$0")/../.."
godot="${GODOT_PATH:-$(cat tools/godot_path.txt)}"
raw="$(mktemp -d)"
trap 'rm -rf "$raw"' EXIT
screen=()
if [ "$(uname)" = "Linux" ] && [ -z "${DISPLAY:-}" ]; then
	screen=(xvfb-run -a -s "-screen 0 2000x1200x24")
fi
if [ "${1:-}" = "--modelos" ]; then
	"$godot" --headless --path . res://scenes/prova_brinquedos/build_toys.tscn -- --no-save
fi
for photo in meias comeco horda urso antes durante depois; do
	size=1920x1080
	case "$photo" in antes | durante | depois) size=960x1080 ;; esac
	timeout 60 "${screen[@]}" "$godot" --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 --resolution "$size" \
		res://scenes/prova_brinquedos/toy_proof.tscn -- --no-save "--photo=$photo" "--shot=$raw/$photo.png" 2>&1 | grep -E "\[prova\]|SCRIPT ERROR|SHADER ERROR" || true
done
python3 scenes/prova_brinquedos/montar_imagens.py "$raw" scenes/prova_brinquedos/imagens
