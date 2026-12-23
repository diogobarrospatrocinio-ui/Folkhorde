#!/usr/bin/env bash
# Builds every 3D model from primitives (scripts/art/) and saves the meshes in
# assets/models/, and paints the map of the ground (assets/textures/ground/clearing.png). Run it
# after changing scripts/art/ or the trails, brook and paving of data/arenas/, then commit.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
timeout 100 "$GODOT" --headless --path "$ROOT_DIR" res://scenes/art/build_models.tscn 2>&1 | strip_ansi | tee "$LOG"
if grep -qE 'ERROR|WARNING' "$LOG"; then
	echo "MODELOS: erro na geração." >&2
	exit 1
fi
# The map of the ground is a texture: import it again.
"$GODOT" --headless --path "$ROOT_DIR" --import >/dev/null 2>&1
echo "MODELOS OK"
