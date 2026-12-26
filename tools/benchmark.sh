#!/usr/bin/env bash
# Crowd benchmark (CLAUDE.md sections 14 and 15).
#   tools/benchmark.sh              windowed (rendering measured), full check:
#                                   avg FPS >= 60, min FPS >= 50, crowd <= 6 ms
#   tools/benchmark.sh --sim-only   only checks the crowd time (machines without a
#                                   real GPU, e.g. the cloud: FPS there is meaningless)
#   tools/benchmark.sh --headless   no window at all (implies --sim-only)
#   tools/benchmark.sh --purify     also forces an Onda de Purificação every 2 s and
#                                   reports the FPS in the second after each one
#   tools/benchmark.sh --final      final battle: the Cuca with 150 bodies of mirror army
#                                   (inside the 250 enemies) and an Oferenda every 2 s
#   tools/benchmark.sh --replay     records the best moment and plays it in the second half
#   tools/benchmark.sh --scenario=wave14|final|chain|chimes|relics|replay
#                                   one of the worst moments of the game (Etapa 11)
#   tools/benchmark.sh --all        the normal battle and every scenario, with a table at the end
#   tools/benchmark.sh --quality=low  the Low quality (default: high)
#   tools/benchmark.sh --allies=150 the horde of the General (default: 120)
#   tools/benchmark.sh --weapons    six weapons at level IV in hand
#   tools/benchmark.sh --no-outline the units without their outline: what the outline costs
# Extra: --duration=SECONDS (default 30). Thresholds can be overridden with the
# environment variables BENCH_MIN_AVG_FPS, BENCH_MIN_MIN_FPS and BENCH_MAX_CROWD_MS.
# Appends one row to benchmark/history.csv and exits non-zero below target.
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_godot_version

MIN_AVG_FPS="${BENCH_MIN_AVG_FPS:-60}"
MIN_MIN_FPS="${BENCH_MIN_MIN_FPS:-50}"
MAX_CROWD_MS="${BENCH_MAX_CROWD_MS:-6}"
SIM_ONLY=0
HEADLESS=0
DURATION=30
PURIFY=0
FINAL=0
REPLAY=0
SCENARIO=""
SCENARIOS=(wave14 final chain chimes relics replay)
NO_OUTLINE=0
QUALITY=high
ALLIES=""
if [[ " $* " == *" --all "* ]]; then
	rest=()
	for arg in "$@"; do [[ "$arg" == --all ]] || rest+=("$arg"); done
	bad=0
	table=""
	for name in normal "${SCENARIOS[@]}"; do
		pick=()
		[[ "$name" == normal ]] || pick=("--scenario=$name")
		out="$("$0" "${rest[@]}" "${pick[@]}" 2>&1)" || { bad=1; echo "$out"; }
		row="$(grep -m1 '^BENCHMARK_RESULT' <<<"$out")"
		get() { grep -oE " $1=[0-9.]+" <<<" $row" | head -n 1 | cut -d= -f2; }
		cost="$(grep -oE 'cpu_frame_ms=[0-9.]+' <<<"$out" | head -n 1 | cut -d= -f2)"
		grep -E '^PERF (wave14|chain|relics|final|purification|replay)' <<<"$out"
		table+="$(printf '%-10s %8s %8s %9s %9s %9s %6s %10s' "$name" "$(get avg_fps)" "$(get min_fps)" "$(get crowd_ms)" "$(get max_crowd_ms)" "$cost" "$(get max_draw_calls)" "$(get max_primitives)")"$'\n'
	done
	printf '%-10s %8s %8s %9s %9s %9s %6s %10s\n' cenário FPS mín. multidão pico CPU/quadro draws triângulos
	printf '%s' "$table"
	exit "$bad"
fi
for arg in "$@"; do
	case "$arg" in
		--scenario=*) SCENARIO="${arg#--scenario=}" ;;
		--sim-only) SIM_ONLY=1 ;;
		--headless) HEADLESS=1; SIM_ONLY=1 ;;
		--duration=*) DURATION="${arg#--duration=}" ;;
		--purify) PURIFY=1 ;;
		--final) FINAL=1 ;;
		--replay) REPLAY=1 ;;
		--no-outline) NO_OUTLINE=1 ;;
		--weapons) WEAPONS=1 ;;
		--allies=*) ALLIES="${arg#--allies=}" ;;
		--quality=low|--quality=high) QUALITY="${arg#--quality=}" ;;
		*) echo "Opção desconhecida: $arg" >&2; exit 2 ;;
	esac
