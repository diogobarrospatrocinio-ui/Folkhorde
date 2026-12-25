class_name PowerFilm
extends Node
## One clip of a Truque or of a Badalada in the real game, for the video and the pictures of the
## Grande Atualização (never part of a release): a crew, a crowd of enemies and the name on the
## screen. Run by tools/film_powers.sh:
##   scenes/art/power_film.tscn -- --guardian=jaci --trick=puxao [--upgrade=puxao_novelo]
##   [--wave=8] [--seconds=6] [--shot=file.png --at=2.2]
## --patchwork=sapo_bomba [--level=2] films one Remendado using its power, from close by.
## --lesson films the first sewing of a new player: the shop, the three steps and the cinematic.

const MAIN: PackedScene = preload("res://scenes/main/main.tscn")
const ALLIES: int = 36
const ENEMIES: int = 100
const USE_AT: float = 1.3
const CAPTION_SIZE: int = 54
const PATCH_ZOOM: float = 11.0
const LESSON_WAVE: int = 3

var _main: Main
var _kind: String = "trick"
var _wave: int = 6
var _seconds: float = 6.0
var _shot: String = ""
var _shot_at: float = 2.5
var _upgrade: StringName = &""
var _patchwork: StringName = &""
var _level: int = 1
var _lesson: bool = false
var _toy: PatchworkToy
var _time: float = 0.0
var _used: bool = false
var _center: Vector3 = Vector3.ZERO


func _ready() -> void:
	SaveSystem.use_memory()
	SaveSystem.unlock_everything()
	for look: StringName in [Main.LOOK_PATCHES, Main.LOOK_HORDE, Main.LOOK_GUARDIAN] as Array[StringName]:
		SaveSystem.set_look(look, false)
	for arg: String in OS.get_cmdline_user_args():
		var value: String = arg.get_slice("=", 1)
		match arg.get_slice("=", 0):
			"--chime":
				_kind = "chime"
			"--wave":
				_wave = value.to_int()
			"--seconds":
				_seconds = value.to_float()
			"--shot":
				_shot = value
			"--at":
				_shot_at = value.to_float()
			"--patchwork":
				_patchwork = StringName(value)
			"--level":
				_level = value.to_int()
			"--lesson":
				_lesson = true
			"--upgrade":
				_upgrade = StringName(value)
	_main = MAIN.instantiate() as Main
	add_child(_main)
	set_physics_process(false)
	_set_the_scene.call_deferred()


func _set_the_scene() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	GameState.set_guardian_invincible(true)
	_main.level_up.hold()
	# Nobody talks over the powers.
	_main.toast.visible = false
	_main.cuca_balloon.visible = false
	_main.cuca_voice.process_mode = Node.PROCESS_MODE_DISABLED
	_main.waves.set_physics_process(false)
	_main.arena.light_wave(_wave, 0.0)
	_main.waves.wave_number = _wave
	GameState.wave = _wave
	_center = _main.guardian.global_position
	if _lesson:
		_film_the_lesson()
		return
	if _patchwork != &"":
		_bring_the_patchwork()
		set_physics_process(true)
		return
	for k: int in mini(ALLIES, crowd.ally_cap) - crowd.ally_count if not crowd.no_allies else 0:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ALLY, _center + Vector3(cos(a), 0.0, sin(a)) * (1.2 + 0.42 * sqrt(float(k))), 1 + k % 2)
	for k: int in ENEMIES:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ENEMY, _center + Vector3(cos(a), 0.0, sin(a) * 0.75) * lerpf(5.0, 15.0, fmod(float(k) * 0.618, 1.0)))
	for upgrade: TrickUpgradeData in _main.ability.data().first_upgrades + _main.ability.data().second_upgrades:
		if upgrade.id == _upgrade:
			_main.ability.learn(upgrade)
	_main.chime.marks = float(_main.chime.config.marks) if _kind == "chime" else 5.0
	_caption()
	set_physics_process(true)


