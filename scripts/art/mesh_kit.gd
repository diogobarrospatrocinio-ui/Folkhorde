class_name MeshKit
extends RefCounted
## Low-poly modelling from primitives, used only by tools/build_models.sh (the game loads the
## saved meshes). Everything ends up in one surface, so a whole creature is one mesh.
##
## Per vertex, read by unit.gdshader and prop.gdshader:
##   NORMAL   smooth inside each primitive: used to push out the outline (the flat shading is
##            computed in the fragment shader)
##   UV       x = Kind + 16 * bone (RigData.Bone, unique characters only), y = animation weight (0 at the root of the part, 1 at the tip)
##   CUSTOM0  rgb = paint (sRGB: the Compatibility renderer shades in sRGB), a = how much it is its own colour (1) or a shade of the team
##            colour (0: 0.5 grey = the team colour itself, 1.0 = twice as bright)
## Models look along -Z, with the feet on y = 0.

enum Kind { BODY = 0, EYE = 1, FLAME = 2, WING = 3, LEG = 4, TAIL = 5, CROWN = 6, BLOOM = 7, SHADOW = 8, GLOW = 9 }

## Low quality (Etapa 8): every primitive with fewer sides and rings. The small details are
## skipped by the models themselves.
static var simple: bool = false
## Faces turned down more than this are never seen by the camera, which looks from above.
const UNDERSIDE: float = -0.8

## Leaves with one face (2 triangles): for the scenery, whose shader draws both sides.
var thin_leaves: bool = false
var kind: Kind = Kind.BODY
var paint: Color = Color(0.5, 0.5, 0.5, 0.0)
## Part of the body (RigData.Bone) of everything added after it changes.
var bone: int = 0
## Applied to everything added after it changes.
var frame: Transform3D = Transform3D.IDENTITY

var _positions: PackedVector3Array = PackedVector3Array()
var _normals: PackedVector3Array = PackedVector3Array()
var _uvs: PackedVector2Array = PackedVector2Array()
var _paints: PackedByteArray = PackedByteArray()
var _indices: PackedInt32Array = PackedInt32Array()
var _bend: PackedInt32Array = PackedInt32Array()


## A shade of the team colour: 1 = the colour itself, 0.5 = darker, up to 2 = brighter.
func team(shade: float, part: Kind = Kind.BODY) -> MeshKit:
	var g: float = clampf(shade * 0.5, 0.0, 1.0)
	paint = Color(g, g, g, 0.0)
	kind = part
	return self


## Its own colour ([param own] below 1 lets the team colour through).
func color(c: Color, part: Kind = Kind.BODY, own: float = 1.0) -> MeshKit:
	paint = Color(c.r, c.g, c.b, own)
	kind = part
	return self


## Goes on with another part of the body.
func on(part_of_body: int) -> MeshKit:
	bone = part_of_body
	return self


## The next tube bends at its joints: one part of the body per point (arms, legs).
func bend(parts: PackedInt32Array) -> MeshKit:
	_bend = parts
	return self


func triangle_count() -> int:
	return int(_indices.size() / 3.0)


## Ellipsoid with [param rings] bands from pole to pole (along the local Y).
func ball(center: Vector3, radii: Vector3, sides: int = 8, rings: int = 5, degrees: Vector3 = Vector3.ZERO, weight: float = 0.0) -> MeshKit:
	if simple:
		sides = maxi(ceili(float(sides) * 0.55), 4)
		rings = maxi(rings - 2, 2)
	var turn: Basis = _turn(degrees)
	var first: int = _positions.size()
	_vertex(center + turn * Vector3(0.0, radii.y, 0.0), weight)
	for r: int in range(1, rings):
		var a: float = PI * float(r) / float(rings)
		for s: int in sides:
			var b: float = TAU * (float(s) + 0.5 * float(r % 2)) / float(sides)
			_vertex(center + turn * Vector3(sin(a) * cos(b) * radii.x, cos(a) * radii.y, sin(a) * sin(b) * radii.z), weight)
	_vertex(center + turn * Vector3(0.0, -radii.y, 0.0), weight)
	var last: int = _positions.size() - 1
	for s: int in sides:
		var next: int = (s + 1) % sides
		_face(first, first + 1 + s, first + 1 + next, center)
		_face(last, last - sides + s, last - sides + next, center)
		for r: int in rings - 2:
			var up: int = first + 1 + r * sides
			var down: int = up + sides
			# Rows are shifted by half a step, alternately.
			if r % 2 == 0:
				_face(up + s, down + s, up + next, center)
				_face(up + next, down + s, down + next, center)
			else:
				_face(up + s, down + s, down + next, center)
				_face(up + s, down + next, up + next, center)
	return _finish(first)


