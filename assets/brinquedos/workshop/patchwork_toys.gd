extends RefCounted
## The seven Remendados of the Mesa de Costura: two toys cut in pieces and sewn together with a
## thick golden thread. About twice the size of a common toy, 1,500 triangles at most, a little
## crooked and very proud. They look along -Z, feet on y = 0. Each part is a joint of
## PatchworkRigData, so the model and the way it moves are written together.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const Stuff: Dictionary = ToyKit.Stuff
const Drive: Dictionary = PatchworkRigData.Drive

const GOLD: Color = Color(1.0, 0.74, 0.16)
const WHITE: Color = Color(1.0, 0.98, 0.92)
const BLACK: Color = Color(0.06, 0.05, 0.07)
const GREEN: Color = Color(0.3, 0.74, 0.2)
const BELLY: Color = Color(1.0, 0.9, 0.52)
const PAPER: Color = Color(0.98, 0.95, 0.86)
const RED: Color = Color(0.94, 0.2, 0.12)
const YELLOW: Color = Color(1.0, 0.78, 0.16)
const ORANGE: Color = Color(1.0, 0.5, 0.12)
const PLATE: Color = Color(0.2, 0.64, 0.2)
const WOOD: Color = Color(0.95, 0.76, 0.5)
const FUR: Color = Color(0.62, 0.38, 0.2)
const CREAM: Color = Color(0.97, 0.82, 0.6)
const BRASS: Color = Color(1.0, 0.78, 0.28)
const MOUTH: Color = Color(0.3, 0.05, 0.08)
const RUBBER: Color = Color(0.13, 0.12, 0.15)

var kit: ToyKit = ToyKit.new()
var rig: PatchworkRigData = PatchworkRigData.new()


static func ids() -> Array[StringName]:
	return [&"sapo_bomba", &"pterodatilo", &"helicoptero", &"discoteca", &"rei_do_barulho", &"sapomovel", &"dino_turbo"] as Array[StringName]


func build(id: StringName) -> void:
	match id:
		&"sapo_bomba":
			_frog_bomb()
		&"pterodatilo":
			_pterodactyl()
		&"helicoptero":
			_helicopter()
		&"discoteca":
			_disco()
		&"rei_do_barulho":
			_king()
		&"sapomovel":
			_frog_car()
		&"dino_turbo":
			_dino_car()


func triangles() -> int:
	return kit.triangle_count()


# ---------------------------------------------------------------------------
# Joints
# ---------------------------------------------------------------------------

func _joint(parent: int, drive: int, at: Vector3, axis: Vector3 = Vector3.RIGHT, amount: float = 0.0, speed: float = 0.0, phase: float = 0.0) -> int:
	rig.joints.append(at)
	rig.hangs_from.append(parent)
	rig.drives.append(drive)
	rig.axes.append(axis.normalized())
	rig.amounts.append(amount)
	rig.speeds.append(speed)
	rig.phases.append(phase)
	return rig.joints.size() - 1


# ---------------------------------------------------------------------------
# Shared pieces
# ---------------------------------------------------------------------------

func _dye(c: Color, what: int) -> void:
	kit.dye(c, what)


## Part of an ellipsoid between two angles around the vertical (0 = +X, a quarter = +Z).
func _wedge(center: Vector3, radii: Vector3, from: float, to: float, sides: int, rings: int, low: float = 0.0, high: float = 1.0) -> void:
	var first: int = kit._positions.size()
	for r: int in rings + 1:
		var t: float = PI * lerpf(low, high, float(r) / float(rings))
		for s: int in sides + 1:
			var a: float = lerpf(from, to, float(s) / float(sides))
			kit._vertex(center + Vector3(cos(a) * sin(t) * radii.x, cos(t) * radii.y, sin(a) * sin(t) * radii.z), 0.0)
	for r: int in rings:
		for s: int in sides:
			var k: int = first + r * (sides + 1) + s
			if r > 0 or low > 0.0:
				kit._face(k, k + sides + 1, k + 1, center)
			if r < rings - 1 or high < 1.0:
				kit._face(k + 1, k + sides + 1, k + sides + 2, center)
	kit._finish(first)


## The thick golden seam: a thread along the cut and slanted stitches over it. [param points] on
## the skin, [param out] = where the skin looks at each of them.
func _seam(points: PackedVector3Array, out: PackedVector3Array, length: float = 0.24, radius: float = 0.036) -> void:
	_dye(GOLD, Stuff.GLOW)
	length *= 1.15
	radius *= 1.35
	for k: int in points.size():
		var before: Vector3 = points[maxi(k - 1, 0)]
		var after: Vector3 = points[mini(k + 1, points.size() - 1)]
		var along: Vector3 = (after - before).normalized()
		var n: Vector3 = out[k].normalized()
		var across: Vector3 = (along.cross(n) + along * (0.35 if k % 2 == 0 else -0.2)).normalized()
		var at: Vector3 = points[k] + n * radius * 0.5
		kit.quiet = true
		kit.tube(PackedVector3Array([at - across * length * 0.5 - n * radius, at + n * radius * 0.7, at + across * length * 0.5 - n * radius]), PackedFloat32Array([radius * 0.75, radius, radius * 0.75]), 4)
		kit.quiet = false


## The seam around an ellipsoid through some directions.
func _seam_on(center: Vector3, radii: Vector3, directions: PackedVector3Array, length: float = 0.24, radius: float = 0.036) -> void:
	var points: PackedVector3Array = PackedVector3Array()
	var out: PackedVector3Array = PackedVector3Array()
	for d: Vector3 in directions:
		points.append(ToyKit.on_ball(center, radii, d, 1.0))
		out.append(ToyKit.ball_normal(radii, d))
	_seam(points, out, length, radius)


## Directions from one to another, evenly.
func _arc(from: Vector3, to: Vector3, count: int) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for k: int in count:
		out.append(from.normalized().slerp(to.normalized(), float(k) / float(maxi(count - 1, 1))))
	return out


