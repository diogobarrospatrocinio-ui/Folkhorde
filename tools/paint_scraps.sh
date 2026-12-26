#!/usr/bin/env bash
# Paints the drawings of the Retalhos on the ground (scripts/art/scrap_meshes.gd) into
# assets/textures/scraps.png. Run it after changing them, then commit.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
"$GODOT" --headless --path "$ROOT_DIR" -s res://scripts/art/paint_scraps.gd 2>&1 | strip_ansi | grep -E "SCRAPS|ERROR"
"$GODOT" --headless --path "$ROOT_DIR" --import >/dev/null 2>&1
