extends RefCounted
## The electric train, the Marionetista and her jack-in-the-boxes. Everything looks along -Z with
## the feet on y = 0. The parts follow the bones of RigData, so the movements of the bosses fit.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const RoomModels: GDScript = preload("res://assets/brinquedos/workshop/room_models.gd")
const Stuff := ToyKit.Stuff

const PURPLE: Color = Color(0.66, 0.22, 0.98)
const PLUM: Color = Color(0.46, 0.13, 0.5)
const DEEP: Color = Color(0.24, 0.08, 0.33)
const GOLD: Color = Color(0.92, 0.68, 0.24)
const PORCELAIN: Color = Color(0.96, 0.92, 0.87)
const DARK: Color = Color(0.09, 0.06, 0.1)
const STEEL: Color = Color(0.74, 0.77, 0.84)
const RED: Color = Color(0.74, 0.14, 0.13)
const CREAM: Color = Color(0.95, 0.87, 0.68)
const PINE: Color = Color(0.82, 0.6, 0.36)


# --- The electric train ------------------------------------------------------------------------

## The engine: a tin boiler, two lamps for eyes and a cow catcher full of teeth (the JAW).
static func engine() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(RigData.Bone.HEAD)
	# Boiler, from the cab to the nose.
	k.dye(Color(0.2, 0.22, 0.34), Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 1.2, 0.6), Vector3.FORWARD, PackedVector2Array([Vector2(0.78, 0.0), Vector2(0.78, 1.9), Vector2(0.72, 2.12), Vector2(0.5, 2.24), Vector2(0.0, 2.26)]), 18)
	for z: float in [0.25, -0.45, -1.15]:
		k.dye(GOLD, Stuff.METAL)
		k.lathe(Vector3(0.0, 1.2, z), Vector3.FORWARD, PackedVector2Array([Vector2(0.78, 0.0), Vector2(0.83, 0.03), Vector2(0.83, 0.13), Vector2(0.78, 0.16)]), 18)
	# The nose: a riveted ring and a dark grille.
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 1.2, -1.5), Vector3.FORWARD, PackedVector2Array([Vector2(0.75, 0.0), Vector2(0.77, 0.08), Vector2(0.68, 0.2), Vector2(0.58, 0.2)]), 18)
	k.quiet = true
	k.dye(GOLD, Stuff.METAL)
	for n: int in 10:
		var a: float = TAU * (float(n) + 0.5) / 10.0
		k.ball(Vector3(cos(a) * 0.64, 1.2 + sin(a) * 0.64, -1.71), Vector3.ONE * 0.045, 6, 4)
	k.quiet = false
	k.dye(DARK, Stuff.METAL)
	for n: int in 5:
		var y: float = 0.86 + 0.17 * float(n)
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, y, -1.74)), Vector3(2.0 * sqrt(maxf(0.27 - pow(y - 1.2, 2.0), 0.02)), 0.07, 0.12), 0.02)
	# Two lamps under heavy visors: the eyes.
	for side: float in [-1.0, 1.0]:
		var at: Vector3 = Vector3(0.44 * side, 1.92, -1.18)
		k.dye(GOLD, Stuff.METAL)
		k.lathe(at + Vector3(0.0, 0.0, 0.36), Vector3.FORWARD, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.2, 0.04), Vector2(0.31, 0.3), Vector2(0.33, 0.44), Vector2(0.27, 0.46)]), 14)
		k.dye(PURPLE, Stuff.GLOW)
		k.ball(at + Vector3(0.0, 0.0, -0.06), Vector3(0.265, 0.265, 0.1), 14, 7)
		k.dye(DARK, Stuff.PLASTIC)
		k.lathe(at + Vector3(0.0, 0.0, -0.13), Vector3.FORWARD, PackedVector2Array([Vector2(0.09, 0.0), Vector2(0.07, 0.04), Vector2(0.0, 0.05)]), 10)
		k.dye(RED, Stuff.PLASTIC)
		k.bevel_box(Transform3D(Basis.from_euler(Vector3(0.22, 0.0, -0.42 * side)), at + Vector3(-0.02 * side, 0.27, -0.12)), Vector3(0.72, 0.09, 0.52), 0.03)
	# Chimney with a purple breath, and the coil that sparks.
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 1.9, -0.62), Vector3.UP, PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.2, 0.42), Vector2(0.36, 0.66), Vector2(0.36, 0.76), Vector2(0.27, 0.76), Vector2(0.24, 0.6), Vector2(0.0, 0.58)]), 14)
	k.dye(PURPLE, Stuff.GLOW)
	k.ball(Vector3(0.0, 2.54, -0.62), Vector3(0.22, 0.1, 0.22), 10, 5)
	k.dye(Color(0.8, 0.42, 0.2), Stuff.METAL)
	var coil: PackedVector3Array = PackedVector3Array()
	var wire: PackedFloat32Array = PackedFloat32Array()
	for n: int in 25:
		var a: float = TAU * float(n) / 6.0
		coil.append(Vector3(cos(a) * 0.17, 1.98 + 0.016 * float(n), 0.05 + sin(a) * 0.17))
		wire.append(0.03)
	k.tube(coil, wire, 4)
	k.dye(PURPLE, Stuff.GLOW)
	k.ball(Vector3(0.0, 2.5, 0.05), Vector3.ONE * 0.12, 9, 6)
	# The cab.
	k.dye(RED, Stuff.PLASTIC)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 1.45, 1.05)), Vector3(1.75, 1.7, 1.1), 0.12)
	k.dye(CREAM, Stuff.PLASTIC)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 2.36, 1.02)), Vector3(2.05, 0.18, 1.42), 0.07)
	for side: float in [-1.0, 1.0]:
		k.dye(PURPLE.darkened(0.25), Stuff.GLOW)
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.88 * side, 1.78, 1.05)), Vector3(0.05, 0.5, 0.6), 0.02)
		k.dye(GOLD, Stuff.PLASTIC)
		k.slab(RoomModels._scaled(RoomModels._star(), 0.26), 0.06, Transform3D(Basis(Vector3.UP, PI * 0.5 * side), Vector3(0.9 * side, 1.05, 1.05)))
	# Wheels, the rod between them, and the floor.
	k.dye(DARK, Stuff.METAL)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.52, 0.0)), Vector3(1.3, 0.26, 3.1), 0.06)
	for side: float in [-1.0, 1.0]:
		for spot: Vector2 in [Vector2(0.98, 0.5), Vector2(0.02, 0.38), Vector2(-0.82, 0.38)] as Array[Vector2]:
			_wheel(k, Vector3(0.74 * side, spot.y, spot.x), side, spot.y)
		k.dye(STEEL, Stuff.METAL)
		k.limb(Vector3(0.95 * side, 0.44, 0.98), Vector3(0.95 * side, 0.36, -0.82), 0.05, 0.05, 5)
	# The jaw: the cow catcher, with teeth of tin.
	k.one_bone(RigData.Bone.JAW)
	k.dye(RED.darkened(0.2), Stuff.PLASTIC)
	for n: int in 7:
		var x: float = (float(n) - 3.0) * 0.25
		k.limb(Vector3(x * 0.95, 0.62, -1.5 + 0.05 * absf(x)), Vector3(x * 1.18, 0.1, -2.2 + 0.42 * absf(x)), 0.075, 0.06, 6)
	k.tube(PackedVector3Array([Vector3(-0.92, 0.12, -1.85), Vector3(0.0, 0.1, -2.24), Vector3(0.92, 0.12, -1.85)]), PackedFloat32Array([0.07, 0.08, 0.07]), 6)
	k.dye(PORCELAIN, Stuff.PLASTIC)
	for n: int in 6:
		var x: float = (float(n) - 2.5) * 0.25
		k.cone(Vector3(x, 0.58, -1.66 + 0.05 * absf(x)), Vector3(x * 1.05, 0.9, -1.92 + 0.08 * absf(x)), 0.1, 5)
	return k