## Two eyes that do not match: the left one is bigger. Each one closes by itself.
func _eyes(parent: int, right: Vector3, left: Vector3, radius: float, look: Vector3) -> void:
	for side: int in 2:
		var c: Vector3 = right if side == 0 else left
		var r: float = radius * (0.86 if side == 0 else 1.12)
		var dir: Vector3 = Vector3(look.x * (1.0 if side == 0 else -1.0), look.y, look.z).normalized()
		var bone: int = _joint(parent, Drive.EYE, c)
		kit.one_bone(bone)
		_dye(WHITE, Stuff.PLASTIC)
		kit.ball(c, Vector3(r, r * 1.08, r), 8, 5)
		kit.quiet = true
		_dye(BLACK, Stuff.PLASTIC)
		kit.lathe(c + dir * r * 0.82, dir, PackedVector2Array([Vector2(r * 0.6, 0.0), Vector2(r * 0.42, r * 0.17), Vector2(0.0, r * 0.23)]), 8)
		_dye(Color(1.0, 1.0, 1.0), Stuff.GLOW)
		var up: Vector3 = (Vector3.UP - dir * dir.y).normalized()
		kit.lathe(c + dir * r * 1.02 + up * r * 0.2 + dir.cross(up) * r * 0.16, dir, PackedVector2Array([Vector2(r * 0.17, 0.0), Vector2(0.0, r * 0.06)]), 5)
		kit.quiet = false


## An angry-proud eyebrow of felt over each eye, one higher than the other.
func _brows(parent: int, right: Vector3, left: Vector3, wide: float, c: Color) -> void:
	kit.one_bone(parent)
	_dye(c, Stuff.FELT)
	kit.tube(PackedVector3Array([right + Vector3(-wide, -wide * 0.35, 0.0), right + Vector3(0.0, 0.0, -0.02), right + Vector3(wide, wide * 0.12, 0.03)]), PackedFloat32Array([0.02, 0.045, 0.02]), 4)
	kit.tube(PackedVector3Array([left + Vector3(wide, wide * 0.05, 0.0), left + Vector3(0.0, wide * 0.42, -0.02), left + Vector3(-wide, wide * 0.3, 0.03)]), PackedFloat32Array([0.02, 0.045, 0.02]), 4)


## A sheet of paper seen from both sides, between two rows of points.
func _sheet(front: PackedVector3Array, back: PackedVector3Array, thick: float) -> void:
	for side: float in [-1.0, 1.0]:
		var first: int = kit._positions.size()
		for k: int in front.size():
			kit._vertex(front[k] + Vector3(0.0, thick * side, 0.0), 0.0)
			kit._vertex(back[k] + Vector3(0.0, thick * side, 0.0), 0.0)
		var from: Vector3 = front[0] - Vector3(0.0, 6.0 * side, 0.0)
		for k: int in front.size() - 1:
			var v: int = first + k * 2
			kit._face(v, v + 1, v + 2, from)
			kit._face(v + 2, v + 1, v + 3, from)
		kit._finish(first)
		for k: int in range(first, kit._positions.size()):
			var p: Vector3 = kit._positions[k]
			kit._normals[k] = (kit._normals[k] * 0.8 + Vector3(p.x, 0.0, p.z).normalized() * 0.7).normalized()


## The folded paper wing of the toy plane: cream page, red edge, a star. [param root] near the
## body, [param tip] far away.
func _paper_wing(side: float, bone: int, root: Vector3, span: float, deep: float, lift: float, sweep: float) -> void:
	kit.one_bone(bone)
	var mid: Vector3 = root + Vector3(span * 0.5 * side, lift, sweep * 0.45)
	var tip: Vector3 = root + Vector3(span * side, lift * 0.7, sweep)
	_dye(PAPER, Stuff.PLASTIC)
	_sheet(PackedVector3Array([root + Vector3(0.0, 0.0, -deep * 0.5), mid + Vector3(0.0, 0.0, -deep * 0.42), tip + Vector3(0.0, 0.0, -deep * 0.12)]),
		PackedVector3Array([root + Vector3(0.0, 0.0, deep * 0.5), mid + Vector3(0.0, 0.0, deep * 0.5), tip + Vector3(0.0, 0.0, deep * 0.3)]), 0.02)
	_dye(RED, Stuff.PLASTIC)
	_sheet(PackedVector3Array([mid.lerp(tip, 0.55) + Vector3(0.0, 0.015, -deep * 0.26), tip + Vector3(0.02 * side, 0.015, -deep * 0.13)]),
		PackedVector3Array([mid.lerp(tip, 0.55) + Vector3(0.0, 0.015, deep * 0.41), tip + Vector3(0.02 * side, 0.015, deep * 0.31)]), 0.03)
	# Lines of the page.
	kit.quiet = true
	_dye(Color(0.45, 0.6, 0.85), Stuff.PLASTIC)
	for n: int in 2:
		var z: float = deep * (0.05 + 0.22 * float(n))
		_sheet(PackedVector3Array([root + Vector3(0.06 * side, 0.03, z), mid + Vector3(0.0, 0.03, z)]), PackedVector3Array([root + Vector3(0.06 * side, 0.03, z + 0.035), mid + Vector3(0.0, 0.03, z + 0.035)]), 0.012)
	kit.quiet = false


## Where a wing meets the body: golden stitches from the front to the back.
func _wing_seam(bone: int, root: Vector3, side: float, deep: float, count: int) -> void:
	kit.one_bone(bone)
	var points: PackedVector3Array = PackedVector3Array()
	var out: PackedVector3Array = PackedVector3Array()
	for k: int in count:
		points.append(root + Vector3(0.05 * side, 0.045, deep * lerpf(-0.42, 0.42, float(k) / float(count - 1))))
		out.append(Vector3(0.0, 1.0, 0.0))
	_seam(points, out, 0.3, 0.04)


func _plates(at: Array[Vector3], sizes: PackedFloat32Array) -> void:
	_dye(PLATE, Stuff.PLASTIC)
	for n: int in at.size():
		var size: float = sizes[n]
		var lean: float = 0.35 if n % 2 == 0 else -0.35
		kit.slab(PackedVector2Array([Vector2(-size * 0.55, 0.0), Vector2(-size * 0.75, size * 0.7), Vector2(0.0, size * 1.5), Vector2(size * 0.75, size * 0.7), Vector2(size * 0.55, 0.0)]), 0.07,
			Transform3D(Basis(Vector3.BACK, Vector3(lean, 1.0, 0.0).normalized(), Vector3(-1.0, lean, 0.0).normalized()), at[n]))


func _tube(points: Array[Vector3], radii: Array[float], sides: int, caps: bool = false) -> void:
	kit.tube(PackedVector3Array(points), PackedFloat32Array(radii), sides, PackedFloat32Array(), caps)


