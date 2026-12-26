#!/usr/bin/env bash
# A frozen copy of the project for the balance robots, twice as fast as the editor binary: it runs
# on the optimised release template and plays the same run tick by tick (--autoplay-digest proves
# it). Edits made in the project while the robots play do not reach them.
#   tools/fast_robot.sh DIR            then: python3 tools/paths.py --project=DIR ...
# Needs the export templates (tools/install_export_templates_linux.sh). The debug options of the
# command line are opened only inside the copy.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version

COPY="${1:?uso: tools/fast_robot.sh PASTA}"
TEMPLATE="$HOME/.local/share/godot/export_templates/4.8.stable/linux_release.x86_64"
[ -f "$TEMPLATE" ] || { echo "Faltam os modelos de exportação: rode tools/install_export_templates_linux.sh"; exit 1; }
# Only an old copy of this script is ever replaced.
if [ -d "$COPY" ] && [ -n "$(ls -A "$COPY")" ] && [ ! -f "$COPY/robot.x86_64" ]; then
	echo "A pasta $COPY já tem outras coisas: escolha outra."; exit 1
fi
rm -rf "$COPY"
mkdir -p "$COPY"
COPY="$(cd "$COPY" && pwd)"
tar c -C "$ROOT_DIR" --exclude=./.git --exclude=./docs --exclude=./releases --exclude=./builds . | tar x -C "$COPY"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
"$GODOT" --headless --path "$COPY" --import > "$LOG" 2>&1
if grep -qE "ERROR" "$LOG"; then grep -E "ERROR" "$LOG" | head; exit 1; fi
sed -i 's/not OS\.is_debug_build()/false/; s/OS\.is_debug_build()/true/' "$COPY/scripts/debug/debug_args.gd"
sed -i 's|^run/main_scene=.*|run/main_scene="res://scenes/main/main.tscn"|' "$COPY/project.godot"
cp "$TEMPLATE" "$COPY/robot.x86_64"
echo "Cópia rápida pronta: $COPY"