static func _wheel(k: ToyKit, at: Vector3, side: float, radius: float) -> void:
	k.dye(Color(0.22, 0.2, 0.26), Stuff.METAL)
	k.lathe(at, Vector3(side, 0.0, 0.0), PackedVector2Array([Vector2(radius * 1.12, 0.0), Vector2(radius * 1.12, 0.06), Vector2(radius, 0.07), Vector2(radius * 0.97, 0.17), Vector2(radius * 0.7, 0.18)]), 14)
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(at, Vector3(side, 0.0, 0.0), PackedVector2Array([Vector2(radius * 0.74, 0.15), Vector2(radius * 0.3, 0.16), Vector2(radius * 0.22, 0.24), Vector2(0.0, 0.24)]), 10)


## One wagon (radius 1, its middle on y = 0). Its body is painted by the colour of the instance.
static func wagon() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(Color.WHITE, Stuff.PLASTIC)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.05, 0.0)), Vector3(1.5, 0.95, 1.9), 0.1)
	k.dye(GOLD, Stuff.METAL)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.52, 0.0)), Vector3(1.62, 0.12, 2.02), 0.04)
	# The load: purple sparks among the coal.
	k.dye(DARK, Stuff.FELT)
	k.ball(Vector3(0.0, 0.5, 0.0), Vector3(0.62, 0.42, 0.8), 9, 5)
	k.dye(PURPLE, Stuff.GLOW)
	for spot: Vector3 in [Vector3(0.22, 0.82, -0.3), Vector3(-0.25, 0.8, 0.05), Vector3(0.12, 0.84, 0.36)] as Array[Vector3]:
		k.ball(spot, Vector3.ONE * 0.17, 6, 4)
	for side: float in [-1.0, 1.0]:
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.76 * side, 0.1, 0.0)), Vector3(0.05, 0.34, 1.1), 0.02)
		k.dye(DARK, Stuff.METAL)
		for z: float in [-0.55, 0.55]:
			k.lathe(Vector3(0.62 * side, -0.56, z), Vector3(side, 0.0, 0.0), PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.34, 0.16), Vector2(0.12, 0.2), Vector2(0.0, 0.2)]), 9)
		k.dye(PURPLE, Stuff.GLOW)
	k.dye(STEEL, Stuff.METAL)
	k.limb(Vector3(0.0, -0.45, -2.0), Vector3(0.0, -0.45, 2.0), 0.08, 0.08, 5)
	return k


