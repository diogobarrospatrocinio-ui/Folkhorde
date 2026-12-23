class_name DebugTools
extends CanvasLayer
## Debug keys F1–F9 (CLAUDE.md section 13). Removed automatically in release builds.
## The overlay text is debug-only and intentionally not translated.

const OVERLAY_REFRESH_SECONDS: float = 0.25
const LUZ_PER_PRESS: int = 100
const DEBUG_SPAWN_COUNT: int = 100
const DEBUG_ALLY_SPAWN_RADIUS: float = 6.0
const DEBUG_EDGE_INSET: float = 1.0
const BENCHMARK_SCENE: String = "res://scenes/benchmark/benchmark.tscn"
## Loaded by path: a release build has no benchmark, and a script that names a class that is
## not there does not load at all.
const BENCHMARK_SCRIPT: String = "res://scripts/debug/benchmark.gd"

@onready var _panel: PanelContainer = $Panel
@onready var _label: Label = $Panel/Label

var _refresh_timer: float = 0.0
var _frame_time_accum: float = 0.0
var _frame_count: int = 0
var _frame_time_ms: float = 0.0
## Debug-only randomness (positions of F4 units); never used for gameplay.
var _debug_rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	# Hidden at start so the playtest shows only the real HUD; F1 shows it.
	_panel.visible = false
	_refresh_overlay()


func _process(delta: float) -> void:
	_frame_time_accum += delta
	_frame_count += 1
	_refresh_timer -= delta
	if _refresh_timer <= 0.0:
		_refresh_timer = OVERLAY_REFRESH_SECONDS
		_frame_time_ms = (_frame_time_accum / maxf(float(_frame_count), 1.0)) * 1000.0
		_frame_time_accum = 0.0
		_frame_count = 0
		if _panel.visible:
			_refresh_overlay()


func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if handle_debug_key(key.keycode):
		get_viewport().set_input_as_handled()


## Runs the action bound to a debug key. Returns true if the key was a debug key.
func handle_debug_key(keycode: Key) -> bool:
	match keycode:
		KEY_F1:
			_panel.visible = not _panel.visible
			if _panel.visible:
				_refresh_overlay()
		KEY_F2:
			print("[debug] F2: skip to the next wave")
			EventBus.debug_skip_wave_requested.emit()
		KEY_F3:
			GameState.add_luz(LUZ_PER_PRESS)
			print("[debug] F3: +%d Luz -> %d" % [LUZ_PER_PRESS, GameState.luz])
		KEY_F4:
			var spawned: Vector2i = spawn_debug_units(DEBUG_SPAWN_COUNT, DEBUG_SPAWN_COUNT)
			print("[debug] F4: spawned %d allies + %d enemies (caps respected)" % [spawned.x, spawned.y])
		KEY_F5:
			GameState.set_guardian_invincible(not GameState.guardian_invincible)
			print("[debug] F5: invincible = %s" % GameState.guardian_invincible)
		KEY_F6:
			print("[debug] F6: save reset")
			SaveSystem.reset_progress()
		KEY_F7:
			print("[debug] F7: everything unlocked (counts from the next run on)")
			SaveSystem.unlock_everything()
		KEY_F8:
			print("[debug] F8: Elite Dourada %s" % ("here it comes" if spawn_golden_elite() else "refused"))
		KEY_F9:
			print("[debug] F9: starting the benchmark scene")
			(load(BENCHMARK_SCRIPT) as GDScript).set(&"interactive", true)
			get_tree().change_scene_to_file.call_deferred(BENCHMARK_SCENE)
		_:
			return false
	_refresh_overlay()
	return true


## Spawns allies around the Guardian and enemies at the arena edges, up to the caps.
## Returns (allies spawned, enemies spawned).
func spawn_debug_units(allies: int, enemies: int) -> Vector2i:
	var crowd: CrowdManager = _crowd()
	if crowd == null:
		return Vector2i.ZERO
	var center: Vector3 = crowd.guardian_position
	var made: Vector2i = Vector2i.ZERO
	var types: int = crowd.unit_types.size()
	for n: int in allies:
		var angle: float = _debug_rng.randf() * TAU
		var radius: float = _debug_rng.randf_range(1.5, DEBUG_ALLY_SPAWN_RADIUS)
		var at: Vector3 = center + Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		if crowd.spawn_unit(_debug_rng.randi_range(0, types - 1), CrowdManager.TEAM_ALLY, at) >= 0:
			made.x += 1
	for n: int in enemies:
		var at: Vector3 = crowd.arena_data.random_edge_point(_debug_rng, DEBUG_EDGE_INSET)
		if crowd.spawn_unit(_debug_rng.randi_range(0, types - 1), CrowdManager.TEAM_ENEMY, at) >= 0:
			made.y += 1
	return made


## An Elite Dourada at the edge of the arena.
func spawn_golden_elite() -> bool:
	var crowd: CrowdManager = _crowd()
	if crowd == null:
		return false
	var elite: int = crowd.spawn_elite(0, crowd.arena_data.random_edge_point(_debug_rng, DEBUG_EDGE_INSET + 3.0))
	if elite >= 0:
		crowd.make_golden(elite)
	return elite >= 0


func _crowd() -> CrowdManager:
	return get_tree().get_first_node_in_group(&"crowd_manager") as CrowdManager


func is_overlay_visible() -> bool:
	return _panel.visible


func overlay_text() -> String:
	return _label.text


func _refresh_overlay() -> void:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("[DEBUG]  F1 overlay | F2 next wave | F3 +100 Luz | F4 spawn | F5 no death | F6 reset save | F7 unlock all | F8 golden elite | F9 benchmark")
	lines.append("FPS: %d   frame: %.2f ms" % [Engine.get_frames_per_second(), _frame_time_ms])
	var crowd: CrowdManager = _crowd()
	if crowd != null:
		lines.append("Crowd sim: %.2f ms + render %.2f ms   Allies: %d/%d   Enemies: %d/%d" % [
			crowd.avg_sim_ms, crowd.avg_render_ms, crowd.ally_count, crowd.ally_cap, crowd.enemy_count, crowd.enemy_cap])
	else:
		lines.append("Crowd sim: -- ms   Allies: 0   Enemies: 0")
	lines.append("Luz: %d   Invincible: %s   Wave: %d" % [GameState.luz, "ON" if GameState.guardian_invincible else "off", GameState.wave])
	if crowd != null:
		lines.append("Legion Force: %d   Hits on Guardian: %d   Absorbed by allies: %d" % [
			crowd.legion_force, crowd.guardian_hits_total, crowd.absorbed_hits_total])
	var guardian: Guardian = crowd.guardian if crowd != null else null
	if guardian != null and guardian.fury != null:
		lines.append("Guardian HP: %.0f/%.0f   Fury: %s (damage x%.2f, speed x%.2f, aura %.1f m)" % [
			guardian.hp, guardian.max_hp(), "ON" if guardian.is_furious() else ("off" if guardian.fury.unlocked else "locked"),
			guardian.damage_multiplier(), guardian.fury.speed_multiplier(), guardian.aura_radius()])
	_label.text = "\n".join(lines)
