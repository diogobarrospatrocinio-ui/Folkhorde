class_name LevelTape
extends HudPiece
## The measuring tape across the top of the screen: it grows until the next card. The tag with
## the level is another piece (LevelTag).

const HEIGHT: float = 20.0

var _shown: int = -1
var _progress: float = 0.0


func show_progress(progress: float) -> void:
	_progress = clampf(progress, 0.0, 1.0)
	var pixels: int = roundi(_progress * size.x)
	if pixels != _shown:
		_shown = pixels
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_shown = -1


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, size.x, HEIGHT), Fabric.TAPE_BACK)
	var width: float = size.x * _progress
	if width > 1.0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * Fabric.SCALE)
		draw_texture_rect(Fabric.TAPE, Rect2(0.0, 0.0, width / Fabric.SCALE, HEIGHT / Fabric.SCALE), true)
		draw_set_transform(Vector2.ZERO)
	Fabric.stamp(self, Fabric.TAPE_END, Vector2(clampf(width, 10.0, size.x - 10.0), 11.0))
