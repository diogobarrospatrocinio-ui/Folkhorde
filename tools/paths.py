#!/usr/bin/env python3
"""Proof that the choices matter: the robot that dodges plays the same way with each path of
choices (BuildPilot), and only the choices change. Prints one line per path.

  python3 tools/paths.py [--paths=multidao,veteranos,armas,fogo,controle,oferenda,random]
      [--seeds=1001-1010] [--night=1] [--guardian=jaci] [--jobs=4] [--out=DIR] [--project=DIR]
      [--waves=15] [--detail] [--no-powers] [--no-sewing] [--extra=--trick=elastico,--chime=birra]

A path can also be a sock (comum, general, furada, bebe) or random_SOCK (choices by lot, always
with that sock; plain "random" draws the sock too). --no-powers plays without Truque and Badalada,
to see what they are worth; --no-sewing plays without the Mesa de Costura. "r/turma" = share of the
Remendados in the damage of the crew.

--project=DIR made by tools/fast_robot.sh plays twice as fast, on the optimised engine.

Runs that are already in DIR are not played again, so a long proof can go on where it stopped.
"""
import concurrent.futures
import os
import re
import statistics
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PATHS = ["multidao", "veteranos", "armas", "fogo", "controle", "oferenda", "random"]
SOCKS = {"comum": "ibere", "general": "general", "furada": "jaci", "bebe": "bebe"}


def godot():
    if os.environ.get("GODOT_PATH"):
        return os.environ["GODOT_PATH"]
    with open(os.path.join(HERE, "tools", "godot_path.txt"), encoding="utf-8") as f:
        return f.read().strip()


def play(job):
    path, seed, options = job
    # "random_furada" = everything by lot, but always with this sock.
    lot, _, sock = path.partition("_")
    guardian = options["guardian"] or SOCKS.get(sock, "")
    log = os.path.join(options["out"], "%s%s_n%s_%s.log" % (path, "_sem" if "no-powers" in options else "_semmesa" if "no-sewing" in options else "", options["night"], seed))
    if not (os.path.exists(log) and "[run] victory" in open(log, encoding="utf-8", errors="replace").read()):
        fast = os.path.join(options["project"], "robot.x86_64")
        command = [fast, "--headless", "--fixed-fps", "60", "--"] if os.path.exists(fast) else [
            godot(), "--headless", "--fixed-fps", "60", "--path", options["project"], "res://scenes/main/main.tscn", "--"]
        command += ["--autoplay", "--autoplay-dodge", "--autoplay-blind", "--no-save", "--autoplay-unlocks", "--autoplay-waves=%s" % options["waves"], "--autoplay-report=20",
                   "--seed=%s" % seed, "--path=%s" % (lot if sock in SOCKS else path), "--night=%s" % options["night"]]
        if guardian:
            command.append("--guardian=%s" % guardian)
        if "no-powers" in options:
            command.append("--no-powers")
        if "no-sewing" in options:
            command.append("--no-sewing")
        if options.get("extra"):
            command += options["extra"].split(",")
        with open(log, "w", encoding="utf-8") as f:
            try:
                code = subprocess.run(command, stdout=f, stderr=subprocess.STDOUT, timeout=600, check=False, cwd=options["project"]).returncode
                if code != 0:
                    f.write("\n[paths] the game closed with code %d\n" % code)
            except subprocess.TimeoutExpired:
                f.write("\n[paths] stopped after 600 s\n")
    text = open(log, encoding="utf-8", errors="replace").read()
    run = re.findall(r"^\[run\] victory=.*$", text, re.M)
    if not run:
        return path, seed, None
    fields = dict(re.findall(r"(\w+)=(\S+)", run[-1]))
    fields["errors"] = len(re.findall(r"ERROR", text))
    fields["bought"] = [int(n) for n in re.findall(r"shop closed \(bought (\d+)", text)]
    return path, seed, fields


def main():
    options = {"paths": ",".join(PATHS), "seeds": "1001-1010", "night": "1", "guardian": "", "jobs": "4", "out": "", "project": HERE, "waves": "15"}
    for arg in sys.argv[1:]:
        key, _, value = arg.lstrip("-").partition("=")
        if key in ("help", "h"):
            print(__doc__)
            return
        options[key] = value or "1"
    options["project"] = os.path.abspath(options["project"])
    options["out"] = os.path.abspath(options["out"] or tempfile.mkdtemp())
    os.makedirs(options["out"], exist_ok=True)
    first, _, last = options["seeds"].partition("-")
    seeds = range(int(first), int(last or first) + 1)
    paths = options["paths"].split(",")
    jobs = [(path, seed, options) for seed in seeds for path in paths]
    results = {path: [] for path in paths}
    with concurrent.futures.ThreadPoolExecutor(int(options["jobs"])) as pool:
        for path, seed, fields in pool.map(play, jobs):
            if fields is None:
                print("sem resultado: %s seed %s" % (path, seed))
            else:
                results[path].append(fields)
    print("Noite %s, seeds %s, logs em %s" % (options["night"], options["seeds"], options["out"]))
    print("%-14s %7s %6s %5s %6s %6s %6s %6s %6s %6s %6s %7s %7s %7s  %s" % ("caminho", "venceu", "%", "onda", "armas%", "horda%", "efeit%", "truq%", "badal%", "remen%", "r/turma", "libert", "compras", "por loja", "derrotas por onda"))
    for path in paths:
        runs = results[path]
        if not runs:
            continue
        won = [r for r in runs if r["victory"] == "true"]
        share = {k: [] for k in ("weapons", "horde", "effects", "trick", "chime", "patchwork")}
        for r in runs:
            total = sum(float(r["damage_" + k]) for k in share) or 1.0
            for k in share:
                share[k].append(100.0 * float(r["damage_" + k]) / total)
        # Goal of the Mesa de Costura: 20 to 35 % of what the crew does.
        crew = [100.0 * float(r["damage_patchwork"]) / max(1.0, float(r["damage_patchwork"]) + float(r["damage_horde"])) for r in runs]
        freed = [100.0 * (int(r["freed_trick"]) + int(r["freed_chime"])) / max(1, int(r["conversions"])) for r in runs]
        lost = {}
        for r in runs:
            if r["victory"] != "true":
                lost[int(r["wave"])] = lost.get(int(r["wave"]), 0) + 1
        shops = [n for r in runs for n in r["bought"][1:]]
        print("%-14s %3d/%-3d %5.0f%% %5.1f %6.0f %6.0f %6.0f %6.1f %6.1f %6.1f %7.1f %6.1f %7.1f %7.2f   %s%s" % (
            path, len(won), len(runs), 100.0 * len(won) / len(runs), statistics.mean(int(r["wave"]) for r in runs),
            statistics.mean(share["weapons"]), statistics.mean(share["horde"]), statistics.mean(share["effects"]),
            statistics.mean(share["trick"]), statistics.mean(share["chime"]), statistics.mean(share["patchwork"]), statistics.mean(crew), statistics.mean(freed),
            statistics.mean(int(r["purchases"]) for r in runs), statistics.mean(shops or [0]),
            " ".join("%d:%d" % (w, lost[w]) for w in sorted(lost)),
            "  ERROS=%d" % sum(r["errors"] for r in runs) if any(r["errors"] for r in runs) else ""))
        if "detail" in options:
            for r in runs:
                print("    %s seed=%s %s onda=%s força=%s nível=%s luz=%s %s" % (r["victory"], r["seed"], r["guardian"], r["wave"], r["max_force"], r["level"], r["luz"], r["build"] + " | mesa " + r["sewing"]))


if __name__ == "__main__":
    main()
