#!/usr/bin/env python3
"""Refuses a build that carries anything that is not the game.

  python3 tools/check_export.py web|windows release|debug FOLDER_OR_ZIP

Checks the files of the folder (or zip) against the list of what Godot exports, and the files
inside the .pck (or inside the .exe, where it is embedded) against what must never ship: tests,
the tools that build the art and, in a release, the robot and the benchmark. tools/export.sh
and tools/package_web.sh run it; it exits with 1 and says what is wrong.
"""
import os
import struct
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import game_name

SLUG = game_name.slug(game_name.names()[0])

ALLOWED = {
    "web": {"index.html", "index.js", "index.wasm", "index.pck", "index.png", "index.icon.png", "index.apple-touch-icon.png",
            "index.audio.worklet.js", "index.audio.position.worklet.js"},
    "windows": {SLUG + ".exe", SLUG + ".pck", SLUG + ".console.exe"},
}
REQUIRED = {"web": {"index.html", "index.js", "index.wasm", "index.pck"}, "windows": {SLUG + ".exe"}}
## The console wrapper is only for debug builds.
DEBUG_ONLY = {SLUG + ".console.exe"}
NEVER = ("tests/", "tools/", "docs/", "releases/", "benchmark/", "scripts/art/", "scenes/art/", "assets/brinquedos/workshop/", "assets/brinquedos/puppets/", "scenes/prova_brinquedos/",
         "assets/models/guardian/", "assets/textures/ground/")
NEVER_IN_RELEASE = ("scenes/benchmark/", "scripts/debug/benchmark", "scripts/debug/autoplay_bot", "scripts/debug/build_pilot", "scripts/debug/film_cut", "scripts/debug/dodge_pilot", "scripts/debug/stance_log", "scripts/debug/frame_probe", "scripts/debug/telemetry")
MUST_HAVE = ("project.binary", "scenes/main/title.tscn", "scenes/main/main.tscn")


def pack_paths(data):
    """Paths of the files in a Godot pack (formats 2 to 4), also when it is inside an .exe."""
    start = 0
    if data[:4] != b"GDPC":
        if data[-4:] != b"GDPC":
            raise ValueError("no Godot pack found")
        size = struct.unpack("<Q", data[-12:-4])[0]
        start = len(data) - 12 - size
        if data[start : start + 4] != b"GDPC":
            raise ValueError("broken embedded pack")
    version = struct.unpack("<I", data[start + 4 : start + 8])[0]
    if version == 2:
        at = start + 20 + 4 + 8 + 16 * 4
    else:
        at = start + struct.unpack("<Q", data[start + 32 : start + 40])[0]
    count = struct.unpack("<I", data[at : at + 4])[0]
    at += 4
    paths = []
    for _ in range(count):
        length = struct.unpack("<I", data[at : at + 4])[0]
        name = data[at + 4 : at + 4 + length].rstrip(b"\0").decode("utf-8")
        paths.append(name.removeprefix("res://"))
        at += 4 + length + 8 + 8 + 16 + 4
    return paths


def read_build(path):
    """{file name: function that reads it}"""
    if path.endswith(".zip"):
        archive = zipfile.ZipFile(path)
        return {name: (lambda n=name: archive.read(n)) for name in archive.namelist()}
    files = {}
    for folder, _, names in os.walk(path):
        for name in names:
            full = os.path.join(folder, name)
            files[os.path.relpath(full, path)] = lambda f=full: open(f, "rb").read()
    return files


def problems(target, mode, path):
    found = []
    files = read_build(path)
    for name in sorted(files):
        if name not in ALLOWED[target] or (mode == "release" and name in DEBUG_ONLY):
            found.append("arquivo que não é do jogo: %s" % name)
    for name in sorted(REQUIRED[target] - set(files)):
        found.append("falta o arquivo: %s" % name)
    pack = next((n for n in ("index.pck", SLUG + ".pck", SLUG + ".exe") if n in files), None)
    if pack is None:
        return found
    try:
        inside = pack_paths(files[pack]())
    except (ValueError, struct.error, UnicodeDecodeError) as error:
        return found + ["não consegui ler o pacote %s: %s" % (pack, error)]
    banned = NEVER + (NEVER_IN_RELEASE if mode == "release" else ())
    for name in sorted(inside):
        if name.startswith(banned):
            found.append("dentro do pacote: %s" % name)
    for name in MUST_HAVE:
        if not any(p == name or p.startswith(name + ".") for p in inside):
            found.append("falta dentro do pacote: %s" % name)
    if not found:
        print("CHECAGEM OK: %s (%s), %d arquivos e %d recursos no pacote, só o jogo." % (os.path.basename(path.rstrip("/")), mode, len(files), len(inside)))
    return found


def main():
    if len(sys.argv) != 4 or sys.argv[1] not in ALLOWED or sys.argv[2] not in ("release", "debug"):
        print(__doc__)
        return 2
    found = problems(sys.argv[1], sys.argv[2], sys.argv[3])
    for line in found:
        print("PROBLEMA: " + line)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
