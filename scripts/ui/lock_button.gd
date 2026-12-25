class_name LockButton
extends Button
## The padlock on the corner of an offer: open, or shut on a golden button when the offer is kept
## for the next shop. The place to touch is larger than the drawing.

const RADIUS: float = 24.0
const SIDE: float = 88.0

var shut: bool = false:
	set(value):
		shut = value
		queue_redraw()


static func make(is_shut: bool) -> LockButton:
	var out: LockButton = LockButton.new()
	out.shut = is_shut
	out.custom_minimum_size = Vector2(SIDE, SIDE)
	for state: StringName in [&"normal", &"hover", &"focus", &"pressed", &"disabled"] as Array[StringName]:
		out.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	UiStyle.follow_focus(out)
	out.focus_entered.connect(out.queue_redraw)
	out.focus_exited.connect(out.queue_redraw)
	return out


func _draw() -> void:
	var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.5)
	if has_focus():
		draw_circle(c, RADIUS + 5.0, Color.WHITE, true, -1.0, true)
	draw_circle(c, RADIUS, Fabric.INK, true, -1.0, true)
	draw_circle(c, RADIUS - 4.0, Fabric.YELLOW if shut else Fabric.PAPER_CARD, true, -1.0, true)
	draw_rect(Rect2(c + Vector2(-10.0, -2.0), Vector2(20.0, 14.0)), Fabric.INK)
	# The open one has its arch up and to the side.
	var at: Vector2 = c + (Vector2(0.0, -2.0) if shut else Vector2(5.0, -5.0))
	draw_arc(at, 6.5, PI, TAU, 12, Fabric.INK, 4.0, true)
	if not shut:
		draw_line(at + Vector2(-6.5, 0.0), at + Vector2(-6.5, 4.0), Fabric.INK, 4.0)
