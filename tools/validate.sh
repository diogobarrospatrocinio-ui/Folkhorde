#!/usr/bin/env bash
# Validates the project headless (CLAUDE.md section 14):
#  1. imports the project;
#  2. loads every script and resource (GDScript warnings are set to Error level,
#     so any warning shows up as a parse error);
#  3. runs the title screen and the game scene for 300 frames (without touching the save).
# Exits non-zero on any ERROR / SCRIPT ERROR / Parse Error, or any WARNING not
# listed in tools/known_warnings.txt.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version

FRAMES="${VALIDATE_FRAMES:-300}"
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
failed=0

echo "[1/3] Importando o projeto..."
if ! run_godot "$LOG" --headless --path "$ROOT_DIR" --import; then
	echo "Falha: a importação terminou com erro."
	failed=1
fi

# Steps 2 and 3 only read the project, so they run at the same time.
echo "[2/3] Carregando todos os scripts e recursos..."
echo "[3/3] Rodando a tela de título e a cena do jogo por $FRAMES frames (headless)..."
run_godot "$LOG.check" --headless --path "$ROOT_DIR" --script "$TOOLS_DIR/check_project.gd" &
check_pid=$!
run_godot "$LOG.title" --headless --path "$ROOT_DIR" --quit-after "$FRAMES" -- --no-save &
title_pid=$!
run_godot "$LOG.main" --headless --path "$ROOT_DIR" --quit-after "$FRAMES" res://scenes/main/main.tscn -- --no-save &
main_pid=$!
if ! wait "$check_pid"; then
	echo "Falha: algum script ou recurso não carregou."
	failed=1
fi
if ! wait "$title_pid"; then
	echo "Falha: a tela de título terminou com erro."
	failed=1
fi
if ! wait "$main_pid"; then
	echo "Falha: a cena do jogo terminou com erro."
	failed=1
fi
cat "$LOG.check" "$LOG.title" "$LOG.main" >> "$LOG"
rm -f "$LOG.check" "$LOG.title" "$LOG.main"

grep -E '^check_project:' "$LOG" || true
if ! scan_log "$LOG"; then
	failed=1
fi

if [[ $failed -ne 0 ]]; then
	echo "VALIDAÇÃO FALHOU"
	exit 1
fi
echo "VALIDAÇÃO OK: zero erros, zero avisos."