# --- The Marionetista ---------------------------------------------------------------------------

## A tall porcelain lady in a dress of theatre curtain, purple wool for hair, pins for a crown
## and the wooden crosses of the threads in her hands.
static func marionetista() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	_dress(k)
	_bodice(k)
	for side: float in [1.0, -1.0]:
		_arm(k, side)
	_face(k)
	_hair(k)
	return k


static func _dress(k: ToyKit) -> void:
	k.one_bone(RigData.Bone.HIPS)
	var rows: Array[PackedVector3Array] = []
	var heights: PackedFloat32Array = PackedFloat32Array([0.04, 0.35, 0.8, 1.3, 1.7, 1.95])
	var radii: PackedFloat32Array = PackedFloat32Array([1.42, 1.3, 1.08, 0.8, 0.54, 0.4])
	for r: int in heights.size():
		var row: PackedVector3Array = PackedVector3Array()
		var fold: float = 0.11 * (1.0 - float(r) / 5.0)
		for s: int in 45:
			var a: float = TAU * float(s) / 44.0
			var wide: float = radii[r] * (1.0 + fold * cos(a * 11.0))
			row.append(Vector3(sin(a) * wide, heights[r], cos(a) * wide + 0.05))
		rows.append(row)
	k.dye(PLUM, Stuff.CLOTH)
	k.sheet(rows, Vector3(0.0, 0.9, 0.0))
	k.one_bone(RigData.Bone.HIPS)
	# Golden cord and tassels, like the curtain of a theatre.
	for line: Vector2 in [Vector2(0.09, 1.53), Vector2(0.42, 1.36)] as Array[Vector2]:
		var ring: PackedVector3Array = PackedVector3Array()
		var thick: PackedFloat32Array = PackedFloat32Array()
		for s: int in 45:
			var a: float = TAU * float(s) / 44.0
			var wide: float = line.y * (1.0 + 0.1 * cos(a * 11.0))
			ring.append(Vector3(sin(a) * wide, line.x, cos(a) * wide + 0.05))
			thick.append(0.05)
		k.dye(GOLD, Stuff.YARN)
		k.tube(ring, thick, 3)
	for n: int in 11:
		var a: float = TAU * (float(n) + 0.5) / 11.0
		var at: Vector3 = Vector3(sin(a) * 1.0, 1.05, cos(a) * 1.0 + 0.05)
		k.dye(GOLD, Stuff.YARN)
		k.ball(at, Vector3(0.07, 0.07, 0.07), 5, 3)
		k.cone(at + Vector3(0.0, -0.3, 0.0), at, 0.09, 6)
	# Two swags held by the tassels.
	for n: int in 11:
		var a: float = TAU * (float(n) + 0.5) / 11.0
		var b: float = a + TAU / 11.0
		var middle: float = (a + b) * 0.5
		k.dye(DEEP.lightened(0.08), Stuff.CLOTH)
		k.tube(PackedVector3Array([Vector3(sin(a) * 0.96, 1.08, cos(a) * 0.96 + 0.05), Vector3(sin(middle) * 1.1, 0.88, cos(middle) * 1.1 + 0.05), Vector3(sin(b) * 0.96, 1.08, cos(b) * 0.96 + 0.05)]), PackedFloat32Array([0.05, 0.12, 0.05]), 4)
	# The toes of her shoes.
	for side: float in [1.0, -1.0]:
		k.one_bone(RigData.Bone.LEG_RIGHT if side > 0.0 else RigData.Bone.LEG_LEFT)
		k.dye(DARK, Stuff.PLASTIC)
		k.ball(Vector3(0.45 * side, 0.15, -1.35), Vector3(0.2, 0.15, 0.4), 10, 6)
	# Scissors that hang from her belt.
	k.one_bone(RigData.Bone.HIPS)
	k.dye(STEEL, Stuff.METAL)
	for side: float in [1.0, -1.0]:
		k.limb(Vector3(0.62 + 0.05 * side, 1.35, -0.62), Vector3(0.66 - 0.06 * side, 0.72, -0.98), 0.045, 0.0, 5)
		var loop: PackedVector3Array = PackedVector3Array()
		var thin: PackedFloat32Array = PackedFloat32Array()
		for s: int in 9:
			var a: float = TAU * float(s) / 8.0
			loop.append(Vector3(0.62 + 0.1 * side + cos(a) * 0.09, 1.46 + sin(a) * 0.1, -0.58))
			thin.append(0.028)
		k.tube(loop, thin, 4)
	# The train of the dress, behind her.
	k.one_bone(RigData.Bone.TAIL)
	var cloth: Array[PackedVector3Array] = []
	for r: int in 5:
		var u: float = float(r) / 4.0
		var row: PackedVector3Array = PackedVector3Array()
		for s: int in 11:
			var x: float = float(s) / 5.0 - 1.0
			row.append(Vector3(x * lerpf(0.75, 1.05, u), lerpf(0.62, 0.07, sqrt(u)) + 0.07 * absf(cos(x * 8.0)) - 0.1 * x * x * (1.0 - u), 0.95 + 1.9 * u - 0.35 * x * x * u))
		cloth.append(row)
	k.dye(PLUM.darkened(0.15), Stuff.CLOTH)
	k.sheet(cloth, Vector3(0.0, -2.0, 1.5))
	k.one_bone(RigData.Bone.TAIL)
	k.dye(GOLD, Stuff.YARN)
	k.tube(cloth[4], PackedFloat32Array([0.04, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.04]), 5)