func _cymbal(at: Vector3, out: Vector3, radius: float) -> void:
	_dye(BRASS, Stuff.METAL)
	kit.lathe(at - out * 0.02, out, PackedVector2Array([Vector2(0.0, -0.03), Vector2(radius, 0.0), Vector2(radius * 0.96, 0.03), Vector2(radius * 0.4, 0.05), Vector2(radius * 0.3, 0.1), Vector2(0.0, 0.12)]), 12)


## A smile with a tongue, on the front of a face.
func _smile(center: Vector3, wide: float, tall: float, turn: float = 0.0) -> void:
	kit.quiet = true
	_dye(MOUTH, Stuff.FELT)
	var shape: PackedVector2Array = PackedVector2Array([Vector2(-wide, tall * 0.35), Vector2(-wide * 0.6, -tall * 0.55), Vector2(0.0, -tall), Vector2(wide * 0.7, -tall * 0.45), Vector2(wide, tall * 0.55)])
	kit.slab(shape, 0.04, Transform3D(Basis(Vector3.UP, turn), center))
	_dye(Color(0.95, 0.42, 0.4), Stuff.FELT)
	kit.ball(center + Vector3(0.02, -tall * 0.55, -0.02), Vector3(wide * 0.42, tall * 0.3, 0.03), 6, 3)
	kit.quiet = false


func _wheel(parent: int, at: Vector3, radius: float, wide: float) -> void:
	var bone: int = _joint(parent, Drive.WHEEL, at, Vector3.RIGHT, -1.6)
	kit.one_bone(bone)
	var side: Vector3 = Vector3(signf(at.x), 0.0, 0.0)
	_dye(RUBBER, Stuff.PLASTIC)
	kit.lathe(at - side * wide * 0.5, side, PackedVector2Array([Vector2(radius * 0.85, 0.0), Vector2(radius, wide * 0.25), Vector2(radius, wide * 0.75), Vector2(radius * 0.8, wide), Vector2(radius * 0.55, wide)]), 10)
	kit.quiet = true
	_dye(YELLOW, Stuff.PLASTIC)
	kit.lathe(at + side * wide * 0.4, side, PackedVector2Array([Vector2(radius * 0.58, 0.0), Vector2(radius * 0.3, wide * 0.25), Vector2(0.0, wide * 0.3)]), 5)
	kit.quiet = false


## Smooth hull through rows (z, bottom, top, half width).
func _shell(rows: Array[Vector4]) -> void:
	var first: int = kit._positions.size()
	for row: Vector4 in rows:
		for p: Vector2 in [Vector2(-row.w, row.y), Vector2(-row.w, lerpf(row.y, row.z, 0.62)), Vector2(-row.w * 0.7, row.z), Vector2(row.w * 0.7, row.z), Vector2(row.w, lerpf(row.y, row.z, 0.62)), Vector2(row.w, row.y)] as Array[Vector2]:
			kit._vertex(Vector3(p.x, p.y, row.x), 0.0)
	for r: int in rows.size() - 1:
		var a: Vector4 = rows[r]
		var b: Vector4 = rows[r + 1]
		var inside: Vector3 = Vector3(0.0, (a.y + a.z + b.y + b.z) * 0.25, (a.x + b.x) * 0.5)
		for s: int in 5:
			var v: int = first + r * 6 + s
			kit._face(v, v + 6, v + 1, inside)
			kit._face(v + 1, v + 6, v + 7, inside)
	for end: int in 2:
		var v: int = first if end == 0 else first + (rows.size() - 1) * 6
		var next: Vector4 = rows[1] if end == 0 else rows[rows.size() - 2]
		for s: int in range(1, 5):
			kit._face(v, v + s, v + s + 1, Vector3(0.0, (next.y + next.z) * 0.5, next.x))
	kit._finish(first)


# ---------------------------------------------------------------------------
# The seven
# ---------------------------------------------------------------------------

## Sapo + Aviãozinho: a fat flying frog with paper wings, its cheeks full of glue.
func _frog_bomb() -> void:
	rig.hop = 0.05
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.2, 0.0))
	kit.one_bone(body)
	var c: Vector3 = Vector3(0.0, 0.72, 0.05)
	var r: Vector3 = Vector3(0.66, 0.6, 0.68)
	_dye(GREEN, Stuff.PLASTIC)
	kit.ball(c, r, 14, 8)
	_dye(BELLY, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 0.56, -0.14), Vector3(0.58, 0.42, 0.58), 12, 5)
	# The seam that closes the belly.
	_seam_on(Vector3(0.0, 0.56, -0.14), Vector3(0.58, 0.42, 0.58), _arc(Vector3(0.1, 0.05, -1.0), Vector3(-0.05, -1.0, -0.35), 4), 0.22, 0.036)
	for side: float in [-1.0, 1.0]:
		var wing: int = _joint(body, Drive.FLAP, Vector3(0.45 * side, 0.92, 0.1), Vector3.BACK, 0.42 * side, 11.0, 0.0)
		_paper_wing(side, wing, Vector3(0.48 * side, 0.94, 0.1), 1.05, 0.95, 0.24, 0.28)
		_wing_seam(body, Vector3(0.52 * side, 0.95, 0.1), side, 0.86, 4)
		kit.one_bone(body)
		_dye(GREEN.lightened(0.08), Stuff.PLASTIC)
		kit.ball(Vector3(0.27 * side, 1.2, -0.3), Vector3(0.23, 0.22, 0.21), 8, 5)
		var leg: int = _joint(body, Drive.SWAY, Vector3(0.36 * side, 0.32, 0.2), Vector3.RIGHT, 0.3, 4.0, 1.4 * side)
		kit.one_bone(leg)
		_dye(GREEN.darkened(0.1), Stuff.PLASTIC)
		_tube([Vector3(0.36 * side, 0.38, 0.2), Vector3(0.44 * side, 0.12, 0.26)], [0.14, 0.08], 6)
		_dye(ORANGE.lightened(0.15), Stuff.PLASTIC)
		kit.box(Vector3(0.46 * side, 0.05, 0.18), Vector3(0.28, 0.08, 0.36), Vector3(0.0, -22.0 * side, 0.0), 0.7)
	_eyes(body, Vector3(0.28, 1.27, -0.4), Vector3(-0.28, 1.29, -0.4), 0.18, Vector3(0.1, 0.12, -1.0))
	_brows(body, Vector3(0.28, 1.5, -0.42), Vector3(-0.3, 1.53, -0.42), 0.17, GREEN.darkened(0.55))
	kit.one_bone(body)
	_smile(Vector3(0.02, 0.84, -0.71), 0.3, 0.15)
	# A drop of glue that never falls.
	_dye(Color(0.85, 1.0, 0.45), Stuff.GLOW)
	kit.ball(Vector3(0.2, 0.6, -0.74), Vector3(0.07, 0.13, 0.06), 6, 4)
	# The tail of the plane.
	_dye(PAPER, Stuff.PLASTIC)
	kit.slab(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.52, 0.42), Vector2(0.56, 0.0)]), 0.05, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.0, 1.05, 0.42)))
	_dye(RED, Stuff.PLASTIC)
	kit.slab(PackedVector2Array([Vector2(0.34, 0.28), Vector2(0.53, 0.44), Vector2(0.57, 0.14)]), 0.065, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.0, 1.05, 0.42)))


