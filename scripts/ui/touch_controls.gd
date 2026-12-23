class_name TouchControls
extends CanvasLayer
## Touch controls (phones and tablets): a floating virtual joystick on the left
## half of the screen for movement, an ability button on the right and, above it, a small
## formation button (formation_next, Etapa 4) and, once unlocked, the Oferenda button.
## Only enabled when the device reports a touch screen. They feed the same Input Map
## actions as the keyboard and the controller (move_*, ability, formation_next) and only touch those
## actions while a finger is on them, so keyboard and controller play is unchanged.

## The finger touched the pause button (Main opens the pause menu).
signal pause_pressed()

const MOVE_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]
const NAME_SIZE: int = 26

@export_group("Joystick")
## Radius of the joystick base, in canvas pixels (1920×1080 base).
@export_range(40.0, 400.0, 1.0) var joystick_radius: float = 150.0
## Where the joystick rests, measured from the bottom-left corner.
@export var joystick_rest_offset: Vector2 = Vector2(260.0, 330.0)
## Fraction of the screen width (from the left) that starts the joystick.
@export_range(0.1, 0.9, 0.01) var joystick_zone_width: float = 0.5
@export_group("Ability button")
@export_range(40.0, 300.0, 1.0) var button_radius: float = 110.0
## Button centre, measured from the bottom-right corner.
@export var button_offset: Vector2 = Vector2(240.0, 300.0)
@export_group("Formation button")
@export_range(30.0, 200.0, 1.0) var formation_button_radius: float = 70.0
## Button centre, measured from the bottom-right corner.
@export var formation_button_offset: Vector2 = Vector2(240.0, 560.0)
@export_group("Offering button")
@export_range(30.0, 200.0, 1.0) var offering_button_radius: float = 70.0
## Button centre, measured from the bottom-right corner.
@export var offering_button_offset: Vector2 = Vector2(440.0, 400.0)
@export_group("Pause button")
@export_range(20.0, 120.0, 1.0) var pause_button_radius: float = 42.0
## Button centre, measured from the top-right corner.
@export var pause_button_offset: Vector2 = Vector2(62.0, 62.0)
@export_group("Phone screen")
## UI scale (HUD, menus and these controls) applied while touch controls are on, so the
## texts stay readable on a small phone screen. 1.0 = same as on the computer.
@export_range(1.0, 3.0, 0.05) var ui_scale_on_touch: float = 1.4
@export_group("Look")
@export var base_color: Color = Color(1.0, 1.0, 1.0, 0.16)
@export var knob_color: Color = Color(1.0, 0.82, 0.35, 0.55)
@export var button_color: Color = Color(1.0, 0.82, 0.35, 0.35)
@export var button_pressed_color: Color = Color(1.0, 0.82, 0.35, 0.7)

## True when the controls are shown and reading touches.
var enabled: bool = false
## Joystick output in [-1, 1] (y positive = down on the screen = move_down).
var stick: Vector2 = Vector2.ZERO
var ability_held: bool = false
var formation_held: bool = false
var offering_held: bool = false
## Hidden until the Oferenda unlocks (Main sets it).
var show_offering: bool = false:
	set(value):
		show_offering = value
		if _canvas != null:
			_canvas.queue_redraw()

## What the buttons show (icons and cooldowns); null in tests of the controls alone.
var ability: GuardianAbility
var offering: OfferingSystem
var hud: Hud

var _canvas: Control
var _shown_state: Vector4i = Vector4i(-1, -1, -1, -1)
var _stick_finger: int = -1
var _button_finger: int = -1
var _formation_finger: int = -1
var _offering_finger: int = -1
var _stick_center: Vector2 = Vector2.ZERO
var _scaled: bool = false
var _previous_ui_scale: float = 1.0


func _ready() -> void:
	layer = 20
	_canvas = Control.new()
	_canvas.name = "TouchCanvas"
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_on_canvas_draw)
	add_child(_canvas)
	set_enabled(DisplayServer.is_touchscreen_available())


func setup(the_ability: GuardianAbility, the_offering: OfferingSystem, the_hud: Hud) -> void:
	ability = the_ability
	offering = the_offering
	hud = the_hud


## The cooldowns move: the buttons are drawn again only when they look different.
func _process(_delta: float) -> void:
	if not enabled:
		return
	var state: Vector4i = Vector4i(roundi(_part_left(ability) * 60.0), roundi(_part_left(offering) * 60.0),
		int(offering != null and offering.is_ready()), hash(hud.formation) if hud != null else 0)
	if state != _shown_state:
		_shown_state = state
		_canvas.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _canvas != null:
		_canvas.queue_redraw()


