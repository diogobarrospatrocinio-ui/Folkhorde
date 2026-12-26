class_name PowerWords
extends CanvasLayer
## The short words of the powers over the head of the sock ("UFA!", "COSTURADA!", "+1") and the
## golden "!" of the baby sock. A fixed pool of labels; a new word pushes the others up.

const POOL: int = 4
const SECONDS: float = 1.15
const SMALL_SECONDS: float = 0.8
## Metres over her feet, for a sock of the usual size.
const HEAD: float = 2.75
const RISE: float = 34.0
const ALERT_SIZE: int = 92
const EDGE: float = 12.0

var guardian: Guardian
## Words said so far (tests).
var said: int = 0

var _labels: Array[Label] = []
var _age: PackedFloat32Array = PackedFloat32Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _next: int = 0
var _alert: Label
var _alert_age: float = 0.0


func _ready() -> void:
	# Under the panel of the run.
	layer = 8
	for k: int in POOL:
		var label: Label = _make("Word%d" % k)
		_labels.append(label)
		_age.append(0.0)
		_life.append(0.0)
	_alert = _make("Alert")
	_alert.text = "!"
	_alert.add_theme_font_override(&"font", UiStyle.TEXT_FONT)
	_alert.add_theme_font_size_override(&"font_size", ALERT_SIZE)
	_alert.add_theme_color_override(&"font_color", SockBits.GOLD)


func _make(label_name: String) -> Label:
	var label: Label = UiStyle.label("", 50, Color.WHITE)
	label.name = label_name
	label.add_theme_font_override(&"font", UiStyle.title_font())
	label.add_theme_color_override(&"font_outline_color", Fabric.INK)
	label.add_theme_constant_override(&"outline_size", 16)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible = false
	add_child(label)
	return label


func say(text: String, color: Color, size: int) -> void:
	var k: int = _next
	_next = (_next + 1) % POOL
	said += 1
	_age[k] = 0.0
	_life[k] = SECONDS if size > 40 else SMALL_SECONDS
	var label: Label = _labels[k]
	label.text = text
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_color", color.lerp(Color.WHITE, 0.18))
	label.reset_size()
	label.visible = true
	_place()


func alert(on: bool) -> void:
	_alert.visible = on
	_alert_age = 0.0
	if on:
		_alert.reset_size()
		_place()


func is_alert() -> bool:
	return _alert.visible


## The newest word on the screen, or "" (tests).
func last_word() -> String:
	var label: Label = _labels[posmod(_next - 1, POOL)]
	return label.text if label.visible else ""


func clear() -> void:
	for label: Label in _labels:
		label.visible = false
	_life.fill(0.0)
	alert(false)


func _process(delta: float) -> void:
	_alert_age += delta
	var any: bool = _alert.visible
	for k: int in POOL:
		if not _labels[k].visible:
			continue
		_age[k] += delta
		if _age[k] >= _life[k]:
			_labels[k].visible = false
		any = true
	if any:
		_place()


func _place() -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null or guardian == null:
		return
	var view: Vector2 = get_viewport().get_visible_rect().size
	var top: Vector3 = guardian.get_global_transform_interpolated().origin + Vector3(0.0, HEAD * guardian.data.body_scale, 0.0)
	var at: Vector2 = camera.unproject_position(top)
	if _alert.visible:
		var pop: float = 1.0 + 0.5 * exp(-_alert_age * 9.0)
		_put(_alert, at, pop, view)
		at.y -= _alert.size.y * 0.72
	for n: int in POOL:
		var k: int = posmod(_next - 1 - n, POOL)
		var label: Label = _labels[k]
		if not label.visible:
			continue
		var u: float = _age[k] / _life[k]
		label.modulate.a = 1.0 - smoothstep(0.75, 1.0, u)
		_put(label, at - Vector2(0.0, RISE * u), 1.0 + 0.35 * exp(-_age[k] * 11.0), view)
		at.y -= label.size.y * 0.8


func _put(label: Label, at: Vector2, size: float, view: Vector2) -> void:
	label.pivot_offset = Vector2(label.size.x * 0.5, label.size.y)
	label.scale = Vector2(size, size)
	label.position = Vector2(clampf(at.x - label.size.x * 0.5, EDGE, maxf(view.x - label.size.x - EDGE, EDGE)), maxf(at.y - label.size.y, EDGE))
