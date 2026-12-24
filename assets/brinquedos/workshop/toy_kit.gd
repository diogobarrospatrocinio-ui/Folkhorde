extends MeshKit
## Low-poly modelling of the toys (visual proof of the toy theme). Everything MeshKit does, plus:
## fabric coordinates, soft joints (each vertex follows two bones), the stuff each part is made of,
## tubes with oval rings, bevelled boxes, buttons, stitches and patches.
##
## Mass toys are saved with exactly the vertex data of the common units of the game:
##   UV = (kind of part, animation weight), CUSTOM0 = paint. CUSTOM0.a = how glossy it is.
## Unique characters and the room also get:
##   UV2 = fabric coordinates (stitches), CUSTOM1 = (bone a, bone b, share of b, Stuff)

## Goes on from MeshKit.Kind: the wind-up key and the painted wedges of the spinning top.
const KIND_KEY: int = 10
const KIND_SPIN: int = 11
## Cymbals that clap and wheels that turn (toy_unit.gdshaderinc).
const KIND_CLAP: int = 13
const KIND_WHEEL: int = 14

enum Stuff { FELT = 0, KNIT = 1, PLASTIC = 2, METAL = 3, PAPER = 4, YARN = 5, GLOW = 6, FUR = 7, WOOD = 8, LINING = 9, CLOTH = 10, PAGE = 11, QUILT = 12, WALL = 13, SKY = 14 }

const Ring: GDScript = preload("res://assets/brinquedos/workshop/knit_ring.gd")

var stuff: Stuff = Stuff.FELT
## Special kind of part (KIND_KEY, KIND_SPIN); -1 = the kind of MeshKit.
var special: int = -1
## Bones of what comes next: whole number = one bone; 2.25 = 75% of bone 2 and 25% of bone 3.
var soft_bone: float = 0.0
## Instead of soft_bone: two bones that do not follow each other, and the share of the second.
var pair: Vector3 = Vector3(-1.0, 0.0, 0.0)
var fabric: Vector2 = Vector2.ZERO
## No outline around what comes next (stitches, lips, things inside the mouth).
var quiet: bool = false

var _fabric: PackedVector2Array = PackedVector2Array()
var _skin: PackedFloat32Array = PackedFloat32Array()


func of(what: Stuff) -> void:
	stuff = what


func part(kind_number: int) -> void:
	special = kind_number


## Paint of a mass toy; [param gloss] 0 = matt, 1 = polished tin.
func gloss(c: Color, shine: float, part_kind: Kind = Kind.BODY) -> void:
	special = -1
	color(c, part_kind, shine)


## Paint of a unique character or of the room.
func dye(c: Color, what: Stuff) -> void:
	special = -1
	stuff = what
	color(c, Kind.BODY, 1.0)


func bones(from: int, to: int, share: float) -> void:
	pair = Vector3(float(from), float(to), share)


func one_bone(b: int) -> void:
	pair = Vector3(-1.0, 0.0, 0.0)
	soft_bone = float(b)


func _vertex(at: Vector3, weight: float) -> void:
	super._vertex(at, weight)
	if special >= 0:
		_uvs[_uvs.size() - 1] = Vector2(float(special), weight)
	if quiet:
		_uvs[_uvs.size() - 1].y = 1.0
	_fabric.append(fabric)
	if pair.x >= 0.0:
		_skin.append_array(PackedFloat32Array([pair.x, pair.y, pair.z, float(stuff)]))
	else:
		var a: float = floorf(soft_bone)
		_skin.append_array(PackedFloat32Array([a, a + (1.0 if soft_bone > a else 0.0), soft_bone - a, float(stuff)]))


