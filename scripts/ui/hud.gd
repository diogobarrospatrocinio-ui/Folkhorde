class_name Hud
extends CanvasLayer
## Panel of the run, made of the cloth of the sock (pieces in assets/ui/fabric): the level on a
## measuring tape across the top, the life in knitting and the crew on a denim patch at the left,
## the wave on a linen tag in the middle, the scraps and the pause at the right, and the round
## buttons of the Truque, the Relógio and the formation at the bottom right (on a touch screen
## TouchControls draws the pause and the round buttons). The middle of the screen stays free.
##
## Pictures instead of words: each piece says its name for a few seconds in the first run, and
## while the game is paused. A piece is drawn again only when its value changes.

## The player asked for the pause with the mouse.
signal pause_pressed()

const FALLING_COLOR: Color = Color(1.0, 0.55, 0.4)
const FURY_COLOR: Color = Color(1.0, 0.36, 0.26)
const FPS_REFRESH_SECONDS: float = 0.5
## The tag of the wave turns this clear while a boss passes behind it.
const FAINT: float = 0.35
const FAINT_SECONDS: float = 0.2
## The names of the pieces in the first run; the option that says that they were already seen.
const NAMES_SECONDS: float = 3.0
const NAMES_SEEN: String = "hud_names_seen"
const FORMATION_NAME_SECONDS: float = 3.0
const TOY_REFRESH_SECONDS: float = 0.25
const MARGIN: float = 24.0
const LINE_TURN_MSEC: float = 2500.0
## The round buttons without a touch screen: nobody presses them, so they are smaller.
const SLOT_SCALE: float = 0.72

var guardian: Guardian
var crowd: CrowdManager
var waves: WaveManager
var level_up: LevelUpSystem
var tribes: TribeSystem
var chime: ChimeSystem
var dodge_blast: DodgeBlast
var ability: GuardianAbility
## The holey sock: toys set free in the wave take the place of the crew.
var freed: FreedPower
## The posts of the General and the patches of the Common sock (null for the others).
var crew_posts: CrewPosts
var body_patches: BodyPatches
## The Mesa de Costura (null in tests that only need the basics).
var patchworks: PatchworkSystem
## Formation in use (null = hidden, before the unlock).
var formation: FormationData:
	set(value):
		if value != formation and value != null:
			_formation_name_left = FORMATION_NAME_SECONDS
		formation = value
## The boss is behind the tag of the wave (Main).
var top_is_in_the_way: bool = false
## Something else is written under the crew (Main): the lines of the collections wait.
var left_is_taken: bool = false
var paused_names: bool = false

var _root: Control
var _tape: LevelTape
var _level: LevelTag
var _life: LifeBar
var _crew: CrewPatch
var _wave: WaveTag
var _scraps: ScrapsPatch
var _pause: PauseButton
var _patches: PatchworkRow
var _sparks: ScrapSparks
var _names: Dictionary[Control, Label] = {}
var _names_left: float = 0.0
var _formation_name_left: float = 0.0
var _fury_label: Label
## "Turma: +20% de dano": what this sock is piling up right now.
var _power: PowerMeter
var _fps_label: Label
var _tribe_box: PanelContainer
var _tribe_label: Label
var _skills: Control
var _ability_slot: SkillSlot
var _chime_slot: SkillSlot
var _formation_slot: SkillSlot
var _touch: bool = false
## The last thing pressed was on a controller: the slots show its buttons.
var _gamepad: bool = false
var _fps_timer: float = 0.0
var _toy_timer: float = 0.0
var _toy: Texture2D


func _ready() -> void:
	_build()
	if not SaveSystem.setting(NAMES_SEEN, false):
		_names_left = NAMES_SECONDS
	EventBus.luz_collected.connect(_on_scraps_collected)


func setup(the_guardian: Guardian, the_crowd: CrowdManager, the_waves: WaveManager, the_level_up: LevelUpSystem) -> void:
	guardian = the_guardian
	crowd = the_crowd
	waves = the_waves
	level_up = the_level_up
	refresh()


