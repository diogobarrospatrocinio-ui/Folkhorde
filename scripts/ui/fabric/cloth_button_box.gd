class_name ClothButtonBox
extends StyleBox
## A button cut from cloth: dark edge, face and a darker fold at the bottom (Fabric.cloth_button).

const EDGE: float = 4.0
const FOLD: float = 7.0
const RADIUS: float = 20.0

var face: Color = Fabric.PAPER
## A light line around the selected one; transparent = none.
var halo: Color = Color.TRANSPARENT
## Pressed: the button goes down on its fold.
var down: float = 0.0

var _flat: StyleBoxFlat = StyleBoxFlat.new()


func _draw(to: RID, rect: Rect2) -> void:
	if halo.a > 0.0:
		_plate(to, rect.grow(4.0), halo, RADIUS + 4.0)
	_plate(to, rect, Fabric.INK, RADIUS)
	var inner: Rect2 = rect.grow(-EDGE)
	_plate(to, inner, face.darkened(0.2), RADIUS - EDGE)
	inner.size.y -= FOLD - down
	_plate(to, inner, face, RADIUS - EDGE)


func _plate(to: RID, rect: Rect2, color: Color, radius: float) -> void:
	_flat.bg_color = color
	_flat.set_corner_radius_all(roundi(radius))
	_flat.draw(to, rect)
