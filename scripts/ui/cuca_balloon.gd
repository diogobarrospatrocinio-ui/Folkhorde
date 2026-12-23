class_name CucaBalloon
extends CanvasLayer
## Speech balloon of the Cuca. In her entrance and in her fall it hangs beside her head. While
## the game runs it opens at the left of the screen, next to her face, far from the Guardian:
## it must never hide an attack. It never covers the Legion Force, the boss bar, the messages
## or the touch buttons either.

## Left edge and top of the balloon when she is not in the arena (under the tribe lines).
const HOME: Vector2 = Vector2(24.0, 208.0)
const PORTRAIT: float = 128.0
const EDGE: float = 24.0
const TOP: float = 170.0
const BOTTOM_SPACE: float = 330.0
const TAIL: float = 26.0
const PADDING: float = 20.0
const FADE_SECONDS: float = 0.25

@export var config: CucaVoiceConfig

var camera: Camera3D
## The Cuca in the arena, or null.
var speaker: Boss
## The fight is on: she speaks from the side of the screen.
var in_fight: bool = false

var _root: Control
var _label: Label
var _portrait: CucaPortrait
var _left: float = 0.0
var _age: float = 0.0
var _tail_at: Vector2 = Vector2.INF
## This line started over her head: if she disappears in the middle, the balloon stays there.
var _over_her: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if config == null:
		config = CucaVoiceConfig.new()
	_root = Control.new()
	_root.name = "Balloon"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.draw.connect(_draw_balloon)
	add_child(_root)
	_label = UiStyle.label("", config.font_size, config.ink)
	_label.add_theme_constant_override(&"outline_size", 0)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_label)
	_portrait = CucaPortrait.new()
	add_child(_portrait)
	clear()


func say(text: String, seconds: float = 0.0) -> void:
	_label.text = text
	_left = seconds if seconds > 0.0 else config.seconds
	_age = 0.0
	_root.visible = true
	_over_her = _is_here()
	_place()


func _is_here() -> bool:
	return speaker != null and is_instance_valid(speaker) and speaker.visible and camera != null and not in_fight


func clear() -> void:
	_left = 0.0
	_root.visible = false
	_portrait.visible = false


## What she is saying ("" when silent).
func text_shown() -> String:
	return _label.text if _root.visible else ""


func balloon_rect() -> Rect2:
	return Rect2(_root.position, _root.size)


## Everything it covers now, portrait included; empty while she is quiet.
func used_rect() -> Rect2:
	if not _root.visible:
		return Rect2()
	return balloon_rect().merge(Rect2(_portrait.position, _portrait.size)) if _portrait.visible else balloon_rect()


func _process(delta: float) -> void:
	if _left > 0.0:
		advance(minf(TimeScaleController.unscaled(delta), 0.1))


func advance(dt: float) -> void:
	_left -= dt
	_age += dt
	if _left <= 0.0:
		clear()
		return
	_place()
	var pop: float = clampf(_age / config.pop_seconds, 0.0, 1.0)
	# A small bounce over the final size.
	var s: float = 1.0 - pow(1.0 - pop, 3.0) + 0.12 * sin(pop * PI)
	_root.scale = Vector2(s, s)
	var alpha: float = clampf(_left / FADE_SECONDS, 0.0, 1.0)
	_root.modulate.a = alpha
	_portrait.modulate.a = alpha
	_portrait.talking = _left > config.seconds * 0.35
	_root.queue_redraw()


func _place() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var width: float = minf(config.width, view.x - EDGE * 2.0 - PORTRAIT)
	_label.custom_minimum_size = Vector2(width - PADDING * 2.0, 0.0)
	_label.size = Vector2(width - PADDING * 2.0, 0.0)
	var height: float = maxf(_label.get_minimum_size().y, float(config.font_size) * 1.4) + PADDING * 2.0
	_root.size = Vector2(width, height)
	_label.position = Vector2(PADDING, PADDING)
	_label.size = Vector2(width - PADDING * 2.0, height - PADDING * 2.0)
	var here: bool = _is_here()
	if _over_her and not here:
		return
	_portrait.visible = not here
	if not here:
		_portrait.position = HOME
		_portrait.size = Vector2(PORTRAIT, PORTRAIT)
		_root.position = HOME + Vector2(PORTRAIT + TAIL, maxf((PORTRAIT - height) * 0.5, 0.0))
		_tail_at = HOME + Vector2(PORTRAIT - 6.0, PORTRAIT * 0.55)
	else:
		var head: Vector2 = camera.unproject_position(speaker.global_position + Vector3(0.0, config.head_height, 0.0))
		var at: Vector2 = head - Vector2(width * 0.5, height + TAIL * 1.6)
		if at.y < TOP:
			# No room above her: beside her, on the side with more space.
			var side: float = 1.0 if head.x < view.x * 0.5 else -1.0
			at = Vector2(head.x + side * (70.0 + width * 0.5) - width * 0.5, maxf(head.y - height * 0.5, TOP))
		at.x = clampf(at.x, EDGE, view.x - width - EDGE)
		at.y = clampf(at.y, TOP, maxf(view.y - BOTTOM_SPACE - height, TOP))
		_root.position = at
		_tail_at = head
	_root.pivot_offset = (_tail_at - _root.position).clamp(Vector2.ZERO, _root.size)


func _draw_balloon() -> void:
	var box: Rect2 = Rect2(Vector2.ZERO, _root.size)
	var tip: Vector2 = _tail_at - _root.position
	var center: Vector2 = box.get_center()
	# The tail starts on the edge of the balloon that faces her and stays short.
	var from: Vector2 = AltarMarkers.edge_point(box.grow(-10.0), tip - center)
	var out: Vector2 = (tip - from).limit_length(TAIL * 2.0)
	var side: Vector2 = out.orthogonal().normalized() * 14.0
	var shape: StyleBoxFlat = StyleBoxFlat.new()
	shape.bg_color = config.paper
	shape.border_color = config.border
	shape.set_border_width_all(5)
	shape.set_corner_radius_all(24)
	shape.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	shape.shadow_size = 6
	if not box.has_point(tip):
		_root.draw_colored_polygon(PackedVector2Array([from + side * 1.5, from - side * 1.5, from + out * 1.12]), config.border)
	_root.draw_style_box(shape, box)
	if not box.has_point(tip):
		_root.draw_colored_polygon(PackedVector2Array([from + side, from - side, from + out * 0.9]), config.paper)
