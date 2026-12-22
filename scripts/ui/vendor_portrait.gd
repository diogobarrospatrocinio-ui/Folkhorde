class_name VendorPortrait
extends Control
## Placeholder portrait of Pedro Malasartes, drawn with simple shapes: straw hat, crooked
## smile, gold tooth. He bounces a little when he speaks.

const SPEAK_SECONDS: float = 0.5

var config: VendorConfig
var _speaking: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(130.0, 130.0)


func speak() -> void:
	_speaking = SPEAK_SECONDS
	queue_redraw()


func _process(delta: float) -> void:
	if _speaking > 0.0:
		_speaking -= delta
		queue_redraw()


func _draw() -> void:
	if config == null:
		return
	var u: float = minf(size.x, size.y) / 130.0
	var bounce: float = absf(sin(_speaking * 18.0)) * 5.0 * u if _speaking > 0.0 else 0.0
	var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.56 - bounce)
	var dark: Color = Color(0.13, 0.08, 0.1)
	draw_circle(Vector2(size.x, size.y) * 0.5, 64.0 * u, Color(0.16, 0.12, 0.24))
	# Shoulders, neck, ears, face.
	_ellipse(Vector2(size.x * 0.5, size.y * 1.0), Vector2(44.0, 26.0) * u, config.shirt)
	draw_rect(Rect2(c + Vector2(-9.0, 22.0) * u, Vector2(18.0, 20.0) * u), config.skin.darkened(0.2))
	for side: float in [-1.0, 1.0]:
		_ellipse(c + Vector2(30.0 * side, 2.0) * u, Vector2(6.0, 9.0) * u, config.skin.darkened(0.12))
	_ellipse(c, Vector2(30.0, 34.0) * u, config.skin)
	# One eyebrow up, one eye winking.
	draw_line(c + Vector2(-20.0, -10.0) * u, c + Vector2(-6.0, -15.0) * u, dark, 4.0 * u, true)
	draw_line(c + Vector2(7.0, -9.0) * u, c + Vector2(20.0, -9.0) * u, dark, 4.0 * u, true)
	draw_circle(c + Vector2(-12.0, -3.0) * u, 5.5 * u, Color.WHITE)
	draw_circle(c + Vector2(-10.5, -3.0) * u, 2.8 * u, dark)
	draw_line(c + Vector2(7.0, -2.0) * u, c + Vector2(19.0, -3.0) * u, dark, 3.5 * u, true)
	_ellipse(c + Vector2(0.0, 6.0) * u, Vector2(5.0, 6.0) * u, config.skin.darkened(0.15))
	# Crooked smile with a gold tooth.
	draw_colored_polygon(PackedVector2Array([c + Vector2(-13.0, 15.0) * u, c + Vector2(4.0, 17.0) * u, c + Vector2(18.0, 10.0) * u, c + Vector2(9.0, 24.0) * u, c + Vector2(-4.0, 24.0) * u]), Color(0.98, 0.95, 0.9))
	draw_rect(Rect2(c + Vector2(2.0, 16.5) * u, Vector2(6.0, 7.0) * u), Color(1.0, 0.78, 0.2))
	# Straw hat with a band and a patch.
	_ellipse(c + Vector2(0.0, -25.0) * u, Vector2(50.0, 10.0) * u, config.hat.darkened(0.1))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-27.0, -26.0) * u, c + Vector2(-20.0, -54.0) * u, c + Vector2(16.0, -57.0) * u, c + Vector2(27.0, -26.0) * u]), config.hat)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-27.0, -26.0) * u, c + Vector2(-25.0, -34.0) * u, c + Vector2(24.0, -35.0) * u, c + Vector2(27.0, -26.0) * u]), config.shirt)
	draw_rect(Rect2(c + Vector2(-8.0, -50.0) * u, Vector2(12.0, 11.0) * u), Color(0.35, 0.55, 0.75))


func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in 24:
		var a: float = TAU * float(k) / 24.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)
