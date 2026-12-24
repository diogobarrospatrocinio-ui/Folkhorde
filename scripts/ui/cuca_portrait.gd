class_name CucaPortrait
extends Control
## The face of the Marionetista ("cuca" in the code and the data) drawn with simple shapes: cracked
## porcelain, purple wool and a crown of pins. Next to her balloon when she is not in the arena;
## her jaw claps like the one of a puppet while she speaks.

const PORCELAIN: Color = Color(0.97, 0.93, 0.88)
const WOOL: Color = Color(0.52, 0.2, 0.74)
const CUSHION: Color = Color(0.8, 0.16, 0.15)
const GOLD: Color = Color(1.0, 0.78, 0.28)
const EYE: Color = Color(0.78, 0.36, 1.0)
const DARK: Color = Color(0.1, 0.03, 0.12)

var talking: bool = false

var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(120.0, 120.0)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()


func _draw() -> void:
	var u: float = minf(size.x, size.y) / 120.0
	var c: Vector2 = size * 0.5
	var jaw: float = absf(sin(_time * 13.0)) * 8.0 if talking else 0.5
	draw_circle(c, 59.0 * u, Color(0.16, 0.07, 0.24))
	draw_arc(c, 58.0 * u, 0.0, TAU, 40, Color(0.62, 0.22, 0.82), 4.0 * u, true)
	# Pins and pincushion.
	for k: int in 5:
		var lean: float = (float(k) - 2.0) * 0.32
		var tip: Vector2 = c + Vector2(sin(lean) * 33.0, -27.0 - cos(lean) * 27.0) * u
		draw_line(c + Vector2(sin(lean) * 12.0, -30.0) * u, tip, Color(0.8, 0.84, 0.92), 2.4 * u, true)
		draw_circle(tip, 4.2 * u, GOLD if k % 2 == 0 else PORCELAIN)
	_ellipse(c + Vector2(0.0, -30.0) * u, Vector2(19.0, 11.0) * u, CUSHION)
	# Two balls of wool with their turns.
	for side: float in [-1.0, 1.0]:
		var ball: Vector2 = c + Vector2(34.0 * side, -13.0) * u
		draw_circle(ball, 16.0 * u, WOOL)
		for n: int in 3:
			draw_arc(ball + Vector2(4.0 * float(n - 1), 0.0) * u, 11.0 * u, -1.1, 1.1, 10, WOOL.lightened(0.3), 2.0 * u, true)
		draw_line(c + Vector2(29.0 * side, 2.0) * u, c + Vector2(31.0 * side, 36.0) * u, WOOL, 6.0 * u, true)
	_ellipse(c + Vector2(0.0, -10.0) * u, Vector2(29.0, 24.0) * u, WOOL)
	# The jaw of a puppet: a block that drops, with the dark behind it.
	draw_rect(Rect2(c + Vector2(-11.0, 20.0) * u, Vector2(22.0, 12.0 + jaw) * u), DARK)
	_ellipse(c + Vector2(0.0, 3.0) * u, Vector2(26.0, 26.0) * u, PORCELAIN)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-10.5, 24.0 + jaw) * u, c + Vector2(10.5, 24.0 + jaw) * u, c + Vector2(8.0, 37.0 + jaw) * u, c + Vector2(-8.0, 37.0 + jaw) * u]), PORCELAIN)
	draw_line(c + Vector2(-10.0, 19.0) * u, c + Vector2(10.0, 19.0) * u, CUSHION, 4.0 * u, true)
	draw_line(c + Vector2(-7.0, 25.0 + jaw) * u, c + Vector2(7.0, 25.0 + jaw) * u, CUSHION, 3.0 * u, true)
	for side: float in [-1.0, 1.0]:
		draw_circle(c + Vector2(17.0 * side, 13.0) * u, 4.6 * u, Color(0.94, 0.52, 0.52))
		_ellipse(c + Vector2(11.0 * side, 1.0) * u, Vector2(8.5, 6.6) * u, DARK)
		draw_circle(c + Vector2(10.5 * side, 1.0) * u, 4.4 * u, EYE)
		draw_rect(Rect2(c + Vector2(10.5 * side - 1.0, -3.0) * u, Vector2(2.0, 8.0) * u), DARK)
		draw_line(c + Vector2(4.5 * side, -7.0) * u, c + Vector2(19.0 * side, -14.0) * u, DARK, 2.8 * u, true)
	# The crack.
	draw_polyline(PackedVector2Array([c + Vector2(4.0, -22.0) * u, c + Vector2(8.0, -15.0) * u, c + Vector2(4.0, -10.0) * u, c + Vector2(9.0, -6.0) * u]), Color(0.4, 0.26, 0.45), 1.8 * u, true)


func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in 24:
		var a: float = TAU * float(k) / 24.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)
