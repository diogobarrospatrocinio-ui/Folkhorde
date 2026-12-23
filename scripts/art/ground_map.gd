class_name GroundMap
extends RefCounted
## Paints the map of the ground from ArenaData (tools/build_models.sh): where the trails, the
## brook and the old paving are. The ground shader draws the details.
##   r = trails, g = brook, b = paving: distance to the border, 0.5 = on it, more = inside,
##       RANGE metres for the whole half of the scale
##   a = shade of what stands on the ground (1 = none)

const PIXELS: int = 1024
const RANGE: float = 2.0
const PATH: String = "res://assets/textures/ground/clearing.png"

static func paint(data: ArenaData) -> Image:
	var layers: Array[PackedFloat32Array] = []
	for n: int in 4:
		var layer: PackedFloat32Array = PackedFloat32Array()
		layer.resize(PIXELS * PIXELS)
		layer.fill(1.0 if n == 3 else 0.0)
		layers.append(layer)
	var reach: float = data.half_size() + data.outside_margin
	for trail: ArenaPath in data.trails:
		_line(layers[0], trail, reach)
	if data.brook != null:
		_line(layers[1], data.brook, reach)
	for spot: Vector3 in data.paving:
		_disc(layers[2], Vector2(spot.x, spot.y), spot.z, reach)
	for obstacle: ArenaObstacle in data.obstacles:
		if obstacle != null:
			_shade(layers[3], obstacle.center, obstacle.radius * 0.7, obstacle.radius + 0.6, 0.62, reach)
	for k: int in data.decor.size():
		var layer: DecorLayer = data.decor[k]
		if layer == null or layer.shade_height < 3.0:
			continue
		for place: Transform3D in ArenaScenery.decor_places(data, k, [] as Array[Color]):
			_shade(layers[3], Vector2(place.origin.x, place.origin.z), 0.5, layer.shade_height * 0.75, 0.68, reach)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(PIXELS * PIXELS * 4)
	for p: int in PIXELS * PIXELS:
		for n: int in 4:
			bytes[p * 4 + n] = int(clampf(layers[n][p], 0.0, 1.0) * 255.0 + 0.5)
	return Image.create_from_data(PIXELS, PIXELS, false, Image.FORMAT_RGBA8, bytes)


## Border at 0.5, growing inwards.
static func _encode(inside: float) -> float:
	return clampf(0.5 + inside / RANGE * 0.5, 0.0, 1.0)


static func _line(layer: PackedFloat32Array, path: ArenaPath, reach: float) -> void:
	var line: PackedVector2Array = path.curve()
	var half: float = path.width * 0.5
	for k: int in line.size() - 1:
		var box: Rect2 = Rect2(line[k], Vector2.ZERO).expand(line[k + 1]).grow(half + RANGE)
		for p: Vector2i in _pixels(box, reach):
			var at: Vector2 = _ground(p, reach)
			var inside: float = half - at.distance_to(Geometry2D.get_closest_point_to_segment(at, line[k], line[k + 1]))
			layer[p.y * PIXELS + p.x] = maxf(layer[p.y * PIXELS + p.x], _encode(inside))


static func _disc(layer: PackedFloat32Array, center: Vector2, radius: float, reach: float) -> void:
	for p: Vector2i in _pixels(Rect2(center, Vector2.ZERO).grow(radius + RANGE), reach):
		layer[p.y * PIXELS + p.x] = maxf(layer[p.y * PIXELS + p.x], _encode(radius - _ground(p, reach).distance_to(center)))


static func _shade(layer: PackedFloat32Array, center: Vector2, near: float, far: float, darkest: float, reach: float) -> void:
	for p: Vector2i in _pixels(Rect2(center, Vector2.ZERO).grow(far), reach):
		var light: float = lerpf(darkest, 1.0, smoothstep(near, far, _ground(p, reach).distance_to(center)))
		layer[p.y * PIXELS + p.x] = maxf(minf(layer[p.y * PIXELS + p.x], 1.0) * light, 0.3)


static func _ground(p: Vector2i, reach: float) -> Vector2:
	return (Vector2(p) + Vector2(0.5, 0.5)) / float(PIXELS) * reach * 2.0 - Vector2(reach, reach)


static func _pixels(box: Rect2, reach: float) -> Array[Vector2i]:
	var scale: float = float(PIXELS) / (reach * 2.0)
	var from: Vector2i = Vector2i(((box.position + Vector2(reach, reach)) * scale).floor()).clamp(Vector2i.ZERO, Vector2i(PIXELS - 1, PIXELS - 1))
	var to: Vector2i = Vector2i(((box.end + Vector2(reach, reach)) * scale).ceil()).clamp(Vector2i.ZERO, Vector2i(PIXELS - 1, PIXELS - 1))
	var list: Array[Vector2i] = []
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			list.append(Vector2i(x, y))
	return list
