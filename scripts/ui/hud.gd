class_name Hud
extends CanvasLayer
## Placeholder HUD: Legion Force (big, top centre, pulses when it grows) with the XP bar and
## Guardian level under it, Fury label, Guardian life, wave and time left, Luz, formation.
## Every text goes through tr().

const FORCE_FONT_SIZE: int = 76
const PULSE_SCALE: float = 1.35
const PULSE_SECONDS: float = 0.28
const FURY_COLOR: Color = Color(1.0, 0.3, 0.22)
const GOLD: Color = Color(1.0, 0.82, 0.35)
const TOUCH_PAUSE_SPACE: float = 90.0
const FPS_REFRESH_SECONDS: float = 0.5
const COOLDOWN_TINT: Color = Color(0.65, 0.65, 0.7)

var guardian: Guardian
var crowd: CrowdManager
var waves: WaveManager
var level_up: LevelUpSystem
var tribes: TribeSystem
var offering: OfferingSystem
var ability: GuardianAbility
## Formation name key shown at the bottom (empty = hidden, before the unlock).
var formation_key: StringName = &""

var _top: VBoxContainer
var _right: VBoxContainer
var _force_label: Label
var _force_caption: Label
var _fury_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _wave_label: Label
var _timer_label: Label
var _luz_label: Label
var _fps_label: Label
var _xp_bar: ProgressBar
var _level_label: Label
var _formation_label: Label
var _tribe_label: Label
var _ability_label: Label
var _offering_label: Label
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


## Etapa 6 systems (null in tests that only need the basics).
func setup_etapa6(the_tribes: TribeSystem, the_offering: OfferingSystem, the_ability: GuardianAbility) -> void:
	tribes = the_tribes
	offering = the_offering
	ability = the_ability
	refresh()


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	refresh()
	_fps_timer -= delta
	if _fps_timer <= 0.0:
		_fps_timer = FPS_REFRESH_SECONDS
		_refresh_fps()
	PerfProbe.finish(PerfProbe.Slot.HUD, tp)


## Leaves the top-right corner free for the touch pause button.
func set_touch_layout(on: bool) -> void:
	_right.offset_left = -300.0 - (TOUCH_PAUSE_SPACE if on else 0.0)
	_right.offset_right = -24.0 - (TOUCH_PAUSE_SPACE if on else 0.0)


## The tribe lines stop before the Legion Force block, also on a narrow phone screen.
func _fit_width() -> void:
	var view: float = get_viewport().get_visible_rect().size.x
	_tribe_label.offset_right = clampf(view * 0.5 + _top.offset_left - 20.0, 200.0, 620.0)


## FPS counter (also in release builds, for the phone playtest). Settings.show_fps hides it.
func _refresh_fps() -> void:
	# A recording runs at its own pace: the number would mean nothing in the video.
	_fps_label.visible = Settings.show_fps and not OS.has_feature("movie")
	if _fps_label.visible:
		_fps_label.text = tr(&"HUD_FPS") % roundi(Engine.get_frames_per_second())


func fps_text() -> String:
	return _fps_label.text if _fps_label.visible else ""


func refresh() -> void:
	if crowd != null:
		var force: int = crowd.legion_force
		if force != _shown_force:
			if force > _shown_force and _shown_force >= 0:
				_pulse_force()
			_shown_force = force
			_force_label.text = str(force)
	if guardian != null and guardian.data != null:
		_hp_bar.max_value = guardian.max_hp()
		_hp_bar.value = guardian.hp
		_hp_label.text = tr(&"HUD_HP") % [ceili(guardian.hp), ceili(guardian.max_hp())]
		var blend: float = guardian.fury.blend if guardian.fury != null else 0.0
		_fury_label.visible = blend > 0.01
		_fury_label.modulate.a = blend
		_force_label.add_theme_color_override(&"font_color", GOLD.lerp(FURY_COLOR, blend))
	_wave_label.text = tr(&"HUD_WAVE") % GameState.wave
	if waves != null:
		_timer_label.text = tr(&"HUD_TIME_ENDLESS") if waves.is_endless() else tr(&"HUD_TIME_LEFT") % RunStats.format_time(ceilf(waves.time_left_in_wave()))
	_luz_label.text = tr(&"HUD_LUZ") % GameState.luz
	if level_up != null:
		_xp_bar.value = level_up.progress()
		_level_label.text = tr(&"HUD_LEVEL") % level_up.level
	_formation_label.visible = formation_key != &""
	if _formation_label.visible:
		_formation_label.text = tr(&"HUD_FORMATION") % tr(formation_key)
	_refresh_etapa6()


