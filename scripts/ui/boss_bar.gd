class_name BossBar
extends CanvasLayer
## The boss's name, state and life while it fights: the same knitting as the life of the sock, in
## the purple of the villain, under the tag of the wave. It never covers the boss: when the boss
## walks behind it, it moves to its other place, at the bottom of the screen, and comes back.

const WIDTH: float = 660.0
const HEIGHT: float = 72.0
const BAR_HEIGHT: float = 48.0
## Corners of the track that are not stretched, in pixels of the piece.
const TRACK_END: float = 60.0
const BOTTOM: float = 20.0
## Its usual place, under the tag of the wave.
const TOP: float = 128.0
## Kept free at both sides of the bottom (life of the Guardian, slots of the skills).
const SIDE_SPACE: float = 440.0
const NARROWEST: float = 420.0
const STATUS_SECONDS: float = 0.25
## How often the boss is looked for, and how long the bar stays in a place at least.
const CHECK_SECONDS: float = 0.1
const STAY_SECONDS: float = 0.8
const FADE_SECONDS: float = 0.15
const ROOM: float = 14.0


## The purple knitting on its track.
class KnitBar:
	extends HudPiece
	var _pixels: int = 0
	var _share: float = 1.0

	func _init() -> void:
		super()
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func show_share(share: float) -> void:
		_share = clampf(share, 0.0, 1.0)
		var pixels: int = roundi(_share * (size.x - 28.0))
		if pixels != _pixels:
			_pixels = pixels
			queue_redraw()

	func _draw() -> void:
		var u: float = BAR_HEIGHT / Fabric.LIFE_TRACK.get_size().y * 1.18
		var piece: Vector2 = Fabric.LIFE_TRACK.get_size()
		var end: float = TRACK_END * u
		var tall: float = piece.y * u
		for part: Array in [[0.0, end, 0.0, TRACK_END], [end, size.x - end * 2.0, TRACK_END, piece.x - TRACK_END * 2.0], [size.x - end, end, piece.x - TRACK_END, TRACK_END]]:
			draw_texture_rect_region(Fabric.LIFE_TRACK, Rect2(part[0] as float, 0.0, part[1] as float, tall), Rect2(part[2] as float, 0.0, part[3] as float, piece.y))
		Fabric.knit(self, Fabric.KNIT_BOSS, Vector2(14.0, 11.0), Vector2(float(_pixels), 28.0))


var boss: Boss
var camera: Camera3D

var _box: VBoxContainer
var _name: Label
var _bar: KnitBar
var _status: Label
var _status_timer: float = 0.0
var _check_timer: float = 0.0
var _stayed: float = 0.0
var _at_top: bool = true
var _points: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	_box = UiStyle.column(2)
	_box.name = "Box"
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_bar = KnitBar.new()
	_bar.custom_minimum_size = Vector2(0.0, BAR_HEIGHT)
	_box.add_child(_bar)
	_name = UiStyle.label("", 27, Fabric.CREAM)
	_name.add_theme_color_override(&"font_outline_color", Fabric.INK)
	_name.add_theme_constant_override(&"outline_size", 10)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name.offset_bottom = -5.0
	_bar.add_child(_name)
	_status = UiStyle.label("", 23, UiStyle.VIOLET)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(_status)
	_box.visible = false
	_place()


func show_boss(value: Boss) -> void:
	boss = value
	_name.text = tr(boss.data.name_key) if boss != null and boss.data != null else ""
	_at_top = true
	_stayed = STAY_SECONDS
	_place()


func _process(delta: float) -> void:
	var shown: bool = boss != null and is_instance_valid(boss) and boss.is_hostile()
	_box.visible = shown
	if not shown:
		return
	_bar.show_share(boss.hp / maxf(boss.max_hp, 0.01))
	_status_timer -= delta
	if _status_timer <= 0.0:
		_status_timer = STATUS_SECONDS
		_name.text = tr(boss.data.name_key)
		_status.text = boss.status_text()
	_name.modulate = Color(1.0, 0.75, 0.55) if boss.fury else Color.WHITE
	_stayed += delta
	_box.modulate.a = clampf(_stayed / FADE_SECONDS, 0.0, 1.0)
	_check_timer -= delta
	if _check_timer <= 0.0:
		_check_timer = CHECK_SECONDS
		keep_clear()


## Goes to the place that hides less of the boss. Public so tests can drive it.
func keep_clear() -> void:
	_points = boss_points()
	_place()
	if _stayed < STAY_SECONDS:
		return
	var here: int = covered(place(_at_top), _points)
	var there: int = covered(place(not _at_top), _points)
	if (here > 0 and there < here) or (not _at_top and there == 0):
		_at_top = not _at_top
		_stayed = 0.0
		_place()


## Where the boss is on the screen: its outline as points (every segment of the Boitatá).
func boss_points() -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	if boss == null or not is_instance_valid(boss) or camera == null:
		return points
	for at: Vector3 in boss.outline_points():
		if not camera.is_position_behind(at):
			points.append(camera.unproject_position(at))
	return points


## True while the boss passes behind [param area] of the screen.
func boss_is_behind(area: Rect2) -> bool:
	return _box.visible and covered(area, _points) > 0


static func covered(area: Rect2, points: PackedVector2Array) -> int:
	var count: int = 0
	var wide: Rect2 = area.grow(ROOM)
	for p: Vector2 in points:
		if wide.has_point(p):
			count += 1
	return count


## The bar at the bottom of the screen or, [param top], under the tag of the wave.
func place(top: bool) -> Rect2:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var width: float = clampf(view.x - SIDE_SPACE * 2.0, NARROWEST, WIDTH)
	var safe: Vector4 = SafeArea.margins(view)
	return Rect2((view.x - width) * 0.5, safe.y + TOP if top else view.y - safe.w - BOTTOM - HEIGHT, width, HEIGHT)


func _place() -> void:
	var rect: Rect2 = place(_at_top)
	_box.position = rect.position
	_box.size = rect.size


func bar_rect() -> Rect2:
	return _box.get_global_rect()


func is_bar_visible() -> bool:
	return _box.visible