## Part of a cooldown still to wait, 0 to 1. Both systems have the same two members.
func _part_left(system: Node) -> float:
	if system == null:
		return 0.0
	if system == ability:
		return ability.cooldown_left / maxf(ability.cooldown_total(), 0.01) if ability.data() != null else 0.0
	return offering.cooldown_left / maxf(offering.cooldown_total(), 0.01)


## Turns the controls on or off. Turning them off releases anything they were holding.
func set_enabled(value: bool) -> void:
	if not value:
		_release_stick()
		_release_button()
		_release_formation()
		_release_offering()
	enabled = value
	visible = value
	_apply_ui_scale(value)
	set_process_input(value)
	_canvas.queue_redraw()


func _exit_tree() -> void:
	_apply_ui_scale(false)


## Enlarges the whole UI while touch controls are on; restores it when they turn off.
func _apply_ui_scale(on: bool) -> void:
	if not is_inside_tree():
		return
	var root_window: Window = get_tree().root
	if on and not _scaled:
		_previous_ui_scale = root_window.content_scale_factor
		root_window.content_scale_factor = ui_scale_on_touch
		_scaled = true
	elif not on and _scaled:
		root_window.content_scale_factor = _previous_ui_scale
		_scaled = false


func _input(event: InputEvent) -> void:
	if handle_touch_event(event):
		get_viewport().set_input_as_handled()


## Processes a touch or drag event. Returns true if it was used by the controls.
func handle_touch_event(event: InputEvent) -> bool:
	if not enabled:
		return false
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch != null:
		var pos: Vector2 = _to_canvas(touch.position)
		if touch.pressed:
			if pos.distance_to(pause_button_center()) <= pause_button_radius * 1.3:
				pause_pressed.emit()
				return true
			if _button_finger < 0 and pos.distance_to(button_center()) <= button_radius * 1.2:
				_button_finger = touch.index
				_press_button()
				return true
			if _formation_finger < 0 and pos.distance_to(formation_button_center()) <= formation_button_radius * 1.2:
				_formation_finger = touch.index
				formation_held = true
				Input.action_press(&"formation_next")
				_canvas.queue_redraw()
				return true
			if show_offering and _offering_finger < 0 and pos.distance_to(offering_button_center()) <= offering_button_radius * 1.2:
				_offering_finger = touch.index
				offering_held = true
				Input.action_press(&"offering")
				_canvas.queue_redraw()
				return true
			if _stick_finger < 0 and pos.x < _canvas_size().x * joystick_zone_width:
				_stick_finger = touch.index
				_stick_center = pos
				_update_stick(pos)
				return true
		else:
			if touch.index == _button_finger:
				_release_button()
				return true
			if touch.index == _formation_finger:
				_release_formation()
				return true
			if touch.index == _offering_finger:
				_release_offering()
				return true
			if touch.index == _stick_finger:
				_release_stick()
				return true
		return false
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null and drag.index == _stick_finger:
		_update_stick(_to_canvas(drag.position))
		return true
	return false


func joystick_rest_center() -> Vector2:
	return Vector2(joystick_rest_offset.x, _canvas_size().y - joystick_rest_offset.y)


func button_center() -> Vector2:
	var size: Vector2 = _canvas_size()
	return Vector2(size.x - button_offset.x, size.y - button_offset.y)


func formation_button_center() -> Vector2:
	var size: Vector2 = _canvas_size()
	return Vector2(size.x - formation_button_offset.x, size.y - formation_button_offset.y)


func offering_button_center() -> Vector2:
	var size: Vector2 = _canvas_size()
	return Vector2(size.x - offering_button_offset.x, size.y - offering_button_offset.y)


func pause_button_center() -> Vector2:
	return Vector2(_canvas_size().x - pause_button_offset.x, pause_button_offset.y)


func _release_offering() -> void:
	if _offering_finger < 0:
		return
	_offering_finger = -1
	offering_held = false
	Input.action_release(&"offering")
	_canvas.queue_redraw()


func _release_formation() -> void:
	if _formation_finger < 0:
		return
	_formation_finger = -1
	formation_held = false
	Input.action_release(&"formation_next")
	_canvas.queue_redraw()


func _update_stick(pos: Vector2) -> void:
	var delta_norm: Vector2 = (pos - _stick_center) / joystick_radius
	stick = delta_norm.limit_length(1.0)
	_apply_move_actions()
	_canvas.queue_redraw()