## Tribe lines (only close to a threshold), Guardian ability and Oferenda cooldowns.
func _refresh_etapa6() -> void:
	var lines: PackedStringArray = tribes.hud_lines() if tribes != null else PackedStringArray()
	_tribe_label.visible = not lines.is_empty()
	if _tribe_label.visible:
		_tribe_label.text = "\n".join(lines)
	_ability_label.visible = ability != null and ability.data() != null
	if _ability_label.visible:
		var left: float = ability.cooldown_left
		var state: String = tr(&"HUD_READY") if left <= 0.0 else tr(&"HUD_SECONDS") % ceili(left)
		_ability_label.text = tr(&"HUD_ABILITY") % [tr(ability.data().name_key), state]
		_ability_label.modulate = Color.WHITE if left <= 0.0 else COOLDOWN_TINT
	_offering_label.visible = offering != null and offering.unlocked
	if _offering_label.visible:
		var left: float = offering.cooldown_left
		var state: String = tr(&"HUD_SECONDS") % ceili(left) if left > 0.0 else tr(&"HUD_READY")
		if left <= 0.0 and not offering.has_enough_force():
			state = tr(&"HUD_NEEDS_FORCE") % offering.config.force_cost
		_offering_label.text = tr(&"HUD_OFFERING") % state
		_offering_label.modulate = Color.WHITE if offering.is_ready() else COOLDOWN_TINT


func tribe_text() -> String:
	return _tribe_label.text if _tribe_label.visible else ""


func offering_text() -> String:
	return _offering_label.text if _offering_label.visible else ""


func ability_text() -> String:
	return _ability_label.text if _ability_label.visible else ""


func force_text() -> String:
	return _force_label.text


func formation_text() -> String:
	return _formation_label.text if _formation_label.visible else ""


## Screen area of the Legion Force block, Fury label included (the boss bar stays below it).
func top_block_rect() -> Rect2:
	return Rect2(_top.global_position, Vector2(_top.size.x, _top.get_combined_minimum_size().y))


