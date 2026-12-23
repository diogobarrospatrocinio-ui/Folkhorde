#!/usr/bin/env python3
"""Reads the balance notes of the game (one CSV per run) and compares them with the targets.

  python3 tools/telemetry.py FOLDER [--waves]

FOLDER holds the files of user://telemetry/ (on Windows:
%APPDATA%\\Godot\\app_userdata\\Folkhorde\\telemetry) or the csv/ folder made by tools/robots.sh.
--waves also prints the median of every wave.
"""
import csv
import glob
import os
import statistics
import sys


def number(row, key):
    return float(row[key])


def median(values):
    return statistics.median(values) if values else float("nan")


def main():
    folder = sys.argv[1]
    runs = []
    for path in sorted(glob.glob(os.path.join(folder, "*.csv"))):
        with open(path, encoding="utf-8") as handle:
            rows = list(csv.DictReader(handle))
        if rows:
            runs.append(rows)
    if not runs:
        print("nenhuma partida em %s" % folder)
        return 1
    ended = [r for r in runs if r[-1]["result"] != "cleared"]
    won = [r for r in ended if r[-1]["result"] == "victory"]
    print("partidas: %d, vitórias: %d" % (len(runs), len(won)))
    full = won or [r for r in ended if number(r[-1], "wave") >= 12]
    minutes = [number(r[-1], "time_s") / 60.0 for r in full]
    levels = [number(r[-1], "level") for r in full]
    if full:
        print("duração (min) mediana %.1f, de %.1f a %.1f  | meta 13 a 15" % (median(minutes), min(minutes), max(minutes)))
        print("nível final mediana %.0f, de %.0f a %.0f | por minuto %.2f  | meta 15 a 18, 1 por minuto"
              % (median(levels), min(levels), max(levels), median([(l - 1.0) / m for l, m in zip(levels, minutes)])))
    first = [number(r[-1], "first_elite_s") for r in runs if number(r[-1], "first_elite_s") >= 0]
    print("primeira elite derrotada (s) mediana %.0f, de %.0f a %.0f  | meta antes de 120" % (median(first), min(first or [0]), max(first or [0])))
    mid = [number(x, "purchases") for r in runs for x in r if 5 <= number(x, "wave") <= 11 and x["result"] == "cleared"]
    print("compras por loja, ondas 5 a 11: média %.2f  | meta 1 a 2" % (sum(mid) / max(len(mid), 1)))
    fury = [r for r in runs if any(number(x, "fury_s") > 0 for x in r)]
    back = [r for r in fury if any(number(a, "fury_s") > 0 and number(b, "allies") >= 15 for a, b in zip(r, r[1:]))]
    print("partidas com Fúria: %d, com virada depois dela (15 aliados na onda seguinte): %d" % (len(fury), len(back)))
    lost = {}
    for r in ended:
        if r[-1]["result"] == "defeat":
            lost[int(r[-1]["wave"])] = lost.get(int(r[-1]["wave"]), 0) + 1
    print("derrotas por onda: %s" % ", ".join("%d: %d" % (w, lost[w]) for w in sorted(lost)))
    if "--waves" in sys.argv:
        keys = ["force", "allies", "allies_peak", "enemies_peak", "hp_min", "luz_earned", "luz_spent", "level", "xp_total", "conv_aura", "conv_purification",
                "conv_relic", "kills_outside", "allies_lost", "purchases", "biggest_purification", "damage_taken"]
        print("onda  n " + " ".join("%8s" % k[:8] for k in keys))
        for wave in range(1, 16):
            rows = [x for r in runs for x in r if int(x["wave"]) == wave]
            if rows:
                print("%4d %2d " % (wave, len(rows)) + " ".join("%8.1f" % median([number(x, k) for x in rows]) for k in keys))
    return 0


if __name__ == "__main__":
    sys.exit(main())