## Rounded tube through [param points]; a radius of 0 at an end makes a tip. [param weights]
## (one per point) drives the animation. Ends are left open (hidden inside other parts or
## seen only from below) unless [param caps].
func tube(points: PackedVector3Array, radii: PackedFloat32Array, sides: int = 6, weights: PackedFloat32Array = PackedFloat32Array(), caps: bool = false) -> MeshKit:
	if simple:
		sides = maxi(ceili(float(sides) * 0.55), 3)
	var first: int = _positions.size()
	var rows: PackedInt32Array = PackedInt32Array()
	var guide: Vector3 = Vector3.RIGHT
	var keep_bone: int = bone
	for k: int in points.size():
		if k < _bend.size():
			bone = _bend[k]
		var ahead: Vector3 = points[mini(k + 1, points.size() - 1)] - points[maxi(k - 1, 0)]
		ahead = ahead.normalized() if ahead.length_squared() > 0.0000001 else Vector3.UP
		if absf(ahead.dot(guide)) > 0.95:
			guide = Vector3.BACK
		var side: Vector3 = (guide - ahead * guide.dot(ahead)).normalized()
		var other: Vector3 = ahead.cross(side)
		var w: float = weights[k] if k < weights.size() else 0.0
		rows.append(_positions.size())
		if radii[k] <= 0.0001:
			_vertex(points[k], w)
			continue
		for s: int in sides:
			var a: float = TAU * (float(s) + 0.5) / float(sides)
			_vertex(points[k] + side * (cos(a) * radii[k]) + other * (sin(a) * radii[k]), w)
	bone = keep_bone
	_bend = PackedInt32Array()
	for k: int in points.size() - 1:
		var axis: Vector3 = (points[k] + points[k + 1]) * 0.5
		var tip_a: bool = radii[k] <= 0.0001
		var tip_b: bool = radii[k + 1] <= 0.0001
		for s: int in sides:
			var next: int = (s + 1) % sides
			if tip_a and tip_b:
				break
			elif tip_a:
				_face(rows[k], rows[k + 1] + s, rows[k + 1] + next, axis)
			elif tip_b:
				_face(rows[k + 1], rows[k] + s, rows[k] + next, axis)
			else:
				_face(rows[k] + s, rows[k + 1] + s, rows[k] + next, axis)
				_face(rows[k] + next, rows[k + 1] + s, rows[k + 1] + next, axis)
	for end: int in [0, points.size() - 1]:
		if not caps or radii[end] <= 0.0001:
			continue
		var inside: Vector3 = points[1] if end == 0 else points[points.size() - 2]
		for s: int in range(1, sides - 1):
			_face(rows[end], rows[end] + s, rows[end] + s + 1, inside)
	return _finish(first)


## Tapered limb from [param a] to [param b].
func limb(a: Vector3, b: Vector3, radius_a: float, radius_b: float, sides: int = 5, weight_a: float = 0.0, weight_b: float = 0.0) -> MeshKit:
	return tube(PackedVector3Array([a, b]), PackedFloat32Array([radius_a, radius_b]), sides, PackedFloat32Array([weight_a, weight_b]))


