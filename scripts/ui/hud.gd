class_name Hud
extends CanvasLayer
## HUD of the run (design section 12.3): the Legion Force (big, top centre, it pulses when it
## grows) with the level and the XP bar under it, the life of the Guardian, wave, time left and
## Luz, the round slots of the Truque, the Relógio and the formation, the bonus that is growing
## (over the life bar) and the tribe
## thresholds. Every text goes through tr() and follows the language at once.

const FORCE_FONT_SIZE: int = 88
const PULSE_SCALE: float = 1.35
const PULSE_SECONDS: float = 0.28
const FURY_COLOR: Color = Color(1.0, 0.36, 0.26)
const LIFE_COLOR: Color = Color(0.9, 0.24, 0.28)
const LIFE_LOW_COLOR: Color = Color(1.0, 0.55, 0.35)
## Below this part of its life the bar of the Guardian blinks.
const LIFE_LOW: float = 0.35
const TOUCH_PAUSE_SPACE: float = 90.0
const FPS_REFRESH_SECONDS: float = 0.5
## The Legion Force turns this clear while a boss passes behind it.
const FAINT: float = 0.35
const FAINT_SECONDS: float = 0.2

var guardian: Guardian
var crowd: CrowdManager
var waves: WaveManager
var level_up: LevelUpSystem
var tribes: TribeSystem
var chime: ChimeSystem
var dodge_blast: DodgeBlast
var ability: GuardianAbility
## Formation in use (null = hidden, before the unlock).
var formation: FormationData
## Something important is behind the Legion Force (Main: the boss).
var top_is_in_the_way: bool = false

var _top: VBoxContainer
var _right: PanelContainer
var _force_label: Label
var _force_caption: Label
## The holey sock: toys set free in the wave take the place of the Legion Force.
var freed: FreedPower:
	set(value):
		freed = value
		_force_caption.text = &"HUD_FREED" if freed != null else &"HUD_LEGION_FORCE"
var _fury_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
## "Livres: +45% de dano": what this sock is piling up right now.
var _growing: Label
var _hp_fill: StyleBoxFlat
var _wave_label: Label
var _timer_label: Label
var _luz_label: Label
var _fps_label: Label
var _xp_bar: ProgressBar
var _level_label: Label
var _tribe_label: Label
var _skills: HBoxContainer
var _ability_slot: SkillSlot
var _chime_slot: SkillSlot
var _formation_slot: SkillSlot
var _touch: bool = false
## The last thing pressed was on a controller: the slots show its buttons.
var _gamepad: bool = false
var _fps_timer: float = 0.0
var _shown_force: int = -1
var _pulse: Tween


func _ready() -> void:
	_build()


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
	if what == NOTIFICATION_TRANSLATION_CHANGED and _force_label != null:
		refresh()


func _input(event: InputEvent) -> void:
	var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
	if event is InputEventJoypadButton or (motion != null and absf(motion.axis_value) > 0.5):
		_gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		_gamepad = false


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	refresh()
	_top.modulate.a = move_toward(_top.modulate.a, FAINT if top_is_in_the_way else 1.0, delta / FAINT_SECONDS)
	_fps_timer -= delta
	if _fps_timer <= 0.0:
		_fps_timer = FPS_REFRESH_SECONDS
		_refresh_fps()
	PerfProbe.finish(PerfProbe.Slot.HUD, tp)


## On a touch screen the buttons show the icons and the cooldowns, and the top-right corner
## is free for the pause button.
func set_touch_layout(on: bool) -> void:
	_touch = on
	_skills.visible = not on
	_right.offset_right = -20.0 - (TOUCH_PAUSE_SPACE if on else 0.0)
	_right.offset_left = _right.offset_right


## The tribe lines stop before the Legion Force block, also on a narrow phone screen.
func _fit_width() -> void:
	var view: float = get_viewport().get_visible_rect().size.x
	_tribe_label.offset_right = clampf(view * 0.5 + _top.offset_left - 20.0, 200.0, 620.0)


## FPS counter (switch in the options, also in release builds).
func _refresh_fps() -> void:
	# A recording runs at its own pace: the number would mean nothing in the video.
	_fps_label.visible = Settings.show_fps and not OS.has_feature("movie")
	if _fps_label.visible:
		_fps_label.text = tr(&"HUD_FPS") % roundi(Engine.get_frames_per_second())


func fps_text() -> String:
	return _fps_label.text if _fps_label.visible else ""


