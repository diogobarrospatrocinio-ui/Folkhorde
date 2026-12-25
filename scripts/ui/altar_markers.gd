class_name AltarMarkers
extends CanvasLayer
## The altars on the screen. Those in view get a plate with their name (and, once the Guardian
## is near, what they do), always at the same readable size, whatever the zoom. While there are
## marks of attacks on the ground or a boss in the fight, only the name stays, without a plate:
## a text never hides an attack. What is outside
## the view, the altars and the Elite Dourada, gets an arrow on the border. The direction comes
## from the ground, so it also works for places behind the camera. Plates and arrows never
## cover each other, nor the buttons of the touch screen.

## Free space for the HUD at the top, at the bottom and at the sides.
const MARGIN_TOP: float = 190.0
## Above the band of the messages (Toast), name of the altar included.
const MARGIN_BOTTOM: float = 298.0
const MARGIN_SIDE: float = 70.0
const ICON_RADIUS: float = 24.0
const FONT_SIZE: int = 26
## Height of the name under the icon.
const NAME_HEIGHT: float = 36.0
## Plate of an altar in view.
const PLATE_NAME_SIZE: int = 34
const PLATE_LINE_SIZE: int = 28
const PLATE_WIDTH: float = 430.0
const PLATE_PAD: Vector2 = Vector2(18.0, 10.0)
const PLATE_BACK: Color = Color(0.05, 0.035, 0.09, 0.74)
## The plate of the nearest altar tells what it does from this distance on, in metres.
const NEAR: float = 11.0
## Seconds without marks nor boss until the plates come back.
const CALM_SECONDS: float = 1.2
## Kept free for the counters at the top and for the messages at the bottom (Toast).
const PLATE_TOP: float = 158.0
const PLATE_BOTTOM: float = 246.0
## The Guardian and what is right around it stay free: half width, above and below.
const GUARDIAN_ROOM: Rect2 = Rect2(-70.0, -110.0, 140.0, 170.0)
## An arrow over another one or over a touch button slides along the border in these steps.
const SLIDE_STEP: float = 16.0
const SLIDE_TRIES: int = 60

var guardian: Guardian
var camera: Camera3D
var altars: AltarSystem
var golden: GoldenElite
## Its buttons are kept free. May be null.
var touch: TouchControls
## What the Cuca says is kept readable. May be null.
var balloon: CucaBalloon
var note: ChallengeNote
## The panel of the run is kept free. May be null.
var hud: Hud
## The marks of the attacks. May be null.
var hazards: HazardSystem
## Knows where the boss is on the screen. May be null.
var boss_bar: BossBar

var _calm: float = CALM_SECONDS
var _canvas: Control
## What is drawn this frame: [screen position, direction, colour, text].
var _marks: Array[Array] = []
## Plates of this frame: [place, colour, name, line, only the name].
var _plates: Array[Array] = []
var _plate_box: StyleBoxFlat
## Places already used this frame.
var _taken: Array[Rect2] = []


func _ready() -> void:
	_canvas = Control.new()
	_canvas.name = "Arrows"
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_on_draw)
	_plate_box = StyleBoxFlat.new()
	_plate_box.bg_color = PLATE_BACK
	_plate_box.set_corner_radius_all(12)
	_plate_box.set_border_width_all(2)
	add_child(_canvas)


func setup(guardian_node: Guardian, view: Camera3D, altar_system: AltarSystem, golden_elite: GoldenElite) -> void:
	guardian = guardian_node
	camera = view
	altars = altar_system
	golden = golden_elite


func mark_count() -> int:
	return _marks.size()


func _process(delta: float) -> void:
	_calm = 0.0 if _is_fight() else _calm + delta
	var had: bool = not _marks.is_empty() or not _plates.is_empty()
	_marks.clear()
	_plates.clear()
	_taken.clear()
	if touch != null and touch.enabled:
		_taken = touch.used_rects()
	if hud != null:
		_taken.append_array(hud.used_rects())
	if balloon != null and balloon.used_rect().has_area():
		_taken.append(balloon.used_rect().grow(6.0))
	if note != null and note.is_shown():
		_taken.append(note.rect().grow(6.0))
	if guardian != null and camera != null:
		if altars != null:
			var nearest: Altar = _nearest()
			if nearest != null:
				_add_plate(nearest, true)
			for altar: Altar in altars.altars:
				if altar != nearest and not altar.done and _in_view(altar.position):
					_add_plate(altar, false)
			for altar: Altar in altars.altars:
				if not altar.done and not _in_view(altar.position):
					_add(altar.position, altar.data.color, tr(altar.data.name_key))
		if golden != null and golden.is_active():
			_add(golden.place(), golden.config.golden_color, tr(&"GOLDEN_ELITE_SHORT"))
	if had or not _marks.is_empty() or not _plates.is_empty():
		_canvas.queue_redraw()


