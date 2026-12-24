extends RefCounted
## The boss: a giant teddy bear that was torn and sewn again, badly. One arm came from another
## toy, one ear is half gone, the belly opens and shows its stuffing, one eye hangs by a thread.
## Looks along -Z, feet on y = 0, about 7 m tall.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const Stuff := ToyKit.Stuff

const HIPS: int = 0
const TRUNK: int = 1
const HEAD: int = 2
const ARM_RIGHT: int = 3
const HAND_RIGHT: int = 4
const ARM_LEFT: int = 5
const HAND_LEFT: int = 6
const LEG_RIGHT: int = 7
const LEG_LEFT: int = 8
const EAR: int = 9
const DANGLE: int = 10
const PARENTS: Array[int] = [-1, 0, 1, 1, 3, 1, 5, 0, 0, 2, 2]

const HONEY: Color = Color(0.72, 0.47, 0.25)
const CREAM: Color = Color(0.9, 0.74, 0.5)
const FELT_PAD: Color = Color(0.82, 0.58, 0.4)
const STUFFING: Color = Color(1.0, 0.97, 0.9)
const DARK: Color = Color(0.14, 0.06, 0.09)
const BLACK: Color = Color(0.08, 0.06, 0.08)
const SEWING: Color = Color(0.13, 0.09, 0.1)
const PURPLE: Color = Color(0.6, 0.2, 0.92)

const BODY: Vector3 = Vector3(0.0, 2.45, 0.0)
const BODY_SIZE: Vector3 = Vector3(1.8, 1.95, 1.5)
const SKULL: Vector3 = Vector3(0.0, 5.3, -0.15)
const SKULL_SIZE: Vector3 = Vector3(1.55, 1.32, 1.35)

var joints: PackedVector3Array = PackedVector3Array([Vector3(0.0, 1.3, 0.0), Vector3(0.0, 1.9, 0.0), Vector3(0.0, 4.25, 0.0),
	Vector3(1.45, 3.75, 0.0), Vector3(2.35, 2.95, -0.2), Vector3(-1.45, 3.75, 0.0), Vector3(-2.35, 2.95, -0.2),
	Vector3(0.95, 1.3, -0.1), Vector3(-0.95, 1.3, -0.1), Vector3(-1.1, 6.25, 0.0), Vector3(-0.62, 5.5, -1.45)])

var _k: ToyKit


func build() -> ArrayMesh:
	_k = ToyKit.new()
	_body()
	_head()
	_arms()
	_legs()
	var mesh: ArrayMesh = _k.finish(true)
	mesh.set_meta(&"joints", joints)
	return mesh


## The same bear with the parts of RigData, for the boss of the game: the button that hangs is
## its JAW and its ear follows the head.
const GAME_BONES: Array[int] = [RigData.Bone.HIPS, RigData.Bone.TRUNK, RigData.Bone.HEAD, RigData.Bone.ARM_RIGHT, RigData.Bone.FOREARM_RIGHT,
	RigData.Bone.ARM_LEFT, RigData.Bone.FOREARM_LEFT, RigData.Bone.LEG_RIGHT, RigData.Bone.LEG_LEFT, RigData.Bone.HEAD, RigData.Bone.JAW]


func build_for_the_game(size: float) -> ArrayMesh:
	build()
	for v: int in _k._positions.size():
		_k._positions[v] *= size
		for share: int in 2:
			_k._skin[v * 4 + share] = float(GAME_BONES[int(_k._skin[v * 4 + share])])
	return _k.finish(true)


## Joints of build_for_the_game(), one per part of RigData.
func game_joints(size: float) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	out.resize(RigData.BONE_COUNT)
	for k: int in GAME_BONES.size():
		if k != EAR:
			out[GAME_BONES[k]] = joints[k] * size
	out[RigData.Bone.SHIN_RIGHT] = Vector3(1.1, 0.4, -0.2) * size
	out[RigData.Bone.SHIN_LEFT] = Vector3(-1.1, 0.4, -0.2) * size
	out[RigData.Bone.TAIL] = Vector3(0.0, 1.3, 1.2) * size
	return out


func triangles() -> int:
	return _k.triangle_count()


## Directions along a line over a ball, for seams.
static func _line(from: Vector3, to: Vector3, count: int) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for n: int in count:
		out.append(from.normalized().slerp(to.normalized(), float(n) / float(count - 1)))
	return out