## Skin through [param rings] between two angles. [param columns] = stitches in a whole turn.
func sweep(rings: Array[Ring], sides: int, columns: float, from: float = 0.0, to: float = TAU) -> void:
	var first: int = _positions.size()
	for ring: Ring in rings:
		soft_bone = ring.bone
		for s: int in sides + 1:
			var a: float = lerpf(from, to, float(s) / float(sides))
			fabric = Vector2(a / TAU * columns, ring.row)
			_vertex(ring.point(a), 0.0)
	var row: int = sides + 1
	for r: int in rings.size() - 1:
		var inside: Vector3 = (rings[r].center + rings[r + 1].center) * 0.5
		for s: int in sides:
			var k: int = first + r * row + s
			_face(k, k + row, k + 1, inside)
			_face(k + 1, k + row, k + row + 1, inside)
	if is_equal_approx(to - from, TAU):
		# The seam: both edges share the same normal.
		for r: int in rings.size():
			var a: int = first + r * row
			var sum: Vector3 = _normals[a] + _normals[a + sides]
			_normals[a] = sum
			_normals[a + sides] = sum
	_finish(first)
	fabric = Vector2.ZERO


## Yarn, ribbon or wire through some points: a smooth curve that never twists.
func cord(points: PackedVector3Array, radii: PackedFloat32Array, sides: int, cuts: int = 3, flat: float = 1.0) -> void:
	var path: PackedVector3Array = PackedVector3Array()
	var size: PackedFloat32Array = PackedFloat32Array()
	var last: int = points.size() - 1
	for k: int in last:
		var before: Vector3 = points[k - 1] if k > 0 else points[0] * 2.0 - points[1]
		var after: Vector3 = points[k + 2] if k + 2 <= last else points[last] * 2.0 - points[last - 1]
		for c: int in cuts:
			var u: float = float(c) / float(cuts)
			path.append(points[k].cubic_interpolate(points[k + 1], before, after, u))
			size.append(lerpf(radii[k], radii[k + 1], u))
	path.append(points[last])
	size.append(radii[last])
	var first: int = _positions.size()
	var ahead: Vector3 = (path[1] - path[0]).normalized()
	var side: Vector3 = (Vector3.UP if absf(ahead.y) < 0.9 else Vector3.RIGHT).cross(ahead).normalized()
	for k: int in path.size():
		var now: Vector3 = (path[mini(k + 1, path.size() - 1)] - path[maxi(k - 1, 0)]).normalized()
		side = (side - now * side.dot(now)).normalized()
		var other: Vector3 = now.cross(side)
		for s: int in sides:
			var a: float = TAU * float(s) / float(sides)
			_vertex(path[k] + (side * cos(a) + other * sin(a) * flat) * maxf(size[k], 0.0005), 0.0)
	for k: int in path.size() - 1:
		var inside: Vector3 = (path[k] + path[k + 1]) * 0.5
		for s: int in sides:
			var v: int = first + k * sides
			var next: int = (s + 1) % sides
			_face(v + s, v + sides + s, v + next, inside)
			_face(v + next, v + sides + s, v + sides + next, inside)
	for end: int in 2:
		var row: int = first if end == 0 else first + (path.size() - 1) * sides
		var behind: Vector3 = path[1] if end == 0 else path[path.size() - 2]
		for s: int in range(1, sides - 1):
			_face(row, row + s, row + s + 1, behind)
	_finish(first)


## Any grid of points, as one smooth skin. [param rows]: PackedVector3Array of equal length.
func sheet(rows: Array[PackedVector3Array], inside: Vector3, soft_bones: PackedFloat32Array = PackedFloat32Array()) -> void:
	var first: int = _positions.size()
	var wide: int = rows[0].size()
	for r: int in rows.size():
		if r < soft_bones.size():
			soft_bone = soft_bones[r]
		for s: int in wide:
			fabric = Vector2(float(s), float(r))
			_vertex(rows[r][s], 0.0)
	for r: int in rows.size() - 1:
		for s: int in wide - 1:
			var k: int = first + r * wide + s
			_face(k, k + wide, k + 1, inside)
			_face(k + 1, k + wide, k + wide + 1, inside)
	_finish(first)
	fabric = Vector2.ZERO


