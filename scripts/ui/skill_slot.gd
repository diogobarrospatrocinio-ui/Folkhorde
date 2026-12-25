class_name SkillSlot
extends Control
## One round button of the panel (Truque, Relógio of the Badalada, formation): the ready pieces of
## the fabric kit, the ring and the seconds of the cooldown, its key and, when it is asked for,
## its name. The touch buttons draw the same ones with paint().

enum Kind { TRICK, CHIME, FORMATION }

const NAME_SIZE: int = 24
const KEY_SIZE: int = 20
const KEY_HEIGHT: float = 28.0
## Room above the button for its name and under it for its key.
const NAME_ROOM: float = 34.0
const KEY_ROOM: float = 16.0
## Radius of the dark edge of each piece, in pixels of the piece.
const TRICK_RADIUS: float = 201.0
const TRICK_CENTER: Vector2 = Vector2(216.0, 216.0)
const CLOCK_RADIUS: float = 129.0
const CLOCK_CENTER: Vector2 = Vector2(148.0, 148.0)
const CLOCK_READY_CENTER: Vector2 = Vector2(200.0, 200.0)
## Middle and width of the ring of the trick and place of the marks of the clock (same pixels).
const RING_RADIUS: float = 172.0
const RING_WIDTH: float = 25.0
const MARKS: int = 12
const MARKS_RADIUS: float = 94.0
## The face of the clock under the picture of the Badalada: it covers the moon of the piece.
const FACE_RADIUS: float = 62.0
const FACE_WAIT: Color = Color("2c2a58")
const FACE_READY: Color = Color("4b3a9b")

var kind: Kind = Kind.TRICK
var radius: float = 60.0
var icon: Texture2D:
	set(value):
		if value != icon:
			icon = value
			queue_redraw()
## Uses in the pocket, for a Truque that keeps more than one; 0 = nothing to say.
var stock: int = 0:
	set(value):
		if value != stock:
			stock = value
			queue_redraw()
var title: String = ""
var key_text: String = ""
## 1 = just used, 0 = over (for the Relógio: the part of the marks still to come).
var cooldown: float = 0.0
var seconds: int = 0
var ready_to_use: bool = true
var formation: FormationData


static func make(slot_kind: Kind, node_name: String, slot_radius: float) -> SkillSlot:
	var slot: SkillSlot = SkillSlot.new()
	slot.kind = slot_kind
	slot.name = node_name
	slot.radius = slot_radius
	slot.custom_minimum_size = Vector2(maxf(slot_radius * 2.0, 104.0), slot_radius * 2.0 + NAME_ROOM + KEY_ROOM)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return slot


## Draws again only when something it shows changed.
func show_state(new_title: String, new_key: String, new_cooldown: float, new_seconds: int, is_ready: bool, new_formation: FormationData = null) -> void:
	# Twenty steps for each of the 12 marks, so that a whole mark is never rounded away.
	new_cooldown = snappedf(new_cooldown, 1.0 / (20.0 * float(MARKS)))
	if title == new_title and key_text == new_key and is_equal_approx(cooldown, new_cooldown) and seconds == new_seconds and ready_to_use == is_ready and formation == new_formation:
		return
	title = new_title
	key_text = new_key
	cooldown = new_cooldown
	seconds = new_seconds
	ready_to_use = is_ready
	formation = new_formation
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = Vector2(size.x * 0.5, NAME_ROOM + radius)
	paint(self, center, radius, kind, cooldown, seconds, ready_to_use, formation, icon, stock)
	if title != "":
		Fabric.write_centered(self, title, Vector2(center.x, NAME_ROOM * 0.5 - 2.0), NAME_SIZE, Fabric.CREAM, size.x + 30.0)
	if key_text != "":
		paint_key(self, key_text, center + Vector2(0.0, radius))


## A key on a small cream tag.
static func paint_key(on: CanvasItem, key: String, at: Vector2) -> void:
	var width: float = maxf(Fabric.width_of(key, KEY_SIZE) + 18.0, KEY_HEIGHT + 4.0)
	var badge: Rect2 = Rect2(at - Vector2(width, KEY_HEIGHT) * 0.5, Vector2(width, KEY_HEIGHT))
	on.draw_style_box(UiStyle.flat(Fabric.INK, 9), badge.grow(3.0))
	on.draw_style_box(UiStyle.flat(Fabric.CREAM, 7), badge)
	Fabric.write_centered(on, key, at, KEY_SIZE, Fabric.INK, INF, 0.0)


