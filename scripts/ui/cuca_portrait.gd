class_name CucaPortrait
extends Control
## The face of the Cuca drawn with simple shapes (an old alligator witch with yellow hair),
## next to her balloon when she is not in the arena. She chews her words while she speaks.

const SCALES: Color = Color(0.32, 0.62, 0.25)
const BELLY: Color = Color(0.68, 0.82, 0.42)
const HAIR: Color = Color(0.98, 0.78, 0.2)
const HAT: Color = Color(0.36, 0.1, 0.42)
const EYE: Color = Color(1.0, 0.92, 0.3)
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
	var jaw: float = absf(sin(_time * 13.0)) * 9.0 if talking else 1.0
	draw_circle(c, 59.0 * u, Color(0.16, 0.07, 0.24))
	draw_arc(c, 58.0 * u, 0.0, TAU, 40, Color(0.62, 0.22, 0.82), 4.0 * u, true)
	# Hair behind the head.
	for side: float in [-1.0, 1.0]:
		_ellipse(c + Vector2(31.0 * side, 8.0) * u, Vector2(15.0, 27.0) * u, HAIR)
	# Lower jaw, then the head and the long snout.
	_ellipse(c + Vector2(0.0, 27.0 + jaw) * u, Vector2(23.0, 12.0) * u, BELLY.darkened(0.15))
	draw_rect(Rect2(c + Vector2(-18.0, 20.0) * u, Vector2(36.0, 6.0 + jaw) * u), Color(0.45, 0.08, 0.14))
	_ellipse(c + Vector2(0.0, -4.0) * u, Vector2(28.0, 23.0) * u, SCALES)
	_ellipse(c + Vector2(0.0, 13.0) * u, Vector2(26.0, 13.0) * u, SCALES.lightened(0.1))
	for k: int in 6:
		var x: float = -17.0 + 6.8 * float(k)
		draw_colored_polygon(PackedVector2Array([c + Vector2(x - 3.0, 22.0) * u, c + Vector2(x + 3.0, 22.0) * u, c + Vector2(x, 29.0) * u]), Color(0.99, 0.98, 0.9))
	for side: float in [-1.0, 1.0]:
		draw_circle(c + Vector2(6.0 * side, 6.0) * u, 2.4 * u, DARK)
		draw_circle(c + Vector2(13.0 * side, -9.0) * u, 8.5 * u, EYE)
		draw_rect(Rect2(c + Vector2(13.0 * side - 1.6, -16.0) * u, Vector2(3.2, 14.0) * u), DARK)
		draw_line(c + Vector2(4.0 * side, -14.0) * u, c + Vector2(23.0 * side, -23.0) * u, DARK, 4.5 * u, true)
	# Witch hat.
	_ellipse(c + Vector2(0.0, -25.0) * u, Vector2(39.0, 7.0) * u, HAT.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-22.0, -26.0) * u, c + Vector2(6.0, -57.0) * u, c + Vector2(22.0, -26.0) * u]), HAT)
	draw_line(c + Vector2(-20.0, -29.0) * u, c + Vector2(20.0, -29.0) * u, HAIR, 4.0 * u, true)


func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in 24:
		var a: float = TAU * float(k) / 24.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)