func level_text() -> String:
	return _level_label.text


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

	# Legion Force, top centre.
	var top: VBoxContainer = VBoxContainer.new()
	top.name = "LegionForce"
	_top = top
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top.offset_left = -220.0
	top.offset_right = 220.0
	top.offset_top = 10.0
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.add_theme_constant_override(&"separation", -6)
	root.add_child(top)
	_force_caption = _label(&"HUD_LEGION_FORCE", 20, GOLD)
	_force_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(_force_caption)
	_force_label = _label(&"", FORCE_FONT_SIZE, GOLD)
	_force_label.name = "ForceValue"
	_force_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_force_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	top.add_child(_force_label)
	# Guardian level and XP bar side by side, right under the Legion Force.
	var xp_row: HBoxContainer = HBoxContainer.new()
	xp_row.name = "Xp"
	xp_row.add_theme_constant_override(&"separation", 10)
	xp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(xp_row)
	_level_label = _label(&"", 20, Color(0.6, 0.9, 1.0))
	_level_label.name = "Level"
	xp_row.add_child(_level_label)
	_xp_bar = ProgressBar.new()
	_xp_bar.name = "XpBar"
	_xp_bar.custom_minimum_size = Vector2(300.0, 14.0)
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_bar.max_value = 1.0
	_xp_bar.step = 0.0
	_xp_bar.show_percentage = false
	var xp_fill: StyleBoxFlat = StyleBoxFlat.new()
	xp_fill.bg_color = Color(0.45, 0.85, 1.0)
	var xp_back: StyleBoxFlat = StyleBoxFlat.new()
	xp_back.bg_color = Color(0.1, 0.08, 0.12, 0.85)
	_xp_bar.add_theme_stylebox_override(&"fill", xp_fill)
	_xp_bar.add_theme_stylebox_override(&"background", xp_back)
	_xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_row.add_child(_xp_bar)
	_fury_label = _label(&"HUD_FURY", 30, FURY_COLOR)
	_fury_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fury_label.text = tr(&"HUD_FURY")
	_fury_label.visible = false
	top.add_child(_fury_label)

	# FPS counter, top left (small, readable on a phone).
	_fps_label = _label(&"", 34, Color(0.75, 1.0, 0.75))
	_fps_label.name = "Fps"
	_fps_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_fps_label.offset_left = 20.0
	_fps_label.offset_top = 14.0
	root.add_child(_fps_label)
	_refresh_fps()

	# Wave, timer and Luz, top right.
	var right: VBoxContainer = VBoxContainer.new()
	right.name = "Wave"
	_right = right
	right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	right.offset_left = -300.0
	right.offset_right = -24.0
	right.offset_top = 16.0
	root.add_child(right)
	_wave_label = _label(&"", 30, Color.WHITE)
	_timer_label = _label(&"", 20, Color(0.8, 0.85, 1.0))
	_luz_label = _label(&"", 24, GOLD)
	for label: Label in [_wave_label, _timer_label, _luz_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		right.add_child(label)

	# Guardian life, bottom left.
	var bottom: VBoxContainer = VBoxContainer.new()
	bottom.name = "Life"
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bottom.offset_left = 24.0
	bottom.offset_right = 384.0
	bottom.offset_top = -86.0
	bottom.offset_bottom = -20.0
	root.add_child(bottom)
	_hp_label = _label(&"", 22, Color.WHITE)
	bottom.add_child(_hp_label)
	_hp_bar = ProgressBar.new()
	_hp_bar.name = "LifeBar"
	_hp_bar.custom_minimum_size = Vector2(360.0, 24.0)
	_hp_bar.show_percentage = false
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = Color(0.85, 0.2, 0.25)
	var back: StyleBoxFlat = StyleBoxFlat.new()
	back.bg_color = Color(0.1, 0.08, 0.12, 0.85)
	_hp_bar.add_theme_stylebox_override(&"fill", fill)
	_hp_bar.add_theme_stylebox_override(&"background", back)
	bottom.add_child(_hp_bar)

	# Tribe thresholds, left side under the FPS counter (only when close to one).
	_tribe_label = _label(&"", 24, GOLD)
	_tribe_label.name = "Tribes"
	_tribe_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_tribe_label.offset_left = 20.0
	_tribe_label.offset_top = 66.0
	_tribe_label.offset_right = 620.0
	_tribe_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tribe_label.visible = false
	root.add_child(_tribe_label)
	root.resized.connect(_fit_width)
	_fit_width()

	# Guardian ability and Oferenda, bottom right.
	var skills: VBoxContainer = VBoxContainer.new()
	skills.name = "Skills"
	skills.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	skills.offset_left = -520.0
	skills.offset_right = -24.0
	skills.offset_top = -86.0
	skills.offset_bottom = -20.0
	skills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(skills)
	_ability_label = _label(&"", 24, Color(0.75, 1.0, 0.75))
	_offering_label = _label(&"", 24, Color(1.0, 0.75, 0.35))
	for label: Label in [_ability_label, _offering_label]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.visible = false
		skills.add_child(label)

	# Formation, bottom centre.
	_formation_label = _label(&"", 26, Color(0.85, 0.95, 1.0))
	_formation_label.name = "Formation"
	_formation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_formation_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_formation_label.offset_left = -300.0
	_formation_label.offset_right = 300.0
	_formation_label.offset_top = -60.0
	_formation_label.offset_bottom = -20.0
	_formation_label.visible = false
	root.add_child(_formation_label)


func _label(key: StringName, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	if key != &"":
		label.text = tr(key)
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_color_override(&"font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	label.add_theme_constant_override(&"outline_size", maxi(int(size / 8.0), 3))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Texts are filled in code with tr() and formatting, so the node must not re-translate them.
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return label