done

STAGE="$(grep -m1 -oE 'Etapa atual: [0-9]+' "$ROOT_DIR/PROGRESSO.md" 2>/dev/null | grep -oE '[0-9]+' || echo '?')"
STAGE="${STAGE:-0}"; STAGE="$(printf "%02d" "$((10#$STAGE))" 2>/dev/null || echo "$STAGE")"
COMMIT="$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo unknown)"
if [[ -n "$(git -C "$ROOT_DIR" status --porcelain 2>/dev/null)" ]]; then
	COMMIT="${COMMIT}-dirty"
fi
MACHINE="$(uname -s)"

PREFIX=()
XVFB=0
if ! command -v timeout >/dev/null 2>&1; then
	timeout() { shift; "$@"; }
fi
GODOT_ARGS=(--path "$ROOT_DIR")
if [[ $HEADLESS -eq 1 ]]; then
	GODOT_ARGS=(--headless "${GODOT_ARGS[@]}")
	MACHINE="$MACHINE-headless"
elif [[ "$(uname -s)" == "Linux" && -z "${DISPLAY:-}" ]]; then
	if command -v xvfb-run >/dev/null 2>&1; then
		# No screen (cloud): virtual display with software OpenGL.
		PREFIX=(xvfb-run -a -s "-screen 0 1920x1080x24")
		# The cloud machine has no sound card either: use the dummy audio driver.
		GODOT_ARGS+=(--rendering-driver opengl3 --audio-driver Dummy)
		MACHINE="$MACHINE-xvfb"
		XVFB=1
	else
		echo "Sem tela e sem xvfb-run: use --headless." >&2
		exit 2
	fi
fi

EXTRA_ARGS=()
if [[ $PURIFY -eq 1 ]]; then
	EXTRA_ARGS+=(--purify-every=2)
	MACHINE="$MACHINE-purify"
fi
if [[ $FINAL -eq 1 ]]; then
	EXTRA_ARGS+=(--final-battle)
	MACHINE="$MACHINE-final"
fi
if [[ $REPLAY -eq 1 ]]; then
	EXTRA_ARGS+=(--replay)
	MACHINE="$MACHINE-replay"
fi
if [[ ${WEAPONS:-0} -eq 1 ]]; then
	EXTRA_ARGS+=(--full-hands)
	MACHINE="$MACHINE-weapons"
fi
if [[ $NO_OUTLINE -eq 1 ]]; then
	EXTRA_ARGS+=(--no-unit-outline)
	MACHINE="$MACHINE-no-outline"
fi
if [[ -n "$SCENARIO" ]]; then
	EXTRA_ARGS+=("--scenario=$SCENARIO")
	MACHINE="$MACHINE-$SCENARIO"
fi
EXTRA_ARGS+=("--quality=$QUALITY")
if [[ -n "$ALLIES" ]]; then
	EXTRA_ARGS+=("--allies=$ALLIES")
	MACHINE="$MACHINE-allies$ALLIES"
fi
if [[ "$QUALITY" == low ]]; then
	MACHINE="$MACHINE-low"
fi

LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
echo "Benchmark: Etapa $STAGE, commit $COMMIT, máquina $MACHINE, ${DURATION}s..."
timeout $((DURATION + 120)) "${PREFIX[@]}" "$GODOT" "${GODOT_ARGS[@]}" res://scenes/benchmark/benchmark.tscn -- \
	--benchmark-quit --stage="$STAGE" --commit="$COMMIT" --machine="$MACHINE" --duration="$DURATION" "${EXTRA_ARGS[@]}" 2>&1 | strip_ansi >> "$LOG"
code=${PIPESTATUS[0]}

RESULT="$(grep -m1 '^BENCHMARK_RESULT' "$LOG" || true)"
if [[ $code -ne 0 || -z "$RESULT" ]]; then
	cat "$LOG"
	echo "BENCHMARK FALHOU: o benchmark não terminou (código $code)."
	exit 1
fi
# Errors in the log also fail the run. Audio driver messages from machines without a
# sound card (cloud) and the V-Sync message of the virtual display are ignored here:
# they come from the machine, not the project.
FILTERED="$(mktemp)"
IGNORE='ALSA|audio_driver_alsa|All audio drivers failed|audio_driver.cpp|^\s+at: (init_output_device|initialize)'
if [[ $XVFB -eq 1 ]]; then
	# Software OpenGL on the virtual display cannot turn V-Sync off (machine limitation).
	IGNORE="$IGNORE|Could not set V-Sync mode"
fi
grep -vE "$IGNORE" "$LOG" > "$FILTERED" || true
if ! scan_log "$FILTERED"; then
	rm -f "$FILTERED"
	echo "BENCHMARK FALHOU: erros na saída."
	exit 1
fi
rm -f "$FILTERED"

value() { echo " $RESULT" | grep -oE " $1=[0-9.]+" | head -n 1 | cut -d= -f2; }
AVG_FPS="$(value avg_fps)"
MIN_FPS="$(value min_fps)"
CROWD_MS="$(value crowd_ms)"
echo "$RESULT"
# Time breakdown per system (PerfProbe), for the profiling notes in PROGRESSO.md.
grep '^PERF ' "$LOG" || true
echo "FPS médio: $AVG_FPS | FPS mínimo: $MIN_FPS | 1% low: $(value low1_fps) | multidão: $CROWD_MS ms (simulação $(value sim_ms) + render $(value render_ms)), pico $(value max_crowd_ms) ms"

CPU_MS="$(value cpu_ms)"
DRAWS="$(value draw_calls)"
PRIMS="$(value primitives)"
MAX_CPU_MS="${BENCH_MAX_CPU_MS:-8}"
MAX_DRAWS="${BENCH_MAX_DRAW_CALLS:-100}"
# Peak of triangles (coordinator, Etapa 8): 400 k in High, 200 k in Low.
MAX_PRIMS="${BENCH_MAX_PRIMITIVES:-$([[ "$QUALITY" == low ]] && echo 200000 || echo 400000)}"
PEAK_PRIMS="$(value max_primitives)"
echo "Monitores da Godot: CPU por quadro (processo + física) $CPU_MS ms (pico $(value max_cpu_ms)) | draw calls $DRAWS (pico $(value max_draw_calls)) | triângulos $PRIMS (pico $(value max_primitives))"
# Performance budget from the coordinator (Etapa 4): reported, not a failure, so the
# numbers are always recorded. Draw calls and triangles are 0 without rendering (--headless).
over=0
if awk -v v="$CPU_MS" -v t="$MAX_CPU_MS" 'BEGIN { exit !(v > t) }'; then
	echo "ACIMA DO ORÇAMENTO: CPU $CPU_MS ms > $MAX_CPU_MS ms"
	over=1
fi
if awk -v v="$DRAWS" -v t="$MAX_DRAWS" 'BEGIN { exit !(v > t) }'; then
	echo "ACIMA DO ORÇAMENTO: draw calls $DRAWS > $MAX_DRAWS"
	over=1
fi
if awk -v v="$PEAK_PRIMS" -v t="$MAX_PRIMS" 'BEGIN { exit !(v > t) }'; then
	echo "ACIMA DO ORÇAMENTO: pico de triângulos $PEAK_PRIMS > $MAX_PRIMS"
	over=1
fi
if [[ $over -eq 0 ]]; then
	echo "Orçamento de desempenho OK (CPU <= $MAX_CPU_MS ms, draw calls <= $MAX_DRAWS, pico de triângulos <= $MAX_PRIMS)."
fi

ok=1
if awk -v v="$CROWD_MS" -v t="$MAX_CROWD_MS" 'BEGIN { exit !(v > t) }'; then
	echo "ABAIXO DA META: multidão $CROWD_MS ms > $MAX_CROWD_MS ms"
	ok=0
fi
if [[ $SIM_ONLY -eq 0 ]]; then
	if awk -v v="$AVG_FPS" -v t="$MIN_AVG_FPS" 'BEGIN { exit !(v < t) }'; then
		echo "ABAIXO DA META: FPS médio $AVG_FPS < $MIN_AVG_FPS"
		ok=0
	fi
	if awk -v v="$MIN_FPS" -v t="$MIN_MIN_FPS" 'BEGIN { exit !(v < t) }'; then
		echo "ABAIXO DA META: FPS mínimo $MIN_FPS < $MIN_MIN_FPS"
		ok=0
	fi
else
	echo "(modo só-simulação: o FPS foi registrado mas não conta para a meta)"
fi
if [[ $ok -eq 1 ]]; then
	echo "BENCHMARK OK"
	exit 0
fi
echo "BENCHMARK ABAIXO DA META"
exit 1