func _apply_move_actions() -> void:
	var strengths: Array[float] = [maxf(-stick.x, 0.0), maxf(stick.x, 0.0), maxf(-stick.y, 0.0), maxf(stick.y, 0.0)]
	for i: int in MOVE_ACTIONS.size():
		if strengths[i] > 0.0:
			Input.action_press(MOVE_ACTIONS[i], strengths[i])
		else:
			Input.action_release(MOVE_ACTIONS[i])


func _release_stick() -> void:
	if _stick_finger < 0:
		return
	_stick_finger = -1
	stick = Vector2.ZERO
	for action: StringName in MOVE_ACTIONS:
		Input.action_release(action)
	_canvas.queue_redraw()


func _press_button() -> void:
	ability_held = true
	Input.action_press(&"ability")
	_canvas.queue_redraw()


func _release_button() -> void:
	if _button_finger < 0:
		return
	_button_finger = -1
	ability_held = false
	Input.action_release(&"ability")
	_canvas.queue_redraw()


## Places of the joystick and the buttons on the screen (other parts of the interface avoid them).
func used_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for entry: Vector3 in [_circle(joystick_rest_center(), joystick_radius), _circle(button_center(), button_radius),
			_circle(formation_button_center(), formation_button_radius), _circle(pause_button_center(), pause_button_radius),
			_circle(offering_button_center(), offering_button_radius)] as Array[Vector3]:
		rects.append(Rect2(entry.x - entry.z, entry.y - entry.z, entry.z * 2.0, entry.z * 2.0))
	return rects


func _circle(center: Vector2, radius: float) -> Vector3:
	return Vector3(center.x, center.y, radius)


func _canvas_size() -> Vector2:
	return _canvas.get_viewport_rect().size


func _to_canvas(screen_position: Vector2) -> Vector2:
	# Touch positions arrive in viewport pixels; the canvas may be stretched (canvas_items).
	return _canvas.get_global_transform_with_canvas().affine_inverse() * screen_position


func _on_canvas_draw() -> void:
	if not enabled:
		return
	var center: Vector2 = _stick_center if _stick_finger >= 0 else joystick_rest_center()
	_canvas.draw_circle(center, joystick_radius, base_color)
	_canvas.draw_arc(center, joystick_radius, 0.0, TAU, 48, Color(base_color, base_color.a * 2.0), 3.0)
	_canvas.draw_circle(center + stick * joystick_radius, joystick_radius * 0.42, knob_color)
	_draw_button(button_center(), button_radius, SkillSlot.Kind.ABILITY, ability_held, _part_left(ability),
		ceili(ability.cooldown_left) if ability != null else 0, true, tr(&"TOUCH_ABILITY"))
	var formation: FormationData = hud.formation if hud != null else null
	if hud == null or formation != null:
		_draw_button(formation_button_center(), formation_button_radius, SkillSlot.Kind.FORMATION, formation_held, 0.0, 0, true,
			tr(formation.name_key) if formation != null else tr(&"TOUCH_FORMATION"))
	var pause_at: Vector2 = pause_button_center()
	_canvas.draw_circle(pause_at, pause_button_radius, button_color)
	for side: float in [-1.0, 1.0]:
		_canvas.draw_rect(Rect2(pause_at + Vector2(side * 11.0 - 5.0, -16.0), Vector2(10.0, 32.0)), Color(1.0, 1.0, 1.0, 0.9))
	if show_offering:
		_draw_button(offering_button_center(), offering_button_radius, SkillSlot.Kind.OFFERING, offering_held, _part_left(offering),
			ceili(offering.cooldown_left) if offering != null else 0, offering == null or offering.has_enough_force(), tr(&"TOUCH_OFFERING"))


## The same icon as in the HUD, with the name under it.
func _draw_button(center: Vector2, radius: float, kind: SkillSlot.Kind, held: bool, left: float, seconds: int, usable: bool, text: String) -> void:
	_canvas.draw_circle(center, radius + 6.0, button_pressed_color if held else button_color)
	SkillSlot.paint(_canvas, center, radius, kind, left, seconds, usable and seconds == 0, hud.formation if hud != null else null)
	var font: Font = UiStyle.TEXT_FONT
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_SIZE).x
	var at: Vector2 = center + Vector2(-width * 0.5, radius + 2.0)
	_canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_SIZE, 8, UiStyle.OUTLINE)
	_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, NAME_SIZE, UiStyle.BONE)
