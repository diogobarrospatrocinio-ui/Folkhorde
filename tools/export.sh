#!/usr/bin/env bash
# Exports the game using the presets in export_presets.cfg.
#   tools/export.sh windows [release|debug]
#   tools/export.sh web     [release|debug]
# Output goes to builds/ (git-ignored). Release builds have no debug keys (F1–F9) and none of
# the test tools (robot, benchmark); use "debug" to get them (needed for the in-game benchmark
# F9 on Web). Each mode has its own preset. The output folder is emptied first, and
# tools/check_export.py refuses a build with any file that is not the game.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

TARGET="${1:-}"
MODE="${2:-release}"
case "$TARGET" in
	windows)
		PRESET="Windows Desktop"
		OUTPUT="builds/windows/$(python3 "$ROOT_DIR/tools/game_name.py" slug).exe"
		;;
	web)
		PRESET="Web"
		OUTPUT="builds/web/index.html"
		;;
	*)
		echo "Uso: tools/export.sh windows|web [release|debug]" >&2
		exit 2
		;;
esac
case "$MODE" in
	release) FLAG="--export-release" ;;
	debug)
		FLAG="--export-debug"
		PRESET="$PRESET (debug)"
		;;
	*)
		echo "Modo inválido '$MODE' (use release ou debug)." >&2
		exit 2
		;;
esac

check_godot_version
python3 "$ROOT_DIR/tools/game_name.py" apply || exit 1
mkdir -p "$ROOT_DIR/$(dirname "$OUTPUT")"
# Keep Godot from importing the exported files (icons, html) back into the project.
touch "$ROOT_DIR/builds/.gdignore"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
# Nothing from an earlier export (or from a test) may stay in the folder.
find "${ROOT_DIR:?}/$(dirname "${OUTPUT:?}")" -mindepth 1 -delete

run_godot "$LOG" --headless --path "$ROOT_DIR" --import
echo "Exportando '$PRESET' ($MODE) para $OUTPUT ..."
run_godot "$LOG" --headless --path "$ROOT_DIR" "$FLAG" "$PRESET" "$ROOT_DIR/$OUTPUT"
code=$?
cat "$LOG"
if [[ $code -ne 0 || ! -f "$ROOT_DIR/$OUTPUT" ]]; then
	echo "EXPORTAÇÃO FALHOU (código $code). Os modelos de exportação da Godot estão instalados?"
	exit 1
fi
if ! python3 "$ROOT_DIR/tools/check_export.py" "$TARGET" "$MODE" "$ROOT_DIR/$(dirname "$OUTPUT")"; then
	echo "EXPORTAÇÃO RECUSADA: há arquivos que não são do jogo (veja acima)."
	exit 1
fi
# Opens the exported pack by itself, outside the project: a script that needs a file that was
# left out only fails there.
PACK="$ROOT_DIR/builds/web/index.pck"
[[ "$TARGET" == windows ]] && PACK="$ROOT_DIR/$OUTPUT"
EMPTY="$(mktemp -d)"
for scene in res://scenes/main/title.tscn res://scenes/main/main.tscn; do
	: > "$LOG"
	(cd "$EMPTY" && GODOT_TIMEOUT=120 run_godot "$LOG" --headless --main-pack "$PACK" "$scene" --quit-after 200 -- --no-save)
	code=$?
	if [[ $code -ne 0 ]] || grep -qE 'ERROR|WARNING|Parse Error' "$LOG"; then
		grep -E 'ERROR|WARNING|Parse Error| at: ' "$LOG" | head -n 20
		echo "EXPORTAÇÃO RECUSADA: o pacote exportado abre com erros em $scene (código $code)."
		rmdir "$EMPTY"
		exit 1
	fi
done
rmdir "$EMPTY"
echo "EXPORTAÇÃO OK: $OUTPUT (o pacote abre sem erros)"