## The powers (null in tests that only need the basics).
func setup_powers(the_tribes: TribeSystem, the_chime: ChimeSystem, the_ability: GuardianAbility) -> void:
	tribes = the_tribes
	chime = the_chime
	ability = the_ability
	refresh()


func _notification(what: int) -> void:
	# Also while the game is paused (options opened from the pause menu).
	if what == NOTIFICATION_TRANSLATION_CHANGED and _root != null:
		refresh()


func _input(event: InputEvent) -> void:
	var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
	if event is InputEventJoypadButton or (motion != null and absf(motion.axis_value) > 0.5):
		_gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		_gamepad = false


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	_toy_timer -= delta
	if _names_left > 0.0:
		_names_left -= delta
		if _names_left <= 0.0:
			SaveSystem.set_setting(NAMES_SEEN, true)
	_formation_name_left -= delta
	refresh()
	_wave.modulate.a = move_toward(_wave.modulate.a, FAINT if top_is_in_the_way else 1.0, delta / FAINT_SECONDS)
	_fps_timer -= delta
	if _fps_timer <= 0.0:
		_fps_timer = FPS_REFRESH_SECONDS
		_refresh_fps()
	PerfProbe.finish(PerfProbe.Slot.HUD, tp)


## On a touch screen TouchControls draws the pause and the round buttons.
func set_touch_layout(on: bool) -> void:
	_touch = on
	_skills.visible = not on
	_pause.visible = not on
	_place()


## The pause menu is open: the names come back.
func show_names(on: bool) -> void:
	paused_names = on
	refresh()


func names_shown() -> bool:
	return paused_names or _names_left > 0.0


## The name of the formation also shows for a moment when it changes.
func formation_name_shown() -> bool:
	return names_shown() or _formation_name_left > 0.0


## FPS counter (switch in the options, also in release builds).
func _refresh_fps() -> void:
	# A recording runs at its own pace: the number would mean nothing in the video.
	_fps_label.visible = Settings.show_fps and not OS.has_feature("movie")
	if _fps_label.visible:
		_fps_label.text = tr(&"HUD_FPS") % roundi(Engine.get_frames_per_second())


func fps_text() -> String:
	return _fps_label.text if _fps_label.visible else ""


func refresh() -> void:
	_refresh_crew()
	_refresh_power()
	if guardian != null and guardian.data != null:
		_life.show_life(guardian.hp, guardian.max_hp())
		_fury_label.visible = guardian.fury != null and guardian.fury.blend > 0.01 and not names_shown()
	_refresh_wave()
	_scraps.show_amount(GameState.luz)
	if patchworks != null:
		_patches.show_state(patchworks)
		_patches.position.x = _root.size.x - SafeArea.margins(_root.size).z - _patches.size.x - 22.0
	if level_up != null:
		_tape.show_progress(level_up.progress())
		_level.show_text(tr(&"HUD_LEVEL_SHORT") % level_up.level)
	var lines: PackedStringArray = tribes.hud_lines() if tribes != null and not left_is_taken else PackedStringArray()
	_tribe_box.visible = not lines.is_empty()
	if _tribe_box.visible:
		# Over the joystick there is only room for one line: they take turns.
		_tribe_label.autowrap_mode = TextServer.AUTOWRAP_OFF if _touch else TextServer.AUTOWRAP_WORD_SMART
		_tribe_label.text = lines[floori(float(Time.get_ticks_msec()) / LINE_TURN_MSEC) % lines.size()] if _touch else "\n".join(lines)
		_tribe_box.size = Vector2(0.0 if _touch else _tribe_box.size.x, 0.0)
	var named: bool = names_shown()
	for piece: Control in _names:
		# The patch of the holey sock already says what it is.
		_names[piece].visible = named and piece.visible and not (piece == _crew and freed != null)
	if not _touch:
		_refresh_slots()
		_pause.show_key(tr(&"HUD_PAD_PAUSE") if _gamepad else tr(&"HUD_KEY_PAUSE"))


