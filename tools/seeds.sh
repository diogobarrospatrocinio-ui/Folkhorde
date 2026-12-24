#!/usr/bin/env bash
# Runs the test robot WITHOUT invincibility on several seeds and prints one line per seed:
# the wave where the run ended, whether the boss of wave 5 joined, and the final stats.
# Usage: tools/seeds.sh [--waves=N] [--jobs=N] [--out=DIR] [seed ...]
#   --waves=N  stop after wave N ends (default 6: "passed wave 5" is what we measure)
#   default seeds: 1 2 3 4 5 6 7 8 9 10
set -uo pipefail
source "$(dirname "$0")/common.sh"

WAVES=6
JOBS=$(nproc)
OUT="$(mktemp -d)"
EXTRA=()
SEEDS=()
for arg in "$@"; do
	case "$arg" in
		--waves=*) WAVES="${arg#*=}" ;;
		--jobs=*) JOBS="${arg#*=}" ;;
		--out=*) OUT="${arg#*=}" ;;
		--autoplay-*) EXTRA+=("$arg") ;;
		*) SEEDS+=("$arg") ;;
	esac
done
[ ${#SEEDS[@]} -eq 0 ] && SEEDS=(1 2 3 4 5 6 7 8 9 10)
mkdir -p "$OUT"

run_seed() {
	timeout 1500 "$GODOT" --headless --fixed-fps 60 --path "$ROOT_DIR" res://scenes/main/main.tscn -- \
		--autoplay --autoplay-blind --autoplay-waves="$WAVES" --seed="$1" --autoplay-report=5 "${EXTRA[@]}" > "$OUT/seed_$1.log" 2>&1
}

for seed in "${SEEDS[@]}"; do
	while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do wait -n; done
	run_seed "$seed" &
done
wait

passed=0
for seed in "${SEEDS[@]}"; do
	log="$OUT/seed_$seed.log"
	ended=$(grep -cE '^\[bot\] wave [0-9]+ ended' "$log")
	boss5=$(grep -qE '^\[boss\] lobisomem joined' "$log" && echo "recrutado" || { grep -q 'lobisomem fled' "$log" && echo "fugiu" || echo "não"; })
	last=$(grep -E '^\[bot\] t=' "$log" | tail -1 | sed -E 's/.*(allies=[0-9]+).*(force=[0-9]+).*(hp=[0-9\/]+).*(level=[0-9]+).*/\1 \2 \3 \4/')
	errors=$(grep -cE 'ERROR|SCRIPT ERROR' "$log")
	ok="NÃO"
	if [ "$ended" -ge 5 ]; then ok="SIM"; passed=$((passed + 1)); fi
	printf 'seed=%-4s ondas_vencidas=%-3s passou_da_5=%s lobisomem=%-9s erros=%s %s\n' "$seed" "$ended" "$ok" "$boss5" "$errors" "$last"
done
echo "SEEDS passou_da_onda_5=$passed de ${#SEEDS[@]} (logs em $OUT)"
