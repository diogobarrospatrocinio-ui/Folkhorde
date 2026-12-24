#!/usr/bin/env python3
"""The name of the game lives in ONE place: the row GAME_TITLE of translations/strings.csv.

  python3 tools/game_name.py          prints the names
  python3 tools/game_name.py slug     prints the name of the files ("meia-noite")
  python3 tools/game_name.py apply    copies the name into project.godot and export_presets.cfg

The menus, the Card da Partida, the window and the names of the saved pictures read the
translation while the game runs. To rename the game: change that row and run "apply" (the tests
refuse a copy that was forgotten). The folder of the saves never changes with the name.
"""
import csv
import os
import re
import sys
import unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def names():
    with open(os.path.join(ROOT, "translations", "strings.csv"), encoding="utf-8") as file:
        for row in csv.reader(file):
            if row and row[0] == "GAME_TITLE":
                return row[1], row[2]
    raise SystemExit("GAME_TITLE is not in translations/strings.csv")


def slug(name):
    plain = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", plain.replace("'", "")).strip("-")


def replace(path, changes):
    full = os.path.join(ROOT, path)
    with open(full, encoding="utf-8") as file:
        text = file.read()
    for pattern, new in changes:
        text, count = re.subn(pattern, lambda _m, n=new: n, text, flags=re.M)
        if count == 0:
            raise SystemExit("%s: nothing matches %s" % (path, pattern))
    with open(full, "w", encoding="utf-8", newline="\n") as file:
        file.write(text)


def apply():
    portuguese, english = names()
    both = "%s / %s" % (portuguese, english)
    replace("project.godot", [
        (r"^config/name=.*$", 'config/name="%s"' % portuguese),
        (r"^config/description=.*$", 'config/description="%s"' % both)])
    replace("export_presets.cfg", [
        (r'^export_path="builds/windows/.*$', 'export_path="builds/windows/%s.exe"' % slug(portuguese)),
        (r"^application/product_name=.*$", 'application/product_name="%s"' % portuguese),
        (r"^application/file_description=.*$", 'application/file_description="%s"' % both)])


if __name__ == "__main__":
    command = sys.argv[1] if len(sys.argv) > 1 else ""
    if command == "slug":
        print(slug(names()[0]))
    elif command == "apply":
        apply()
        print("OK: %s / %s" % names())
    else:
        print("%s / %s" % names())
