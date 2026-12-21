class_name Benchmark
extends Node3D
## Crowd benchmark (CLAUDE.md section 14): 120 allies + 250 enemies fighting for 30 s
## with vsync off, the Guardian invincible and a fixed camera over the whole arena.
##
## Run by tools/benchmark.sh (prints the results, appends a row to
## res://benchmark/history.csv and quits) or with F9 from the game, where the results
## are shown on screen instead. The on-screen text is debug-only and not translated.
##
## Command-line options (after "--"): --benchmark-quit, --stage=NN, --commit=HASH,
## --machine=NAME, --duration=SECONDS, --warmup=SECONDS.
##
## Etapa 4: every unit type fights (Sapo, Morcego, Onça, Saci, with their abilities and the
## enemy Morcego projectiles), the Guardian uses its starting weapon, and the Godot
## performance monitors are recorded: CPU time per frame (process + physics), draw calls
## and primitives (triangles) per frame.

const HISTORY_PATH: String = "res://benchmark/history.csv"
const HISTORY_HEADER: String = "date,stage,commit,machine,video_adapter,duration_s,allies,enemies,avg_fps,min_fps,low1_fps,avg_frame_ms,max_frame_ms,crowd_ms,sim_ms,render_ms,max_crowd_ms,physics_ticks,cpu_ms,max_cpu_ms,draw_calls,max_draw_calls,primitives,max_primitives"
const MAIN_SCENE: String = "res://scenes/main/main.tscn"
const MAX_RECORDED_FRAMES: int = 200000
const EDGE_INSET: float = 1.0
const BENCHMARK_SEED: int = 20260202

## Set by the F9 debug key: show the results on screen instead of quitting.
static var interactive: bool = false

@export_range(1.0, 600.0, 1.0, "suffix:s") var duration: float = 30.0
@export_range(0.0, 60.0, 0.5, "suffix:s") var warmup: float = 2.0
@export_range(0, 500, 1) var allies: int = 120
@export_range(0, 1000, 1) var enemies: int = 250

var _crowd: CrowdManager
var _quit_when_done: bool = true
var _stage: String = "?"
var _commit: String = "unknown"
var _machine: String = "unknown"
var _elapsed: float = 0.0
var _last_usec: int = 0
var _measuring: bool = false
var _finished: bool = false
var _frame_usec: PackedInt32Array = PackedInt32Array()
var _frames: int = 0
var _measure_start_usec: int = 0
var _second_start_usec: int = 0
var _second_frames: int = 0
var _min_second_frames: int = -1
var _sim_start_usec: int = 0
var _render_start_usec: int = 0
var _ticks_start: int = 0
var _max_crowd_usec: int = 0
var _top_up_types: int = 0
var _cpu_sum: float = 0.0
var _cpu_max: float = 0.0
var _draw_sum: float = 0.0
var _draw_max: float = 0.0
var _prim_sum: float = 0.0
var _prim_max: float = 0.0

@onready var _arena: Arena = $Arena
@onready var _guardian: Guardian = $Guardian
@onready var _label: Label = $Overlay/Panel/Label
@onready var _projectiles: ProjectileSystem = $Projectiles


func _ready() -> void:
	_read_args()
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	GameState.start_run(BENCHMARK_SEED)
	GameState.set_guardian_invincible(true)
	_crowd = _arena.crowd
	_guardian.arena_half_size = _arena.half_size()
	# The Guardian stands still in the centre; its aura and basic attack stay active.
	_guardian.set_physics_process(false)
	_guardian.weapons.crowd = _crowd
	if _guardian.data.starting_weapon != null:
		_guardian.weapons.set_weapon_level(_guardian.data.starting_weapon, 1)
	_crowd.guardian = _guardian
	_crowd.projectiles = _projectiles
	_projectiles.crowd = _crowd
	_projectiles.guardian = _guardian
	_crowd.set_ally_cap(allies)
	_top_up_types = _crowd.unit_types.size()
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_frame_usec.resize(MAX_RECORDED_FRAMES)
	_top_up()
	_label.text = "[DEBUG] Benchmark: aquecendo..."
	print("[benchmark] %d allies + %d enemies, %.0f s (+%.0f s warm-up)" % [allies, enemies, duration, warmup])


func _physics_process(_delta: float) -> void:
	if not _finished:
		_top_up()


