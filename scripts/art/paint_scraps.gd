extends SceneTree
## Paints the drawings of the Retalhos (ScrapMeshes) into one small picture, so that the sixty on
## the ground cost two triangles each. Run by tools/paint_scraps.sh; needs no screen.
## Red = how light the cloth is (1.0 = LIGHTEST), green = thread, black = outline.

const CELL: int = 128
const FINE: int = 4
const LIGHTEST: float = 1.3
const SIZE: float = 0.26
const OUT: String = "res://assets/textures/scraps.png"


func _initialize() -> void:
	var shapes: int = ScrapMeshes.Shape.size()
	var picture: Image = Image.create_empty(CELL * shapes, CELL, false, Image.FORMAT_RGBA8)
	for shape: int in shapes:
		_paint(picture, shape, ScrapMeshes.build(shape as ScrapMeshes.Shape, SIZE))
	var error: Error = picture.save_png(OUT)
	print("SCRAPS %s" % ("OK" if error == OK else "ERROR %d" % error))
	quit(0 if error == OK else 1)


func _paint(picture: Image, shape: int, mesh: ArrayMesh) -> void:
	var fine: int = CELL * FINE
	var red: PackedFloat32Array = PackedFloat32Array()
	red.resize(fine * fine)
	red.fill(0.0)
	var green: PackedFloat32Array = red.duplicate()
	var cover: PackedFloat32Array = red.duplicate()
	var arrays: Array = mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var looks: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var reach: float = SIZE * ScrapCard.REACH
	for t: int in range(0, points.size(), 3):
		var corner: PackedVector2Array = PackedVector2Array()
		for c: int in 3:
			var p: Vector3 = points[t + c]
			corner.append(Vector2(p.x / reach, -p.y / cos(ScrapCard.LEAN) / reach) * 0.5 * float(fine) + Vector2.ONE * 0.5 * float(fine))
		var look: Vector2 = looks[t]
		var box: Rect2 = Rect2(corner[0], Vector2.ZERO).expand(corner[1]).expand(corner[2])
		for y: int in range(maxi(floori(box.position.y), 0), mini(ceili(box.end.y) + 1, fine)):
			for x: int in range(maxi(floori(box.position.x), 0), mini(ceili(box.end.x) + 1, fine)):
				if Geometry2D.point_is_inside_triangle(Vector2(float(x) + 0.5, float(y) + 0.5), corner[0], corner[1], corner[2]):
					var at: int = y * fine + x
					cover[at] = 1.0
					red[at] = look.y / LIGHTEST if look.x > 0.75 else 0.0
					green[at] = 1.0 if look.x > 0.25 and look.x < 0.75 else 0.0
	for y: int in CELL:
		for x: int in CELL:
			var r: float = 0.0
			var g: float = 0.0
			var a: float = 0.0
			for v: int in FINE:
				for u: int in FINE:
					var at: int = (y * FINE + v) * fine + x * FINE + u
					r += red[at]
					g += green[at]
					a += cover[at]
			if a > 0.0:
				picture.set_pixel(shape * CELL + x, y, Color(r / a, g / a, 0.0, a / float(FINE * FINE)))
