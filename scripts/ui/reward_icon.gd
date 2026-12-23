class_name RewardIcon
extends Control
## Small drawn icon of a kind of content: coloured when unlocked, a dark silhouette with a
## question mark while it is locked.

enum Shape { RELIC, WEAPON, GUARDIAN, MODE, LOOK, EVOLUTION, BOON, TOTEM, TRAINING }

const COLORS: Array[Color] = [
	Color(0.45, 0.85, 1.0), Color(1.0, 0.6, 0.3), Color(0.6, 1.0, 0.65),
	Color(0.75, 0.6, 1.0), Color(1.0, 0.85, 0.35), Color(1.0, 0.8, 0.25),
	Color(0.6, 0.95, 0.6), Color(0.95, 0.7, 0.4), Color(0.6, 0.85, 1.0)]
const SILHOUETTE: Color = Color(0.2, 0.17, 0.3)
const BACK: Color = Color(0.1, 0.08, 0.17)

var shape: Shape = Shape.RELIC
var locked: bool = true
## Colour of its own (a guardian); transparent = the colour of the shape.
var tint: Color = Color.TRANSPARENT


static func make(icon_shape: Shape, is_locked: bool, side: float) -> RewardIcon:
	var icon: RewardIcon = RewardIcon.new()
	icon.shape = icon_shape
	icon.locked = is_locked
	icon.custom_minimum_size = Vector2(side, side)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var u: float = minf(size.x, size.y) / 100.0
	var color: Color = SILHOUETTE if locked else (tint if tint.a > 0.0 else COLORS[shape])
	draw_circle(c, 48.0 * u, BACK)
	draw_arc(c, 47.0 * u, 0.0, TAU, 40, color if not locked else Color(0.36, 0.32, 0.5), 3.0 * u, true)
	match shape:
		Shape.RELIC:
			# A pendant on its cord.
			draw_arc(c + Vector2(0.0, -20.0) * u, 16.0 * u, PI, TAU, 16, color, 4.0 * u, true)
			_poly(c, u, [Vector2(0.0, 32.0), Vector2(-22.0, 2.0), Vector2(-12.0, -14.0), Vector2(12.0, -14.0), Vector2(22.0, 2.0)], color)
		Shape.WEAPON:
			# A club and an arrow, crossed.
			draw_line(c + Vector2(-24.0, 26.0) * u, c + Vector2(10.0, -12.0) * u, color, 7.0 * u, true)
			draw_circle(c + Vector2(17.0, -19.0) * u, 13.0 * u, color)
			draw_line(c + Vector2(24.0, 26.0) * u, c + Vector2(-20.0, -20.0) * u, color, 4.0 * u, true)
			_poly(c, u, [Vector2(-30.0, -30.0), Vector2(-12.0, -24.0), Vector2(-24.0, -12.0)], color)
		Shape.GUARDIAN:
			draw_circle(c + Vector2(0.0, -10.0) * u, 15.0 * u, color)
			_poly(c, u, [Vector2(-27.0, 34.0), Vector2(-20.0, 12.0), Vector2(20.0, 12.0), Vector2(27.0, 34.0)], color)
			for k: int in 5:
				var a: float = lerpf(-2.5, -0.64, float(k) / 4.0)
				draw_line(c + (Vector2(0.0, -10.0) + Vector2(cos(a), sin(a)) * 14.0) * u, c + (Vector2(0.0, -10.0) + Vector2(cos(a), sin(a)) * 30.0) * u, color, 6.0 * u, true)
		Shape.MODE:
			draw_circle(c, 28.0 * u, color)
			draw_circle(c + Vector2(13.0, -8.0) * u, 24.0 * u, BACK)
		Shape.LOOK, Shape.EVOLUTION:
			var points: Array[Vector2] = []
			var tips: int = 5 if shape == Shape.LOOK else 8
			for k: int in tips * 2:
				var r: float = 32.0 if k % 2 == 0 else (14.0 if shape == Shape.LOOK else 20.0)
				var a: float = TAU * float(k) / float(tips * 2) - PI * 0.5
				points.append(Vector2(cos(a), sin(a)) * r)
			_poly(c, u, points, color)
		Shape.BOON:
			# A leaf with its vein.
			_poly(c, u, [Vector2(-22.0, 26.0), Vector2(-26.0, -4.0), Vector2(-10.0, -26.0), Vector2(26.0, -30.0), Vector2(24.0, 4.0), Vector2(6.0, 22.0)], color)
			draw_line(c + Vector2(-32.0, 34.0) * u, c + Vector2(16.0, -20.0) * u, BACK, 4.0 * u, true)
			for k: int in 3:
				var at: Vector2 = Vector2(-18.0, 18.0).lerp(Vector2(10.0, -13.0), float(k) / 2.6)
				draw_line(c + at * u, c + (at + Vector2(16.0, 0.0)) * u, BACK, 3.0 * u, true)
				draw_line(c + at * u, c + (at + Vector2(0.0, -15.0)) * u, BACK, 3.0 * u, true)
		Shape.TOTEM:
			# Two carved faces, one over the other, with wings.
			_poly(c, u, [Vector2(-36.0, -22.0), Vector2(-14.0, -14.0), Vector2(-14.0, -2.0), Vector2(-30.0, -8.0)], color.darkened(0.25))
			_poly(c, u, [Vector2(36.0, -22.0), Vector2(14.0, -14.0), Vector2(14.0, -2.0), Vector2(30.0, -8.0)], color.darkened(0.25))
			for k: int in 2:
				var top: float = -34.0 + 34.0 * float(k)
				draw_rect(Rect2(c + Vector2(-16.0, top) * u, Vector2(32.0, 31.0) * u), color if k == 0 else color.darkened(0.12))
				for side: float in [-1.0, 1.0]:
					draw_circle(c + Vector2(7.0 * side, top + 11.0) * u, 4.0 * u, BACK)
				draw_rect(Rect2(c + Vector2(-9.0, top + 20.0) * u, Vector2(18.0, 5.0) * u), BACK)
		Shape.TRAINING:
			for k: int in 3:
				var y: float = 22.0 - 20.0 * float(k)
				_poly(c, u, [Vector2(-24.0, y), Vector2(0.0, y - 20.0), Vector2(24.0, y), Vector2(24.0, y + 11.0), Vector2(0.0, y - 9.0), Vector2(-24.0, y + 11.0)], color.darkened(0.3 - 0.15 * float(k)))
	if locked:
		var font: Font = get_theme_default_font()
		var font_size: int = maxi(roundi(46.0 * u), 8)
		var width: float = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
		draw_string(font, c + Vector2(-width * 0.5, 17.0 * u), "?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, Color(0.75, 0.7, 0.95, 0.9))


func _poly(c: Vector2, u: float, points: Array[Vector2], color: Color) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		out.append(c + p * u)
	draw_colored_polygon(out, color)