## Something on the ground or a boss must stay in sight.
func _is_fight() -> bool:
	return (hazards != null and hazards.active_count() > 0) or (boss_bar != null and boss_bar.is_bar_visible())


## True while the plates tell only the names.
func only_names() -> bool:
	return _calm < CALM_SECONDS


func plate_count() -> int:
	return _plates.size()


func _in_view(at: Vector3) -> bool:
	return not camera.is_position_behind(at) and Rect2(Vector2.ZERO, _canvas.size).grow(-30.0).has_point(camera.unproject_position(at))


## The altar in view the Guardian is going to, or null.
func _nearest() -> Altar:
	var best: Altar = null
	var best_distance: float = NEAR
	for altar: Altar in altars.altars:
		var away: float = Vector2(altar.position.x - guardian.global_position.x, altar.position.z - guardian.global_position.z).length()
		if not altar.done and away <= best_distance and _in_view(altar.position):
			best = altar
			best_distance = away
	return best


func _add_plate(altar: Altar, whole: bool) -> void:
	var font: Font = _canvas.get_theme_default_font()
	var title: String = tr(altar.data.name_key)
	if only_names():
		_add_name(font, altar, title)
		return
	var line: String = altar.line if whole else ""
	var top: Vector2 = camera.unproject_position(altar.position + Vector3.UP * Altar.LABEL_HEIGHT)
	var guardian_at: Vector2 = camera.unproject_position(guardian.global_position)
	var busy: Array[Rect2] = _taken.duplicate()
	busy.append(Rect2(guardian_at + GUARDIAN_ROOM.position, GUARDIAN_ROOM.size))
	var place: Rect2 = place_plate(top, plate_size(font, title, line), _canvas.size, busy)
	_taken.append(place)
	_plates.append([place, altar.data.color, title, line, false])


## Just the name over the altar, and not even that in front of the boss.
func _add_name(font: Font, altar: Altar, title: String) -> void:
	var top: Vector2 = camera.unproject_position(altar.position + Vector3.UP * Altar.LABEL_HEIGHT)
	var box: Vector2 = Vector2(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x, NAME_HEIGHT)
	var place: Rect2 = Rect2(top - Vector2(box.x * 0.5, box.y), box)
	for other: Rect2 in _taken:
		if place.intersects(other):
			return
	if boss_bar != null and boss_bar.boss_is_behind(place.grow(12.0)):
		return
	_taken.append(place)
	_plates.append([place, altar.data.color, title, "", true])


static func plate_size(font: Font, title: String, line: String) -> Vector2:
	var out: Vector2 = Vector2(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, PLATE_NAME_SIZE).x, font.get_height(PLATE_NAME_SIZE))
	if line != "":
		var words: Vector2 = font.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_CENTER, PLATE_WIDTH, PLATE_LINE_SIZE)
		out = Vector2(maxf(out.x, words.x), out.y + words.y)
	return out + PLATE_PAD * 2.0


## A plate of [param box] pixels over the point [param top], inside the view and away from
## [param taken]: it climbs, and if there is no room above it comes down on the other side.
static func place_plate(top: Vector2, box: Vector2, view: Vector2, taken: Array[Rect2]) -> Rect2:
	var room: Rect2 = Rect2(Vector2(12.0, PLATE_TOP), (view - Vector2(24.0, PLATE_TOP + PLATE_BOTTOM) - box).max(Vector2.ZERO))
	var first: Rect2 = Rect2((top - Vector2(box.x * 0.5, box.y)).clamp(room.position, room.end), box)
	for way: float in [-1.0, 1.0]:
		var place: Rect2 = first
		for k: int in SLIDE_TRIES:
			var free: bool = true
			for other: Rect2 in taken:
				free = free and not place.grow(4.0).intersects(other)
			if free:
				return place
			place.position.y += SLIDE_STEP * way
			if place.position.y < room.position.y or place.position.y > room.end.y:
				break
	return first


func _add(at: Vector3, color: Color, text: String) -> void:
	var view: Vector2 = _canvas.size
	var box: Rect2 = Rect2(MARGIN_SIDE, MARGIN_TOP, view.x - MARGIN_SIDE * 2.0, view.y - MARGIN_TOP - MARGIN_BOTTOM)
	if _in_view(at):
		return
	var g: Vector3 = guardian.global_position
	# The camera looks north: x is the right of the screen and z its bottom.
	var direction: Vector2 = Vector2(at.x - g.x, at.z - g.z)
	var width: float = _canvas.get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x
	var place: Vector2 = free_place(edge_point(box, direction), width, box, _taken)
	_taken.append(mark_rect(place, width, view.x))
	_marks.append([place, direction.normalized(), color, text])