func _refresh_crew() -> void:
	if crowd == null:
		return
	if freed != null:
		_crew.show_freed(tr(&"HUD_FREED"), str(freed.count))
		return
	if _toy == null or _toy_timer <= 0.0:
		_toy_timer = TOY_REFRESH_SECONDS
		var common: int = crowd.most_common_ally()
		if common >= 0:
			_toy = crowd.unit_types[common].hud_icon
		elif _toy == null:
			_toy = crowd.unit_types[0].hud_icon
	_crew.show_crew(crowd.ally_count - crowd.sewn_count, crowd.ally_cap, _toy)


func _refresh_wave() -> void:
	var left: int = -1
	if waves != null and waves.current != null and not waves.current.is_boss_wave and not waves.is_endless():
		left = ceili(waves.time_left_in_wave())
	_wave.show_wave(tr(&"HUD_WAVE_WORD"), GameState.wave, left)


func _refresh_slots() -> void:
	var named: bool = names_shown()
	_ability_slot.visible = ability != null and ability.data() != null
	if _ability_slot.visible:
		_ability_slot.icon = ability.data().icon
		_ability_slot.stock = ability.stock() if ability.data().stock() > 1 else 0
		_ability_slot.show_state(tr(ability.data().name_key) if named else "", tr(&"HUD_PAD_ABILITY") if _gamepad else tr(&"HUD_KEY_ABILITY"),
			ability.part_left(), ability.seconds_left(), ability.is_ready())
	_chime_slot.visible = chime != null and chime.chime != null
	if _chime_slot.visible:
		_chime_slot.icon = chime.chime.icon
		_chime_slot.show_state(tr(chime.chime.name_key) if named else "", tr(&"HUD_PAD_OFFERING") if _gamepad else tr(&"HUD_KEY_OFFERING"),
			1.0 - chime.filled(), 0, chime.is_ready())
	_formation_slot.visible = formation != null and freed == null
	if _formation_slot.visible:
		_formation_slot.show_state(tr(formation.name_key) if formation_name_shown() else "",
			tr(&"HUD_PAD_FORMATION") if _gamepad else tr(&"HUD_KEY_FORMATION"), 0.0, 0, true, formation)


## The scraps just picked up shine from the sock to their patch.
func _on_scraps_collected(_amount: int, at: Vector3) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null and visible and not camera.is_position_behind(at):
		_sparks.launch(camera.unproject_position(at + Vector3.UP))


## The bonus this sock is piling up, or "". The one of the holey sock is on her patch.
## The meter of the power of the sock.
func power_text() -> String:
	return _power.text() if _power.visible else ""


func _refresh_power() -> void:
	_power.visible = dodge_blast != null or freed != null or crew_posts != null or body_patches != null
	if dodge_blast != null:
		_power.show_lines(PowerMeter.Icon.DODGE, tr(&"METER_DODGES") % dodge_blast.dodges, tr(&"METER_CRIT") % RuleText.number(dodge_blast.bonus() * 100.0), -1.0, Fabric.YELLOW)
	elif freed != null:
		_power.show_lines(PowerMeter.Icon.NEEDLE, tr(&"METER_DAMAGE") % roundi(freed.bonus() * 100.0), "", freed.part(), Fabric.YELLOW)
	elif crew_posts != null:
		var now: CrewPostData = crew_posts.current()
		var next: CrewPostData = crew_posts.next()
		var small: String = tr(&"METER_POST_TOP")
		if crew_posts.falling > 0.0:
			small = tr(&"METER_POST_FALLING") % ceili(crew_posts.falling)
		elif next != null:
			small = tr(&"METER_POST_NEXT") % [maxi(next.allies - crew_posts.count(), 0), tr(next.name_key)]
		_power.show_lines(PowerMeter.Icon.FLAG, tr(&"METER_POST") % [tr(now.name_key), roundi(now.damage * 100.0)] if now != null else tr(&"METER_NO_POST"),
			small, -1.0, FALLING_COLOR if crew_posts.falling > 0.0 else (now.color.lightened(0.25) if now != null else Fabric.CREAM))
	elif body_patches != null:
		var full: bool = body_patches.patches >= body_patches.data.most
		_power.show_patches(body_patches.patches, body_patches.part(), tr(&"METER_PATCHES"),
			tr(&"METER_FULL") if full else "%d/%d" % [body_patches.progress, body_patches.data.per_patch], body_patches.data.colors)


