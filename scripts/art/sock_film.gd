class_name SockFilm
extends Node
## The power of each sock happening in the real game (never part of a release), run by
## tools/film_socks.sh, one process per sock:
##   scenes/art/sock_film.tscn -- --guardian=bebe --out=DIR [--moments=1.2,3.4] [--film] [--seconds=10]
## Without --film it saves one PNG at each moment (seconds from the start of the scene).

const MAIN: PackedScene = preload("res://scenes/main/main.tscn")
const CIRCLE: HazardData = preload("res://data/hazards/salto_da_elite.tres")
const LINE: HazardData = preload("res://data/hazards/raio_da_cuca.tres")
const DRAWN_BEFORE: int = 3
const LEAVES_AT: float = 0.3
const WALK_SECONDS: float = 0.55

var _main: Main
var _out: String = "user://"
var _moments: PackedFloat64Array = PackedFloat64Array()
var _film: bool = false
var _seconds: float = 10.0
var _clock: float = 0.0
var _running: bool = false
var _done: int = 0
var _walk: Vector2 = Vector2.ZERO
var _walk_left: float = 0.0
var _side: float = 1.0
var _kills: float = 0.0
var _enemies: int = 34


func _ready() -> void:
	SaveSystem.use_memory()
	SaveSystem.unlock_everything()
	for look: StringName in [Main.LOOK_PATCHES, Main.LOOK_HORDE, Main.LOOK_GUARDIAN] as Array[StringName]:
		SaveSystem.set_look(look, false)
	SaveSystem.set_setting(Hud.NAMES_SEEN, true)
	SaveSystem.set_setting(Main.GOLD_SEEN, true)
	for arg: String in OS.get_cmdline_user_args():
		var value: String = arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--out":
				_out = value
			"--moments":
				_moments = value.split_floats(",")
			"--film":
				_film = true
			"--seconds":
				_seconds = value.to_float()
			"--enemies":
				_enemies = value.to_int()
	GameState.guardian_invincible = true
	_main = MAIN.instantiate() as Main
	add_child(_main)
	if OS.get_cmdline_user_args().has("--touch"):
		_main.touch_controls.set_enabled(true)
		_main.hud.set_touch_layout(true)
	_begin.call_deferred()


func _begin() -> void:
	_main.level_up.hold()
	_main.toast.visible = false
	_main.cuca_balloon.visible = false
	_main.cuca_voice.process_mode = Node.PROCESS_MODE_DISABLED
	_main.threats.process_mode = Node.PROCESS_MODE_DISABLED
	_main.waves.set_physics_process(false)
	_main.arena.light_wave(6, 0.0)
	_main.waves.wave_number = 6
	GameState.wave = 6
	var crowd: CrowdManager = _main.arena.crowd
	crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	crowd.night_hp = 6.0
	if _main.guardian.data.id == &"bebe":
		_enemies = 16
	_fill()
	match _main.guardian.data.id:
		&"general":
			crowd.set_ally_cap(130)
			_friends(26)
		&"jaci":
			_main.freed.kept = 0.15
		&"ibere":
			_friends(14)
			_main.body_patches.progress = _main.body_patches.data.per_patch - 6
	# Only the blows of the scene: a crowd around her would hide the power.
	_main.guardian.safe = true
	_running = true
	if _film:
		return
	RenderingServer.render_loop_enabled = false


func _fill() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	var center: Vector3 = _main.guardian.global_position
	for k: int in maxi(_enemies - crowd.enemy_count, 0):
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE + _clock
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ENEMY, center + Vector3(cos(a), 0.0, sin(a) * 0.8) * lerpf(5.0, 10.0, fmod(float(k) * 0.618, 1.0)))


func _friends(count: int) -> void:
	var crowd: CrowdManager = _main.arena.crowd
	for k: int in maxi(count - crowd.ally_count, 0):
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit((k * 7) % 6, CrowdManager.TEAM_ALLY, _main.guardian.global_position + Vector3(cos(a), 0.0, sin(a)) * (2.0 + 0.5 * sqrt(float(k))))


func _physics_process(delta: float) -> void:
	if not _running:
		return
	var before: float = _clock
	_clock += delta
	match _main.guardian.data.id:
		&"bebe":
			_baby(before)
		&"jaci":
			_free_toys(delta, 4.0)
		&"general":
			for plan: Array in [[1.2, 31], [4.0, 71], [6.6, 124]]:
				if _passed(before, plan[0] as float):
					_friends(plan[1] as int)
		&"ibere":
			_free_toys(delta, 3.6)
			if _passed(before, 5.0):
				_main.body_patches.progress = _main.body_patches.data.per_patch - 3
			for at: float in [3.6, 7.2] as Array[float]:
				if _passed(before, at):
					_main.guardian.safe = false
					_main.guardian.take_damage(12.0, &"melee")
					_main.guardian.safe = true
	if _passed(before, 3.0) or _passed(before, 6.0):
		_fill()
	_walk_left -= delta
	_steer(_walk if _walk_left > 0.0 else Vector2.ZERO)
	if _film:
		if _clock >= _seconds:
			_running = false
			AudioManager.quit_after_silence(0)
	elif _done < _moments.size() and _clock >= _moments[_done] - float(DRAWN_BEFORE) / 60.0:
		_shoot(_moments[_done])
		_done += 1


func _passed(before: float, at: float) -> bool:
	return before < at and _clock >= at


## Marks fall on her; she waits for the gold, like a player who knows.
func _baby(before: float) -> void:
	var here: Vector3 = _main.guardian.global_position
	if _passed(before, 0.4) or _passed(before, 5.2):
		_main.hazards.mark(CIRCLE, here)
	if _passed(before, 2.8) or _passed(before, 7.4):
		var from: Vector3 = here - Vector3(7.0, 0.0, 0.0)
		_main.hazards.mark(LINE, from, Vector2(1.0, 0.0))
	if _main.hazards.open_for() < LEAVES_AT and _walk_left <= 0.0:
		_side = -_side
		_walk = Vector2(_side, 0.0) if _clock < 2.6 or (_clock > 5.0 and _clock < 7.2) else Vector2(0.0, _side)
		_walk_left = WALK_SECONDS


## The nearest enemies lose their thread, [param rate] per second.
func _free_toys(delta: float, rate: float) -> void:
	_kills += delta * rate
	var crowd: CrowdManager = _main.arena.crowd
	while _kills >= 1.0:
		_kills -= 1.0
		var unit: int = crowd.get_nearest(_main.guardian.global_position, CrowdManager.TEAM_ENEMY, 9.0)
		if unit < 0:
			return
		crowd.convert_unit(unit)


func _steer(way: Vector2) -> void:
	for axis: Array in [[&"move_right", way.x], [&"move_left", -way.x], [&"move_down", way.y], [&"move_up", -way.y]]:
		if float(axis[1]) > 0.05:
			Input.action_press(axis[0] as StringName, axis[1] as float)
		else:
			Input.action_release(axis[0] as StringName)


func _shoot(moment: float) -> void:
	RenderingServer.render_loop_enabled = true
	for k: int in DRAWN_BEFORE:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%04d.png" % [_out, _main.guardian.data.id, roundi(moment * 100.0)])
	print("[film] %s %.2f: %s, %d triangles, %d draw calls" % [_main.guardian.data.id, moment, _main.hud.power_text(),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	RenderingServer.render_loop_enabled = false
	if _done >= _moments.size():
		RenderingServer.render_loop_enabled = true
		_running = false
		AudioManager.quit_after_silence(0)