## Cone from its base centre to its tip.
func cone(base: Vector3, tip: Vector3, radius: float, sides: int = 5, weight_base: float = 0.0, weight_tip: float = 0.0) -> MeshKit:
	return limb(base, tip, radius, 0.0, sides, weight_base, weight_tip)


## A flame: a teardrop that bends in the wind of the shader.
func flame(base: Vector3, tip: Vector3, radius: float, sides: int = 5) -> MeshKit:
	var keep: Kind = kind
	kind = Kind.FLAME
	tube(PackedVector3Array([base, base.lerp(tip, 0.35), tip]), PackedFloat32Array([radius * 0.55, radius, 0.0]), sides, PackedFloat32Array([0.0, 0.3, 1.0]))
	kind = keep
	return self


## Box; [param top] scales its upper face.
func box(center: Vector3, size: Vector3, degrees: Vector3 = Vector3.ZERO, top: float = 1.0, weight: float = 0.0) -> MeshKit:
	var turn: Basis = _turn(degrees)
	var first: int = _positions.size()
	for y: int in 2:
		var k: float = top if y == 1 else 1.0
		for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
			_vertex(center + turn * Vector3(corner.x * size.x * 0.5 * k, (float(y) - 0.5) * size.y, corner.y * size.z * 0.5 * k), weight)
	for quad: Array in [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]:
		_face(first + (quad[0] as int), first + (quad[1] as int), first + (quad[2] as int), center)
		_face(first + (quad[0] as int), first + (quad[2] as int), first + (quad[3] as int), center)
	return _finish(first)


## Thin plate (wings, leaves, feathers): the outline of [param points] in the XY plane of
## [param at], with a little thickness along its Z.
func slab(points: PackedVector2Array, thickness: float, at: Transform3D, weights: PackedFloat32Array = PackedFloat32Array()) -> MeshKit:
	var first: int = _positions.size()
	var n: int = points.size()
	for side: float in [0.5, -0.5]:
		for k: int in n:
			_vertex(at * Vector3(points[k].x, points[k].y, thickness * side), weights[k] if k < weights.size() else 0.0)
	var up: Vector3 = at.basis.z.normalized()
	var ids: PackedInt32Array = Geometry2D.triangulate_polygon(points)
	for k: int in range(0, ids.size(), 3):
		var middle: Vector3 = at * Vector3((points[ids[k]].x + points[ids[k + 1]].x + points[ids[k + 2]].x) / 3.0, (points[ids[k]].y + points[ids[k + 1]].y + points[ids[k + 2]].y) / 3.0, 0.0)
		_face(first + ids[k], first + ids[k + 1], first + ids[k + 2], middle - up * 0.01)
		_face(first + n + ids[k], first + n + ids[k + 1], first + n + ids[k + 2], middle + up * 0.01)
	for k: int in n:
		var next: int = (k + 1) % n
		var along: Vector2 = (points[next] - points[k]).normalized()
		# Outward side of this edge: away from a point just inside the polygon.
		var mid: Vector2 = (points[k] + points[next]) * 0.5
		var inward: Vector2 = Vector2(-along.y, along.x) * 0.002
		if not Geometry2D.is_point_in_polygon(mid + inward, points):
			inward = -inward
		var inside: Vector3 = at * Vector3(mid.x + inward.x, mid.y + inward.y, 0.0)
		_face(first + k, first + next, first + n + k, inside)
		_face(first + next, first + n + next, first + n + k, inside)
	return _finish(first)


## Pointed leaf or feather from [param base] towards [param tip], facing [param up]: only 4
## triangles (two faces, no thickness).
func leaf(base: Vector3, tip: Vector3, width: float, up: Vector3, weight_tip: float = 0.0) -> MeshKit:
	var along: Vector3 = tip - base
	var side: Vector3 = along.cross(up).normalized() * width * 0.5
	var middle: Vector3 = base + along * 0.45 + up.normalized() * width * 0.12
	var back: Vector3 = up.normalized()
	var first: int = _positions.size()
	for facing: float in ([1.0] if simple or thin_leaves else [1.0, -1.0]):
		var row: int = _positions.size()
		_vertex(base, 0.0)
		_vertex(middle + side, weight_tip * 0.45)
		_vertex(tip, weight_tip)
		_vertex(middle - side, weight_tip * 0.45)
		_face(row, row + 1, row + 2, base - back * facing * 10.0)
		_face(row, row + 2, row + 3, base - back * facing * 10.0)
	return _finish(first)