## The round button, on any canvas. [param cooldown_left] 0..1 = the part still to wait.
static func paint(on: CanvasItem, center: Vector2, size_radius: float, slot_kind: Kind, cooldown_left: float, seconds_left: int, is_ready: bool, of_formation: FormationData = null, picture: Texture2D = null, in_pocket: int = 0) -> void:
	if slot_kind == Kind.CHIME:
		_paint_clock(on, center, size_radius, 1.0 - cooldown_left, is_ready, picture)
		return
	var u: float = size_radius / TRICK_RADIUS
	var base: Texture2D = Fabric.TRICK if is_ready else Fabric.TRICK_WAIT
	on.draw_texture_rect(base, Rect2(center - TRICK_CENTER * u, base.get_size() * u), false)
	var done: float = clampf(1.0 - cooldown_left, 0.0, 1.0)
	if done >= 0.999:
		on.draw_arc(center, RING_RADIUS * u, 0.0, TAU, 64, Fabric.GLOW, RING_WIDTH * u, true)
	elif done > 0.005:
		var until: float = -PI * 0.5 + TAU * done
		on.draw_arc(center, RING_RADIUS * u, -PI * 0.5, until, maxi(ceili(64.0 * done), 3), Fabric.GLOW_WAIT, RING_WIDTH * u, true)
		for angle: float in [-PI * 0.5, until] as Array[float]:
			on.draw_circle(center + Vector2.from_angle(angle) * RING_RADIUS * u, RING_WIDTH * 0.5 * u, Fabric.GLOW_WAIT, true, -1.0, true)
	if slot_kind == Kind.FORMATION:
		_paint_formation(on, center, size_radius / 54.0, Fabric.CREAM, of_formation)
	elif picture != null:
		Fabric.stamp(on, picture, center, u, Color(1.0, 1.0, 1.0, 1.0 if is_ready else 0.5))
	if seconds_left > 0:
		Fabric.write_centered(on, str(seconds_left), center, roundi(size_radius * 0.62), Fabric.CREAM)
	if in_pocket > 0:
		var badge: Vector2 = center + Vector2.from_angle(-PI * 0.25) * size_radius * 0.9
		on.draw_circle(badge, size_radius * 0.27, Fabric.INK, true, -1.0, true)
		on.draw_circle(badge, size_radius * 0.22, UiStyle.GOLD, true, -1.0, true)
		Fabric.write_centered(on, str(in_pocket), badge, roundi(size_radius * 0.34), Fabric.INK, INF, 0.0)


## The Relógio: its twelve marks light up one by one (the one being filled, little by little),
## around the picture of the Badalada. It shines when it can ring.
static func _paint_clock(on: CanvasItem, center: Vector2, size_radius: float, charge: float, is_ready: bool, picture: Texture2D) -> void:
	var u: float = size_radius / CLOCK_RADIUS
	var base: Texture2D = Fabric.CLOCK_READY if is_ready else Fabric.CLOCK
	on.draw_texture_rect(base, Rect2(center - (CLOCK_READY_CENTER if is_ready else CLOCK_CENTER) * u, base.get_size() * u), false)
	if picture != null:
		on.draw_circle(center, FACE_RADIUS * u, FACE_READY if is_ready else FACE_WAIT, true, -1.0, true)
		Fabric.stamp(on, picture, center, u * 0.56, Color.WHITE if is_ready else Color(0.62, 0.62, 0.78))
	var lit: int = marks_lit(charge, is_ready)
	var part: float = clampf(charge * float(MARKS) - float(lit), 0.0, 1.0)
	for k: int in MARKS:
		# The first mark after twelve o'clock is the first one to light up, twelve is the last.
		var number: int = k + 1
		var at: Vector2 = center + Vector2.from_angle(TAU * float(number) / float(MARKS) - PI * 0.5) * MARKS_RADIUS * u
		var side: float = u * (1.3 if number == MARKS else 1.0)
		Fabric.stamp(on, Fabric.MARK_ON if number <= lit else Fabric.MARK_OFF, at, side)
		if number == lit + 1 and part > 0.05:
			Fabric.stamp(on, Fabric.MARK_ON, at, side, Color(1.0, 1.0, 1.0, part * 0.8))


## All twelve only when it can really be used.
static func marks_lit(charge: float, is_ready: bool) -> int:
	return MARKS if is_ready else clampi(floori(charge * float(MARKS) + 0.001), 0, MARKS - 1)


## The Guardian in the middle and the horde around: close ring (Escudo), wedge (Investida) or
## spread out (Caçada).
static func _paint_formation(on: CanvasItem, center: Vector2, u: float, color: Color, of_formation: FormationData) -> void:
	on.draw_circle(center, 6.0 * u, Color(UiStyle.GOLD))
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