func _body() -> void:
	_k.one_bone(TRUNK)
	_k.dye(HONEY, Stuff.FUR)
	_k.ball(BODY, BODY_SIZE, 24, 16)
	# The seam down the middle of every teddy bear.
	_k.dye(SEWING, Stuff.YARN)
	_k.seam(BODY, BODY_SIZE, _line(Vector3(0.0, 0.9, -0.55), Vector3(0.0, 0.42, -1.0), 7), 0.22, 0.03)
	# The tear: a dark mouth in the belly, full of stuffing, held by a few stitches.
	var tear: Vector3 = Vector3(0.3, 0.0, -1.0).normalized()
	_tear(BODY, BODY_SIZE, tear, Vector2(0.62, 0.24), -0.5)
	_k.patch(BODY, BODY_SIZE, Vector3(-0.62, 0.22, -0.85), Vector2(0.27, 0.25), 0.25, 1.012, Color(0.72, 0.2, 0.16), STUFFING, 0.032)
	_k.patch(BODY, BODY_SIZE, Vector3(0.75, 0.75, -0.35), Vector2(0.2, 0.2), -0.3, 1.012, Color(0.2, 0.48, 0.5), SEWING, 0.03)
	_k.patch(BODY, BODY_SIZE, Vector3(-0.3, 0.45, 0.95), Vector2(0.3, 0.26), 0.2, 1.012, Color(0.88, 0.66, 0.24), SEWING, 0.032)
	# Neck.
	_k.dye(HONEY.darkened(0.15), Stuff.FUR)
	_k.bones(TRUNK, HEAD, 0.5)
	_k.ball(Vector3(0.0, 4.25, 0.0), Vector3(0.95, 0.45, 0.85), 14, 5)
	_k.dye(SEWING, Stuff.YARN)
	for n: int in 14:
		var a: float = TAU * float(n) / 14.0
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var at: Vector3 = Vector3(0.0, 4.28, 0.0) + Vector3(out.x * 0.97, 0.0, out.z * 0.87)
		_k.stitch(at + Vector3(0.0, 0.2, 0.0) + out.cross(Vector3.UP) * 0.06, at - Vector3(0.0, 0.2, 0.0) - out.cross(Vector3.UP) * 0.06, out, 0.035)
	# Pins that somebody forgot in its back and in its shoulder.
	_k.one_bone(TRUNK)
	for pin: Array in [[Vector3(0.75, 0.9, 0.35), Color(0.9, 0.2, 0.15)], [Vector3(0.4, 0.95, 0.75), Color(1.0, 0.8, 0.25)], [Vector3(-0.75, 0.9, 0.5), Color(0.2, 0.65, 0.7)]]:
		var foot: Vector3 = ToyKit.on_ball(BODY, BODY_SIZE, pin[0] as Vector3)
		var up: Vector3 = ((pin[0] as Vector3).normalized() + Vector3(0.15, 0.5, 0.1)).normalized()
		_k.dye(Color(0.8, 0.82, 0.88), Stuff.METAL)
		_k.limb(foot - up * 0.1, foot + up * 0.75, 0.025, 0.025, 5)
		_k.dye(pin[1] as Color, Stuff.PLASTIC)
		_k.ball(foot + up * 0.8, Vector3.ONE * 0.12, 9, 6)


