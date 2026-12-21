#!/usr/bin/env bash
# Runs the self-written test runner (res://tests/test_runner.tscn) headless.
# Exits non-zero if any test fails or any error appears in the output.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version

LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
failed=0

# Make sure imports (translations, class names) are up to date before testing.
if ! run_godot "$LOG" --headless --path "$ROOT_DIR" --import; then
	echo "Falha: a importação terminou com erro."
	failed=1
fi
: > "$LOG.tests"
if ! run_godot "$LOG.tests" --headless --path "$ROOT_DIR" res://tests/test_runner.tscn; then
	failed=1
fi
grep -E '^(PASS|FAIL|  |Resultado|TESTES)' "$LOG.tests" || true
cat "$LOG.tests" >> "$LOG"
rm -f "$LOG.tests"

if ! grep -q 'TESTES OK' "$LOG"; then
	failed=1
fi
if ! scan_log "$LOG"; then
	failed=1
fi
if [[ $failed -ne 0 ]]; then
	echo "TESTES FALHARAM"
	exit 1
fi
echo "TESTES OK"
