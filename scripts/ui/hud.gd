class_name Hud
extends CanvasLayer
## Placeholder HUD (Etapa 3): Legion Force (big, top centre, pulses when it grows), Fury
## label, Guardian life, current wave and timer, Luz. Every text goes through tr().

const FORCE_FONT_SIZE: int = 76
const PULSE_SCALE: float = 1.35
const PULSE_SECONDS: float = 0.28
const FURY_COLOR: Color = Color(1.0, 0.3, 0.22)
const GOLD: Color = Color(1.0, 0.82, 0.35)
const FPS_REFRESH_SECONDS: float = 0.5

var guardian: Guardian
var crowd: CrowdManager
var spawner: SpawnerStub

var _force_label: Label
var _force_caption: Label
var _fury_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _wave_label: Label
var _timer_label: Label
var _luz_label: Label
var _fps_label: Label
var _fps_timer: float = 0.0
var _shown_force: int = -1
var _pulse: Tween


func _ready() -> void:
	_build()


func setup(the_guardian: Guardian, the_crowd: CrowdManager, the_spawner: SpawnerStub) -> void:
	guardian = the_guardian
	crowd = the_crowd
	spawner = the_spawner
	refresh()


func _process(delta: float) -> void:
	refresh()
	_fps_timer -= delta
	if _fps_timer <= 0.0:
		_fps_timer = FPS_REFRESH_SECONDS
		_refresh_fps()


## FPS counter (also in release builds, for the phone playtest). Settings.show_fps hides it.
func _refresh_fps() -> void:
	_fps_label.visible = Settings.show_fps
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
		_hp_bar.max_value = guardian.data.max_hp
		_hp_bar.value = guardian.hp
		_hp_label.text = tr(&"HUD_HP") % [ceili(guardian.hp), ceili(guardian.data.max_hp)]
		var blend: float = guardian.fury.blend if guardian.fury != null else 0.0
		_fury_label.visible = blend > 0.01
		_fury_label.modulate.a = blend
		_force_label.add_theme_color_override(&"font_color", GOLD.lerp(FURY_COLOR, blend))
	_wave_label.text = tr(&"HUD_WAVE") % GameState.wave
	if spawner != null:
		_timer_label.text = tr(&"HUD_NEXT_WAVE") % RunStats.format_time(ceilf(spawner.time_left_in_wave()))
	_luz_label.text = tr(&"HUD_LUZ") % GameState.luz


func force_text() -> String:
	return _force_label.text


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
