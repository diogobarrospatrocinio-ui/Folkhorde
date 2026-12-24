extends RefCounted
## Paints the shadows of the big things on the floor once, when the models are built: they
## cost nothing during the game. R = shade of the moon, G = dark near the things (contact).

const RoomModels: GDScript = preload("res://assets/brinquedos/workshop/room_models.gd")
const RoomPlan: GDScript = preload("res://assets/brinquedos/workshop/room_plan.gd")
const PIXELS: int = 640
## Side of the square of floor on the map, centred on the origin. Must match rug.gdshader.
const SIZE: float = 128.0
## Must match night.gdshaderinc.
const MOON: Vector3 = Vector3(-0.1525, -0.5719, 0.8060)


static func paint() -> ImageTexture:
	var moon: PackedFloat32Array = PackedFloat32Array()
	var near: PackedFloat32Array = PackedFloat32Array()
	moon.resize(PIXELS * PIXELS)
	near.resize(PIXELS * PIXELS)
	var meshes: Dictionary[StringName, PackedVector3Array] = {}
	for thing: Array in RoomPlan.THINGS:
		var id: StringName = thing[0]
		if id == &"parede":
			continue
		if not meshes.has(id):
			meshes[id] = RoomModels.build(id)._positions
		var at: Transform3D = RoomPlan.place(thing)
		var shade: PackedVector2Array = PackedVector2Array()
		var foot: PackedVector2Array = PackedVector2Array()
		var lowest: float = INF
		for p: Vector3 in meshes[id]:
			lowest = minf(lowest, (at * p).y)
		for p: Vector3 in meshes[id]:
			var w: Vector3 = at * p
			var fall: Vector3 = w + MOON * (w.y / -MOON.y)
			shade.append(Vector2(fall.x, fall.z))
			if w.y < lowest + 0.9 and lowest < 1.0:
				foot.append(Vector2(w.x, w.z))
		_fill(moon, Geometry2D.convex_hull(shade))
		if id == &"cama":
			foot = PackedVector2Array([Vector2(-29.0, RoomModels.BED_FRONT), Vector2(22.0, RoomModels.BED_FRONT), Vector2(22.0, -52.0), Vector2(-29.0, -52.0)])
		_fill(near, Geometry2D.convex_hull(foot))
	moon = _blur(_blur(moon, 1), 2)
	near = _blur(_blur(near, 3), 4)
	var image: Image = Image.create(PIXELS, PIXELS, false, Image.FORMAT_RG8)
	for y: int in PIXELS:
		for x: int in PIXELS:
			var k: int = y * PIXELS + x
			image.set_pixel(x, y, Color(moon[k], near[k], 0.0))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


static func _fill(map: PackedFloat32Array, hull: PackedVector2Array) -> void:
	if hull.size() < 3:
		return
	var box: Rect2 = Rect2(hull[0], Vector2.ZERO)
	for p: Vector2 in hull:
		box = box.expand(p)
	var scale: float = float(PIXELS) / SIZE
	for y: int in range(maxi(floori((box.position.y + SIZE * 0.5) * scale), 0), mini(ceili((box.end.y + SIZE * 0.5) * scale), PIXELS)):
		for x: int in range(maxi(floori((box.position.x + SIZE * 0.5) * scale), 0), mini(ceili((box.end.x + SIZE * 0.5) * scale), PIXELS)):
			var p: Vector2 = Vector2(float(x) + 0.5, float(y) + 0.5) / scale - Vector2.ONE * SIZE * 0.5
			if Geometry2D.is_point_in_polygon(p, hull):
				map[y * PIXELS + x] = 1.0


static func _blur(map: PackedFloat32Array, radius: int) -> PackedFloat32Array:
	var now: PackedFloat32Array = map
	for axis: int in 2:
		var out: PackedFloat32Array = PackedFloat32Array()
		out.resize(now.size())
		for a: int in PIXELS:
			var sum: float = 0.0
			for b: int in range(-radius, PIXELS):
				var enters: int = b + radius
				var leaves: int = b - radius - 1
				if enters < PIXELS:
					sum += now[a * PIXELS + enters] if axis == 0 else now[enters * PIXELS + a]
				if leaves >= 0:
					sum -= now[a * PIXELS + leaves] if axis == 0 else now[leaves * PIXELS + a]
				if b >= 0:
					out[a * PIXELS + b if axis == 0 else b * PIXELS + a] = clampf(sum / float(radius * 2 + 1), 0.0, 1.0)
		now = out
	return now
