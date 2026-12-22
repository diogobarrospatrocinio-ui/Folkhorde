#!/usr/bin/env bash
# Builds every 3D model from primitives (scripts/art/) and saves the meshes in
# assets/models/. Run it after changing scripts/art/, then commit the .res files.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
"$GODOT" --headless --path "$ROOT_DIR" res://scenes/art/build_models.tscn 2>&1 | strip_ansi | tee "$LOG"
if grep -qE 'ERROR|WARNING' "$LOG"; then
	echo "MODELOS: erro na geração." >&2
	exit 1
fi
echo "MODELOS OK"
