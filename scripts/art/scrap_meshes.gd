class_name ScrapMeshes
extends RefCounted
## The drawings of the Retalhos on the ground, as flat meshes that lean back to face the camera:
## a square of cloth with a stitched hem, a bow and a roll of cloth. At most 60 triangles each.
## UV.x: 0 = dark outline, 0.5 = cream thread, 1 = cloth; UV.y = how light the cloth is there.
## tools/paint_scraps.sh turns them into the picture that the game draws.

enum Shape { SQUARE, BOW, ROLL }

## How far they lean back (the camera looks from above).
const LEAN: float = ScrapCard.LEAN
const OUTLINE: float = 0.17
const INK: Vector2 = Vector2(0.0, 1.0)
const THREAD: Vector2 = Vector2(0.5, 1.0)
const CLOTH: Vector2 = Vector2(1.0, 1.0)
const CLOTH_DARK: Vector2 = Vector2(1.0, 0.74)
const CLOTH_LIGHT: Vector2 = Vector2(1.0, 1.22)


static func build(shape: Shape, size: float) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	match shape:
		Shape.SQUARE:
			_square(tool, size)
		Shape.BOW:
			_bow(tool, size * 1.15)
		Shape.ROLL:
			_roll(tool, size * 1.3)
	return tool.commit()


## Cut by hand: the corners are not quite right; one of them is folded.
static func _square(tool: SurfaceTool, u: float) -> void:
	var cloth: PackedVector2Array = PackedVector2Array([Vector2(-0.98, -0.9), Vector2(0.9, -1.0), Vector2(1.0, 0.92), Vector2(-0.88, 1.0)])
	_outline(tool, [cloth], u)
	_shape(tool, cloth, CLOTH, u)
	_shape(tool, PackedVector2Array([Vector2(-0.98, -0.9), Vector2(0.9, -1.0), Vector2(0.92, -0.72), Vector2(-0.97, -0.62)]), CLOTH_DARK, u)
	_shape(tool, PackedVector2Array([Vector2(1.0, 0.92), Vector2(0.42, 0.95), Vector2(0.98, 0.36)]), CLOTH_LIGHT, u)
	for side: int in 4:
		var turn: float = float(side) * PI * 0.5
		for k: int in 3:
			_stitch(tool, Vector2(-0.44 + 0.44 * float(k), 0.68).rotated(turn), turn, u)


static func _bow(tool: SurfaceTool, u: float) -> void:
	var parts: Array[PackedVector2Array] = []
	for side: float in [-1.0, 1.0] as Array[float]:
		parts.append(PackedVector2Array([Vector2(0.1 * side, 0.0), Vector2(0.32 * side, -1.0), Vector2(0.62 * side, -0.72), Vector2(0.95 * side, -0.8)]))
	for side: float in [-1.0, 1.0] as Array[float]:
		parts.append(PackedVector2Array([Vector2(0.0, 0.16), Vector2(0.72 * side, 0.82), Vector2(1.12 * side, 0.6), Vector2(1.1 * side, -0.2), Vector2(0.7 * side, -0.42), Vector2(0.0, -0.1)]))
	var knot: PackedVector2Array = PackedVector2Array([Vector2(-0.26, -0.22), Vector2(0.26, -0.22), Vector2(0.24, 0.3), Vector2(-0.24, 0.3)])
	_outline(tool, parts, u)
	for k: int in parts.size():
		_shape(tool, parts[k], CLOTH_DARK if k < 2 else CLOTH, u)
	for side: float in [-1.0, 1.0] as Array[float]:
		_shape(tool, PackedVector2Array([Vector2(0.3 * side, 0.08), Vector2(0.86 * side, 0.34), Vector2(0.84 * side, -0.02)]), CLOTH_DARK, u)
	_shape(tool, knot, CLOTH_LIGHT, u)
	_stitch(tool, Vector2(0.0, 0.04), PI * 0.5, u)


static func _roll(tool: SurfaceTool, u: float) -> void:
	var end: PackedVector2Array = PackedVector2Array()
	for k: int in 8:
		var a: float = TAU * float(k) / 8.0
		end.append(Vector2(0.72 + cos(a) * 0.3, 0.18 + sin(a) * 0.52))
	var body: PackedVector2Array = PackedVector2Array([Vector2(-0.8, 0.7), Vector2(-1.05, 0.18), Vector2(-0.8, -0.34), Vector2(0.72, -0.34), Vector2(0.72, 0.7)])
	var flap: PackedVector2Array = PackedVector2Array([Vector2(-0.8, -0.3), Vector2(0.5, -0.3), Vector2(0.72, -0.86), Vector2(-0.62, -0.86)])
	_outline(tool, [body, end, flap], u)
	_shape(tool, flap, CLOTH_DARK, u)
	_shape(tool, body, CLOTH, u)
	_shape(tool, PackedVector2Array([Vector2(-0.84, 0.6), Vector2(-0.9, 0.42), Vector2(0.6, 0.42), Vector2(0.6, 0.6)]), CLOTH_LIGHT, u)
	_shape(tool, end, THREAD, u)
	_shape(tool, PackedVector2Array([Vector2(0.72, -0.04), Vector2(0.86, 0.18), Vector2(0.72, 0.4), Vector2(0.58, 0.18)]), CLOTH_DARK, u)
	for k: int in 3:
		_stitch(tool, Vector2(-0.36 + 0.36 * float(k), -0.7), 0.0, u)


static func _outline(tool: SurfaceTool, parts: Array[PackedVector2Array], u: float) -> void:
	for part: PackedVector2Array in parts:
		for grown: PackedVector2Array in Geometry2D.offset_polygon(part, OUTLINE, Geometry2D.JOIN_MITER):
			_shape(tool, grown, INK, u)


static func _stitch(tool: SurfaceTool, at: Vector2, turn: float, u: float) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for corner: Vector2 in [Vector2(-0.13, -0.05), Vector2(0.13, -0.05), Vector2(0.13, 0.05), Vector2(-0.13, 0.05)] as Array[Vector2]:
		points.append(at + corner.rotated(turn))
	_shape(tool, points, THREAD, u)


static func _shape(tool: SurfaceTool, points: PackedVector2Array, look: Vector2, u: float) -> void:
	for index: int in Geometry2D.triangulate_polygon(points):
		var p: Vector2 = points[index] * u
		tool.set_uv(look)
		tool.set_normal(Vector3.UP)
		tool.add_vertex(Vector3(p.x, p.y * cos(LEAN), -p.y * sin(LEAN)))
