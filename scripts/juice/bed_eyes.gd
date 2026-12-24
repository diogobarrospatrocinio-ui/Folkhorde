class_name BedEyes
extends CanvasLayer
## While a Badalada rings, the shadow of the bed comes down over the top corners of the screen
## and pairs of eyes watch the sock from there. Thin and clear, under the interface: it never
## hides a mark on the ground.

const PAIRS: int = 9
const SHADOW: Color = Color(0.03, 0.02, 0.09)
const SHADOW_ALPHA: float = 0.42
const DEPTH: float = 96.0
const IRIS: Color = Color(1.0, 0.86, 0.45)
const OPEN_SECONDS: float = 0.5

var _canvas: Control
var _guardian: Node3D
var _left: float = 0.0
var _open: float = 0.0
var _clock: float = 0.0


func _ready() -> void:
	layer = 8
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_on_draw)
	add_child(_canvas)
	visible = false
	set_process(false)


func watch(who: Node3D, seconds: float) -> void:
	_guardian = who
	_left = seconds
	visible = true
	set_process(true)


func close() -> void:
	_left = 0.0


func _process(delta: float) -> void:
	_clock += delta
	_left = maxf(_left - delta, 0.0)
	_open = move_toward(_open, 1.0 if _left > 0.0 else 0.0, delta / OPEN_SECONDS)
	if _open <= 0.0 and _left <= 0.0:
		visible = false
		set_process(false)
	_canvas.queue_redraw()


func _on_draw() -> void:
	var view: Vector2 = _canvas.get_viewport_rect().size
	var u: float = smoothstep(0.0, 1.0, _open)
	var deep: float = DEPTH * u
	# Two soft corners: the middle, where the numbers are, stays clear.
	for side: float in [0.0, 1.0]:
		var corner: float = view.x * side
		var middle: float = lerpf(corner, view.x * 0.5, 0.86)
		_canvas.draw_polygon(PackedVector2Array([Vector2(corner, 0.0), Vector2(middle, 0.0), Vector2(corner, deep * 1.9)]),
			PackedColorArray([Color(SHADOW, SHADOW_ALPHA * 1.6 * u), Color(SHADOW, 0.0), Color(SHADOW, 0.0)]))
	var target: Vector2 = view * 0.5
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null and is_instance_valid(_guardian):
		target = camera.unproject_position(_guardian.global_position)
	for k: int in PAIRS:
		var side: float = -1.0 if k % 2 == 0 else 1.0
		var step: float = float(k >> 1)
		var at: Vector2 = Vector2(view.x * 0.5 + side * view.x * (0.2 + 0.062 * step), 26.0 + 17.0 * fposmod(step * 1.7, 2.0))
		# Each pair opens in its turn and blinks on its own.
		var lid: float = clampf(u * 2.2 - 0.12 * float(k), 0.0, 1.0)
		if fposmod(_clock + float(k) * 0.73, 3.1) < 0.12:
			lid *= 0.1
		var big: float = 9.0 + 3.0 * fposmod(float(k) * 0.37, 1.0)
		var look: Vector2 = (target - at).normalized() * big * 0.34
		for eye: float in [-1.0, 1.0]:
			var c: Vector2 = at + Vector2(eye * big * 1.25, 0.0)
			_canvas.draw_set_transform(c, 0.0, Vector2(1.0, maxf(lid, 0.02)))
			_canvas.draw_circle(Vector2.ZERO, big, Color(IRIS, u))
			_canvas.draw_circle(look, big * 0.5, Color(0.05, 0.03, 0.08, u))
	_canvas.draw_set_transform(Vector2.ZERO)
