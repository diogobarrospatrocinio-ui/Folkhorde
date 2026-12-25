class_name LevelTag
extends HudPiece
## "Nv 4" on a yellow tag.

var text: String = ""


func _init() -> void:
	super()
	size = Fabric.LEVEL.get_size() * Fabric.SCALE


func show_text(value: String) -> void:
	if value != text:
		text = value
		queue_redraw()


func _draw() -> void:
	draw_texture_rect(Fabric.LEVEL, Rect2(Vector2.ZERO, size), false)
	Fabric.write_centered(self, text, Vector2(50.0, 27.0), 27, Fabric.INK, 74.0, 0.0)