## "36 / 36": what the life bar shows.
func life_text() -> String:
	return "%d / %d" % [_life.hp, _life.most]


## The words on the patch of the crew: "5/68", or the bonus of the holey sock.
func crew_text() -> String:
	return _crew.text()


## Screen area of the tag of the wave (the boss bar stays under it).
func top_block_rect() -> Rect2:
	return Rect2(_wave.position, _wave.size)


## Places of the pieces on the screen (arrows and plates of the altars avoid them).
func used_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for piece: Control in [_level, _life, _crew, _wave, _scraps] as Array[Control]:
		rects.append(Rect2(piece.position, piece.size))
	if _power.visible:
		rects.append(Rect2(_power.position, _power.size))
	if _patches.visible:
		rects.append(Rect2(_patches.position, _patches.size))
	return rects


func is_fury_shown() -> bool:
	return _fury_label.visible


# ---------------------------------------------------------------------------

func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_root)
	_tape = LevelTape.new()
	_level = LevelTag.new()
	_crew = CrewPatch.new()
	_life = LifeBar.new()
	_wave = WaveTag.new()
	_scraps = ScrapsPatch.new()
	_pause = PauseButton.new()
	_patches = PatchworkRow.new()
	_patches.visible = false
	_pause.pressed.connect(pause_pressed.emit)
	for entry: Array in [[_tape, "Tape", &""], [_level, "Level", &"HUD_NAME_LEVEL"], [_crew, "Crew", &"HUD_NAME_CREW"], [_life, "Life", &"HUD_NAME_LIFE"],
			[_wave, "Wave", &"HUD_NAME_TIME"], [_scraps, "Scraps", &"HUD_NAME_SCRAPS"], [_pause, "Pause", &"HUD_NAME_PAUSE"], [_patches, "Patches", &""]]:
		var piece: Control = entry[0] as Control
		piece.name = entry[1] as String
		_root.add_child(piece)
		if entry[2] as StringName != &"":
			var label: Label = Fabric.name_label(entry[2] as StringName)
			label.name = "Name%s" % piece.name
			label.visible = false
			_names[piece] = label
			_root.add_child(label)
			label.minimum_size_changed.connect(_place.call_deferred)
	_fury_label = UiStyle.label_key(&"HUD_FURY", 32, FURY_COLOR)
	_fury_label.visible = false
	_root.add_child(_fury_label)
	_power = PowerMeter.new()
	_power.name = "Power"
	_power.visible = false
	_root.add_child(_power)
	_build_skills()
	_sparks = ScrapSparks.new()
	_sparks.name = "Sparks"
	_sparks.patch = _scraps
	_root.add_child(_sparks)
	_fps_label = UiStyle.label("", 26, UiStyle.MOSS)
	_fps_label.name = "Fps"
	_root.add_child(_fps_label)
	_refresh_fps()
	# Lines of the collections, under the crew (only when close to a bonus).
	_tribe_box = PanelContainer.new()
	_tribe_box.name = "Tribes"
	_tribe_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tribe_box.add_theme_stylebox_override(&"panel", _tribe_board())
	_tribe_label = UiStyle.label("", 22, UiStyle.GOLD)
	_tribe_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tribe_box.add_child(_tribe_label)
	_tribe_box.visible = false
	_root.add_child(_tribe_box)
	_root.resized.connect(_place)
	_place()


static func _tribe_board() -> StitchBox:
	var board: StitchBox = Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 26.0)
	board.content_margin_top = 13.0
	board.content_margin_bottom = 13.0
	return board


