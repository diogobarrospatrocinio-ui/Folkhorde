class_name AltarMarkers
extends CanvasLayer
## Arrows on the border of the screen that point to what is outside it: the altars and the
## Elite Dourada. The direction comes from the ground, so it also works for places behind the
## camera.

## Free space for the HUD at the top, at the bottom and at the sides.
const MARGIN_TOP: float = 190.0
const MARGIN_BOTTOM: float = 150.0
const MARGIN_SIDE: float = 70.0
const ICON_RADIUS: float = 24.0
const FONT_SIZE: int = 20

var guardian: Guardian
var camera: Camera3D
var altars: AltarSystem
var golden: GoldenElite

var _canvas: Control
## What is drawn this frame: [screen position, direction, colour, text].
var _marks: Array[Array] = []


func _ready() -> void:
	_canvas = Control.new()
	_canvas.name = "Arrows"
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_on_draw)
	add_child(_canvas)


func setup(guardian_node: Guardian, view: Camera3D, altar_system: AltarSystem, golden_elite: GoldenElite) -> void:
	guardian = guardian_node
	camera = view
	altars = altar_system
	golden = golden_elite


func mark_count() -> int:
	return _marks.size()


func _process(_delta: float) -> void:
	var had: bool = not _marks.is_empty()
	_marks.clear()
	if guardian != null and camera != null:
		if altars != null:
			for altar: Altar in altars.altars:
				if not altar.done:
					_add(altar.position, altar.data.color, tr(altar.data.name_key))
		if golden != null and golden.is_active():
			_add(golden.place(), golden.config.golden_color, tr(&"GOLDEN_ELITE_SHORT"))
	if had or not _marks.is_empty():
		_canvas.queue_redraw()


func _add(at: Vector3, color: Color, text: String) -> void:
	var view: Vector2 = _canvas.size
	var box: Rect2 = Rect2(MARGIN_SIDE, MARGIN_TOP, view.x - MARGIN_SIDE * 2.0, view.y - MARGIN_TOP - MARGIN_BOTTOM)
	if not camera.is_position_behind(at) and Rect2(Vector2.ZERO, view).grow(-30.0).has_point(camera.unproject_position(at)):
		return
	var g: Vector3 = guardian.global_position
	# The camera looks north: x is the right of the screen and z its bottom.
	_marks.append([edge_point(box, Vector2(at.x - g.x, at.z - g.z)), Vector2(at.x - g.x, at.z - g.z).normalized(), color, text])


## Where a ray from the centre of [param box] in [param direction] leaves it.
static func edge_point(box: Rect2, direction: Vector2) -> Vector2:
	var center: Vector2 = box.get_center()
	if direction.length_squared() < 0.0001:
		return center
	var half: Vector2 = box.size * 0.5
	var tx: float = half.x / absf(direction.x) if absf(direction.x) > 0.0001 else INF
	var ty: float = half.y / absf(direction.y) if absf(direction.y) > 0.0001 else INF
	return center + direction * minf(tx, ty)


func _on_draw() -> void:
	var font: Font = _canvas.get_theme_default_font()
	for mark: Array in _marks:
		var p: Vector2 = mark[0] as Vector2
		var dir: Vector2 = mark[1] as Vector2
		var color: Color = mark[2] as Color
		var text: String = mark[3] as String
		var side: Vector2 = dir.orthogonal()
		_canvas.draw_circle(p, ICON_RADIUS, Color(0.05, 0.03, 0.09, 0.85))
		_canvas.draw_arc(p, ICON_RADIUS, 0.0, TAU, 28, color, 3.0, true)
		_canvas.draw_colored_polygon(PackedVector2Array([p + dir * 15.0, p - dir * 9.0 + side * 10.0, p - dir * 9.0 - side * 10.0]), color)
		var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x
		var x: float = clampf(p.x - width * 0.5, 8.0, maxf(_canvas.size.x - width - 8.0, 8.0))
		var at: Vector2 = Vector2(x, p.y + ICON_RADIUS + 22.0)
		_canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, 6, Color(0.0, 0.0, 0.0, 0.85))
		_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, color.lerp(Color.WHITE, 0.3))
