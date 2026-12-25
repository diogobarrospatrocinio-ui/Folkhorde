class_name PartPatch
extends Control
## The piece of toy sewn onto a weapon: its picture on a small golden patch with stitches, on the
## corner of the picture of the weapon.

const STITCHES: int = 10

var icon: Texture2D


static func make(picture: Texture2D, side: float) -> PartPatch:
	var out: PartPatch = PartPatch.new()
	out.icon = picture
	out.size = Vector2(side, side)
	out.custom_minimum_size = out.size
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return out


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.5
	draw_circle(c, r, Fabric.INK)
	draw_circle(c, r * 0.9, Fabric.FELT_LIGHT)
	for k: int in STITCHES:
		var way: Vector2 = Vector2.from_angle(TAU * float(k) / float(STITCHES))
		draw_line(c + way * r * 0.72, c + way * r * 1.02, SewingTable.GOLD, maxf(r * 0.1, 1.5), true)
	var box: Vector2 = icon.get_size()
	box *= r * 1.35 / maxf(box.x, box.y)
	draw_texture_rect(icon, Rect2(c - box * 0.5, box), false)
