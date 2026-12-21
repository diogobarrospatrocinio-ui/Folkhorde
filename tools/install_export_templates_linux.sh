#!/usr/bin/env bash
# Downloads the official export templates of the project's fixed Godot version
# (4.8 stable), verifies their SHA-512 and installs them where the Linux editor
# looks for them (~/.local/share/godot/export_templates/4.8.stable). Cloud/Linux
# sessions only; on Windows use Editor > Manage Export Templates > Download and Install.
set -euo pipefail
VERSION="4.8-stable"
TEMPLATE_DIR_NAME="4.8.stable"
FILE="Godot_v${VERSION}_export_templates.tpz"
URL="https://github.com/godotengine/godot/releases/download/${VERSION}"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${TEMPLATE_DIR_NAME}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if [[ -f "$DEST/version.txt" ]]; then
	echo "Modelos já instalados: $DEST ($(cat "$DEST/version.txt"))"
	exit 0
fi
echo "Baixando $FILE ..."
curl -sSfL -o "$WORK/$FILE" "$URL/$FILE"
curl -sSfL -o "$WORK/SHA512-SUMS.txt" "$URL/SHA512-SUMS.txt"
expected="$(grep " $FILE\$" "$WORK/SHA512-SUMS.txt" | cut -d' ' -f1)"
actual="$(sha512sum "$WORK/$FILE" | cut -d' ' -f1)"
if [[ -z "$expected" || "$expected" != "$actual" ]]; then
	echo "ERRO: checksum SHA-512 não confere para $FILE" >&2
	exit 1
fi
mkdir -p "$WORK/unpacked"
unzip -q "$WORK/$FILE" -d "$WORK/unpacked"
mkdir -p "$DEST"
cp -r "$WORK/unpacked/templates/." "$DEST/"
echo "Modelos instalados: $DEST ($(cat "$DEST/version.txt"))"
