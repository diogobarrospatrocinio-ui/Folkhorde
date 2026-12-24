class_name SkillSlot
extends Control
## One round slot of the HUD: the Truque and the formation (icon, sweep and seconds of the
## recharge), and the Relógio, whose 12 marks light up until the Badalada is ready. With its key
## and its name. The touch buttons draw the same icons with paint() and paint_clock().

enum Kind { TRICK, CHIME, FORMATION }

const SIZE: Vector2 = Vector2(158.0, 122.0)
const RADIUS: float = 38.0
const NAME_SIZE: int = 21
const KEY_SIZE: int = 18
const SECONDS_SIZE: int = 34
## Side of the picture of a power, in radii.
const PICTURE: float = 0.72
const MARKS: int = 12
const BACK: Color = Color(0.06, 0.035, 0.11, 0.88)
const COLORS: Array[Color] = [Color(0.55, 0.95, 0.75), Color(1.0, 0.62, 0.3), Color(0.72, 0.85, 1.0)]

var kind: Kind = Kind.TRICK
var title: String = ""
var key_text: String = ""
## 1 = just used, 0 = over.
var cooldown: float = 0.0
var seconds: int = 0
var ready_to_use: bool = true
var formation: FormationData
## Own picture of the power.
var picture: Texture2D
## Lit marks of the Relógio.
var marks: float = 0.0


static func make(slot_kind: Kind, node_name: String) -> SkillSlot:
	var slot: SkillSlot = SkillSlot.new()
	slot.kind = slot_kind
	slot.name = node_name
	slot.custom_minimum_size = SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return slot


## Draws again only when something it shows changed.
func show_state(new_title: String, new_key: String, new_cooldown: float, new_seconds: int, is_ready: bool, new_formation: FormationData = null, new_picture: Texture2D = null, new_marks: float = 0.0) -> void:
	new_cooldown = snappedf(new_cooldown, 0.01)
	if title == new_title and key_text == new_key and is_equal_approx(cooldown, new_cooldown) and seconds == new_seconds and ready_to_use == is_ready and formation == new_formation and picture == new_picture and is_equal_approx(marks, new_marks):
		return
	title = new_title
	key_text = new_key
	cooldown = new_cooldown
	seconds = new_seconds
	ready_to_use = is_ready
	formation = new_formation
	picture = new_picture
	marks = new_marks
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = Vector2(size.x * 0.5, RADIUS + 6.0)
	if kind == Kind.CHIME:
		paint_clock(self, center, RADIUS, marks, ready_to_use, picture)
	else:
		paint(self, center, RADIUS, kind, cooldown, seconds, ready_to_use, formation, picture)
	var font: Font = get_theme_default_font()
	var tint: Color = UiStyle.BONE if ready_to_use else UiStyle.MUTED
	_text(font, title, Vector2(size.x * 0.5, size.y - 10.0), NAME_SIZE, tint)
	if key_text != "":
		var width: float = font.get_string_size(key_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, KEY_SIZE).x + 14.0
		var badge: Rect2 = Rect2(center + Vector2(-width * 0.5, RADIUS - 13.0), Vector2(width, 24.0))
		draw_style_box(UiStyle.flat(UiStyle.BONE if ready_to_use else UiStyle.MUTED, 6), badge)
		draw_string(font, badge.position + Vector2(7.0, 18.0), key_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, KEY_SIZE, UiStyle.INK)


func _text(font: Font, text: String, at: Vector2, font_size: int, color: Color) -> void:
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
	var place: Vector2 = at - Vector2(width * 0.5, 0.0)
	draw_string_outline(font, place, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, 6, UiStyle.OUTLINE)
	draw_string(font, place, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)