## Slides [param p] along the border of [param box] until its arrow and name touch nothing.
static func free_place(p: Vector2, width: float, box: Rect2, taken: Array[Rect2]) -> Vector2:
	var on_side: bool = absf(absf(p.x - box.get_center().x) - box.size.x * 0.5) < 1.0
	var slide: Vector2 = Vector2(0.0, -SLIDE_STEP) if on_side else Vector2(-SLIDE_STEP if p.x >= box.get_center().x else SLIDE_STEP, 0.0)
	var place: Vector2 = p
	for k: int in SLIDE_TRIES:
		var here: Rect2 = mark_rect(place, width, box.end.x + MARGIN_SIDE)
		var free: bool = true
		for other: Rect2 in taken:
			free = free and not here.intersects(other)
		if free:
			return place
		place += slide
		if place.y < box.position.y:
			# No room above: comes down on the other side of the obstacle.
			place.y = p.y
			slide = Vector2(0.0, SLIDE_STEP)
	return p


## The icon and the name under it, on a view [param view_width] wide.
static func mark_rect(p: Vector2, width: float, view_width: float) -> Rect2:
	var icon: Rect2 = Rect2(p - Vector2(ICON_RADIUS, ICON_RADIUS), Vector2(ICON_RADIUS, ICON_RADIUS) * 2.0)
	return icon.merge(Rect2(name_x(p.x, width, view_width), p.y + ICON_RADIUS, width, NAME_HEIGHT))


static func name_x(x: float, width: float, view_width: float) -> float:
	return clampf(x - width * 0.5, 8.0, maxf(view_width - width - 8.0, 8.0))


## Where a ray from the centre of [param box] in [param direction] leaves it.
static func edge_point(box: Rect2, direction: Vector2) -> Vector2:
	var center: Vector2 = box.get_center()
	if direction.length_squared() < 0.0001:
		return center
	var half: Vector2 = box.size * 0.5
	var tx: float = half.x / absf(direction.x) if absf(direction.x) > 0.0001 else INF
	var ty: float = half.y / absf(direction.y) if absf(direction.y) > 0.0001 else INF
	return center + direction * minf(tx, ty)


func _on_draw() -> void:
	var font: Font = _canvas.get_theme_default_font()
	for plate: Array in _plates:
		var place: Rect2 = plate[0] as Rect2
		var edge: Color = plate[1] as Color
		if plate[4] as bool:
			_draw_name(font, place.position + Vector2(0.0, 27.0), plate[2] as String, edge)
			continue
		_plate_box.border_color = Color(edge, 0.9)
		_canvas.draw_style_box(_plate_box, place)
		var at: Vector2 = place.position + PLATE_PAD
		var inner: float = place.size.x - PLATE_PAD.x * 2.0
		_canvas.draw_string(font, at + Vector2(0.0, font.get_ascent(PLATE_NAME_SIZE)), plate[2] as String, HORIZONTAL_ALIGNMENT_CENTER, inner, PLATE_NAME_SIZE, edge.lerp(Color.WHITE, 0.25))
		if plate[3] as String != "":
			at.y += font.get_height(PLATE_NAME_SIZE)
			_canvas.draw_multiline_string(font, at + Vector2(0.0, font.get_ascent(PLATE_LINE_SIZE)), plate[3] as String, HORIZONTAL_ALIGNMENT_CENTER, inner, PLATE_LINE_SIZE, -1, UiStyle.BONE)
	for mark: Array in _marks:
		var p: Vector2 = mark[0] as Vector2
		var dir: Vector2 = mark[1] as Vector2
		var color: Color = mark[2] as Color
		var text: String = mark[3] as String
		var side: Vector2 = dir.orthogonal()
		_canvas.draw_circle(p, ICON_RADIUS, Color(0.05, 0.03, 0.09, 0.85))
		_canvas.draw_arc(p, ICON_RADIUS, 0.0, TAU, 28, color, 3.0, true)
		_canvas.draw_colored_polygon(PackedVector2Array([p + dir * 15.0, p - dir * 9.0 + side * 10.0, p - dir * 9.0 - side * 10.0]), color)
		var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x
		var at: Vector2 = Vector2(name_x(p.x, width, _canvas.size.x), p.y + ICON_RADIUS + 27.0)
		_draw_name(font, at, text, color)


func _draw_name(font: Font, at: Vector2, text: String, color: Color) -> void:
	_canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, 6, Color(0.0, 0.0, 0.0, 0.85))
	_canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, color.lerp(Color.WHITE, 0.3))
