class_name ChallengeNote
extends CanvasLayer
## A challenge of the album was completed: a small sticker in a free corner, for a few seconds.
## It never covers the fight: it takes the first corner with no boss, jack-in-the-box or balloon
## behind it, moves if one walks in, and waits while there is no free corner or a menu is open.

const SIZE: Vector2 = Vector2(348.0, 74.0)
const MARGIN: float = 16.0
## Under the panel of the wave (right) and under the lines of the collections (left).
const TOP_RIGHT: float = 172.0
const TOP_LEFT: float = 176.0
const ICON: float = 50.0
const TITLE_SIZE: int = 22
const TEXT_SIZE: int = 20
const FADE_SECONDS: float = 0.25
const CHECK_SECONDS: float = 0.15
const ROOM: float = 30.0

## Seconds that each sticker stays.
var seconds: float = 4.0
## Set by Main; null = nothing to stay clear of (tests).
var camera: Camera3D
var balloon: CucaBalloon
## The boss on the arena (Callable returning a Boss or null).
var find_boss: Callable = Callable()

var _box: PanelContainer
var _title: Label
var _text: Label
var _icon_place: CenterContainer
var _waiting: Array[ChallengeData] = []
var _time_left: float = 0.0
var _check_left: float = 0.0
var _corner: int = 0


func _ready() -> void:
	_box = PanelContainer.new()
	_box.name = "Sticker"
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back: StyleBoxFlat = UiStyle.panel_style(UiStyle.GOLD, Color(UiStyle.NIGHT, 0.86))
	back.set_border_width_all(2)
	back.set_content_margin_all(8.0)
	_box.add_theme_stylebox_override(&"panel", back)
	add_child(_box)
	var row: HBoxContainer = UiStyle.row(10, BoxContainer.ALIGNMENT_BEGIN)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(row)
	_icon_place = CenterContainer.new()
	_icon_place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_icon_place)
	var lines: VBoxContainer = UiStyle.column(-4)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(lines)
	_title = UiStyle.label_key(&"CHALLENGE_NOTE", TITLE_SIZE, UiStyle.GOLD)
	_text = UiStyle.label("", TEXT_SIZE, UiStyle.BONE)
	_text.clip_text = true
	_text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lines.add_child(_title)
	lines.add_child(_text)
	_box.visible = false


func show_challenge(challenge: ChallengeData) -> void:
	_waiting.append(challenge)


func is_shown() -> bool:
	return _box.visible


func rect() -> Rect2:
	return corner_rect(_corner)


func clear() -> void:
	_waiting.clear()
	_time_left = 0.0
	_box.visible = false


func _process(delta: float) -> void:
	advance(delta)


## Public so tests can drive it.
func advance(delta: float) -> void:
	if get_tree().paused or (_time_left <= 0.0 and _waiting.is_empty()):
		if _time_left <= 0.0:
			_box.visible = false
		return
	_check_left -= delta
	if _check_left <= 0.0 or not _box.visible:
		_check_left = CHECK_SECONDS
		var free: int = _free_corner()
		if free < 0:
			_box.visible = false
			return
		_corner = free
		if _time_left <= 0.0:
			_open(_waiting.pop_front() as ChallengeData)
		_box.position = corner_rect(_corner).position
		_box.size = SIZE
		_box.visible = true
	_time_left -= delta
	_box.modulate.a = clampf(minf(_time_left, seconds - _time_left) / FADE_SECONDS, 0.0, 1.0)
	if _time_left <= 0.0:
		_box.visible = false


func _open(challenge: ChallengeData) -> void:
	_time_left = seconds
	_text.text = tr(challenge.reward_name_key)
	for old: Node in _icon_place.get_children():
		_icon_place.remove_child(old)
		old.queue_free()
	var icon: RewardIcon = RewardIcon.make(challenge.reward_kind as int as RewardIcon.Shape, false, ICON)
	icon.picture = challenge.reward_icon()
	_icon_place.add_child(icon)


func corner_rect(corner: int) -> Rect2:
	var view: Vector2 = get_viewport().get_visible_rect().size
	return Rect2(Vector2(view.x - SIZE.x - MARGIN, TOP_RIGHT) if corner == 0 else Vector2(MARGIN, TOP_LEFT), SIZE)


## The corner in use while it is free, then the other one; -1 = none.
func _free_corner() -> int:
	for corner: int in [_corner, 1 - _corner]:
		if is_free(corner_rect(corner)):
			return corner
	return -1


func is_free(area: Rect2) -> bool:
	if balloon != null and balloon.used_rect().has_area() and balloon.used_rect().intersects(area):
		return false
	var boss: Boss = find_boss.call() as Boss if find_boss.is_valid() else null
	if boss == null or not is_instance_valid(boss) or camera == null:
		return true
	var wide: Rect2 = area.grow(ROOM)
	var points: PackedVector3Array = boss.outline_points()
	# The other parts too: wagons, jack-in-the-boxes.
	for k: int in boss.parts.size():
		points.append_array(Boss.column_points(boss.parts[k], boss.part_radius[k], 1.6))
	for at: Vector3 in points:
		if not camera.is_position_behind(at) and wide.has_point(camera.unproject_position(at)):
			return false
	return true