## An almond-shaped hole on a ball, with puffs of stuffing and loose stitches across it.
func _tear(center: Vector3, size: Vector3, direction: Vector3, half: Vector2, turn: float) -> void:
	var n: Vector3 = direction.normalized()
	var u: Vector3 = Vector3.UP.cross(n).normalized().rotated(n, turn)
	var v: Vector3 = n.cross(u)
	var lips: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	var dark: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var count: int = 14
	for s: int in count + 1:
		var x: float = float(s) / float(count) * 2.0 - 1.0
		var open: float = pow(maxf(1.0 - x * x, 0.0), 0.8) * half.y * (1.0 + 0.16 * sin(float(s) * 2.7))
		for row: int in 3:
			dark[row].append(ToyKit.on_ball(center, size, n + u * tan(x * half.x) + v * tan(open * (float(row) - 1.0)), 1.008))
		lips[0].append(ToyKit.on_ball(center, size, n + u * tan(x * half.x) + v * tan(open), 1.012))
		lips[1].append(ToyKit.on_ball(center, size, n + u * tan(x * half.x) - v * tan(open), 1.012))
	_k.dye(DARK, Stuff.FELT)
	var keep: float = _k.soft_bone
	_k.sheet(dark, center)
	_k.soft_bone = keep
	# Turned-out edges of the cloth.
	for lip: PackedVector3Array in lips:
		_k.dye(HONEY.darkened(0.3), Stuff.FUR)
		var radii: PackedFloat32Array = PackedFloat32Array()
		for s: int in lip.size():
			radii.append(0.035 + 0.05 * sin(PI * float(s) / float(count)))
		_k.tube(lip, radii, 6)
	# Stuffing.
	_k.dye(STUFFING, Stuff.FUR)
	for s: int in 11:
		var x: float = float(s) / 10.0 * 1.7 - 0.85
		var open: float = (1.0 - x * x) * half.y
		var y: float = open * 0.45 * sin(float(s) * 2.4)
		var puff: float = 0.12 + 0.2 * (1.0 - x * x) * (0.8 + 0.3 * sin(float(s) * 4.1))
		_k.ball(ToyKit.on_ball(center, size, n + u * tan(x * half.x) + v * tan(y), 1.02), Vector3(puff, puff * 0.9, puff), 9, 6, Vector3(20.0 * float(s), 33.0 * float(s), 0.0))
	# The thread that tried to close it.
	_k.dye(SEWING, Stuff.YARN)
	for s: int in [2, 3, 5, 8, 11, 12]:
		var a: Vector3 = lips[0][s]
		var b: Vector3 = lips[1][mini(s + 1, count)]
		var out: Vector3 = ToyKit.ball_normal(size, (a + b) * 0.5 - center)
		var over: Vector3 = (a - b).normalized() * 0.1
		_k.tube(PackedVector3Array([a + over, a.lerp(b, 0.25) + out * 0.24, a.lerp(b, 0.75) + out * 0.24, b - over]), PackedFloat32Array([0.032, 0.036, 0.036, 0.032]), 5)