## Solid of revolution around [param axis] from [param base]; [param profile] = (radius, height).
func lathe(base: Vector3, axis: Vector3, profile: PackedVector2Array, sides: int) -> void:
	if MeshKit.simple:
		sides = maxi(ceili(float(sides) * 0.6), 4)
	var up: Vector3 = axis.normalized()
	var side: Vector3 = up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.UP).normalized()
	var other: Vector3 = up.cross(side)
	var middle: float = 0.0
	for p: Vector2 in profile:
		middle += p.y / float(profile.size())
	var inside: Vector3 = base + up * middle
	var first: int = _positions.size()
	var starts: PackedInt32Array = PackedInt32Array()
	for p: Vector2 in profile:
		starts.append(_positions.size())
		if p.x <= 0.0001:
			_vertex(base + up * p.y, 0.0)
			continue
		for s: int in sides:
			var a: float = TAU * float(s) / float(sides)
			_vertex(base + up * p.y + (side * cos(a) + other * sin(a)) * p.x, 0.0)
	for r: int in profile.size() - 1:
		var low: Vector2 = profile[r]
		var high: Vector2 = profile[r + 1]
		# Turned away from the axis; a flat ring or a dent looks up or down.
		var out: Vector2 = Vector2(high.y - low.y, low.x - high.x).normalized()
		for s: int in sides:
			var next: int = (s + 1) % sides
			var a: float = TAU * (float(s) + 0.5) / float(sides)
			var dir: Vector3 = side * cos(a) + other * sin(a)
			var at: Vector3 = base + up * (low.y + high.y) * 0.5 + dir * (low.x + high.x) * 0.5
			var behind: Vector3 = at - (dir * out.x + up * out.y) if out.length_squared() > 0.5 else inside
			if low.x <= 0.0001:
				_face(starts[r], starts[r + 1] + s, starts[r + 1] + next, behind)
			elif high.x <= 0.0001:
				_face(starts[r + 1], starts[r] + s, starts[r] + next, behind)
			else:
				_face(starts[r] + s, starts[r + 1] + s, starts[r] + next, behind)
				_face(starts[r] + next, starts[r + 1] + s, starts[r + 1] + next, behind)
	_finish(first)