static func _bodice(k: ToyKit) -> void:
	k.one_bone(RigData.Bone.TRUNK)
	k.dye(DEEP, Stuff.CLOTH)
	k.lathe(Vector3(0.0, 1.82, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.37, 0.14), Vector2(0.46, 0.42), Vector2(0.52, 0.62), Vector2(0.4, 0.82), Vector2(0.17, 0.94)]), 16)
	k.dye(GOLD, Stuff.YARN)
	k.lathe(Vector3(0.0, 1.85, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.41, 0.0), Vector2(0.47, 0.05), Vector2(0.41, 0.1)]), 16)
	# Laced with one of her own threads.
	k.dye(PURPLE, Stuff.GLOW)
	for n: int in 4:
		var y: float = 2.02 + 0.13 * float(n)
		var out: float = -0.42 - 0.03 * float(n)
		k.stitch(Vector3(-0.13, y, out), Vector3(0.13, y + 0.1, out - 0.01), Vector3(0.0, 0.0, -1.0), 0.02)
		k.stitch(Vector3(0.13, y, out), Vector3(-0.13, y + 0.1, out - 0.01), Vector3(0.0, 0.0, -1.0), 0.02)
	# A ruff of paper lace.
	var ruff: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	for s: int in 33:
		var a: float = TAU * float(s) / 32.0
		ruff[0].append(Vector3(sin(a) * 0.17, 2.74, cos(a) * 0.17 - 0.03))
		ruff[1].append(Vector3(sin(a) * 0.62, 2.72 + 0.075 * cos(a * 8.0), cos(a) * 0.62 - 0.03))
	k.dye(PORCELAIN, Stuff.CLOTH)
	k.sheet(ruff, Vector3(0.0, 1.0, 0.0))
	k.one_bone(RigData.Bone.TRUNK)
	# Her tape measure.
	k.dye(Color(0.95, 0.78, 0.3), Stuff.CLOTH)
	for side: float in [1.0, -1.0]:
		var end: float = 1.5 if side > 0.0 else 1.85
		var tape: Array[PackedVector3Array] = []
		for r: int in 6:
			var u: float = float(r) / 5.0
			var at: Vector3 = Vector3(0.33 * side, lerpf(2.8, end, u), -0.36 - 0.24 * sin(u * 1.9))
			tape.append(PackedVector3Array([at + Vector3(-0.055, 0.0, 0.0), at + Vector3(0.055, 0.0, 0.0)]))
		k.sheet(tape, Vector3(0.33 * side, 2.2, 1.0))
		k.one_bone(RigData.Bone.TRUNK)