## Aviãozinho + Dinossauro: wide paper wings, a long beak and claws ready to grab.
func _pterodactyl() -> void:
	rig.hop = 0.05
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.3, 0.0))
	kit.one_bone(body)
	_dye(ORANGE, Stuff.PLASTIC)
	_tube([Vector3(0.0, 0.72, 0.75), Vector3(0.0, 0.7, 0.3), Vector3(0.0, 0.74, -0.15), Vector3(0.0, 0.92, -0.42)], [0.12, 0.36, 0.4, 0.2], 10, true)
	_dye(BELLY, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 0.58, 0.02), Vector3(0.3, 0.26, 0.42), 9, 5)
	_seam(PackedVector3Array([Vector3(0.0, 0.62, -0.38), Vector3(0.03, 0.45, -0.24), Vector3(-0.02, 0.35, -0.02)]), PackedVector3Array([Vector3(0.0, -0.1, -1.0), Vector3(0.0, -0.7, -0.7), Vector3(0.0, -1.0, 0.0)]), 0.24, 0.036)
	for side: float in [-1.0, 1.0]:
		var wing: int = _joint(body, Drive.FLAP, Vector3(0.28 * side, 0.92, 0.1), Vector3.BACK, 0.48 * side, 8.0, 0.0)
		_paper_wing(side, wing, Vector3(0.3 * side, 0.92, 0.1), 1.45, 0.95, 0.3, 0.55)
		_wing_seam(body, Vector3(0.32 * side, 0.95, 0.1), side, 0.9, 4)
		var leg: int = _joint(body, Drive.SWAY, Vector3(0.18 * side, 0.45, 0.2), Vector3.RIGHT, 0.35, 5.0, 0.8 * side)
		kit.one_bone(leg)
		_dye(ORANGE.darkened(0.12), Stuff.PLASTIC)
		_tube([Vector3(0.18 * side, 0.48, 0.22), Vector3(0.22 * side, 0.12, 0.14)], [0.13, 0.07], 6)
		_dye(WHITE, Stuff.PLASTIC)
		for toe: float in [-0.09, 0.0, 0.09]:
			kit.cone(Vector3(0.22 * side + toe, 0.12, 0.08), Vector3(0.22 * side + toe * 1.3, 0.0, -0.1), 0.045, 4)
	_plates([Vector3(0.0, 1.05, 0.12), Vector3(0.0, 0.98, 0.42), Vector3(0.0, 0.8, 0.68)] as Array[Vector3], PackedFloat32Array([0.2, 0.18, 0.13]))
	# The head, on a neck that nods.
	var head: int = _joint(body, Drive.SWAY, Vector3(0.0, 0.98, -0.42), Vector3.RIGHT, 0.1, 3.0, 0.0)
	kit.one_bone(head)
	_dye(ORANGE, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 1.18, -0.56), Vector3(0.34, 0.31, 0.34), 11, 6)
	_tube([Vector3(0.0, 1.14, -0.8), Vector3(0.0, 1.1, -1.12), Vector3(0.0, 1.06, -1.42)], [0.19, 0.12, 0.02], 7)
	# The crest: a wedge of folded paper with a red point.
	_dye(PAPER, Stuff.PLASTIC)
	kit.slab(PackedVector2Array([Vector2(-0.28, 0.0), Vector2(0.62, 0.42), Vector2(0.2, 0.0)]), 0.07, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.0, 1.4, -0.56)))
	_dye(RED, Stuff.PLASTIC)
	kit.slab(PackedVector2Array([Vector2(0.3, 0.24), Vector2(0.64, 0.44), Vector2(0.42, 0.16)]), 0.085, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.0, 1.4, -0.56)))
	_seam(PackedVector3Array([Vector3(0.0, 1.46, -0.72), Vector3(0.0, 1.49, -0.54), Vector3(0.0, 1.46, -0.36)]), PackedVector3Array([Vector3(0.0, 1.0, -0.5), Vector3.UP, Vector3(0.0, 1.0, 0.4)]), 0.24, 0.036)
	_eyes(head, Vector3(0.24, 1.3, -0.74), Vector3(-0.24, 1.32, -0.74), 0.155, Vector3(0.28, 0.12, -1.0))
	_brows(head, Vector3(0.25, 1.49, -0.78), Vector3(-0.25, 1.52, -0.78), 0.15, Color(0.45, 0.16, 0.05))
	var jaw: int = _joint(head, Drive.MOUTH, Vector3(0.0, 1.04, -0.72), Vector3.RIGHT, -0.5)
	kit.one_bone(jaw)
	_dye(BELLY, Stuff.PLASTIC)
	_tube([Vector3(0.0, 1.01, -0.7), Vector3(0.0, 0.98, -1.05), Vector3(0.0, 0.99, -1.3)], [0.15, 0.08, 0.015], 6)


