#!/usr/bin/env bash
# Runs the self-written test runner (res://tests/test_runner.tscn) headless, one process
# per test file, several at a time, with simulated time (--fixed-fps: same results, no
# real-time waiting). Exits non-zero if any test fails or any error appears.
# Usage: tools/test.sh [--jobs=N] [test_file.gd ...]   (no file = all of them)
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version

JOBS="$(nproc 2>/dev/null || echo 4)"
FILES=()
for arg in "$@"; do
	case "$arg" in
		--jobs=*) JOBS="${arg#*=}" ;;
		*) FILES+=("$(basename "$arg")") ;;
	esac
done
if [[ ${#FILES[@]} -eq 0 ]]; then
	for path in "$ROOT_DIR"/tests/test_*.gd; do
		name="$(basename "$path")"
		[[ "$name" == "test_runner.gd" ]] || FILES+=("$name")
	done
fi

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
failed=0

# Make sure imports (translations, class names) are up to date before testing.
if ! run_godot "$OUT/import.log" --headless --path "$ROOT_DIR" --import; then
	echo "Falha: a importação terminou com erro."
	failed=1
fi

run_file() {
	run_godot "$OUT/$1.log" --headless --fixed-fps 60 --path "$ROOT_DIR" res://tests/test_runner.tscn -- "--files=$1"
	echo $? > "$OUT/$1.code"
}

for name in "${FILES[@]}"; do
	while [[ "$(jobs -rp | wc -l)" -ge "$JOBS" ]]; do wait -n; done
	run_file "$name" &
done
wait

passed=0
broken=0
for name in "${FILES[@]}"; do
	log="$OUT/$name.log"
	grep -E '^(PASS|FAIL|  )' "$log" || true
	passed=$((passed + $(grep -c '^PASS' "$log" || true)))
	broken=$((broken + $(grep -c '^FAIL' "$log" || true)))
	if ! grep -q 'TESTES OK' "$log" || [[ "$(cat "$OUT/$name.code" 2>/dev/null)" != "0" ]]; then
		echo "Falha em $name"
		failed=1
	fi
done
cat "$OUT"/*.log > "$OUT/all.txt"
if ! scan_log "$OUT/all.txt"; then
	failed=1
fi
echo "Resultado: $passed passaram, $broken falharam"
if [[ $failed -ne 0 ]]; then
	echo "TESTES FALHARAM"
	exit 1
fi
echo "TESTES OK"