static func _arm(k: ToyKit, side: float) -> void:
	var upper: int = RigData.Bone.ARM_RIGHT if side > 0.0 else RigData.Bone.ARM_LEFT
	var lower: int = upper + 1
	k.one_bone(upper)
	k.dye(PLUM.lightened(0.06), Stuff.CLOTH)
	k.ball(Vector3(0.56 * side, 2.52, -0.05), Vector3(0.3, 0.27, 0.27), 12, 8, Vector3(0.0, 0.0, 25.0 * side))
	k.dye(GOLD, Stuff.YARN)
	k.lathe(Vector3(0.7 * side, 2.37, -0.12), Vector3(0.7 * side, -0.55, -0.35), PackedVector2Array([Vector2(0.12, 0.0), Vector2(0.17, 0.04), Vector2(0.12, 0.08)]), 10)
	k.dye(PORCELAIN, Stuff.PLASTIC)
	k.limb(Vector3(0.72 * side, 2.35, -0.14), Vector3(1.05 * side, 2.1, -0.35), 0.105, 0.085, 8)
	# A joint of a doll at the elbow, long gloves, long fingers.
	k.dye(GOLD, Stuff.METAL)
	k.ball(Vector3(1.05 * side, 2.1, -0.35), Vector3.ONE * 0.115, 9, 6)
	k.one_bone(lower)
	k.dye(DEEP, Stuff.CLOTH)
	var hand: Vector3 = Vector3(1.4 * side, 2.46, -0.9)
	k.limb(Vector3(1.07 * side, 2.12, -0.38), hand, 0.12, 0.075, 8)
	k.ball(hand + Vector3(0.02 * side, 0.03, -0.06), Vector3(0.12, 0.08, 0.14), 9, 6)
	for n: int in 4:
		var spread: float = (float(n) - 1.5) * 0.085
		var root: Vector3 = hand + Vector3(spread, 0.05, -0.15)
		k.tube(PackedVector3Array([root, root + Vector3(spread * 0.4, 0.03, -0.14), root + Vector3(spread * 0.5, -0.08, -0.22)]), PackedFloat32Array([0.035, 0.03, 0.02]), 4)
	# The cross of the threads.
	var cross_at: Vector3 = hand + Vector3(0.0, 0.0, -0.3)
	for turn: float in [0.5, -1.05]:
		k.dye(PINE, Stuff.WOOD)
		k.bevel_box(Transform3D(Basis.from_euler(Vector3(0.12, turn, 0.0)), cross_at), Vector3(0.11, 0.08, 1.15), 0.025)
	for turn: float in [0.5, -1.05]:
		for end: float in [-0.52, 0.52]:
			var tip: Vector3 = cross_at + Basis.from_euler(Vector3(0.12, turn, 0.0)) * Vector3(0.0, 0.0, end)
			k.dye(PURPLE, Stuff.GLOW)
			k.ball(tip, Vector3.ONE * 0.05, 6, 4)
			k.quiet = true
			k.tube(PackedVector3Array([tip, tip + Vector3(0.03 * end, -0.7, 0.02), tip + Vector3(-0.05 * end, -1.5 - 0.3 * end, 0.0)]), PackedFloat32Array([0.016, 0.014, 0.008]), 4)
			k.quiet = false