## Aviãozinho + Pião: a top that hangs from four paper blades.
func _helicopter() -> void:
	rig.hop = 0.04
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.3, 0.0))
	var turning: int = _joint(body, Drive.SPIN, Vector3(0.0, 0.5, 0.0), Vector3.UP, 0.0, 3.4)
	kit.one_bone(turning)
	_dye(Color(0.8, 0.82, 0.85), Stuff.METAL)
	kit.cone(Vector3(0.0, 0.16, 0.0), Vector3(0.0, 0.0, 0.0), 0.08, 6)
	_dye(WOOD, Stuff.WOOD)
	kit.lathe(Vector3.ZERO, Vector3.UP, PackedVector2Array([Vector2(0.06, 0.12), Vector2(0.3, 0.38), Vector2(0.52, 0.62)]), 12)
	var bands: Array[Color] = [RED, YELLOW, WHITE, Color(0.14, 0.64, 0.24), RED, YELLOW, WHITE, Color(0.14, 0.64, 0.24)]
	for n: int in bands.size():
		_dye(bands[n], Stuff.PLASTIC)
		_wedge(Vector3(0.0, 0.66, 0.0), Vector3(0.6, 0.2, 0.6), TAU * float(n) / 8.0, TAU * float(n + 1) / 8.0, 2, 3, 0.12, 0.72)
	# The face does not turn.
	kit.one_bone(body)
	_dye(WOOD, Stuff.WOOD)
	kit.ball(Vector3(0.0, 1.1, 0.0), Vector3(0.44, 0.38, 0.42), 12, 7)
	_seam_on(Vector3(0.0, 1.1, 0.0), Vector3(0.44, 0.38, 0.42), PackedVector3Array([Vector3(-0.9, -0.55, -0.6), Vector3(-0.45, -0.62, -0.9), Vector3(0.0, -0.64, -1.0), Vector3(0.45, -0.62, -0.9), Vector3(0.9, -0.55, -0.6)]), 0.22, 0.038)
	_eyes(body, Vector3(0.18, 1.17, -0.33), Vector3(-0.19, 1.19, -0.32), 0.165, Vector3(0.08, 0.1, -1.0))
	_brows(body, Vector3(0.2, 1.38, -0.34), Vector3(-0.2, 1.41, -0.33), 0.15, Color(0.36, 0.2, 0.1))
	kit.one_bone(body)
	_smile(Vector3(0.03, 0.97, -0.41), 0.15, 0.085)
	# The tail of the plane, sewn behind.
	_dye(PAPER, Stuff.PLASTIC)
	_tube([Vector3(0.0, 1.08, 0.34), Vector3(0.0, 1.14, 1.0)], [0.16, 0.07], 6, true)
	kit.slab(PackedVector2Array([Vector2(-0.16, 0.0), Vector2(0.12, 0.42), Vector2(0.24, 0.42), Vector2(0.18, 0.0)]), 0.05, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.0, 1.14, 0.95)))
	_dye(RED, Stuff.PLASTIC)
	kit.slab(PackedVector2Array([Vector2(0.02, 0.27), Vector2(0.12, 0.44), Vector2(0.25, 0.44), Vector2(0.22, 0.27)]), 0.066, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.0, 1.14, 0.95)))
	_seam(PackedVector3Array([Vector3(0.13, 1.12, 0.42), Vector3(0.0, 1.25, 0.42), Vector3(-0.13, 1.12, 0.42)]), PackedVector3Array([Vector3.RIGHT, Vector3.UP, Vector3.LEFT]), 0.22, 0.036)
	# The rotor: two paper planes crossed on a button.
	var rotor: int = _joint(body, Drive.SPIN, Vector3(0.0, 1.6, 0.0), Vector3.UP, 0.0, 9.0)
	kit.one_bone(body)
	_dye(BRASS, Stuff.METAL)
	kit.limb(Vector3(0.0, 1.44, 0.0), Vector3(0.0, 1.62, 0.0), 0.06, 0.05, 6)
	kit.one_bone(rotor)
	for n: int in 4:
		var turn: Basis = Basis(Vector3.UP, TAU * float(n) / 4.0)
		var points: PackedVector3Array = PackedVector3Array([turn * Vector3(0.08, 0.0, -0.1), turn * Vector3(0.75, 0.05, -0.17), turn * Vector3(1.12, 0.07, -0.05)])
		var back: PackedVector3Array = PackedVector3Array([turn * Vector3(0.08, 0.0, 0.1), turn * Vector3(0.75, 0.0, 0.17), turn * Vector3(1.12, 0.04, 0.12)])
		for k: int in 3:
			points[k] += Vector3(0.0, 1.62, 0.0)
			back[k] += Vector3(0.0, 1.62, 0.0)
		_dye(PAPER, Stuff.PLASTIC)
		_sheet(points.slice(0, 2), back.slice(0, 2), 0.02)
		_dye(RED, Stuff.PLASTIC)
		_sheet(points.slice(1), back.slice(1), 0.02)
	_dye(GOLD, Stuff.GLOW)
	kit.lathe(Vector3(0.0, 1.63, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.05), Vector2(0.0, 0.09)]), 8)