func _process(delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	if _finished:
		return
	_elapsed += delta
	if not _measuring:
		if _elapsed >= warmup:
			_start_measuring(now)
		_last_usec = now
		return
	var frame: int = now - _last_usec
	_last_usec = now
	if _frames < MAX_RECORDED_FRAMES:
		_frame_usec[_frames] = frame
	_frames += 1
	_max_crowd_usec = maxi(_max_crowd_usec, _crowd.last_sim_usec + _crowd.last_render_usec)
	var cpu: float = (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
	var draws: float = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims: float = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	_cpu_sum += cpu
	_cpu_max = maxf(_cpu_max, cpu)
	_draw_sum += draws
	_draw_max = maxf(_draw_max, draws)
	_prim_sum += prims
	_prim_max = maxf(_prim_max, prims)
	_second_frames += 1
	if now - _second_start_usec >= 1000000:
		if _min_second_frames < 0 or _second_frames < _min_second_frames:
			_min_second_frames = _second_frames
		_second_frames = 0
		_second_start_usec = now
	if float(now - _measure_start_usec) >= duration * 1000000.0:
		_finish(now)


func _unhandled_input(event: InputEvent) -> void:
	if _finished and interactive and event.is_action_pressed(&"pause"):
		interactive = false
		get_tree().change_scene_to_file.call_deferred(MAIN_SCENE)


func _start_measuring(now: int) -> void:
	_measuring = true
	_measure_start_usec = now
	_second_start_usec = now
	_sim_start_usec = _crowd.total_sim_usec
	_render_start_usec = _crowd.total_render_usec
	_ticks_start = _crowd.total_ticks
	_label.text = "[DEBUG] Benchmark: medindo %.0f s..." % duration


## Keeps the load constant: refills allies around the Guardian and enemies at the edges.
func _top_up() -> void:
	var rng: RandomNumberGenerator = GameState.rng_spawn
	var center: Vector3 = _guardian.global_position
	while _crowd.ally_count < allies:
		var angle: float = rng.randf() * TAU
		var radius: float = rng.randf_range(1.5, 6.0)
		var at: Vector3 = center + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if _crowd.spawn_unit(rng.randi_range(0, _top_up_types - 1), CrowdManager.TEAM_ALLY, at) < 0:
			break
	while _crowd.enemy_count < enemies:
		var at: Vector3 = _arena.data.random_edge_point(rng, EDGE_INSET)
		if _crowd.spawn_unit(rng.randi_range(0, _top_up_types - 1), CrowdManager.TEAM_ENEMY, at) < 0:
			break


func _finish(now: int) -> void:
	_finished = true
	var elapsed_s: float = float(now - _measure_start_usec) / 1000000.0
	var recorded: int = mini(_frames, MAX_RECORDED_FRAMES)
	var times: PackedInt32Array = _frame_usec.slice(0, recorded)
	times.sort()
	var max_frame: int = times[recorded - 1] if recorded > 0 else 0
	var worst_count: int = maxi(1, int(ceilf(float(recorded) * 0.01)))
	var worst_sum: int = 0
	for k: int in worst_count:
		worst_sum += times[recorded - 1 - k]
	var ticks: int = _crowd.total_ticks - _ticks_start
	var sim_ms: float = float(_crowd.total_sim_usec - _sim_start_usec) / float(maxi(ticks, 1)) / 1000.0
	var render_ms: float = float(_crowd.total_render_usec - _render_start_usec) / float(maxi(ticks, 1)) / 1000.0
	var results: Dictionary = {
		"avg_fps": float(_frames) / maxf(elapsed_s, 0.001),
		"min_fps": float(maxi(_min_second_frames, 0)),
		"low1_fps": 1000000.0 / maxf(float(worst_sum) / float(worst_count), 1.0),
		"avg_frame_ms": elapsed_s * 1000.0 / float(maxi(_frames, 1)),
		"max_frame_ms": float(max_frame) / 1000.0,
		"crowd_ms": sim_ms + render_ms,
		"sim_ms": sim_ms,
		"render_ms": render_ms,
		"max_crowd_ms": float(_max_crowd_usec) / 1000.0,
		"physics_ticks": ticks,
		"allies": _crowd.ally_count,
		"enemies": _crowd.enemy_count,
		"cpu_ms": _cpu_sum / float(maxi(_frames, 1)),
		"max_cpu_ms": _cpu_max,
		"draw_calls": _draw_sum / float(maxi(_frames, 1)),
		"max_draw_calls": _draw_max,
		"primitives": _prim_sum / float(maxi(_frames, 1)),
		"max_primitives": _prim_max,
	}
	var line: String = "BENCHMARK_RESULT avg_fps=%.1f min_fps=%.1f low1_fps=%.1f avg_frame_ms=%.2f max_frame_ms=%.2f crowd_ms=%.3f sim_ms=%.3f render_ms=%.3f max_crowd_ms=%.3f physics_ticks=%d allies=%d enemies=%d cpu_ms=%.3f max_cpu_ms=%.3f draw_calls=%.1f max_draw_calls=%.0f primitives=%.0f max_primitives=%.0f" % [
		results["avg_fps"], results["min_fps"], results["low1_fps"], results["avg_frame_ms"], results["max_frame_ms"],
		results["crowd_ms"], results["sim_ms"], results["render_ms"], results["max_crowd_ms"], results["physics_ticks"],
		results["allies"], results["enemies"], results["cpu_ms"], results["max_cpu_ms"], results["draw_calls"],
		results["max_draw_calls"], results["primitives"], results["max_primitives"]]
	print(line)
	_label.text = "[DEBUG] Benchmark (%d aliados + %d inimigos, %.0f s)\nFPS médio: %.1f   FPS mínimo: %.1f   1%% low: %.1f\nFrame: médio %.2f ms, máximo %.2f ms\nMultidão: %.2f ms por tick (simulação %.2f + render %.2f)\nCPU (processo + física): %.2f ms   Draw calls: %.0f   Triângulos: %.0f\nEsc / Start: voltar" % [
		allies, enemies, duration, results["avg_fps"], results["min_fps"], results["low1_fps"],
		results["avg_frame_ms"], results["max_frame_ms"], results["crowd_ms"], results["sim_ms"], results["render_ms"],
		results["cpu_ms"], results["draw_calls"], results["primitives"]]
	if _quit_when_done and not interactive:
		_append_history(results)
		get_tree().quit(0)


func _append_history(results: Dictionary) -> void:
	if OS.has_feature("template"):
		return
	var path: String = ProjectSettings.globalize_path(HISTORY_PATH)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var exists: bool = FileAccess.file_exists(path)
	var file: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE if exists else FileAccess.WRITE)
	if file == null:
		push_error("Benchmark: cannot write %s" % path)
		return
	if exists:
		file.close()
		_migrate_history(path)
		file = FileAccess.open(path, FileAccess.READ_WRITE)
		file.seek_end()
	else:
		file.store_line(HISTORY_HEADER)
	var adapter: String = RenderingServer.get_video_adapter_name().replace(",", " ")
	var row: PackedStringArray = PackedStringArray([
		Time.get_datetime_string_from_system(), _stage, _commit, _machine, adapter,
		"%.0f" % duration, str(results["allies"]), str(results["enemies"]),
		"%.1f" % results["avg_fps"], "%.1f" % results["min_fps"], "%.1f" % results["low1_fps"],
		"%.2f" % results["avg_frame_ms"], "%.2f" % results["max_frame_ms"],
		"%.3f" % results["crowd_ms"], "%.3f" % results["sim_ms"], "%.3f" % results["render_ms"],
		"%.3f" % results["max_crowd_ms"], str(results["physics_ticks"]),
		"%.3f" % results["cpu_ms"], "%.3f" % results["max_cpu_ms"],
		"%.1f" % results["draw_calls"], "%.0f" % results["max_draw_calls"],
		"%.0f" % results["primitives"], "%.0f" % results["max_primitives"],
	])
	file.store_line(",".join(row))
	file.close()
	print("[benchmark] row appended to %s" % HISTORY_PATH)


## Older rows (before Etapa 4) have fewer columns: rewrite the header and pad them.
func _migrate_history(path: String) -> void:
	var text: String = FileAccess.get_file_as_string(path)
	var lines: PackedStringArray = text.strip_edges(false, true).split("\n")
	if lines.is_empty() or lines[0] == HISTORY_HEADER:
		return
	var columns: int = HISTORY_HEADER.split(",").size()
	var out: PackedStringArray = PackedStringArray([HISTORY_HEADER])
	for k: int in range(1, lines.size()):
		var row: String = lines[k]
		var missing: int = columns - row.split(",").size()
		out.append(row + ",".repeat(maxi(missing, 0)))
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	file.close()


func _read_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--benchmark-quit":
			_quit_when_done = true
			interactive = false
		elif arg.begins_with("--stage="):
			_stage = arg.trim_prefix("--stage=")
		elif arg.begins_with("--commit="):
			_commit = arg.trim_prefix("--commit=")
		elif arg.begins_with("--machine="):
			_machine = arg.trim_prefix("--machine=")
		elif arg.begins_with("--duration="):
			duration = maxf(arg.trim_prefix("--duration=").to_float(), 1.0)
		elif arg.begins_with("--warmup="):
			warmup = maxf(arg.trim_prefix("--warmup=").to_float(), 0.0)
	if interactive:
		_quit_when_done = false