static func _face(k: ToyKit) -> void:
	k.bones(RigData.Bone.TRUNK, RigData.Bone.HEAD, 0.5)
	k.dye(PORCELAIN.darkened(0.08), Stuff.PLASTIC)
	k.limb(Vector3(0.0, 2.68, -0.04), Vector3(0.0, 3.0, -0.08), 0.14, 0.13, 10)
	k.one_bone(RigData.Bone.HEAD)
	var center: Vector3 = Vector3(0.0, 3.4, -0.12)
	var size: Vector3 = Vector3(0.56, 0.62, 0.54)
	k.dye(PORCELAIN, Stuff.PLASTIC)
	k.ball(center, size, 16, 10)
	k.ball(Vector3(0.0, 3.3, -0.68), Vector3(0.06, 0.1, 0.08), 8, 5)
	for side: float in [1.0, -1.0]:
		var way: Vector3 = Vector3(0.42 * side, 0.12, -1.0)
		var at: Vector3 = ToyKit.on_ball(center, size, way)
		var out: Vector3 = ToyKit.ball_normal(size, way)
		k.quiet = true
		# Long almond eyes painted black, and a light behind them.
		k.dye(DARK, Stuff.FELT)
		k.ball(at - out * 0.015, Vector3(0.19, 0.125, 0.04), 12, 6, Vector3(0.0, -20.0 * side, -20.0 * side))
		k.dye(PURPLE, Stuff.GLOW)
		k.ball(at + out * 0.02, Vector3(0.095, 0.095, 0.035), 10, 6, Vector3(0.0, -20.0 * side, 0.0))
		k.dye(DARK, Stuff.FELT)
		k.ball(at + out * 0.055, Vector3(0.022, 0.075, 0.012), 6, 4)
		for n: int in 4:
			var root: Vector3 = at + Vector3((0.06 + 0.05 * float(n)) * side, 0.1 + 0.005 * float(n), 0.02 * float(n))
			k.limb(root, root + Vector3((0.02 + 0.03 * float(n)) * side, 0.1, -0.05), 0.014, 0.003, 4)
		# Thin brows, high and cruel.
		k.tube(PackedVector3Array([ToyKit.on_ball(center, size, Vector3(0.12 * side, 0.34, -1.0), 1.01), ToyKit.on_ball(center, size, Vector3(0.4 * side, 0.62, -1.0), 1.01), ToyKit.on_ball(center, size, Vector3(0.75 * side, 0.55, -1.0), 1.01)]), PackedFloat32Array([0.02, 0.026, 0.006]), 5)
		# Round doll cheeks.
		k.dye(Color(0.9, 0.42, 0.44), Stuff.FELT)
		var cheek: Vector3 = Vector3(0.62 * side, -0.28, -1.0)
		k.lathe(ToyKit.on_ball(center, size, cheek, 0.995), ToyKit.ball_normal(size, cheek), PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.085, 0.014), Vector2(0.0, 0.016)]), 12)
		# The lines of a jaw that opens.
		k.dye(DARK, Stuff.FELT)
		k.tube(PackedVector3Array([ToyKit.on_ball(center, size, Vector3(0.34 * side, -0.5, -1.0), 1.004), ToyKit.on_ball(center, size, Vector3(0.32 * side, -0.8, -0.95), 1.004), ToyKit.on_ball(center, size, Vector3(0.3 * side, -1.25, -0.75), 1.004)]), PackedFloat32Array([0.012, 0.014, 0.012]), 4)
	# A crack from the brow to the cheek.
	k.dye(Color(0.35, 0.22, 0.38), Stuff.FELT)
	var crack: PackedVector3Array = PackedVector3Array()
	for way: Vector3 in [Vector3(-0.12, 1.0, -0.9), Vector3(-0.3, 0.75, -1.0), Vector3(-0.2, 0.55, -1.0), Vector3(-0.46, 0.36, -1.0), Vector3(-0.7, 0.05, -1.0), Vector3(-0.62, -0.12, -1.0), Vector3(-0.85, -0.45, -0.9)] as Array[Vector3]:
		crack.append(ToyKit.on_ball(center, size, way, 1.003))
	k.tube(crack, PackedFloat32Array([0.004, 0.016, 0.014, 0.018, 0.014, 0.012, 0.003]), 4)
	# The mouth: dark inside, the upper lip here and the lower one on the jaw.
	k.dye(DARK, Stuff.FELT)
	k.ball(Vector3(0.0, 3.06, -0.5), Vector3(0.15, 0.07, 0.08), 10, 5)
	k.dye(RED, Stuff.PLASTIC)
	k.tube(PackedVector3Array([Vector3(-0.19, 3.135, -0.555), Vector3(-0.07, 3.115, -0.63), Vector3(0.0, 3.095, -0.64), Vector3(0.07, 3.115, -0.63), Vector3(0.19, 3.135, -0.555)]), PackedFloat32Array([0.008, 0.032, 0.022, 0.032, 0.008]), 6)
	k.one_bone(RigData.Bone.JAW)
	k.dye(PORCELAIN, Stuff.PLASTIC)
	k.ball(Vector3(0.0, 2.9, -0.44), Vector3(0.185, 0.15, 0.15), 12, 7)
	k.dye(RED, Stuff.PLASTIC)
	k.tube(PackedVector3Array([Vector3(-0.13, 3.06, -0.58), Vector3(0.0, 3.03, -0.62), Vector3(0.13, 3.06, -0.58)]), PackedFloat32Array([0.01, 0.035, 0.01]), 6)
	k.quiet = false


