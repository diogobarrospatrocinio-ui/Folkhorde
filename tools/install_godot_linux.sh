#!/usr/bin/env bash
# Downloads the project's fixed Godot version (Linux x86_64, standard build) for
# headless use in a cloud/Linux session, verifies its SHA-512 and installs it in
# /opt/godot. Not needed on Diogo's Windows computer.
set -euo pipefail
VERSION="4.8-stable"
FILE="Godot_v${VERSION}_linux.x86_64"
URL="https://github.com/godotengine/godot/releases/download/${VERSION}"
DEST="${GODOT_INSTALL_DIR:-/opt/godot}"

mkdir -p "$DEST"
cd "$DEST"
if [[ -x "$FILE" ]]; then
	echo "Já instalada: $DEST/$FILE"
	"./$FILE" --headless --version
	exit 0
fi
curl -sSfL -o "$FILE.zip" "$URL/$FILE.zip"
curl -sSfL -o SHA512-SUMS.txt "$URL/SHA512-SUMS.txt"
expected="$(grep " $FILE.zip\$" SHA512-SUMS.txt | cut -d' ' -f1)"
actual="$(sha512sum "$FILE.zip" | cut -d' ' -f1)"
if [[ -z "$expected" || "$expected" != "$actual" ]]; then
	echo "ERRO: checksum SHA-512 não confere para $FILE.zip" >&2
	exit 1
fi
unzip -o -q "$FILE.zip"
rm -f "$FILE.zip"
chmod +x "$FILE"
"./$FILE" --headless --version
echo "Instalada: $DEST/$FILE"
