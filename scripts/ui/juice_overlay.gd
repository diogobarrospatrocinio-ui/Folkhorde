class_name JuiceOverlay
extends CanvasLayer
## Full-screen effects (design sections 4 and 12.5): golden flash, the giant "+N!" of the
## Onda de Purificação, the boss cinematic (letterbox bars and name card) and the giant
## "X SE JUNTA À LEGIÃO" text. Everything runs on real time (it keeps going during slow
## motion, freeze frames and while the tree is paused).

const LETTERBOX_FRACTION: float = 0.13
const LETTERBOX_SECONDS: float = 0.35
const NAME_CARD_COLOR: Color = UiStyle.RED
## Height of the letters of the name card and of the line under it, as a part of the screen:
## both stay inside the black bar at the bottom, so they never cover the boss.
const NAME_FRACTION: float = 0.075
const TAG_FRACTION: float = 0.028
const POP_SECONDS: float = 0.18
## Band of the screen where the giant text is centred.
const BIG_TEXT_TOP: float = 0.52
const BIG_TEXT_BOTTOM: float = 0.88
## Its other band, over the Guardian, when a boss is in the first one.
const BIG_TEXT_HIGH_TOP: float = 0.16
const BIG_TEXT_HIGH_BOTTOM: float = 0.44
const SUN_SHADER: Shader = preload("res://assets/shaders/sun_rays.gdshader")
const SUN_SECONDS: float = 2.4

## Says whether a boss is behind an area of the screen (Main); not set = there is none.
var boss_is_behind: Callable = Callable()

var _flash: ColorRect
var _big: Label
var _top_bar: ColorRect
var _bottom_bar: ColorRect
var _name_card: VBoxContainer
var _name: Label
var _tag: Label
var _flash_alpha: float = 0.0
var _flash_left: float = 0.0
var _flash_total: float = 1.0
var _big_left: float = 0.0
var _big_total: float = 1.0
var _letterbox: float = 0.0
var _letterbox_target: float = 0.0
var _name_left: float = 0.0
var _sun: ColorRect
var _sun_material: ShaderMaterial
var _sun_amount: float = 0.0
var _sun_target: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_sun_material = ShaderMaterial.new()
	_sun_material.shader = SUN_SHADER
	_sun = ColorRect.new()
	_sun.name = "Sun"
	_sun.material = _sun_material
	_sun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sun.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sun.visible = false
	add_child(_sun)
	_top_bar = _bar()
	_bottom_bar = _bar()
	_flash = ColorRect.new()
	_flash.name = "Flash"
	_flash.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.visible = false
	add_child(_flash)
	_big = UiStyle.label("", 150, Color(1.0, 0.85, 0.3))
	_big.name = "BigText"
	_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_big.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Below the Guardian (in the middle of the screen), who must always be seen.
	_big.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_big.anchor_top = BIG_TEXT_TOP
	_big.anchor_bottom = BIG_TEXT_BOTTOM
	_big.offset_left = 60.0
	_big.offset_right = -60.0
	_big.visible = false
	add_child(_big)
	_name_card = UiStyle.column(-6)
	_name_card.name = "NameCard"
	_name_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name = UiStyle.heading("", 80, NAME_CARD_COLOR)
	_name_card.add_child(_name)
	_tag = UiStyle.label("", 30, UiStyle.BONE)
	_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_card.add_child(_tag)
	_name_card.visible = false
	add_child(_name_card)


func _process(delta: float) -> void:
	# Unscaled time: effects keep their speed during slow motion and pauses.
	var dt: float = minf(TimeScaleController.unscaled(delta), 0.1)
	advance(dt)


## Advances every effect by [param dt] real seconds. Public so tests can drive it.
func advance(dt: float) -> void:
	if _flash_left > 0.0:
		_flash_left -= dt
		_flash.color.a = _flash_alpha * clampf(_flash_left / _flash_total, 0.0, 1.0)
		_flash.visible = _flash_left > 0.0
	if _big_left > 0.0:
		_big_left -= dt
		var age: float = _big_total - _big_left
		var pop: float = clampf(age / POP_SECONDS, 0.0, 1.0)
		var s: float = lerpf(1.8, 1.0, pop * pop * (3.0 - 2.0 * pop))
		_big.pivot_offset = _big.size * 0.5
		_big.scale = Vector2(s, s)
		_big.modulate.a = clampf(_big_left / 0.35, 0.0, 1.0)
		_big.visible = _big_left > 0.0
	if not is_equal_approx(_sun_amount, _sun_target):
		_sun_amount = move_toward(_sun_amount, _sun_target, dt / SUN_SECONDS)
		_sun.visible = _sun_amount > 0.0
		_sun_material.set_shader_parameter(&"amount", _sun_amount)
		_sun_material.set_shader_parameter(&"aspect", _sun.size.x / maxf(_sun.size.y, 1.0))
	if not is_equal_approx(_letterbox, _letterbox_target):
		_letterbox = move_toward(_letterbox, _letterbox_target, dt / LETTERBOX_SECONDS)
		_layout_letterbox()
	if _name_left > 0.0:
		_name_left -= dt
		_name_card.modulate.a = clampf(_name_left / 0.4, 0.0, 1.0)
		_name_card.visible = _name_left > 0.0


