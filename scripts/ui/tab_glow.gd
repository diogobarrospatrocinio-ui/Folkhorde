class_name TabGlow
extends Control
## A golden thread that breathes around its parent: "there is something for you here". Still
## with the option of fewer effects.

const COLOR: Color = Color(1.0, 0.82, 0.3)
const SPEED: float = 4.0

var lit: bool = false:
	set(value):
		lit = value
		visible = value
		set_process(value)

var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lit = lit


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var beat: float = 0.5 if Settings.reduced_shake else 0.5 + 0.5 * sin(_time * SPEED)
	var rect: Rect2 = Rect2(Vector2.ZERO, size)
	for k: int in 3:
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.draw_center = false
		box.border_color = Color(COLOR, (0.9 - 0.28 * float(k)) * (0.35 + 0.65 * beat))
		box.set_border_width_all(4)
		box.set_corner_radius_all(roundi(size.y * 0.42) + 4 * k)
		draw_style_box(box, rect.grow(2.0 + float(k) * (3.0 + 2.0 * beat)))
