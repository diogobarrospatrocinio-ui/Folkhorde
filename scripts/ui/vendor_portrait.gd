class_name VendorPortrait
extends Control
## The grumpy piggy bank who keeps the shop, drawn with simple shapes. He rattles a little when
## he speaks, and so does his coin.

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
	var talk: float = absf(sin(_speaking * 18.0)) if _speaking > 0.0 else 0.0
	var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.56 - talk * 5.0 * u)
	var dark: Color = Color(0.2, 0.07, 0.12)
	var clay: Color = config.clay
	draw_circle(Vector2(size.x, size.y) * 0.5, 64.0 * u, Color(0.16, 0.12, 0.24))
	# A coin over the slot: he is always counting.
	draw_circle(c + Vector2(0.0, -40.0 - talk * 5.0) * u, 13.0 * u, config.coin.darkened(0.25))
	draw_circle(c + Vector2(0.0, -40.0 - talk * 5.0) * u, 10.0 * u, config.coin)
	# Ears, body, slot.
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([c + Vector2(20.0 * side, -24.0) * u, c + Vector2(47.0 * side, -34.0) * u, c + Vector2(40.0 * side, -4.0) * u]), clay.darkened(0.16))
		draw_colored_polygon(PackedVector2Array([c + Vector2(28.0 * side, -21.0) * u, c + Vector2(42.0 * side, -28.0) * u, c + Vector2(38.0 * side, -11.0) * u]), config.glaze)
		_ellipse(c + Vector2(22.0 * side, 38.0) * u, Vector2(10.0, 9.0) * u, clay.darkened(0.2))
	_ellipse(c + Vector2(0.0, 4.0) * u, Vector2(45.0, 38.0) * u, clay)
	_ellipse(c + Vector2(-14.0, -18.0) * u, Vector2(14.0, 6.0) * u, clay.lightened(0.35))
	draw_line(c + Vector2(-13.0, -30.0) * u, c + Vector2(13.0, -30.0) * u, dark, 5.0 * u, true)
	# Grumpy: half shut eyes under heavy brows.
	for side: float in [-1.0, 1.0]:
		draw_circle(c + Vector2(20.0 * side, -3.0) * u, 8.0 * u, Color.WHITE)
		draw_circle(c + Vector2(18.0 * side, -1.0) * u, 4.0 * u, dark)
		draw_colored_polygon(PackedVector2Array([c + Vector2(9.0 * side, -13.0) * u, c + Vector2(31.0 * side, -13.0) * u, c + Vector2(31.0 * side, -8.0) * u, c + Vector2(9.0 * side, -2.0) * u]), clay.darkened(0.1))
		draw_line(c + Vector2(8.0 * side, -4.0) * u, c + Vector2(31.0 * side, -13.0) * u, dark, 5.0 * u, true)
	# Snout, and a mouth that never smiles.
	_ellipse(c + Vector2(0.0, 11.0) * u, Vector2(17.0, 12.0) * u, config.glaze)
	for side: float in [-1.0, 1.0]:
		_ellipse(c + Vector2(6.0 * side, 11.0) * u, Vector2(3.0, 4.5) * u, dark)
	draw_arc(c + Vector2(0.0, 36.0 + talk * 2.0) * u, (11.0 + talk) * u, PI + 0.4, TAU - 0.4, 12, dark, 4.0 * u, true)
	# A chip and its crack: somebody has already tried the hammer.
	draw_polyline(PackedVector2Array([c + Vector2(30.0, -20.0) * u, c + Vector2(34.0, -12.0) * u, c + Vector2(30.0, -7.0) * u, c + Vector2(37.0, 2.0) * u]), dark, 2.4 * u, true)
	# A plaster over it.
	draw_line(c + Vector2(29.0, 22.0) * u, c + Vector2(39.0, 13.0) * u, Color(0.95, 0.8, 0.6), 8.0 * u, true)


func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in 24:
		var a: float = TAU * float(k) / 24.0
		points.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(points, color)
