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

const HISTORY_PATH: String = "res://benchmark/history.csv"
const HISTORY_HEADER: String = "date,stage,commit,machine,video_adapter,duration_s,allies,enemies,avg_fps,min_fps,low1_fps,avg_frame_ms,max_frame_ms,crowd_ms,sim_ms,render_ms,max_crowd_ms,physics_ticks"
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

@onready var _arena: Arena = $Arena
@onready var _guardian: Guardian = $Guardian
@onready var _label: Label = $Overlay/Panel/Label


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
	(_guardian.get_node("AutoAttack") as GuardianAutoAttack).crowd = _crowd
	_crowd.guardian = _guardian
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
	}
	var line: String = "BENCHMARK_RESULT avg_fps=%.1f min_fps=%.1f low1_fps=%.1f avg_frame_ms=%.2f max_frame_ms=%.2f crowd_ms=%.3f sim_ms=%.3f render_ms=%.3f max_crowd_ms=%.3f physics_ticks=%d allies=%d enemies=%d" % [
		results["avg_fps"], results["min_fps"], results["low1_fps"], results["avg_frame_ms"], results["max_frame_ms"],
		results["crowd_ms"], results["sim_ms"], results["render_ms"], results["max_crowd_ms"], results["physics_ticks"],
		results["allies"], results["enemies"]]
	print(line)
	_label.text = "[DEBUG] Benchmark (%d aliados + %d inimigos, %.0f s)\nFPS médio: %.1f   FPS mínimo: %.1f   1%% low: %.1f\nFrame: médio %.2f ms, máximo %.2f ms\nMultidão: %.2f ms por tick (simulação %.2f + render %.2f)\nEsc / Start: voltar" % [
		allies, enemies, duration, results["avg_fps"], results["min_fps"], results["low1_fps"],
		results["avg_frame_ms"], results["max_frame_ms"], results["crowd_ms"], results["sim_ms"], results["render_ms"]]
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
	])
	file.store_line(",".join(row))
	file.close()
	print("[benchmark] row appended to %s" % HISTORY_PATH)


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