func _head() -> void:
	_k.one_bone(HEAD)
	_k.dye(HONEY, Stuff.FUR)
	_k.ball(SKULL, SKULL_SIZE, 22, 14)
	var muzzle: Vector3 = Vector3(0.0, 4.93, -1.32)
	var muzzle_size: Vector3 = Vector3(0.72, 0.56, 0.56)
	_k.dye(CREAM, Stuff.FUR)
	_k.ball(muzzle, muzzle_size, 16, 10)
	_k.dye(BLACK, Stuff.FELT)
	_k.ball(Vector3(0.0, 5.2, -1.79), Vector3(0.3, 0.2, 0.17), 10, 6)
	_k.stitch(Vector3(0.0, 5.05, -1.9), Vector3(0.0, 4.8, -1.88), Vector3(0.0, 0.0, -1.0), 0.03)
	# A mouth sewn shut: a crooked smile and the stitches across it.
	var smile: PackedVector3Array = PackedVector3Array()
	var smile_dirs: PackedVector3Array = PackedVector3Array()
	for n: int in 9:
		var x: float = float(n) / 8.0 * 2.0 - 1.0
		var dir: Vector3 = Vector3(x * 0.95, -0.42 + 0.34 * x * x + 0.1 * x, -1.0)
		smile_dirs.append(dir)
		smile.append(ToyKit.on_ball(muzzle, muzzle_size, dir, 1.01))
	_k.dye(DARK, Stuff.FELT)
	_k.tube(smile, PackedFloat32Array([0.02, 0.04, 0.055, 0.05, 0.05, 0.055, 0.06, 0.045, 0.02]), 5)
	_k.dye(SEWING, Stuff.YARN)
	_k.seam(muzzle, muzzle_size, smile_dirs, 0.24, 0.024, 0.3, 1.03)
	# Seam over the head, and the patch of an old wound.
	_k.seam(SKULL, SKULL_SIZE, _line(Vector3(0.0, 0.55, -1.0), Vector3(0.0, 1.0, 0.15), 8), 0.2, 0.028)
	_k.patch(SKULL, SKULL_SIZE, Vector3(0.52, 0.85, -0.42), Vector2(0.21, 0.19), 0.5, 1.012, Color(0.3, 0.42, 0.62), STUFFING, 0.028)
	# One eye: a big button lit from behind.
	var eye: Vector3 = Vector3(0.62, 0.3, -1.0)
	var at: Vector3 = ToyKit.on_ball(SKULL, SKULL_SIZE, eye)
	var out: Vector3 = (ToyKit.ball_normal(SKULL_SIZE, eye) + Vector3(-0.15, 0.1, -0.5)).normalized()
	_k.dye(DARK, Stuff.FELT)
	_k.lathe(at - out * 0.1, out, PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.45, 0.1), Vector2(0.4, 0.14), Vector2(0.0, 0.15)]), 18)
	_k.button(at + out * 0.04, out, Vector3.RIGHT, 0.34, PURPLE, BLACK, 4, 20, true)
	# The other eye: the hole, a cross of thread that glows, and the button that hangs.
	var lost: Vector3 = Vector3(-0.6, 0.27, -1.0)
	at = ToyKit.on_ball(SKULL, SKULL_SIZE, lost, 1.0)
	out = (ToyKit.ball_normal(SKULL_SIZE, lost) + Vector3(0.1, 0.05, -0.4)).normalized()
	_k.dye(DARK, Stuff.FELT)
	_k.lathe(at - out * 0.12, out, PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.38, 0.13), Vector2(0.0, 0.15)]), 14)
	var u: Vector3 = Vector3.UP.cross(out).normalized()
	var v: Vector3 = out.cross(u)
	_k.dye(PURPLE, Stuff.GLOW)
	for side: float in [-1.0, 1.0]:
		var arm: Vector3 = (u + v * side) * 0.24
		_k.tube(PackedVector3Array([at - arm, at + out * 0.09, at + arm]), PackedFloat32Array([0.05, 0.065, 0.05]), 5)
	joints[DANGLE] = at
	_k.one_bone(DANGLE)
	var low: Vector3 = at + Vector3(-0.12, -0.72, -0.28)
	_k.dye(SEWING, Stuff.YARN)
	_k.tube(PackedVector3Array([at + out * 0.05, at + Vector3(-0.08, -0.1, -0.3), at + Vector3(-0.12, -0.45, -0.3), low + Vector3(0.0, 0.2, 0.0)]), PackedFloat32Array([0.022, 0.022, 0.022, 0.022]), 4)
	_k.button(low, Vector3(-0.45, 0.2, -1.0), Vector3(1.0, 0.6, 0.0), 0.27, Color(0.16, 0.12, 0.15), STUFFING, 4, 18)
	# Ears: a whole one, and one torn in half, full of stuffing.
	_k.one_bone(HEAD)
	_k.dye(HONEY, Stuff.FUR)
	_k.ball(Vector3(1.15, 6.4, -0.05), Vector3(0.62, 0.62, 0.3), 14, 9, Vector3(0.0, -12.0, -18.0))
	_k.dye(CREAM, Stuff.FUR)
	_k.ball(Vector3(1.14, 6.38, -0.22), Vector3(0.42, 0.42, 0.18), 12, 7, Vector3(0.0, -12.0, -18.0))
	_k.one_bone(EAR)
	_k.dye(HONEY.darkened(0.08), Stuff.FUR)
	_k.ball(Vector3(-1.2, 6.2, -0.05), Vector3(0.6, 0.34, 0.28), 12, 7, Vector3(0.0, 12.0, 30.0))
	_k.dye(STUFFING, Stuff.FUR)
	for n: int in 5:
		_k.ball(Vector3(-1.62 + 0.19 * float(n), 6.28 + 0.13 * float(n) + 0.05 * sin(float(n) * 3.0), -0.05), Vector3.ONE * (0.15 + 0.05 * sin(float(n) * 2.2)), 8, 5)