func refresh() -> void:
	if crowd != null:
		var force: int = freed.count if freed != null else crowd.legion_force
		_growing.text = growing_text()
		if force != _shown_force:
			if force > _shown_force and _shown_force >= 0:
				_pulse_force()
			_shown_force = force
			_force_label.text = str(force)
	if guardian != null and guardian.data != null:
		_hp_bar.max_value = guardian.max_hp()
		_hp_bar.value = guardian.hp
		_hp_label.text = tr(&"HUD_HP") % [ceili(guardian.hp), ceili(guardian.max_hp())]
		var low: bool = guardian.hp < guardian.max_hp() * LIFE_LOW
		_hp_fill.bg_color = LIFE_COLOR.lerp(LIFE_LOW_COLOR, 0.5 + 0.5 * sin(GameState.run_time * 9.0)) if low else LIFE_COLOR
		var blend: float = guardian.fury.blend if guardian.fury != null else 0.0
		# The word FÚRIA takes the place of the caption, so the block never changes its height.
		_fury_label.visible = blend > 0.01
		_force_caption.visible = not _fury_label.visible
		_force_label.add_theme_color_override(&"font_color", UiStyle.GOLD.lerp(FURY_COLOR, blend))
	_wave_label.text = tr(&"HUD_WAVE") % GameState.wave
	if waves != null:
		_timer_label.text = tr(&"HUD_TIME_ENDLESS") if waves.is_endless() else tr(&"HUD_TIME_LEFT") % RunStats.format_time(ceilf(waves.time_left_in_wave()))
	_luz_label.text = tr(&"HUD_LUZ") % GameState.luz
	if level_up != null:
		_xp_bar.value = level_up.progress()
		_level_label.text = tr(&"HUD_LEVEL") % level_up.level
	var lines: PackedStringArray = tribes.hud_lines() if tribes != null else PackedStringArray()
	_tribe_label.visible = not lines.is_empty()
	if _tribe_label.visible:
		_tribe_label.text = "\n".join(lines)
	if not _touch:
		_refresh_slots()


func _refresh_slots() -> void:
	_ability_slot.visible = ability != null and ability.data() != null
	if _ability_slot.visible:
		_ability_slot.show_state(trick_name(ability), tr(&"HUD_PAD_ABILITY") if _gamepad else tr(&"HUD_KEY_ABILITY"),
			ability.part_left(), ability.seconds_left(), ability.is_ready(), null, ability.data().icon)
	_chime_slot.visible = chime != null and chime.chime != null
	if _chime_slot.visible:
		_chime_slot.show_state(tr(chime.chime.name_key), tr(&"HUD_PAD_OFFERING") if _gamepad else tr(&"HUD_KEY_OFFERING"), 0.0, 0,
			chime.is_ready(), null, chime.chime.icon, snappedf(chime.marks, 0.05))
	_formation_slot.visible = formation != null and freed == null
	if _formation_slot.visible:
		_formation_slot.show_state(tr(formation.name_key), tr(&"HUD_PAD_FORMATION") if _gamepad else tr(&"HUD_KEY_FORMATION"), 0.0, 0, true, formation)


## With more than one use in the pocket, how many: "Cambalhota 2".
static func trick_name(runner: GuardianAbility) -> String:
	var text: String = TranslationServer.translate(runner.data().name_key)
	return "%s %d" % [text, runner.stock()] if runner.data().stock() > 1 else text


## The bonus this sock is piling up, or "".
func growing_text() -> String:
	if freed != null:
		return tr(&"HUD_GROWING_FREED") % roundi(freed.bonus() * 100.0)
	if dodge_blast != null:
		return tr(&"HUD_GROWING_DODGE") % roundi(dodge_blast.bonus() * 100.0)
	var bond: float = crowd.bond_bonus()
	return tr(&"HUD_GROWING_CREW") % roundi(bond * 100.0) if bond > 0.0 else ""


func life_text() -> String:
	return _hp_label.text


func force_text() -> String:
	return _force_label.text


## Screen area of the Legion Force block (the boss bar and the tribes stay out of it).
func top_block_rect() -> Rect2:
	return Rect2(_top.global_position, Vector2(_top.size.x, _top.get_combined_minimum_size().y))


func is_fury_shown() -> bool:
	return _fury_label.visible