static func _hair(k: ToyKit) -> void:
	k.one_bone(RigData.Bone.HEAD)
	var wool: Color = Color(0.5, 0.17, 0.72)
	k.dye(wool, Stuff.YARN)
	k.ball(Vector3(0.0, 3.58, 0.1), Vector3(0.62, 0.55, 0.52), 12, 6)
	# Two big balls of wool, wound around and around, with a needle through each.
	for side: float in [1.0, -1.0]:
		var at: Vector3 = Vector3(0.68 * side, 3.85, 0.1)
		k.dye(wool, Stuff.YARN)
		k.ball(at, Vector3.ONE * 0.4, 10, 7)
		k.dye(wool.lightened(0.16), Stuff.YARN)
		for n: int in 4:
			var turn: Basis = Basis.from_euler(Vector3(0.7 * float(n), 1.3 * float(n), 0.4))
			var loop: PackedVector3Array = PackedVector3Array()
			var thick: PackedFloat32Array = PackedFloat32Array()
			for s: int in 11:
				var a: float = TAU * float(s) / 10.0
				loop.append(at + turn * Vector3(cos(a) * 0.4, 0.06 * float(n - 2), sin(a) * 0.4))
				thick.append(0.035)
			k.tube(loop, thick, 3)
		k.dye(STEEL, Stuff.METAL)
		k.limb(at + Vector3(-0.5 * side, -0.35, 0.05), at + Vector3(0.62 * side, 0.5, -0.05), 0.026, 0.03, 6)
		k.dye(GOLD, Stuff.PLASTIC)
		k.ball(at + Vector3(0.66 * side, 0.53, -0.055), Vector3.ONE * 0.09, 9, 6)
		# A strand that came loose.
		k.dye(wool, Stuff.YARN)
		k.cord(PackedVector3Array([Vector3(0.5 * side, 3.6, -0.2), Vector3(0.63 * side, 3.25, -0.28), Vector3(0.52 * side, 2.95, -0.25), Vector3(0.64 * side, 2.62, -0.22), Vector3(0.56 * side, 2.4, -0.3)]), PackedFloat32Array([0.07, 0.065, 0.06, 0.05, 0.02]), 6)
	# The crown: a pincushion bristling with pins.
	k.dye(RED, Stuff.FELT)
	k.ball(Vector3(0.0, 4.16, 0.02), Vector3(0.4, 0.26, 0.38), 12, 5)
	k.dye(GOLD, Stuff.YARN)
	for n: int in 8:
		var a: float = TAU * float(n) / 8.0
		k.quiet = true
		k.tube(PackedVector3Array([Vector3(sin(a) * 0.41, 4.13, 0.02 + cos(a) * 0.39), Vector3(sin(a) * 0.3, 4.35, 0.02 + cos(a) * 0.285), Vector3(0.0, 4.43, 0.02)]), PackedFloat32Array([0.014, 0.014, 0.014]), 4)
		k.quiet = false
	for n: int in 9:
		var a: float = TAU * float(n) / 9.0 + 0.35
		var foot: Vector3 = Vector3(sin(a) * 0.29, 4.32, 0.02 + cos(a) * 0.27)
		var tall: float = 0.62 if n % 2 == 0 else 0.46
		var up: Vector3 = Vector3(sin(a) * 0.42, 1.0, cos(a) * 0.42).normalized()
		k.dye(STEEL, Stuff.METAL)
		k.limb(foot - up * 0.05, foot + up * tall, 0.018, 0.018, 4)
		k.dye([GOLD, PORCELAIN, PURPLE][n % 3] as Color, Stuff.GLOW if n % 3 == 2 else Stuff.PLASTIC)
		k.ball(foot + up * tall, Vector3.ONE * 0.08, 6, 4)


# --- The jack-in-the-box --------------------------------------------------------------------------

