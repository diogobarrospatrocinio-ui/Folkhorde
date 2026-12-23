class_name BossBar
extends CanvasLayer
## The boss's name, state and life while it fights: a thin bar at the bottom of the screen. It
## never covers the boss: when the boss walks behind it, it moves to its other place, under the
## Legion Force, and back.

const WIDTH: float = 660.0
const HEIGHT: float = 66.0
const BOTTOM: float = 20.0
## Its other place, below the Legion Force block of the HUD.
const TOP: float = 176.0
## Kept free at both sides of the bottom (life of the Guardian, slots of the skills).
const SIDE_SPACE: float = 440.0
const NARROWEST: float = 420.0
const STATUS_SECONDS: float = 0.25
## How often the boss is looked for, and how long the bar stays in a place at least.
const CHECK_SECONDS: float = 0.1
const STAY_SECONDS: float = 0.8
const FADE_SECONDS: float = 0.15
const ROOM: float = 14.0

var boss: Boss
var camera: Camera3D

var _box: VBoxContainer
var _name: Label
var _bar: ProgressBar
var _status: Label
var _status_timer: float = 0.0
var _check_timer: float = 0.0
var _stayed: float = 0.0
var _at_top: bool = false
var _points: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	_box = UiStyle.column(2)
	_box.name = "Box"
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	var line: HBoxContainer = UiStyle.row(20)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(line)
	_name = UiStyle.heading("", 34, UiStyle.RED)
	line.add_child(_name)
	_status = UiStyle.label("", 23, UiStyle.VIOLET)
	_status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(_status)
	_bar = UiStyle.bar(Color(0.88, 0.24, 0.18), Vector2(0.0, 22.0))
	_box.add_child(_bar)
	_box.visible = false
	_place()


func show_boss(value: Boss) -> void:
	boss = value
	_name.text = tr(boss.data.name_key) if boss != null and boss.data != null else ""
	_at_top = false
	_stayed = STAY_SECONDS
	_place()


func _process(delta: float) -> void:
	var shown: bool = boss != null and is_instance_valid(boss) and boss.is_hostile()
	_box.visible = shown
	if not shown:
		return
	_bar.max_value = boss.max_hp
	_bar.value = boss.hp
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
	if here > 0 and covered(place(not _at_top), _points) < here:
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


## The bar at the bottom of the screen or, [param top], under the Legion Force.
func place(top: bool) -> Rect2:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var width: float = clampf(view.x - SIDE_SPACE * 2.0, NARROWEST, WIDTH)
	return Rect2((view.x - width) * 0.5, TOP if top else view.y - BOTTOM - HEIGHT, width, HEIGHT)


func _place() -> void:
	var rect: Rect2 = place(_at_top)
	_box.position = rect.position
	_box.size = rect.size


func bar_rect() -> Rect2:
	return _box.get_global_rect()


func is_bar_visible() -> bool:
	return _box.visible