## Full-screen flash fading from [param alpha] over [param seconds].
func flash(alpha: float, seconds: float, color: Color = Color.WHITE) -> void:
	_flash_alpha = clampf(alpha, 0.0, 1.0)
	_flash_total = maxf(seconds, 0.01)
	_flash_left = _flash_total
	_flash.color = Color(color.r, color.g, color.b, _flash_alpha)
	_flash.visible = true


## Giant text in the middle of the screen with a pop ("+25!", "O LOBISOMEM SE JUNTA À LEGIÃO").
func big_text(text: String, seconds: float, color: Color, font_size: int) -> void:
	# One giant message at a time.
	_name_left = 0.0
	_name_card.visible = false
	_big.text = text
	_big.add_theme_font_size_override(&"font_size", font_size)
	_big.add_theme_constant_override(&"outline_size", maxi(int(font_size / 10.0), 4))
	_big.add_theme_color_override(&"font_color", color)
	var high: bool = boss_is_behind.is_valid() and (boss_is_behind.call(_band(BIG_TEXT_TOP, BIG_TEXT_BOTTOM)) as bool)
	_big.anchor_top = BIG_TEXT_HIGH_TOP if high else BIG_TEXT_TOP
	_big.anchor_bottom = BIG_TEXT_HIGH_BOTTOM if high else BIG_TEXT_BOTTOM
	_big_total = maxf(seconds, 0.1)
	_big_left = _big_total
	_big.modulate.a = 1.0
	_big.visible = true
	print("[juice] big text: %s" % text)


func big_text_shown() -> String:
	return _big.text if _big.visible else ""


## A giant text, the name card or the letterbox is on screen: smaller messages wait.
func is_busy() -> bool:
	return _big.visible or _name_card.visible or _letterbox > 0.01


## The rays of the rising sun (victory), until clear().
func show_sun(on: bool) -> void:
	_sun_target = 1.0 if on else 0.0


func sun_amount() -> float:
	return _sun_amount


func is_flashing() -> bool:
	return _flash.visible


## Letterbox bars in (true) or out (false).
func set_letterbox(enabled: bool) -> void:
	_letterbox_target = 1.0 if enabled else 0.0


func letterbox_amount() -> float:
	return _letterbox


## The name of the boss and who it is, inside the black bar at the bottom.
func name_card(text: String, seconds: float, tag: String = "") -> void:
	_big_left = 0.0
	_big.visible = false
	_name.text = text
	_tag.text = tag
	_tag.visible = tag != ""
	var view: Vector2 = _view()
	_name.add_theme_font_size_override(&"font_size", int(view.y * NAME_FRACTION))
	_tag.add_theme_font_size_override(&"font_size", int(view.y * TAG_FRACTION))
	_name_card.position = Vector2(0.0, view.y * (1.0 - LETTERBOX_FRACTION))
	_name_card.size = Vector2(view.x, view.y * LETTERBOX_FRACTION)
	_name_left = seconds
	_name_card.modulate.a = 1.0
	_name_card.visible = true
	print("[juice] name card: %s" % text)


func name_card_rect() -> Rect2:
	return _name_card.get_global_rect()


## Part of the screen where a giant text with these limits is written (its middle).
func _band(top: float, bottom: float) -> Rect2:
	var view: Vector2 = _view()
	return Rect2(view.x * 0.2, view.y * top, view.x * 0.6, view.y * (bottom - top))


func _view() -> Vector2:
	return get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1280.0, 720.0)


func name_card_shown() -> String:
	return _name.text if _name_card.visible else ""


## Hides everything at once (new run).
func clear() -> void:
	_flash_left = 0.0
	_flash.visible = false
	_big_left = 0.0
	_big.visible = false
	_name_left = 0.0
	_name_card.visible = false
	_letterbox = 0.0
	_letterbox_target = 0.0
	_layout_letterbox()
	_sun_amount = 0.0
	_sun_target = 0.0
	_sun.visible = false


func _bar() -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = Color.BLACK
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = false
	add_child(rect)
	return rect


func _layout_letterbox() -> void:
	var view: Vector2 = _view()
	var h: float = view.y * LETTERBOX_FRACTION * _letterbox
	_top_bar.position = Vector2.ZERO
	_top_bar.size = Vector2(view.x, h)
	_bottom_bar.position = Vector2(0.0, view.y - h)
	_bottom_bar.size = Vector2(view.x, h)
	_top_bar.visible = h > 0.5
	_bottom_bar.visible = h > 0.5