func _arms() -> void:
	# The right arm is its own; the left one came from another toy.
	for side: float in [1.0, -1.0]:
		var arm: int = ARM_RIGHT if side > 0.0 else ARM_LEFT
		var hand: int = arm + 1
		var cloth: Color = HONEY if side > 0.0 else Color(0.33, 0.45, 0.5)
		var pad: Color = FELT_PAD if side > 0.0 else Color(0.86, 0.72, 0.42)
		var points: PackedVector3Array = PackedVector3Array([Vector3(1.15 * side, 3.95, 0.0), Vector3(1.55 * side, 3.7, -0.02), Vector3(1.95 * side, 3.33, -0.1), Vector3(2.35 * side, 2.92, -0.2), Vector3(2.62 * side, 2.45, -0.36), Vector3(2.72 * side, 1.95, -0.52), Vector3(2.7 * side, 1.6, -0.6), Vector3(2.67 * side, 1.42, -0.62)])
		var radii: PackedFloat32Array = PackedFloat32Array([0.5, 0.64, 0.62, 0.58, 0.64, 0.7, 0.5, 0.0])
		var shares: Array[Vector3] = [Vector3(TRUNK, arm, 0.3), Vector3(TRUNK, arm, 0.8), Vector3(arm, hand, 0.0), Vector3(arm, hand, 0.5), Vector3(arm, hand, 1.0), Vector3(arm, hand, 1.0), Vector3(arm, hand, 1.0), Vector3(arm, hand, 1.0)]
		_k.dye(cloth, Stuff.FUR)
		_soft_tube(points, radii, shares, 14)
		_k.one_bone(hand)
		_k.dye(pad, Stuff.FELT)
		_k.ball(Vector3(2.62 * side, 1.85, -1.03), Vector3(0.4, 0.44, 0.2), 12, 6, Vector3(12.0, 0.0, 0.0))
		# Claws made of bent needles.
		for n: int in 3:
			var x: float = (float(n) - 1.0) * 0.3
			var root: Vector3 = Vector3(2.68 * side + x, 1.5, -0.85)
			_k.dye(Color(0.82, 0.84, 0.9), Stuff.METAL)
			_k.tube(PackedVector3Array([root + Vector3(0.0, 0.15, 0.1), root + Vector3(0.0, -0.15, -0.16), root + Vector3(0.0, -0.45, -0.12)]), PackedFloat32Array([0.07, 0.055, 0.0]), 6)
		_k.dye(SEWING if side > 0.0 else STUFFING, Stuff.YARN)
		_k.bones(TRUNK, arm, 0.75)
		var axis: Vector3 = (points[2] - points[0]).normalized()
		var u: Vector3 = axis.cross(Vector3.BACK).normalized()
		var v: Vector3 = axis.cross(u)
		var many: int = 12 if side < 0.0 else 9
		for n: int in many:
			var a: float = TAU * float(n) / float(many)
			var out: Vector3 = u * cos(a) + v * sin(a)
			var at: Vector3 = points[1] + out * 0.655
			var long: float = 0.24 if side < 0.0 else 0.15
			_k.stitch(at - axis * long + out.cross(axis) * 0.07, at + axis * long - out.cross(axis) * 0.07, out, 0.042 if side < 0.0 else 0.028)
	_k.one_bone(HAND_LEFT)
	_k.dye(Color(0.9, 0.66, 0.2), Stuff.CLOTH)
	_k.tube(PackedVector3Array([Vector3(-2.5, 2.72, -0.28), Vector3(-2.62, 2.45, -0.36)]), PackedFloat32Array([0.625, 0.665]), 14)


func _soft_tube(points: PackedVector3Array, radii: PackedFloat32Array, shares: Array[Vector3], sides: int) -> void:
	# MeshKit.tube with a pair of bones for each ring.
	var first: int = _k._skin.size()
	_k.tube(points, radii, sides)
	var at: int = first
	for r: int in points.size():
		var many: int = sides if radii[r] > 0.0001 else 1
		for s: int in many:
			_k._skin[at] = shares[r].x
			_k._skin[at + 1] = shares[r].y
			_k._skin[at + 2] = shares[r].z
			at += 4


func _legs() -> void:
	for side: float in [1.0, -1.0]:
		var leg: int = LEG_RIGHT if side > 0.0 else LEG_LEFT
		_k.dye(HONEY.darkened(0.06), Stuff.FUR)
		var points: PackedVector3Array = PackedVector3Array([Vector3(0.8 * side, 1.75, 0.0), Vector3(0.98 * side, 1.25, -0.08), Vector3(1.08 * side, 0.7, -0.15), Vector3(1.1 * side, 0.3, -0.18), Vector3(1.1 * side, 0.0, -0.18)])
		_soft_tube(points, PackedFloat32Array([0.7, 0.8, 0.76, 0.78, 0.7]), [Vector3(HIPS, leg, 0.2), Vector3(HIPS, leg, 0.7), Vector3(HIPS, leg, 1.0), Vector3(HIPS, leg, 1.0), Vector3(HIPS, leg, 1.0)] as Array[Vector3], 14)
		_k.one_bone(leg)
		_k.ball(Vector3(1.12 * side, 0.42, -0.72), Vector3(0.72, 0.44, 0.78), 14, 8)
		_k.dye(FELT_PAD, Stuff.FELT)
		_k.ball(Vector3(1.13 * side, 0.5, -1.36), Vector3(0.46, 0.34, 0.2), 12, 6, Vector3(-14.0, 0.0, 0.0))
	_k.one_bone(LEG_RIGHT)
	_k.patch(Vector3(1.12, 0.42, -0.72), Vector3(0.72, 0.44, 0.78), Vector3(0.35, 1.0, -0.2), Vector2(0.4, 0.4), 0.3, 1.015, Color(0.2, 0.48, 0.5), STUFFING, 0.03)