## Box with cut edges, so that they catch the light. 44 triangles. Each face has its own normal.
func bevel_box(at: Transform3D, size: Vector3, bevel: float) -> void:
	var h: Vector3 = size * 0.5
	var inner: Vector3 = h - Vector3.ONE * bevel
	var center: Vector3 = at.origin
	var axes: Array[Vector3] = [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	for k: int in 3:
		var u: int = (k + 1) % 3
		var v: int = (k + 2) % 3
		for sign_k: float in [-1.0, 1.0]:
			_quad(at, [axes[k] * h[k] * sign_k - axes[u] * inner[u] - axes[v] * inner[v], axes[k] * h[k] * sign_k + axes[u] * inner[u] - axes[v] * inner[v],
				axes[k] * h[k] * sign_k + axes[u] * inner[u] + axes[v] * inner[v], axes[k] * h[k] * sign_k - axes[u] * inner[u] + axes[v] * inner[v]] as Array[Vector3], center)
			for sign_u: float in [-1.0, 1.0]:
				# The strip between the faces k and u.
				_quad(at, [axes[k] * h[k] * sign_k + axes[u] * inner[u] * sign_u - axes[v] * inner[v], axes[k] * inner[k] * sign_k + axes[u] * h[u] * sign_u - axes[v] * inner[v],
					axes[k] * inner[k] * sign_k + axes[u] * h[u] * sign_u + axes[v] * inner[v], axes[k] * h[k] * sign_k + axes[u] * inner[u] * sign_u + axes[v] * inner[v]] as Array[Vector3], center)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var first: int = _positions.size()
				_vertex(at * Vector3(h.x * x, inner.y * y, inner.z * z), 0.0)
				_vertex(at * Vector3(inner.x * x, h.y * y, inner.z * z), 0.0)
				_vertex(at * Vector3(inner.x * x, inner.y * y, h.z * z), 0.0)
				_face(first, first + 1, first + 2, center)
				_finish(first)


func _quad(at: Transform3D, corners: Array[Vector3], inside: Vector3) -> void:
	var first: int = _positions.size()
	for c: Vector3 in corners:
		_vertex(at * c, 0.0)
	_face(first, first + 1, first + 2, inside)
	_face(first, first + 2, first + 3, inside)
	_finish(first)


## A sewn button on a surface: [param normal] = out of the cloth. Holes and the thread too.
func button(at: Vector3, normal: Vector3, across: Vector3, radius: float, body: Color, thread: Color, holes: int = 4, sides: int = 16, glow: bool = false) -> void:
	var n: Vector3 = normal.normalized()
	var u: Vector3 = (across - n * across.dot(n)).normalized()
	var v: Vector3 = n.cross(u)
	var t: float = radius * 0.3
	dye(body, Stuff.GLOW if glow else Stuff.PLASTIC)
	lathe(at, n, PackedVector2Array([Vector2(radius * 0.94, 0.0), Vector2(radius, t * 0.45), Vector2(radius * 0.94, t), Vector2(radius * 0.76, t), Vector2(radius * 0.66, t * 0.66), Vector2(0.0, t * 0.62)]), sides)
	var spots: Array[Vector3] = []
	var far: float = radius * 0.27
	if holes == 4:
		spots = [u * far + v * far, -u * far + v * far, -u * far - v * far, u * far - v * far]
	else:
		spots = [u * far, -u * far]
	var keep: bool = quiet
	quiet = true
	dye(body.darkened(0.8), Stuff.FELT)
	for spot: Vector3 in spots:
		lathe(at + spot + n * t * 0.62, n, PackedVector2Array([Vector2(radius * 0.13, 0.0), Vector2(radius * 0.11, radius * 0.02), Vector2(0.0, radius * 0.02)]), 6)
	dye(thread, Stuff.YARN)
	var lift: Vector3 = n * (t * 0.62 + radius * 0.05)
	if holes == 4:
		tube(PackedVector3Array([at + spots[0] + lift * 0.8, at + lift * 1.02, at + spots[2] + lift * 0.8]), PackedFloat32Array([radius * 0.045, radius * 0.05, radius * 0.045]), 4)
		tube(PackedVector3Array([at + spots[1] + lift * 0.8, at + lift * 1.18, at + spots[3] + lift * 0.8]), PackedFloat32Array([radius * 0.045, radius * 0.05, radius * 0.045]), 4)
	else:
		for side: float in [-1.0, 1.0]:
			tube(PackedVector3Array([at + spots[0] + lift * 0.8 + v * radius * 0.05 * side, at + lift * 1.3 + v * radius * 0.05 * side, at + spots[1] + lift * 0.8 + v * radius * 0.05 * side]), PackedFloat32Array([radius * 0.045, radius * 0.05, radius * 0.045]), 4)
	quiet = keep


## One coarse stitch lying on a surface, a little arched.
func stitch(from: Vector3, to: Vector3, normal: Vector3, radius: float) -> void:
	var n: Vector3 = normal.normalized()
	var keep: bool = quiet
	quiet = true
	tube(PackedVector3Array([from - n * radius * 0.6, from.lerp(to, 0.2) + n * radius * 0.9, from.lerp(to, 0.8) + n * radius * 0.9, to - n * radius * 0.6]),
		PackedFloat32Array([radius * 0.7, radius, radius, radius * 0.7]), 4)
	quiet = keep


## Stitches across a line that runs over an ellipsoid (a seam that closes a tear).
func seam(center: Vector3, radii: Vector3, directions: PackedVector3Array, length: float, radius: float, slant: float = 0.25, lift: float = 1.01) -> void:
	for k: int in directions.size():
		var before: Vector3 = on_ball(center, radii, directions[maxi(k - 1, 0)], lift)
		var after: Vector3 = on_ball(center, radii, directions[mini(k + 1, directions.size() - 1)], lift)
		var n: Vector3 = ball_normal(radii, directions[k])
		var along: Vector3 = (after - before).normalized()
		var across: Vector3 = (along.cross(n) + along * (slant if k % 2 == 0 else -slant)).normalized()
		var at: Vector3 = on_ball(center, radii, directions[k], lift)
		stitch(at - across * length * 0.5, at + across * length * 0.5, n, radius)


static func on_ball(center: Vector3, radii: Vector3, direction: Vector3, lift: float = 1.0) -> Vector3:
	var d: Vector3 = direction.normalized()
	var k: float = 1.0 / sqrt(d.x * d.x / (radii.x * radii.x) + d.y * d.y / (radii.y * radii.y) + d.z * d.z / (radii.z * radii.z))
	return center + d * k * lift


static func ball_normal(radii: Vector3, direction: Vector3) -> Vector3:
	var d: Vector3 = direction.normalized()
	return Vector3(d.x / (radii.x * radii.x), d.y / (radii.y * radii.y), d.z / (radii.z * radii.z)).normalized()


## A piece of another cloth sewn on an ellipsoid; [param half] = half size in radians.
func patch(center: Vector3, radii: Vector3, direction: Vector3, half: Vector2, turn: float, lift: float, cloth: Color, thread: Color, stitch_radius: float, steps: int = 4) -> void:
	var n: Vector3 = direction.normalized()
	var u: Vector3 = Vector3.UP.cross(n).normalized().rotated(n, turn)
	var v: Vector3 = n.cross(u)
	var rows: Array[PackedVector3Array] = []
	for r: int in steps + 1:
		var row: PackedVector3Array = PackedVector3Array()
		for s: int in steps + 1:
			var x: float = (float(s) / float(steps) * 2.0 - 1.0) * half.x * (1.0 + 0.06 * sin(float(r) * 2.1))
			var y: float = (float(r) / float(steps) * 2.0 - 1.0) * half.y * (1.0 + 0.06 * sin(float(s) * 1.7 + 1.0))
			row.append(on_ball(center, radii, n + u * tan(x) + v * tan(y), lift))
		rows.append(row)
	dye(cloth, Stuff.CLOTH)
	var keep: float = soft_bone
	sheet(rows, center)
	soft_bone = keep
	dye(thread, Stuff.YARN)
	for side: int in 4:
		for k: int in steps:
			var f: float = (float(k) + 0.5) / float(steps) * 2.0 - 1.0
			var edge: Vector2 = [Vector2(f, -1.0), Vector2(1.0, f), Vector2(f, 1.0), Vector2(-1.0, f)][side]
			var out: Vector2 = [Vector2(0.0, -1.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0)][side]
			var a: Vector2 = Vector2(edge.x * half.x, edge.y * half.y) - out * half.x * 0.16
			var b: Vector2 = Vector2(edge.x * half.x, edge.y * half.y) + out * half.x * 0.16
			var pa: Vector3 = on_ball(center, radii, n + u * tan(a.x) + v * tan(a.y), lift * 1.004)
			var pb: Vector3 = on_ball(center, radii, n + u * tan(b.x) + v * tan(b.y), lift * 1.004)
			stitch(pa, pb, ball_normal(radii, n + u * tan(edge.x * half.x) + v * tan(edge.y * half.y)), stitch_radius)


## [param rich]: with the data of the unique characters and of the room (UV2 and CUSTOM1).
func finish(rich: bool, offset: Vector3 = Vector3.ZERO) -> ArrayMesh:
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
	var flags: int = Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if rich:
		arrays[Mesh.ARRAY_TEX_UV2] = _fabric
		arrays[Mesh.ARRAY_CUSTOM1] = _skin
		flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	return mesh