## Pião + Macaco: the monkey dances on a top of coloured mirrors.
func _disco() -> void:
	rig.hop = 0.1
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.0, 0.0))
	var turning: int = _joint(body, Drive.SPIN, Vector3(0.0, 0.5, 0.0), Vector3.UP, 0.0, 3.0)
	kit.one_bone(turning)
	_dye(Color(0.8, 0.82, 0.85), Stuff.METAL)
	kit.cone(Vector3(0.0, 0.18, 0.0), Vector3(0.0, 0.0, 0.0), 0.09, 6)
	_dye(WOOD, Stuff.WOOD)
	kit.lathe(Vector3.ZERO, Vector3.UP, PackedVector2Array([Vector2(0.07, 0.14), Vector2(0.3, 0.32)]), 10)
	# The mirrors: a ball of little lit tiles.
	var lights: Array[Color] = [Color(1.0, 0.42, 0.34), Color(1.0, 0.86, 0.3), Color(0.35, 0.86, 1.0), Color(0.5, 0.95, 0.45)]
	for ring: int in 3:
		for n: int in 10:
			var shiny: bool = (n + ring) % 2 == 0
			_dye(lights[(floori(float(n) * 0.5) + ring) % 4] if shiny else Color(0.86, 0.9, 0.95), Stuff.GLOW if shiny else Stuff.METAL)
			_wedge(Vector3(0.0, 0.62, 0.0), Vector3(0.6, 0.38, 0.6), TAU * float(n) / 10.0, TAU * float(n + 1) / 10.0, 1, 1, 0.2 + 0.2 * float(ring), 0.4 + 0.2 * float(ring))
	# The monkey, from the waist up.
	kit.one_bone(body)
	_dye(Color(0.2, 0.6, 0.26), Stuff.CLOTH)
	kit.ball(Vector3(0.0, 1.06, 0.0), Vector3(0.34, 0.3, 0.3), 10, 5)
	_seam(PackedVector3Array([Vector3(0.36, 0.95, -0.08), Vector3(0.2, 0.93, -0.27), Vector3(0.0, 0.92, -0.33), Vector3(-0.2, 0.93, -0.27), Vector3(-0.36, 0.95, -0.08)]), PackedVector3Array([Vector3(1.0, 0.3, -0.3), Vector3(0.5, 0.3, -1.0), Vector3(0.0, 0.3, -1.0), Vector3(-0.5, 0.3, -1.0), Vector3(-1.0, 0.3, -0.3)]), 0.24, 0.04)
	var head: int = _joint(body, Drive.SWAY, Vector3(0.0, 1.3, 0.0), Vector3.BACK, 0.16, 5.87, 0.0)
	kit.one_bone(head)
	_dye(FUR, Stuff.FUR)
	kit.ball(Vector3(0.0, 1.55, 0.0), Vector3(0.37, 0.34, 0.34), 11, 6)
	_dye(CREAM, Stuff.FELT)
	kit.ball(Vector3(0.0, 1.46, -0.22), Vector3(0.27, 0.2, 0.18), 9, 4)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(0.4 * side, 1.56, 0.0), Vector3(0.13, 0.15, 0.07), 7, 4)
	_smile(Vector3(0.02, 1.42, -0.41), 0.15, 0.08)
	_eyes(head, Vector3(0.15, 1.64, -0.28), Vector3(-0.15, 1.66, -0.27), 0.135, Vector3(0.05, 0.1, -1.0))
	_brows(head, Vector3(0.17, 1.82, -0.29), Vector3(-0.17, 1.85, -0.28), 0.13, FUR.darkened(0.5))
	kit.one_bone(head)
	_dye(RED, Stuff.FELT)
	_tube([Vector3(0.02, 1.8, 0.03), Vector3(0.05, 1.98, 0.05), Vector3(0.08, 2.08, 0.06)], [0.3, 0.2, 0.02], 9)
	_dye(WHITE, Stuff.FUR)
	kit.ball(Vector3(0.09, 2.12, 0.06), Vector3(0.1, 0.1, 0.1), 6, 4)
	for side: float in [-1.0, 1.0]:
		var arm: int = _joint(body, Drive.FLAP, Vector3(0.3 * side, 1.2, 0.0), Vector3.UP, 0.55 * side, 5.87, 0.0)
		kit.one_bone(arm)
		_dye(FUR, Stuff.FUR)
		_tube([Vector3(0.28 * side, 1.2, 0.0), Vector3(0.6 * side, 1.26, -0.18), Vector3(0.62 * side, 1.42, -0.42)], [0.11, 0.09, 0.08], 6)
		_cymbal(Vector3(0.6 * side, 1.46, -0.5), Vector3(-side, 0.15, -0.25).normalized(), 0.3)


## Macaco + Dinossauro: half of each face, a paper crown and cymbals in the claws.
func _king() -> void:
	rig.hop = 0.12
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.0, 0.0))
	kit.one_bone(body)
	var c: Vector3 = Vector3(0.0, 0.78, 0.05)
	var r: Vector3 = Vector3(0.5, 0.55, 0.48)
	_dye(ORANGE, Stuff.PLASTIC)
	kit.ball(c, r, 12, 7)
	_dye(BELLY, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 0.68, -0.1), Vector3(0.38, 0.4, 0.39), 10, 5)
	_tube([Vector3(0.0, 0.6, 0.35), Vector3(0.0, 0.42, 0.75), Vector3(0.0, 0.55, 1.1)], [0.32, 0.17, 0.01], 8)
	_plates([Vector3(0.0, 1.2, 0.36), Vector3(0.0, 0.92, 0.52), Vector3(0.0, 0.56, 0.72)] as Array[Vector3], PackedFloat32Array([0.24, 0.23, 0.17]))
	for side: float in [-1.0, 1.0]:
		var leg: int = _joint(body, Drive.WALK, Vector3(0.28 * side, 0.42, 0.05), Vector3.RIGHT, 0.7 * side, 0.0, 0.0)
		kit.one_bone(leg)
		_dye(ORANGE.darkened(0.12) if side > 0.0 else FUR, Stuff.PLASTIC if side > 0.0 else Stuff.FUR)
		_tube([Vector3(0.28 * side, 0.46, 0.05), Vector3(0.31 * side, 0.1, 0.04)], [0.2, 0.15], 7)
		_dye(ORANGE if side > 0.0 else CREAM, Stuff.PLASTIC)
		kit.box(Vector3(0.31 * side, 0.06, -0.06), Vector3(0.32, 0.12, 0.44), Vector3(0.0, -8.0 * side, 0.0), 0.75)
	# The head, sewn from two halves.
	var head: int = _joint(body, Drive.SWAY, Vector3(0.0, 1.25, 0.0), Vector3.BACK, 0.07, 2.4, 0.0)
	kit.one_bone(head)
	var hc: Vector3 = Vector3(0.0, 1.55, -0.04)
	var hr: Vector3 = Vector3(0.52, 0.44, 0.46)
	_dye(ORANGE, Stuff.PLASTIC)
	_wedge(hc, hr, -PI * 0.5, PI * 0.5, 7, 7)
	_dye(FUR, Stuff.FUR)
	_wedge(hc, hr, PI * 0.5, PI * 1.5, 7, 7)
	_seam_on(hc, hr, PackedVector3Array([Vector3(0.0, 0.12, -1.0), Vector3(0.0, 0.42, -1.0), Vector3(0.0, 0.8, -0.85), Vector3(0.0, 1.0, 0.5)]), 0.27, 0.046)
	# And the belly, closed after the toys were stuffed inside.
	kit.one_bone(body)
	_seam_on(Vector3(0.0, 0.68, -0.1), Vector3(0.38, 0.4, 0.39), PackedVector3Array([Vector3(0.05, 0.35, -1.0), Vector3(-0.02, 0.0, -1.0), Vector3(0.04, -0.4, -1.0)]), 0.24, 0.036)
	kit.one_bone(head)
	_dye(CREAM, Stuff.FELT)
	kit.ball(Vector3(-0.55, 1.58, 0.0), Vector3(0.16, 0.19, 0.08), 8, 4)
	_dye(PLATE, Stuff.PLASTIC)
	kit.cone(Vector3(0.44, 1.7, 0.0), Vector3(0.74, 1.88, 0.05), 0.13, 5)
	_eyes(head, Vector3(0.2, 1.68, -0.42), Vector3(-0.21, 1.7, -0.41), 0.165, Vector3(0.06, 0.06, -1.0))
	_brows(head, Vector3(0.22, 1.88, -0.42), Vector3(-0.22, 1.91, -0.41), 0.17, Color(0.3, 0.13, 0.06))
	# The big mouth: cheeks of cream felt over a jaw that opens.
	kit.one_bone(head)
	_dye(CREAM, Stuff.FELT)
	kit.ball(Vector3(0.0, 1.46, -0.42), Vector3(0.36, 0.13, 0.2), 10, 4)
	kit.quiet = true
	_dye(MOUTH, Stuff.FELT)
	kit.ball(Vector3(0.0, 1.36, -0.36), Vector3(0.3, 0.12, 0.2), 8, 4)
	kit.quiet = false
	var jaw: int = _joint(head, Drive.MOUTH, Vector3(0.0, 1.36, -0.12), Vector3.RIGHT, -0.75)
	kit.one_bone(jaw)
	_dye(CREAM.darkened(0.06), Stuff.FELT)
	kit.ball(Vector3(0.0, 1.27, -0.34), Vector3(0.32, 0.1, 0.23), 10, 4)
	_dye(WHITE, Stuff.PLASTIC)
	for x: float in [-0.16, 0.16]:
		kit.cone(Vector3(x, 1.33, -0.48), Vector3(x, 1.45, -0.5), 0.045, 4)
	# The crown.
	kit.one_bone(head)
	_dye(YELLOW, Stuff.PLASTIC)
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0 + 0.3
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var side_way: Vector3 = Vector3.UP.cross(out)
		kit.slab(PackedVector2Array([Vector2(-0.19, 0.0), Vector2(-0.17, 0.16), Vector2(0.0, 0.34), Vector2(0.17, 0.16), Vector2(0.19, 0.0)]), 0.04, Transform3D(Basis(side_way, (Vector3.UP + out * 0.2).normalized(), out), Vector3(0.05, 1.9, 0.0) + out * 0.25))
	for side: float in [-1.0, 1.0]:
		var arm: int = _joint(body, Drive.FLAP, Vector3(0.42 * side, 1.05, 0.0), Vector3.UP, 0.4 * side, 6.0, 0.0)
		kit.one_bone(arm)
		_dye(FUR if side > 0.0 else ORANGE, Stuff.FUR if side > 0.0 else Stuff.PLASTIC)
		_tube([Vector3(0.4 * side, 1.05, 0.0), Vector3(0.7 * side, 0.95, -0.2), Vector3(0.66 * side, 1.05, -0.5)], [0.15, 0.11, 0.1], 6)
		_cymbal(Vector3(0.6 * side, 1.08, -0.6), Vector3(-side, 0.12, -0.2).normalized(), 0.32)
		_seam(PackedVector3Array([Vector3(0.5 * side, 1.16, -0.05), Vector3(0.52 * side, 1.02, -0.2)]), PackedVector3Array([Vector3(0.2 * side, 1.0, 0.0), Vector3(0.0, 0.3, -1.0)]), 0.24, 0.038)


