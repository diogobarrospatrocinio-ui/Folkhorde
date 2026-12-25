class_name SewingButtonBox
extends StyleBox
## A long sewing button: dark edge, rim, lighter face and two holes at each end.

const EDGE: float = 4.0
const RIM: float = 6.0
const THICK: float = 6.0
const HOLE: float = 3.6

var rim: Color = Color.WHITE
var face: Color = Color.WHITE
## Pressed: the button goes down.
var down: float = 0.0

var _flat: StyleBoxFlat = StyleBoxFlat.new()


func _draw(to: RID, rect: Rect2) -> void:
	var body: Rect2 = Rect2(rect.position + Vector2(0.0, down), rect.size - Vector2(0.0, down))
	_plate(to, body, Fabric.INK)
	var top: Rect2 = body.grow(-EDGE)
	_plate(to, top, rim.darkened(0.3))
	top.size.y -= THICK - down
	_plate(to, top, rim)
	var inner: Rect2 = top.grow(-RIM)
	_plate(to, inner, face)
	if inner.size.x < 90.0:
		return
	for x: float in [inner.position.x + 15.0, inner.end.x - 15.0] as Array[float]:
		var middle: Vector2 = Vector2(x, inner.get_center().y)
		RenderingServer.canvas_item_add_line(to, middle - Vector2(0.0, 7.0), middle + Vector2(0.0, 7.0), Fabric.DANGER.lerp(rim, 0.15), 3.0, true)
		for side: float in [-7.0, 7.0] as Array[float]:
			RenderingServer.canvas_item_add_circle(to, middle + Vector2(0.0, side), HOLE, Fabric.INK, true)


func _plate(to: RID, rect: Rect2, color: Color) -> void:
	_flat.bg_color = color
	_flat.corner_detail = 10
	_flat.set_corner_radius_all(roundi(minf(rect.size.y * 0.5, 34.0)))
	_flat.draw(to, rect)