## One Remendado beside the sock, with a crowd it can reach.
func _bring_the_patchwork() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	var table: PatchworkSystem = _main.patchworks
	var recipe: PatchworkData = table.config.recipe(_patchwork)
	crowd.night_hp = 3.0
	crowd.despawn_team(CrowdManager.TEAM_ALLY)
	table.threads = _level
	for turn: int in _level:
		for unit: UnitData in recipe.toys():
			for k: int in table.cost() + (2 if turn == 0 else 0):
				var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
				crowd.spawn_over_cap(crowd.type_index_of(unit.id), _center + Vector3(cos(a), 0.0, sin(a)) * 2.4, 1)
		_toy = table.sew(recipe)
	for k: int in 24:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		crowd.spawn_unit(k % 6, CrowdManager.TEAM_ENEMY, _center + Vector3(cos(a), 0.0, sin(a) * 0.8) * lerpf(6.5, 11.0, fmod(float(k) * 0.618, 1.0)))
	_main.hud.visible = false
	_toy.rest_left = USE_AT
	_main.camera.config = null
	_main.camera.min_zoom = 6.0
	_main.camera.target_zoom = PATCH_ZOOM
	_main.camera.zoom_distance = PATCH_ZOOM
	_main.camera.target = _toy.body
	_main.camera.snap_to_target()
	_write_caption(tr(recipe.name_key), "%s + %s" % [tr(recipe.toy_a.short_name_key), tr(recipe.toy_b.short_name_key)])


## A new player after wave 3: the robot does what the balloon says, at the pace of a person.
func _film_the_lesson() -> void:
	var crowd: CrowdManager = _main.arena.crowd
	SaveSystem.reset_progress()
	SaveSystem.set_setting(SewingShow.SEEN, false)
	for id: StringName in [&"sapo", &"morcego"] as Array[StringName]:
		for k: int in 9 if id == &"sapo" else 7:
			crowd.spawn_over_cap(crowd.type_index_of(id), _center + Vector3(-3.0 + 0.7 * float(k), 0.0, 2.0 if id == &"sapo" else 3.0))
	_main.waves.wave_number = LESSON_WAVE
	_main.patchworks.threads = 1
	GameState.luz = 45
	_main.shop.open_shop(LESSON_WAVE + 1, _main.level_up.build)
	_main.shop_screen.open_screen()
	get_tree().paused = true
	var pilot: BuildPilot = BuildPilot.new(&"multidao", _main)
	await get_tree().create_timer(2.2).timeout
	await pilot.sew_on_screen(1.5)
	await get_tree().create_timer(1.0).timeout
	AudioManager.quit_after_silence(0)


func _caption() -> void:
	var power: PowerData = _main.chime.power_data() if _kind == "chime" else _main.ability.power_data()
	_write_caption(tr(power.name_key), "%s · %s" % ["Badalada" if _kind == "chime" else "Truque", tr(_main.guardian.data.display_name_key)])


func _write_caption(title: String, below: String) -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var box: VBoxContainer = UiStyle.column(0)
	box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	# The panel of the run is hidden while a Remendado is filmed.
	box.offset_top = 128.0 if _toy == null else 14.0
	layer.add_child(box)
	box.add_child(UiStyle.heading(title, CAPTION_SIZE))
	var who: Label = UiStyle.label(below, 26, UiStyle.BONE)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(who)


func _physics_process(delta: float) -> void:
	_time += delta
	if _toy == null:
		_walk()
	if not _used and _time >= USE_AT:
		_used = true
		if _toy != null:
			pass
		elif _kind == "chime":
			_main.chime.use()
		else:
			_main.ability.use()
	if _shot != "" and _time >= _shot_at:
		var path: String = _shot
		_shot = ""
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(path)
		print("[film] %s" % path)
	if _time >= _seconds:
		set_physics_process(false)
		AudioManager.quit_after_silence(0)


## To the right before the Truque; a circle for the Linha Solta; a slow walk otherwise.
func _walk() -> void:
	var way: Vector2 = Vector2.RIGHT * 0.55
	if _main.ability.data() is ThreadTrick and _used and _main.ability.active_left > 0.0:
		way = Vector2.RIGHT.rotated((_time - USE_AT) * 2.6)
	elif _time > USE_AT + 0.6:
		way = Vector2.LEFT.rotated((_time - USE_AT) * 0.7) * 0.5
	for axis: Array in [[&"move_left", &"move_right", way.x], [&"move_up", &"move_down", way.y]]:
		var amount: float = axis[2]
		Input.action_release(axis[1] as StringName if amount < 0.0 else axis[0] as StringName)
		Input.action_press(axis[0] as StringName if amount < 0.0 else axis[1] as StringName, absf(amount))