## Sapo + Carrinho: the frog drives itself, with the legs of a jumper behind the wheels.
func _frog_car() -> void:
	rig.hop = 0.07
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.1, 0.0))
	kit.one_bone(body)
	_dye(RED, Stuff.PLASTIC)
	_shell([Vector4(-0.95, 0.34, 0.6, 0.42), Vector4(-0.8, 0.26, 0.74, 0.56), Vector4(0.0, 0.24, 0.86, 0.62), Vector4(0.8, 0.28, 0.8, 0.56), Vector4(0.98, 0.38, 0.66, 0.42)] as Array[Vector4])
	_dye(YELLOW, Stuff.PLASTIC)
	kit.box(Vector3(0.0, 0.3, -0.95), Vector3(0.95, 0.13, 0.12), Vector3.ZERO, 0.9)
	kit.box(Vector3(0.0, 0.34, 0.98), Vector3(0.9, 0.13, 0.12), Vector3.ZERO, 0.9)
	kit.box(Vector3(0.0, 1.06, 0.86), Vector3(1.05, 0.06, 0.26), Vector3(10.0, 0.0, 0.0))
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(0.36 * side, 0.92, 0.84), Vector3(0.06, 0.26, 0.14))
	# The frog, sewn into the seat.
	_dye(GREEN, Stuff.PLASTIC)
	var c: Vector3 = Vector3(0.0, 1.02, -0.16)
	var r: Vector3 = Vector3(0.52, 0.42, 0.52)
	kit.ball(c, r, 13, 7)
	_dye(BELLY, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 0.92, -0.3), Vector3(0.45, 0.24, 0.45), 11, 4)
	for side: float in [-1.0, 1.0]:
		_dye(GREEN.lightened(0.08), Stuff.PLASTIC)
		kit.ball(Vector3(0.25 * side, 1.4, -0.36), Vector3(0.21, 0.2, 0.19), 8, 4)
	_seam(PackedVector3Array([Vector3(0.56, 0.86, 0.1), Vector3(0.5, 0.84, -0.4), Vector3(0.22, 0.82, -0.72), Vector3(-0.1, 0.82, -0.76), Vector3(-0.38, 0.83, -0.6), Vector3(-0.56, 0.85, -0.15)]),
		PackedVector3Array([Vector3(1.0, 0.6, 0.0), Vector3(1.0, 0.6, -0.5), Vector3(0.3, 0.6, -1.0), Vector3(-0.2, 0.6, -1.0), Vector3(-0.8, 0.6, -0.8), Vector3(-1.0, 0.6, 0.0)]), 0.28, 0.042)
	_eyes(body, Vector3(0.26, 1.47, -0.45), Vector3(-0.26, 1.49, -0.45), 0.17, Vector3(0.1, 0.1, -1.0))
	_brows(body, Vector3(0.27, 1.69, -0.47), Vector3(-0.28, 1.72, -0.47), 0.17, GREEN.darkened(0.55))
	kit.one_bone(body)
	_smile(Vector3(0.02, 1.08, -0.7), 0.27, 0.12)
	for side: float in [-1.0, 1.0]:
		var leg: int = _joint(body, Drive.WALK, Vector3(0.62 * side, 0.6, 0.5), Vector3.RIGHT, 0.35, 0.0, 0.0)
		kit.one_bone(leg)
		_dye(GREEN.darkened(0.08), Stuff.PLASTIC)
		kit.ball(Vector3(0.7 * side, 0.62, 0.42), Vector3(0.17, 0.26, 0.36), 8, 5)
		_tube([Vector3(0.74 * side, 0.5, 0.6), Vector3(0.82 * side, 0.12, 0.42)], [0.1, 0.07], 5)
		_dye(ORANGE.lightened(0.15), Stuff.PLASTIC)
		kit.box(Vector3(0.86 * side, 0.05, 0.26), Vector3(0.3, 0.09, 0.4), Vector3(0.0, -14.0 * side, 0.0), 0.7)
		for z: float in [-0.56, 0.62]:
			_wheel(body, Vector3(0.6 * side, 0.27, z), 0.27, 0.2)