## Flat dark disc on the ground under the model (a cheap blob shadow; no real shadows).
func ground_shadow(radius: float, sides: int = 8) -> MeshKit:
	if simple:
		sides = 6
	var keep: Color = paint
	var first: int = _positions.size()
	color(Color(0.08, 0.16, 0.1), Kind.SHADOW)
	_vertex(Vector3.ZERO, 0.0)
	for s: int in sides:
		var a: float = TAU * float(s) / float(sides)
		_vertex(Vector3(cos(a) * radius, 0.0, sin(a) * radius), 0.0)
	for s: int in sides:
		_face(first, first + 1 + s, first + 1 + (s + 1) % sides, Vector3(0.0, -1.0, 0.0))
	paint = keep
	kind = Kind.BODY
	return _finish(first)


## Removes the faces that look down: the camera never sees them (units and scenery only).
func drop_underside() -> MeshKit:
	var kept: PackedInt32Array = PackedInt32Array()
	for k: int in range(0, _indices.size(), 3):
		var a: Vector3 = _positions[_indices[k]]
		var b: Vector3 = _positions[_indices[k + 1]]
		var c: Vector3 = _positions[_indices[k + 2]]
		if (a - c).cross(a - b).normalized().y >= UNDERSIDE:
			kept.append_array(PackedInt32Array([_indices[k], _indices[k + 1], _indices[k + 2]]))
	_indices = kept
	return self


## The finished mesh, moved by [param offset].
func build(material: Material = null, offset: Vector3 = Vector3.ZERO) -> ArrayMesh:
	var points: PackedVector3Array = PackedVector3Array()
	points.resize(_positions.size())
	for k: int in _positions.size():
		points[k] = _positions[k] + offset
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_CUSTOM0] = _paints
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	if material != null:
		mesh.surface_set_material(0, material)
	return mesh


func _vertex(at: Vector3, weight: float) -> void:
	_positions.append(frame * at)
	_normals.append(Vector3.ZERO)
	_uvs.append(Vector2(float(kind) + 16.0 * float(bone), weight))
	_paints.append(int(roundf(clampf(paint.r, 0.0, 1.0) * 255.0)))
	_paints.append(int(roundf(clampf(paint.g, 0.0, 1.0) * 255.0)))
	_paints.append(int(roundf(clampf(paint.b, 0.0, 1.0) * 255.0)))
	_paints.append(int(roundf(clampf(paint.a, 0.0, 1.0) * 255.0)))


## Adds a triangle turned away from [param inside] (a point behind it, before the frame).
func _face(a: int, b: int, c: int, inside: Vector3) -> void:
	var pa: Vector3 = _positions[a]
	var pb: Vector3 = _positions[b]
	var pc: Vector3 = _positions[c]
	# Godot's front faces are clockwise.
	var normal: Vector3 = (pa - pc).cross(pa - pb)
	if normal.length_squared() < 0.0000000001:
		return
	if normal.dot((pa + pb + pc) / 3.0 - frame * inside) < 0.0:
		var keep: int = b
		b = c
		c = keep
		normal = -normal
	_indices.append(a)
	_indices.append(b)
	_indices.append(c)
	for v: int in [a, b, c]:
		_normals[v] += normal


func _finish(first: int) -> MeshKit:
	for k: int in range(first, _normals.size()):
		_normals[k] = _normals[k].normalized() if _normals[k].length_squared() > 0.0000000001 else Vector3.UP
	return self


static func _turn(degrees: Vector3) -> Basis:
	return Basis.from_euler(Vector3(deg_to_rad(degrees.x), deg_to_rad(degrees.y), deg_to_rad(degrees.z)))
