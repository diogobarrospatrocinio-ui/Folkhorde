class_name FitBox
extends Container
## Centres its child at its natural size and shrinks it when the window is too small for it
## (1280×720, a phone, a narrow window). On phones and tablets it also enlarges the menus.

## Space kept free around the child, in canvas pixels.
@export_range(0.0, 200.0, 1.0) var room: float = 24.0
## How much it may grow on a computer too, for the screens drawn for the size of a phone.
@export_range(1.0, 4.0, 0.05) var grow: float = 1.0
## Where the child goes when there is room left: 0 = left, 0.5 = middle, 1 = right.
@export_range(0.0, 1.0, 0.05) var side: float = 0.5
## At the top of the room instead of the middle.
@export var top: bool = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_place()


## Largest size of the menus: the same on the whole game, also while the touch controls
## already enlarge the interface.
static func largest_scale(window: Window) -> float:
	var enlarged: float = window.content_scale_factor if window != null else 1.0
	return maxf(Settings.menu_scale / maxf(enlarged, 0.1), 1.0)


func _place() -> void:
	var free: Vector2 = Vector2(maxf(size.x - room * 2.0, 1.0), maxf(size.y - room * 2.0, 1.0))
	for child: Node in get_children():
		var content: Control = child as Control
		if content == null or not content.visible or content.top_level:
			continue
		var wanted: Vector2 = content.get_combined_minimum_size()
		content.size = wanted
		wanted = wanted.max(content.size)
		var s: float = minf(minf(free.x / maxf(wanted.x, 1.0), free.y / maxf(wanted.y, 1.0)), maxf(largest_scale(get_window()), grow))
		content.pivot_offset = Vector2.ZERO
		content.scale = Vector2(s, s)
		content.position = Vector2(lerpf(room, size.x - room - wanted.x * s, side), room if top else (size.y - wanted.y * s) * 0.5)


## Part of the window the child takes (tests).
func content_rect() -> Rect2:
	for child: Node in get_children():
		var content: Control = child as Control
		if content != null and content.visible:
			return Rect2(content.position, content.size * content.scale)
	return Rect2()
