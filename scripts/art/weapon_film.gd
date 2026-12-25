class_name WeaponFilm
extends Node
## Pictures and clips of the weapons in the real game (never part of a release), run by
## tools/film_weapons.sh:
##   scenes/art/weapon_film.tscn -- --out=DIR [--set=tesoura:4,cabide:2]... [--moments=0.05,0.3]
##   [--guardian=jaci] [--wave=6] [--enemies=70] [--allies=0] [--force=N] [--panel] [--part=onca]
## Each --set is one picture sequence: those weapons in hand (id:level), a crowd around the sock and
## one PNG at each moment (seconds after the first of them goes off for the second time).
## --film writes a clip instead: every set for --seconds, with the name on the screen.

const MAIN: PackedScene = preload("res://scenes/main/main.tscn")
const TOUGH: float = 60.0
## Frames really drawn before a picture: the shaders need the clock to run.
const DRAWN_BEFORE: int = 4
const LONGEST_WAIT: float = 9.0

var _main: Main
var _walks: bool = false
var _walked: float = 0.0
var _out: String = "user://"
var _sets: PackedStringArray = PackedStringArray()
var _moments: PackedFloat64Array = PackedFloat64Array([0.08, 0.35])
var _wave: int = 6
var _enemies: int = 70
var _allies: int = 0
var _force: int = 0
var _panel: bool = false
var _part: StringName = &""
var _film: bool = false
var _seconds: float = 2.4
var _title: Label
var _family: Label


func _ready() -> void:
	SaveSystem.use_memory()
	SaveSystem.unlock_everything()
	for look: StringName in [Main.LOOK_PATCHES, Main.LOOK_HORDE, Main.LOOK_GUARDIAN] as Array[StringName]:
		SaveSystem.set_look(look, false)
	for arg: String in OS.get_cmdline_user_args():
		var value: String = arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--out":
				_out = value
			"--set":
				_sets.append(value)
			"--moments":
				_moments = value.split_floats(",")
			"--wave":
				_wave = value.to_int()
			"--enemies":
				_enemies = value.to_int()
			"--allies":
				_allies = value.to_int()
			"--force":
				_force = value.to_int()
			"--panel":
				_panel = true
			"--part":
				_part = StringName(value)
			"--film":
				_film = true
			"--seconds":
				_seconds = value.to_float()
			"--quality":
				Settings.set_quality(Settings.Quality.LOW if value == "low" else Settings.Quality.HIGH, false)
	GameState.guardian_invincible = true
	_main = MAIN.instantiate() as Main
	add_child(_main)
	_run.call_deferred()


func _run() -> void:
	_main.level_up.hold()
	_main.toast.visible = false
	_main.cuca_balloon.visible = false
	_main.cuca_voice.process_mode = Node.PROCESS_MODE_DISABLED
	_main.waves.set_physics_process(false)
	_main.arena.light_wave(_wave, 0.0)
	_main.waves.wave_number = _wave
	GameState.wave = _wave
	if not _panel:
		for layer: Node in _main.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = false
	if _film:
		_make_caption()
	for line: String in _sets:
		await _one(line)
	AudioManager.quit_after_silence(0)


## The candle only burns while the sock walks: it goes around in a circle.
func _physics_process(delta: float) -> void:
	_walked = _walked + delta if _walks else 0.0
	var way: Vector2 = Vector2.from_angle(_walked * 1.7) if _walks else Vector2.ZERO
	for axis: Array in [[&"move_right", way.x], [&"move_left", -way.x], [&"move_down", way.y], [&"move_up", -way.y]]:
		if float(axis[1]) > 0.05:
			Input.action_press(axis[0] as StringName, axis[1] as float)
		else:
			Input.action_release(axis[0] as StringName)


func _one(line: String) -> void:
	var weapons: WeaponSystem = _main.guardian.weapons
	weapons.clear_weapons()
	# Nothing of the weapon before stays on the floor.
	weapons.ground_effects.clear()
	_crowd_around()
	var first: WeaponRuntime = null
	var number: int = 0
	for item: String in line.split(","):
		var id: String = item.get_slice(":", 0)
		var path: String = "res://data/weapons/%s.tres" % id
		if not ResourceLoader.exists(path):
			path = "res://data/evolutions/arma_%s.tres" % id
		var weapon: WeaponData = load(path) as WeaponData
		var level: int = item.get_slice(":", 1).to_int() if item.contains(":") else 1
		var runtime: WeaponRuntime = weapon.create_runtime()
		runtime.set_level(level)
		runtime.ledger = weapons.ledger.row_for(weapon, weapons.crowd)
		# They do not all go off together.
		runtime.cooldown = 0.45 + 0.17 * float(number)
		if _part != &"":
			for part: WeaponPartData in _main.patchworks.config.weapon_parts:
				if part.unit.id == _part:
					runtime.part = part
		weapons.runtimes.append(runtime)
		first = runtime if first == null else first
		number += 1
	_walks = first is TrailWeaponRuntime
	if _film:
		_write_caption(first.data)
		await get_tree().create_timer(_seconds).timeout
		return
	# Nothing is drawn while it waits (several times faster). It needs --fixed-fps, and has to go if
	# the game ever gets GPU particles, which only move in frames that are drawn.
	RenderingServer.render_loop_enabled = false
	var waited: float = 0.0
	while first.blows < 2 and waited < LONGEST_WAIT:
		await get_tree().physics_frame
		waited += 1.0 / 60.0
	var done: float = 0.0
	for moment: float in _moments:
		var frames: int = maxi(roundi((moment - done) * float(Engine.physics_ticks_per_second)) - DRAWN_BEFORE, 0)
		for k: int in frames:
			await get_tree().process_frame
		RenderingServer.render_loop_enabled = true
		for k: int in DRAWN_BEFORE:
			await RenderingServer.frame_post_draw
		var file: String = "%s/%s_%03d.png" % [_out, line.replace(",", "+").replace(":", "").left(60), roundi(moment * 100.0)]
		get_viewport().get_texture().get_image().save_png(file)
		RenderingServer.render_loop_enabled = false
		done = moment
	print("[film] %s: %d triangles, ring %d, zoom %.2f" % [line, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), weapons.ring.triangle_count(), weapons.ring.zoom])
	RenderingServer.render_loop_enabled = true


func _crowd_around() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	var center: Vector3 = _main.guardian.global_position
	crowd.night_hp = TOUGH
	crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	crowd.despawn_team(CrowdManager.TEAM_ALLY)
	crowd.set_ally_cap(maxi(_allies, crowd.ally_cap))
	for k: int in _allies:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ALLY, center + Vector3(cos(a), 0.0, sin(a)) * (1.5 + 0.5 * sqrt(float(k))), 3 if _force > _allies * 2 else 1)
	for k: int in _enemies:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		var way: Vector3 = Vector3(cos(a), 0.0, sin(a) * 0.7) * lerpf(4.0, 13.0, fmod(float(k) * 0.618, 1.0))
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ENEMY, center + way)


func _make_caption() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var box: VBoxContainer = UiStyle.column(0)
	box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.offset_top = 18.0
	layer.add_child(box)
	_title = UiStyle.heading("", 54)
	box.add_child(_title)
	_family = UiStyle.label("", 28, UiStyle.BONE)
	_family.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_family)


func _write_caption(weapon: WeaponData) -> void:
	_title.text = tr(weapon.name_key)
	_family.text = tr(WeaponFamilies.SET.find(weapon.family).name_key)


