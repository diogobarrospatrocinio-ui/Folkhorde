#!/usr/bin/env bash
# Exports the Web build (release, no threads) and zips it for itch.io:
#   tools/package_web.sh [nome-do-zip]   (default: folkhorde-web-etapaNN.zip)
# The zip has index.html at its root (what itch.io needs) and goes to releases/.
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAGE="$(grep -m1 -oE 'Etapa atual: [0-9]+' "$ROOT_DIR/PROGRESSO.md" | grep -oE '[0-9]+' || echo 0)"
NAME="${1:-folkhorde-web-etapa$(printf '%02d' "$((10#$STAGE))").zip}"
"$ROOT_DIR/tools/export.sh" web release
mkdir -p "$ROOT_DIR/releases"
rm -f "$ROOT_DIR/releases/$NAME"
(cd "$ROOT_DIR/builds/web" && zip -q -9 -r "$ROOT_DIR/releases/$NAME" .)
echo "ZIP OK: releases/$NAME ($(du -h "$ROOT_DIR/releases/$NAME" | cut -f1))"
unzip -l "$ROOT_DIR/releases/$NAME"
