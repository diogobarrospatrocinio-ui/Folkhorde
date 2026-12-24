extends RefCounted
## The toys that only the powers bring: the dummy of the Chupeta-Bomba, the tin soldier of the
## Parada Militar and the paw of the cat. They face -Z (the paw sweeps along X).

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")

const DARK: Color = Color(0.05, 0.06, 0.12)
const DARK_PIECES: int = 5
const ARM_FROM: Vector3 = Vector3(-2.4, 7.0, 0.0)
const ARM_TO: Vector3 = Vector3(-5.0, 12.0, 0.0)


static func ids() -> Array[StringName]:
	return [&"chupeta", &"soldado", &"pata"] as Array[StringName]


static func build(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	match id:
		&"chupeta":
			_dummy(k)
		&"soldado":
			_soldier(k)
		&"pata":
			_paw(k)
	return k


static func _dummy(k: ToyKit) -> void:
	k.dye(Color(1.0, 0.5, 0.62), ToyKit.Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.42, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.56, 0.06), Vector2(0.5, 0.13), Vector2(0.2, 0.18), Vector2(0.0, 0.18)]), 14)
	# The teat.
	k.dye(Color(0.98, 0.84, 0.56), ToyKit.Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.58, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.14, 0.0), Vector2(0.13, 0.14), Vector2(0.24, 0.3), Vector2(0.24, 0.42), Vector2(0.14, 0.54), Vector2(0.0, 0.57)]), 10)
	# The ring under it.
	k.dye(Color(0.25, 0.78, 0.72), ToyKit.Stuff.PLASTIC)
	var ring: PackedVector3Array = PackedVector3Array()
	var thick: PackedFloat32Array = PackedFloat32Array()
	for n: int in 13:
		var a: float = TAU * float(n) / 12.0
		ring.append(Vector3(cos(a) * 0.3, 0.3 + sin(a) * 0.26, 0.0))
		thick.append(0.06)
	k.tube(ring, thick, 6)
	# A fuse: this one explodes.
	k.dye(Color(1.0, 0.85, 0.35), ToyKit.Stuff.GLOW)
	k.ball(Vector3(0.0, 1.2, 0.0), Vector3(0.08, 0.08, 0.08), 6, 4)


static func _soldier(k: ToyKit) -> void:
	k.dye(Color(0.2, 0.34, 0.8), ToyKit.Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		k.limb(Vector3(0.11 * side, 0.08, 0.0), Vector3(0.1 * side, 0.55, 0.0), 0.1, 0.11, 6)
	k.dye(Color(0.1, 0.09, 0.13), ToyKit.Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		k.box(Vector3(0.11 * side, 0.05, -0.04), Vector3(0.18, 0.1, 0.28))
	k.dye(Color(1.0, 0.24, 0.18), ToyKit.Stuff.PLASTIC)
	k.box(Vector3(0.0, 0.78, 0.0), Vector3(0.46, 0.5, 0.3), Vector3.ZERO, 0.92)
	for side: float in [-1.0, 1.0]:
		k.limb(Vector3(0.27 * side, 0.95, 0.0), Vector3(0.32 * side, 0.6, -0.08), 0.07, 0.07, 5)
	k.dye(Color(1.0, 0.8, 0.28), ToyKit.Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		k.ball(Vector3(0.26 * side, 1.02, 0.0), Vector3(0.12, 0.05, 0.13), 6, 3)
	k.box(Vector3(0.0, 0.56, 0.0), Vector3(0.48, 0.06, 0.32))
	k.dye(Color(1.0, 0.98, 0.92), ToyKit.Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		k.box(Vector3(0.0, 0.8, -0.155), Vector3(0.52, 0.06, 0.02), Vector3(0.0, 0.0, 42.0 * side))
	k.dye(Color(0.98, 0.78, 0.6), ToyKit.Stuff.PLASTIC)
	k.ball(Vector3(0.0, 1.17, 0.0), Vector3(0.16, 0.16, 0.16), 8, 5)
	# The game sees him from above: the hat is what tells him apart.
	k.dye(Color(0.2, 0.42, 0.95), ToyKit.Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 1.24, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.18, 0.3), Vector2(0.0, 0.34)]), 8)
	k.dye(Color(1.0, 0.8, 0.28), ToyKit.Stuff.PLASTIC)
	k.box(Vector3(0.0, 1.27, -0.15), Vector3(0.28, 0.03, 0.14))
	k.box(Vector3(0.0, 1.57, 0.0), Vector3(0.2, 0.05, 0.2))
	k.dye(Color(1.0, 0.98, 0.92), ToyKit.Stuff.PLASTIC)
	k.cone(Vector3(0.0, 1.52, -0.12), Vector3(0.0, 1.85, -0.12), 0.1, 5)


## A forearm that comes from the ceiling, tabby, with four toes on the ground.
static func _paw(k: ToyKit) -> void:
	var fur: Color = Color(0.98, 0.62, 0.26)
	k.dye(fur, ToyKit.Stuff.FUR)
	k.tube(PackedVector3Array([Vector3(0.4, 1.3, 0.0), Vector3(-0.6, 3.4, 0.0), Vector3(-2.4, 7.0, 0.0)]),
		PackedFloat32Array([1.7, 1.45, 1.6]), 12)
	# The rest of the cat stays in the dark: each piece of the arm is darker than the one before.
	for n: int in DARK_PIECES:
		var a: float = float(n) / float(DARK_PIECES)
		var b: float = float(n + 1) / float(DARK_PIECES)
		k.dye(fur.lerp(DARK, b), ToyKit.Stuff.FUR)
		k.tube(PackedVector3Array([ARM_FROM.lerp(ARM_TO, a), ARM_FROM.lerp(ARM_TO, b)]), PackedFloat32Array([lerpf(1.6, 1.9, a), lerpf(1.6, 1.9, b)]), 12)
	k.dye(fur, ToyKit.Stuff.FUR)
	k.ball(Vector3(0.7, 1.35, 0.0), Vector3(2.1, 1.45, 2.4), 14, 8)
	for n: int in 4:
		k.ball(Vector3(1.95, 1.0, (float(n) - 1.5) * 1.12), Vector3(1.05, 0.95, 0.72), 9, 6)
	k.dye(Color(0.76, 0.36, 0.12), ToyKit.Stuff.FUR)
	for n: int in 4:
		var at: Vector3 = Vector3(-0.6, 3.4, 0.0).lerp(Vector3(-2.4, 7.0, 0.0), float(n) * 0.3)
		k.tube(PackedVector3Array([at + Vector3(0.62, -0.26, -1.36), at + Vector3(1.42, 0.5, 0.0), at + Vector3(0.62, -0.26, 1.36)]), PackedFloat32Array([0.05, 0.3, 0.05]), 5)
	k.dye(Color(1.0, 0.96, 0.86), ToyKit.Stuff.PLASTIC)
	for n: int in 4:
		var z: float = (float(n) - 1.5) * 1.12
		k.cone(Vector3(2.75, 0.9, z), Vector3(3.35, 0.2, z), 0.2, 6)
