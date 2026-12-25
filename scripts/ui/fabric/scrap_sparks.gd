class_name ScrapSparks
extends Control
## A small light goes from the sock to the patch of the scraps for what was just picked up; the
## patch jumps when it arrives. A fixed number of lights; nothing is drawn without them.

const COUNT: int = 10
const SECONDS: float = 0.45
## At most one light in this time: a full pocket is one stream, not a cloud.
const WAIT: float = 0.07
const OUTSIDE: float = 60.0
const COLOR: Color = Color(1.0, 0.86, 0.36)

var patch: ScrapsPatch

var _from: PackedVector2Array = PackedVector2Array()
var _age: PackedFloat32Array = PackedFloat32Array()
var _next: int = 0
var _wait: float = 0.0
var _alive: int = 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_from.resize(COUNT)
	_age.resize(COUNT)
	_age.fill(-1.0)


func launch(from: Vector2) -> void:
	if patch == null or _wait > 0.0 or Settings.reduced_shake:
		return
	# While the camera flies to a boss the sock can be behind it: no place on the screen.
	if not from.is_finite() or not get_viewport_rect().grow(OUTSIDE).has_point(from):
		return
	_wait = WAIT
	if _age[_next] < 0.0:
		_alive += 1
	_from[_next] = from
	_age[_next] = 0.0
	_next = (_next + 1) % COUNT


func alive() -> int:
	return _alive


func _process(delta: float) -> void:
	advance(delta)


## Public so tests can drive it.
func advance(delta: float) -> void:
	_wait -= delta
	if _alive == 0:
		return
	for k: int in COUNT:
		if _age[k] < 0.0:
			continue
		_age[k] += delta / SECONDS
		if _age[k] >= 1.0:
			_age[k] = -1.0
			_alive -= 1
			patch.hop()
	queue_redraw()


func _draw() -> void:
	if patch == null:
		return
	var to: Vector2 = patch.target()
	for k: int in COUNT:
		if _age[k] < 0.0:
			continue
		for tail: int in 4:
			var t: float = clampf(_age[k] - 0.05 * float(tail), 0.0, 1.0)
			var eased: float = t * t * (3.0 - 2.0 * t)
			var at: Vector2 = _from[k].lerp(to, eased) + Vector2(0.0, -60.0 * sin(t * PI))
			if tail == 0:
				_star(at, 15.0, Fabric.INK)
				_star(at, 11.0, COLOR)
			else:
				draw_circle(at, 5.0 - float(tail), Color(COLOR, 0.6 - 0.14 * float(tail)))


func _star(at: Vector2, radius: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in 8:
		points.append(at + Vector2.from_angle(TAU * float(k) / 8.0) * (radius if k % 2 == 0 else radius * 0.42))
	draw_colored_polygon(points, color)