## The round icon, on any canvas. [param cooldown_left] 0..1 darkens the part still to wait.
static func paint(on: CanvasItem, center: Vector2, radius: float, slot_kind: Kind, cooldown_left: float, seconds_left: int, is_ready: bool, of_formation: FormationData = null, image: Texture2D = null) -> void:
	var color: Color = COLORS[slot_kind] if is_ready else COLORS[slot_kind].darkened(0.45)
	on.draw_circle(center, radius, BACK)
	var u: float = radius / 40.0
	match slot_kind:
		Kind.TRICK, Kind.CHIME:
			if image != null:
				on.draw_texture_rect(image, Rect2(center - Vector2.ONE * radius * PICTURE, Vector2.ONE * radius * PICTURE * 2.0), false,
					Color.WHITE if is_ready else Color(0.55, 0.55, 0.62))
		Kind.FORMATION:
			_paint_formation(on, center, u, color, of_formation)
	if cooldown_left > 0.0:
		var points: PackedVector2Array = PackedVector2Array([center])
		var steps: int = maxi(int(36.0 * cooldown_left), 2)
		for k: int in steps + 1:
			points.append(center + Vector2.from_angle(-PI * 0.5 - TAU * minf(cooldown_left, 0.999) * float(k) / float(steps)) * radius)
		on.draw_colored_polygon(points, Color(0.02, 0.01, 0.05, 0.72))
	on.draw_arc(center, radius, 0.0, TAU, 40, color if is_ready else UiStyle.EDGE, 4.0 * maxf(u, 0.8), true)
	if seconds_left > 0:
		var font: Font = UiStyle.TEXT_FONT
		var font_size: int = int(SECONDS_SIZE * u)
		var text: String = str(seconds_left)
		var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
		var at: Vector2 = center + Vector2(-width * 0.5, float(font_size) * 0.34)
		on.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, int(8.0 * u), UiStyle.OUTLINE)
		on.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, UiStyle.BONE)


## The Relógio: 12 marks around the Badalada, the hand on the last one. At midnight it shines.
static func paint_clock(on: CanvasItem, center: Vector2, radius: float, lit: float, is_ready: bool, image: Texture2D) -> void:
	var gold: Color = COLORS[Kind.CHIME]
	on.draw_circle(center, radius, BACK)
	if is_ready:
		on.draw_circle(center, radius * 0.98, Color(gold, 0.28))
	if image != null:
		on.draw_texture_rect(image, Rect2(center - Vector2.ONE * radius * 0.6, Vector2.ONE * radius * 1.2), false,
			Color.WHITE if is_ready else Color(0.5, 0.5, 0.6, 0.65))
	for k: int in MARKS:
		var way: Vector2 = Vector2.from_angle(-PI * 0.5 + TAU * float(k + 1) / float(MARKS))
		var part: float = clampf(lit - float(k), 0.0, 1.0)
		var side: float = radius * (0.17 if (k + 1) % 3 == 0 else 0.12)
		on.draw_circle(center + way * radius * 0.83, side, Color(UiStyle.EDGE, 0.9).lerp(gold, part))
	if not is_ready:
		var angle: float = -PI * 0.5 + TAU * lit / float(MARKS)
		on.draw_line(center, center + Vector2.from_angle(angle) * radius * 0.62, UiStyle.BONE, maxf(radius * 0.09, 2.0), true)
		on.draw_circle(center, radius * 0.1, UiStyle.BONE)
	on.draw_arc(center, radius, 0.0, TAU, 40, gold if is_ready else UiStyle.EDGE, maxf(radius * (0.14 if is_ready else 0.1), 3.0), true)


## The Guardian in the middle and the horde around: close ring (Escudo), wedge (Investida) or
## spread out (Caçada).
static func _paint_formation(on: CanvasItem, center: Vector2, u: float, color: Color, of_formation: FormationData) -> void:
	on.draw_circle(center, 5.0 * u, UiStyle.BONE)
	if of_formation != null and of_formation.shape == FormationData.Shape.WEDGE:
		for row: int in 3:
			for k: int in row + 1:
				var x: float = (float(k) - float(row) * 0.5) * 13.0
				on.draw_circle(center + Vector2(x, -29.0 + 10.0 * float(row)) * u, 4.6 * u, color)
		return
	var holds: bool = of_formation == null or of_formation.hold_radius > 0.0
	var count: int = 10 if holds else 6
	for k: int in count:
		var angle: float = TAU * float(k) / float(count) - PI * 0.5
		if holds:
			on.draw_circle(center + Vector2.from_angle(angle) * 19.0 * u, 4.6 * u, color)
		else:
			# Hunting: arrows that leave in every direction.
			var way: Vector2 = Vector2.from_angle(angle)
			var side: Vector2 = way.orthogonal()
			on.draw_colored_polygon(PackedVector2Array([center + way * 30.0 * u, center + (way * 17.0 + side * 6.0) * u, center + (way * 17.0 - side * 6.0) * u]), color)
