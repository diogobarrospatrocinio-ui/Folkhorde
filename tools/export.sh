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
		OUTPUT="builds/windows/Folkhorde.exe"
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
echo "EXPORTAÇÃO OK: $OUTPUT"
