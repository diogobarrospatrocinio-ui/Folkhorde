class_name ScrapsPatch
extends HudPiece
## The checked patch with the scraps of the player (run and shop).

const TURN: float = 0.022
const ICON: Vector2 = Vector2(50.0, 41.0)

var amount: int = -1


func _init() -> void:
	super()
	size = Fabric.SCRAPS.get_size() * Fabric.SCALE
	custom_minimum_size = size
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func show_amount(value: int) -> void:
	if value != amount:
		amount = value
		queue_redraw()


## Where the light of a scrap lands.
func target() -> Vector2:
	return get_global_transform_with_canvas() * ICON


func _draw() -> void:
	draw_set_transform(size * 0.5, TURN)
	draw_texture_rect(Fabric.SCRAPS, Rect2(-size * 0.5, size), false)
	var at: Vector2 = ICON - size * 0.5
	Fabric.stamp(self, Fabric.SCRAPS_ICON, at)
	Fabric.write_centered(self, str(amount), at + Vector2(74.0, 0.0), 39, Fabric.CREAM, 82.0)
