class_name RewardIcon
extends Control
## The icon of a content of the game. A weapon, Dom, relic, Totem or Treinar shows its own
## picture on a plate in the colour of its rarity; a guardian, a mode or a look, which have no
## picture, a small drawing. While it is locked, a dark silhouette with a question mark.

enum Shape { RELIC, WEAPON, GUARDIAN, MODE, LOOK, EVOLUTION }

const COLORS: Array[Color] = [
	Color(0.45, 0.85, 1.0), Color(1.0, 0.6, 0.3), Color(0.6, 1.0, 0.65),
	Color(0.75, 0.6, 1.0), Color(1.0, 0.85, 0.35), Color(1.0, 0.8, 0.25)]
const SILHOUETTE: Color = Color(0.2, 0.17, 0.3)
const LOCKED_EDGE: Color = Color(0.36, 0.32, 0.5)
const BACK: Color = Color(0.1, 0.08, 0.17)
## Everything is drawn on a square of 100 units.
const CORNER: float = 20.0
const EDGE: float = 3.5
## Side of the picture on its plate.
const PICTURE: float = 84.0

var shape: Shape = Shape.RELIC
var locked: bool = true
## Own picture; null = the drawing of [member shape].
var picture: Texture2D
## Colour of its own (rarity, guardian); transparent = the colour of the shape.
var tint: Color = Color.TRANSPARENT
## Rarity 0..3: from epic on the plate has a second line, a legendary one shines.
var rank: int = 0


static func make(icon_shape: Shape, is_locked: bool, side: float) -> RewardIcon:
	var icon: RewardIcon = RewardIcon.new()
	icon.shape = icon_shape
	icon.locked = is_locked
	icon.custom_minimum_size = Vector2(side, side)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


## The picture of an item on the plate of its rarity.
static func picture_of(image: Texture2D, color: Color, rarity: int, side: float) -> RewardIcon:
	var icon: RewardIcon = make(Shape.RELIC, false, side)
	icon.picture = image
	icon.tint = color
	icon.rank = rarity
	return icon


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var u: float = minf(size.x, size.y) / 100.0
	var color: Color = tint if tint.a > 0.0 else COLORS[shape]
	if picture != null:
		_draw_plate(c, u, LOCKED_EDGE if locked else color)
		# The pictures of the panel are wider than tall: they keep their shape.
		var side: Vector2 = picture.get_size()
		side *= PICTURE * u / maxf(side.x, side.y)
		var box: Rect2 = Rect2(c - side * 0.5, side)
		draw_texture_rect(picture, box, false, Color(0.0, 0.0, 0.0, 0.55) if locked else Color.WHITE)
	else:
		draw_circle(c, 48.0 * u, BACK)
		draw_arc(c, 47.0 * u, 0.0, TAU, 40, LOCKED_EDGE if locked else color, 3.0 * u, true)
		_draw_shape(c, u, SILHOUETTE if locked else color)
	if locked:
		var font: Font = get_theme_default_font()
		var font_size: int = maxi(roundi(46.0 * u), 8)
		var width: float = font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
		draw_string(font, c + Vector2(-width * 0.5, 17.0 * u), "?", HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, Color(0.75, 0.7, 0.95, 0.9))


func _draw_plate(c: Vector2, u: float, color: Color) -> void:
	if rank >= RelicData.Rarity.LEGENDARY and not locked:
		for k: int in 3:
			_plate(c, (50.0 + 3.0 * float(k)) * u, Color(color, 0.0), Color(color, 0.22 - 0.06 * float(k)), 5.0 * u, u)
	_plate(c, 49.0 * u, BACK.lerp(color, 0.06 if locked else 0.2), color, EDGE * u, u)
	if not locked:
		# A light behind the picture, so that dark drawings stand out.
		for k: int in 4:
			draw_circle(c, (42.0 - 8.0 * float(k)) * u, Color(color.lerp(Color.WHITE, 0.25), 0.07))
	if rank >= RelicData.Rarity.EPIC and not locked:
		_plate(c, 43.0 * u, Color(color, 0.0), Color(color, 0.55), 1.5 * u, u)


func _plate(c: Vector2, half: float, fill: Color, edge: Color, width: float, u: float) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.draw_center = fill.a > 0.0
	box.border_color = edge
	box.set_border_width_all(maxi(roundi(width), 1))
	box.set_corner_radius_all(maxi(roundi(CORNER * u * half / (49.0 * u)), 1))
	draw_style_box(box, Rect2(c - Vector2(half, half), Vector2(half, half) * 2.0))


func _draw_shape(c: Vector2, u: float, color: Color) -> void:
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


func _poly(c: Vector2, u: float, points: Array[Vector2], color: Color) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		out.append(c + p * u)
	draw_colored_polygon(out, color)