## Formation, Relógio and Truque, each with its key.
func _build_skills() -> void:
	_skills = Control.new()
	_skills.name = "Skills"
	_skills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_skills)
	_formation_slot = SkillSlot.make(SkillSlot.Kind.FORMATION, "Formation", TouchControls.FORMATION_RADIUS * SLOT_SCALE)
	_chime_slot = SkillSlot.make(SkillSlot.Kind.CHIME, "Clock", TouchControls.OFFERING_RADIUS * SLOT_SCALE)
	_ability_slot = SkillSlot.make(SkillSlot.Kind.TRICK, "Ability", TouchControls.ABILITY_RADIUS * SLOT_SCALE)
	var x: float = 0.0
	for slot: SkillSlot in [_formation_slot, _chime_slot, _ability_slot]:
		slot.visible = false
		_skills.add_child(slot)
		slot.size = slot.custom_minimum_size
		slot.position = Vector2(x, _ability_slot.custom_minimum_size.y - slot.size.y)
		x += slot.size.x + 6.0
	_skills.size = Vector2(x - 6.0, _ability_slot.size.y)


## Where the pieces at the left end, and the margin of the safe area there (the pause menu puts the
## bars of the damage below them).
func left_end() -> float:
	var power_end: float = _power.position.y + _power.size.y + 8.0
	return maxf(_tribe_box.position.y + _tribe_box.size.y, power_end) if _tribe_box.visible and _tribe_box.size.x > 0.0 else power_end


func left_margin() -> float:
	return SafeArea.margins(_root.size).x


## Everything in its place, inside the safe area; the tape crosses the whole screen.
func _place() -> void:
	var view: Vector2 = _root.size
	var safe: Vector4 = SafeArea.margins(view)
	var left: float = safe.x
	var right: float = view.x - safe.z
	_tape.size = Vector2(view.x, 32.0)
	_level.position = Vector2(left + MARGIN, safe.y + 20.0)
	_life.position = Vector2(left + 20.0, safe.y + 66.0)
	_crew.position = Vector2(left + 29.0, safe.y + 145.0)
	_wave.position = Vector2((view.x - _wave.size.x) * 0.5, safe.y + 2.0)
	_pause.position = Vector2(right - _pause.size.x - 22.0, safe.y + 28.0)
	_scraps.position = Vector2(right - 310.0, safe.y + 34.0)
	_patches.position.y = safe.y + 152.0
	_skills.position = Vector2(right - _skills.size.x - MARGIN, view.y - safe.w - _skills.size.y - 14.0)
	_fps_label.position = Vector2(left + MARGIN, view.y - safe.w - 44.0)
	_fury_label.position = Vector2(_crew.position.x + _crew.size.x + 12.0, _crew.position.y + 26.0)
	_power.position = Vector2(left + 26.0, _crew.position.y + _crew.size.y + 2.0)
	# On touch the joystick is right below: the line of the collections goes beside the patch.
	_tribe_box.position = Vector2(_crew.position.x + _crew.size.x + 14.0, _crew.position.y + 14.0) if _touch else Vector2(left + MARGIN, _power.position.y + _power.size.y + 8.0)
	_tribe_box.size = Vector2(0.0 if _touch else clampf(_wave.position.x - left - MARGIN * 2.0, 200.0, 460.0), 0.0)
	for piece: Control in _names:
		var label: Label = _names[piece]
		label.reset_size()
		var under: Vector2 = Vector2(piece.position.x + (piece.size.x - label.size.x) * 0.5, piece.position.y + piece.size.y - 8.0)
		if piece == _pause:
			under.x = minf(under.x, right - label.size.x - 8.0)
			under.y += 10.0 if not _touch else 0.0
		elif piece != _scraps:
			# The loose thread of the life ends a little further.
			under = Vector2(piece.position.x + piece.size.x + (32.0 if piece == _life else 6.0), piece.position.y + (piece.size.y - label.size.y) * 0.5)
		label.position = under