## The box, open and with its crank (radius 1).
static func surprise_box() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(PLUM.lightened(0.08), Stuff.WOOD)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.62, 0.0)), Vector3(1.6, 1.2, 1.6), 0.08)
	for y: float in [0.1, 1.2]:
		k.dye(GOLD, Stuff.WOOD)
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, y, 0.0)), Vector3(1.74, 0.14, 1.74), 0.04)
	for side: int in 4:
		var turn: Basis = Basis(Vector3.UP, PI * 0.5 * float(side))
		var face: Transform3D = Transform3D(turn, turn * Vector3(0.0, 0.65, 0.8))
		k.dye([RED, Color(0.16, 0.46, 0.5)][side % 2] as Color, Stuff.WOOD)
		k.slab(RoomModels._scaled(RoomModels._square(1.0), 0.45), 0.05, face)
		k.dye(CREAM, Stuff.WOOD)
		k.slab(RoomModels._scaled(RoomModels._star() if side % 2 == 0 else RoomModels._moon(), 0.34), 0.12, face)
	k.dye(DARK, Stuff.FELT)
	k.quiet = true
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 1.27, 0.0)), Vector3(1.4, 0.03, 1.4), 0.01)
	k.quiet = false
	# The lid, thrown back.
	var lid: Transform3D = Transform3D(Basis(Vector3.RIGHT, 1.95), Vector3(0.0, 1.95, 1.12))
	k.dye(PLUM.lightened(0.08), Stuff.WOOD)
	k.bevel_box(lid, Vector3(1.66, 0.13, 1.6), 0.05)
	k.dye(GOLD, Stuff.WOOD)
	k.slab(RoomModels._scaled(RoomModels._star(), 0.5), 0.2, lid * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	# The crank.
	k.dye(STEEL, Stuff.METAL)
	k.tube(PackedVector3Array([Vector3(0.8, 0.65, 0.0), Vector3(1.06, 0.65, 0.0), Vector3(1.08, 0.66, 0.0), Vector3(1.08, 1.0, -0.12), Vector3(1.1, 1.02, -0.13), Vector3(1.32, 1.02, -0.13)]), PackedFloat32Array([0.05, 0.05, 0.05, 0.05, 0.05, 0.05]), 6)
	k.dye(RED, Stuff.PLASTIC)
	k.ball(Vector3(1.36, 1.02, -0.13), Vector3(0.13, 0.11, 0.11), 9, 6)
	return k


## What jumps out of it while the spell is alive: a grinning jester on a spring.
static func jester() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(STEEL, Stuff.METAL)
	var spring: PackedVector3Array = PackedVector3Array()
	var wire: PackedFloat32Array = PackedFloat32Array()
	for n: int in 19:
		var a: float = TAU * float(n) / 6.0
		spring.append(Vector3(cos(a) * 0.3, 1.2 + 0.045 * float(n), sin(a) * 0.3))
		wire.append(0.045)
	k.tube(spring, wire, 3)
	# Collar with points and bells.
	for n: int in 8:
		var a: float = TAU * float(n) / 8.0
		var out: Vector3 = Vector3(sin(a), 0.0, cos(a))
		k.dye([PURPLE.darkened(0.35), Color(0.85, 0.2, 0.55)][n % 2] as Color, Stuff.CLOTH)
		k.cone(Vector3(0.0, 2.0, 0.0) + out * 0.2, Vector3(0.0, 1.78, 0.0) + out * 0.68, 0.18, 5)
		k.dye(GOLD, Stuff.METAL)
		k.ball(Vector3(0.0, 1.77, 0.0) + out * 0.7, Vector3.ONE * 0.06, 6, 4)
	k.dye(PORCELAIN, Stuff.PLASTIC)
	k.ball(Vector3(0.0, 2.38, 0.0), Vector3(0.43, 0.42, 0.42), 10, 7)
	k.dye(RED, Stuff.PLASTIC)
	k.ball(Vector3(0.0, 2.38, -0.45), Vector3.ONE * 0.09, 8, 5)
	k.quiet = true
	for side: float in [1.0, -1.0]:
		k.dye(DARK, Stuff.FELT)
		k.ball(Vector3(0.17 * side, 2.48, -0.36), Vector3(0.115, 0.125, 0.05), 9, 5)
		k.dye(PURPLE, Stuff.GLOW)
		k.ball(Vector3(0.17 * side, 2.48, -0.4), Vector3(0.07, 0.08, 0.035), 8, 5)
	k.dye(DARK, Stuff.FELT)
	k.tube(PackedVector3Array([Vector3(-0.27, 2.32, -0.33), Vector3(-0.14, 2.2, -0.39), Vector3(0.0, 2.17, -0.4), Vector3(0.14, 2.2, -0.39), Vector3(0.27, 2.32, -0.33)]), PackedFloat32Array([0.01, 0.05, 0.06, 0.05, 0.01]), 6)
	k.dye(PORCELAIN, Stuff.PLASTIC)
	for n: int in 5:
		var x: float = (float(n) - 2.0) * 0.08
		k.ball(Vector3(x, 2.185 + 0.5 * x * x, -0.45 + 0.4 * x * x), Vector3(0.032, 0.035, 0.02), 5, 3)
	k.quiet = false
	# A hat with two tails.
	k.dye(PURPLE.darkened(0.35), Stuff.CLOTH)
	k.ball(Vector3(0.0, 2.6, 0.05), Vector3(0.44, 0.27, 0.43), 10, 5)
	for side: float in [1.0, -1.0]:
		k.dye(PURPLE.darkened(0.35) if side > 0.0 else Color(0.85, 0.2, 0.55), Stuff.CLOTH)
		k.tube(PackedVector3Array([Vector3(0.12 * side, 2.68, 0.04), Vector3(0.42 * side, 2.98, 0.04), Vector3(0.74 * side, 2.92, 0.0), Vector3(0.86 * side, 2.66, -0.04)]), PackedFloat32Array([0.27, 0.2, 0.12, 0.04]), 7)
		k.dye(GOLD, Stuff.METAL)
		k.ball(Vector3(0.87 * side, 2.6, -0.04), Vector3.ONE * 0.085, 8, 5)
	return k
