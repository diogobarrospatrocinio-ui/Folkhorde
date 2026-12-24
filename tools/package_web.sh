#!/usr/bin/env bash
# Exports the Web build (no threads) and zips it for itch.io:
#   tools/package_web.sh [release|debug] [nome-do-zip]
#   default: release -> NOME-web-etapaNN.zip; debug -> NOME-web-etapaNN-debug.zip
# The debug zip keeps the debug keys (F1-F9), needed for the Web benchmark (F9).
# The zip has index.html at its root (what itch.io needs) and goes to releases/.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAGE="$(grep -m1 -oE 'Etapa atual: [0-9]+' "$ROOT_DIR/PROGRESSO.md" | grep -oE '[0-9]+' || echo 0)"
MODE="release"
if [[ "${1:-}" == "release" || "${1:-}" == "debug" ]]; then
  MODE="$1"
  shift
fi
SUFFIX=""
if [[ "$MODE" == "debug" ]]; then
  SUFFIX="-debug"
fi
NAME="${1:-$(python3 "$ROOT_DIR/tools/game_name.py" slug)-web-etapa$(printf '%02d' "$((10#$STAGE))")$SUFFIX.zip}"
"$ROOT_DIR/tools/export.sh" web "$MODE"
mkdir -p "$ROOT_DIR/releases"
rm -f "$ROOT_DIR/releases/$NAME"
(cd "$ROOT_DIR/builds/web" && zip -q -9 -r "$ROOT_DIR/releases/$NAME" .)
python3 "$ROOT_DIR/tools/check_export.py" web "$MODE" "$ROOT_DIR/releases/$NAME"
echo "ZIP OK: releases/$NAME ($(du -h "$ROOT_DIR/releases/$NAME" | cut -f1))"
unzip -l "$ROOT_DIR/releases/$NAME"