func _pulse_force() -> void:
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_force_label.pivot_offset = _force_label.size * 0.5
	_force_label.scale = Vector2.ONE * PULSE_SCALE
	_pulse = create_tween()
	_pulse.tween_property(_force_label, "scale", Vector2.ONE, PULSE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _build() -> void:
	var root: Control = Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_force(root)
	_build_wave(root)
	_build_life(root)
	_build_skills(root)
	_fps_label = UiStyle.label("", 26, UiStyle.MOSS)
	_fps_label.name = "Fps"
	_fps_label.position = Vector2(20.0, 12.0)
	root.add_child(_fps_label)
	_refresh_fps()
	# Tribe thresholds, left side under the FPS counter (only when close to one).
	_tribe_label = UiStyle.label("", 25, UiStyle.GOLD)
	_tribe_label.name = "Tribes"
	_tribe_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_tribe_label.offset_left = 20.0
	_tribe_label.offset_top = 52.0
	_tribe_label.offset_right = 620.0
	_tribe_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tribe_label.visible = false
	root.add_child(_tribe_label)
	root.resized.connect(_fit_width)
	_fit_width()


## Legion Force, top centre, with the level and the XP bar under it.
func _build_force(root: Control) -> void:
	_top = UiStyle.column(-10, BoxContainer.ALIGNMENT_BEGIN)
	_top.name = "LegionForce"
	_top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_top.offset_left = -220.0
	_top.offset_right = 220.0
	_top.offset_top = 6.0
	root.add_child(_top)
	_force_caption = UiStyle.label_key(&"HUD_LEGION_FORCE", 22, UiStyle.BONE)
	_force_caption.name = "Caption"
	_fury_label = UiStyle.label_key(&"HUD_FURY", 22, FURY_COLOR)
	_fury_label.visible = false
	_force_label = UiStyle.label("", FORCE_FONT_SIZE, UiStyle.GOLD)
	_force_label.name = "ForceValue"
	for line: Label in [_force_caption, _fury_label, _force_label]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_top.add_child(line)
	var xp_row: HBoxContainer = UiStyle.row(10)
	xp_row.name = "Xp"
	xp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.add_child(xp_row)
	_level_label = UiStyle.label("", 22, Color(0.65, 0.92, 1.0))
	_level_label.name = "Level"
	xp_row.add_child(_level_label)
	_xp_bar = UiStyle.bar(Color(0.45, 0.85, 1.0), Vector2(300.0, 16.0))
	_xp_bar.name = "XpBar"
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_bar.max_value = 1.0
	_xp_bar.step = 0.0
	xp_row.add_child(_xp_bar)


## Wave, time left and Luz, on a small dark board at the top right.
func _build_wave(root: Control) -> void:
	_right = PanelContainer.new()
	_right.name = "Wave"
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back: StyleBoxFlat = UiStyle.flat(Color(UiStyle.NIGHT, 0.6), 14)
	back.set_content_margin_all(10.0)
	back.content_margin_left = 20.0
	back.content_margin_right = 20.0
	_right.add_theme_stylebox_override(&"panel", back)
	_right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_right.offset_right = -20.0
	_right.offset_left = -20.0
	_right.offset_top = 14.0
	root.add_child(_right)
	var lines: VBoxContainer = UiStyle.column(-2)
	_right.add_child(lines)
	_wave_label = UiStyle.label("", 34, UiStyle.BONE)
	_timer_label = UiStyle.label("", 23, UiStyle.MUTED)
	_luz_label = UiStyle.label("", 30, UiStyle.GOLD)
	for line: Label in [_wave_label, _timer_label, _luz_label]:
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lines.add_child(line)


## Life of the Guardian, bottom left, with the number inside the bar.
func _build_life(root: Control) -> void:
	_hp_bar = UiStyle.bar(LIFE_COLOR, Vector2(400.0, 40.0))
	_hp_bar.name = "Life"
	_hp_fill = UiStyle.flat(LIFE_COLOR, 10)
	_hp_bar.add_theme_stylebox_override(&"fill", _hp_fill)
	_hp_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_hp_bar.offset_left = 24.0
	_hp_bar.offset_right = 424.0
	_hp_bar.offset_top = -64.0
	_hp_bar.offset_bottom = -24.0
	_hp_bar.step = 0.0
	root.add_child(_hp_bar)
	_hp_label = UiStyle.label("", 25, UiStyle.BONE)
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_bar.add_child(_hp_label)
	_growing = UiStyle.label("", 27, UiStyle.MOSS)
	_growing.name = "Growing"
	_growing.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_growing.offset_left = 28.0
	_growing.offset_right = 600.0
	_growing.offset_top = -108.0
	_growing.offset_bottom = -68.0
	root.add_child(_growing)


## Formation, Relógio and Truque, bottom right.
func _build_skills(root: Control) -> void:
	_skills = UiStyle.row(0, BoxContainer.ALIGNMENT_END)
	_skills.name = "Skills"
	_skills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skills.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_skills.offset_left = -500.0
	_skills.offset_right = -16.0
	_skills.offset_top = -SkillSlot.SIZE.y - 12.0
	_skills.offset_bottom = -12.0
	root.add_child(_skills)
	_formation_slot = SkillSlot.make(SkillSlot.Kind.FORMATION, "Formation")
	_chime_slot = SkillSlot.make(SkillSlot.Kind.CHIME, "Clock")
	_ability_slot = SkillSlot.make(SkillSlot.Kind.TRICK, "Ability")
	for slot: SkillSlot in [_formation_slot, _chime_slot, _ability_slot]:
		slot.visible = false
		_skills.add_child(slot)
