#!/usr/bin/env bash
# Draws the icon and the opening picture (assets/brand/) from the sock and the name of the game,
# and the .ico of the Windows build. Run it after changing the name (GAME_TITLE) or the sock.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
command=("$GODOT" --path "$ROOT_DIR" --rendering-driver opengl3 --audio-driver Dummy --resolution 640x360 res://scenes/art/brand_art.tscn)
if [[ "$(uname -s)" == "Linux" && -z "${DISPLAY:-}" ]]; then
	command=(xvfb-run -a -s "-screen 0 1280x720x24" "${command[@]}")
fi
timeout 90 "${command[@]}" 2>&1 | strip_ansi | grep -E 'BRAND OK|ERROR|WARNING'
python3 - "$ROOT_DIR/assets/brand" <<'PY'
import sys
from PIL import Image
folder = sys.argv[1]
icon = Image.open(folder + "/icon.png").convert("RGBA")
icon.save(folder + "/icon.ico", sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])
print("icon.ico")
PY
"$GODOT" --headless --path "$ROOT_DIR" --import >/dev/null 2>&1
