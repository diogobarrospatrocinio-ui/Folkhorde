#!/usr/bin/env bash
# The two robots of the balance goal (Etapa 8), without invincibility, on several seeds:
#   still = never moves (it must die early), dodge = gets out of the marked attacks.
#   tools/robots.sh [--mode=still|dodge|both] [--guardian=ibere|jaci] [--jobs=N] [--out=DIR] [--project=DIR] [seed ...]
# Default: both, seeds 1-10, 3 at a time (about 5 minutes; the logs stay in DIR).
# Goal: still dies by wave 6 in 8 of 10 or more; dodge reaches wave 10 in 7 or more and wins 3 to 5.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version
MODE=both
JOBS=3
OUT=""
PROJECT="$ROOT_DIR"
GUARDIAN=ibere
SEEDS=()
for arg in "$@"; do
	case "$arg" in
		--mode=*) MODE="${arg#*=}" ;;
		--jobs=*) JOBS="${arg#*=}" ;;
		--out=*) OUT="${arg#*=}" ;;
		--project=*) PROJECT="${arg#*=}" ;;
		--guardian=*) GUARDIAN="${arg#*=}" ;;
		*) SEEDS+=("$arg") ;;
	esac
done
[ ${#SEEDS[@]} -eq 0 ] && SEEDS=(1 2 3 4 5 6 7 8 9 10)
[ -z "$OUT" ] && OUT="$(mktemp -d)"
mkdir -p "$OUT"
MODES=(still dodge)
[ "$MODE" != both ] && MODES=("$MODE")

for mode in "${MODES[@]}"; do
	for seed in "${SEEDS[@]}"; do
		while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do wait -n || true; done
		timeout 900 "$GODOT" --headless --fixed-fps 60 --path "$PROJECT" res://scenes/main/main.tscn -- \
			--autoplay --autoplay-blind "--autoplay-$mode" --autoplay-waves=15 --seed="$seed" --autoplay-report=5 --autoplay-digest "--guardian=$GUARDIAN" "--telemetry=$OUT/csv" > "$OUT/${mode}_$seed.log" 2>&1 &
	done
done
wait || true

for mode in "${MODES[@]}"; do
	died6=0; reached10=0; won=0
	for seed in "${SEEDS[@]}"; do
		log="$OUT/${mode}_$seed.log"
		run=$(grep '^\[run\] victory' "$log" | tail -1 || true)
		wave=$(sed -nE 's/.* wave=([0-9]+).*/\1/p' <<< "$run")
		victory=$(sed -nE 's/.*victory=([a-z]+).*/\1/p' <<< "$run")
		numbers=$(sed -nE 's/.*duration=([0-9.]+)s.*max_force=([0-9]+).*damage_taken=([0-9.]+).*level=([0-9]+).*/tempo=\1s forca=\2 dano=\3 nivel=\4/p' <<< "$run")
		hits=$(grep '^\[bot\] hits' "$log" | tail -1 | sed 's/^\[bot\] hits: //' || true)
		errors=$(grep -cE 'ERROR' "$log" || true)
		wave=${wave:-0}
		[ "$victory" != true ] && [ "$wave" -le 6 ] && died6=$((died6 + 1))
		[ "$wave" -ge 10 ] && reached10=$((reached10 + 1))
		[ "$victory" = true ] && won=$((won + 1))
		printf '%-5s seed=%-3s onda=%-2s venceu=%-5s %s erros=%s | %s\n' "$mode" "$seed" "$wave" "${victory:-?}" "$numbers" "$errors" "$hits"
	done
	echo "ROBO $mode: morreu_ate_a_onda_6=$died6 chegou_a_onda_10=$reached10 venceu=$won de ${#SEEDS[@]} (logs em $OUT)"
done