## Dinossauro + Carrinho: a plastic dinosaur on wheels with fire in its exhaust.
func _dino_car() -> void:
	rig.hop = 0.05
	var body: int = _joint(-1, Drive.STILL, Vector3(0.0, 0.1, 0.0))
	kit.one_bone(body)
	_dye(RED, Stuff.PLASTIC)
	_shell([Vector4(-0.9, 0.34, 0.62, 0.44), Vector4(-0.75, 0.27, 0.8, 0.58), Vector4(0.0, 0.25, 0.9, 0.64), Vector4(0.75, 0.28, 0.86, 0.6), Vector4(0.95, 0.38, 0.7, 0.46)] as Array[Vector4])
	_dye(YELLOW, Stuff.PLASTIC)
	kit.box(Vector3(0.0, 0.31, -0.92), Vector3(0.98, 0.14, 0.12), Vector3.ZERO, 0.9)
	for side: float in [-1.0, 1.0]:
		kit.slab(PackedVector2Array([Vector2(-0.55, 0.0), Vector2(0.3, 0.12), Vector2(0.62, 0.04), Vector2(0.2, -0.06)]), 0.03, Transform3D(Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT), Vector3(0.645 * side, 0.6, 0.0)))
	# Neck, back and tail of the dinosaur.
	_dye(ORANGE, Stuff.PLASTIC)
	_tube([Vector3(0.0, 0.72, 0.7), Vector3(0.0, 0.92, 0.25), Vector3(0.0, 0.98, -0.2), Vector3(0.0, 1.3, -0.52)], [0.3, 0.42, 0.42, 0.27], 10, true)
	var tail: int = _joint(body, Drive.SWAY, Vector3(0.0, 0.72, 0.8), Vector3.UP, 0.3, 4.0, 0.0)
	kit.one_bone(tail)
	_tube([Vector3(0.0, 0.72, 0.7), Vector3(0.0, 0.76, 1.1), Vector3(0.0, 1.0, 1.5)], [0.28, 0.17, 0.01], 8)
	kit.one_bone(body)
	_plates([Vector3(0.0, 1.32, -0.2), Vector3(0.0, 1.3, 0.12), Vector3(0.0, 1.16, 0.44), Vector3(0.0, 0.94, 0.76)] as Array[Vector3], PackedFloat32Array([0.24, 0.27, 0.23, 0.17]))
	_seam(PackedVector3Array([Vector3(0.44, 0.92, 0.35), Vector3(0.46, 0.92, 0.0), Vector3(0.44, 0.9, -0.36), Vector3(0.24, 0.86, -0.62), Vector3(-0.04, 0.85, -0.68), Vector3(-0.3, 0.87, -0.56), Vector3(-0.46, 0.9, -0.2), Vector3(-0.46, 0.92, 0.16)]),
		PackedVector3Array([Vector3(0.7, 1.0, 0.0), Vector3(0.7, 1.0, 0.0), Vector3(0.7, 1.0, -0.3), Vector3(0.3, 1.0, -0.8), Vector3(0.0, 1.0, -1.0), Vector3(-0.4, 1.0, -0.8), Vector3(-0.7, 1.0, 0.0), Vector3(-0.7, 1.0, 0.0)]), 0.28, 0.042)
	var head: int = _joint(body, Drive.SWAY, Vector3(0.0, 1.3, -0.45), Vector3.RIGHT, 0.07, 3.0, 0.0)
	kit.one_bone(head)
	_dye(ORANGE, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 1.5, -0.66), Vector3(0.4, 0.33, 0.38), 11, 6)
	_dye(BELLY, Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 1.4, -0.98), Vector3(0.31, 0.16, 0.26), 9, 4)
	kit.quiet = true
	_dye(BLACK, Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		kit.ball(Vector3(0.1 * side, 1.5, -1.17), Vector3(0.035, 0.03, 0.03), 4, 2)
	kit.quiet = false
	_eyes(head, Vector3(0.23, 1.66, -0.88), Vector3(-0.23, 1.68, -0.88), 0.16, Vector3(0.18, 0.1, -1.0))
	_brows(head, Vector3(0.24, 1.85, -0.92), Vector3(-0.24, 1.88, -0.92), 0.16, Color(0.45, 0.16, 0.05))
	var jaw: int = _joint(head, Drive.MOUTH, Vector3(0.0, 1.32, -0.72), Vector3.RIGHT, -0.55)
	kit.one_bone(jaw)
	_dye(BELLY.darkened(0.08), Stuff.PLASTIC)
	kit.ball(Vector3(0.0, 1.27, -0.92), Vector3(0.27, 0.09, 0.27), 8, 4)
	_dye(WHITE, Stuff.PLASTIC)
	for x: float in [-0.15, 0.15]:
		kit.cone(Vector3(x, 1.32, -1.1), Vector3(x, 1.43, -1.12), 0.04, 4)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.54, 0.56]:
			_wheel(body, Vector3(0.62 * side, 0.28, z), 0.28, 0.22)
	# Exhaust pipes with fire.
	for side: float in [-1.0, 1.0]:
		kit.one_bone(body)
		_dye(Color(0.8, 0.82, 0.85), Stuff.METAL)
		kit.limb(Vector3(0.42 * side, 0.45, 0.85), Vector3(0.46 * side, 0.5, 1.12), 0.09, 0.1, 6)
		var flame: int = _joint(body, Drive.FLAP, Vector3(0.46 * side, 0.5, 1.12), Vector3.UP, 0.25, 21.0, side)
		kit.one_bone(flame)
		_dye(Color(1.0, 0.6, 0.12), Stuff.GLOW)
		kit.cone(Vector3(0.46 * side, 0.5, 1.1), Vector3(0.5 * side, 0.56, 1.5), 0.1, 6)
