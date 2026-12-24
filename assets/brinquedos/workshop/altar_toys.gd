extends RefCounted
## The four "altars" of the room, about 2 m tall: a night light, a drum, a present and the
## giant spool of the Marionetista. GLOW makes its own light.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const RoomModels: GDScript = preload("res://assets/brinquedos/workshop/room_models.gd")
const Stuff := ToyKit.Stuff

const GOLD: Color = Color(1.0, 0.8, 0.34)
const CREAM: Color = Color(0.95, 0.88, 0.72)
const RED: Color = Color(0.78, 0.17, 0.14)
const TEAL: Color = Color(0.14, 0.47, 0.5)
const PINE: Color = Color(0.8, 0.58, 0.34)


## A star that keeps the dark away, on its little stand.
static func night_light() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(TEAL, Stuff.PLASTIC)
	k.lathe(Vector3.ZERO, Vector3.UP, PackedVector2Array([Vector2(0.95, 0.0), Vector2(1.0, 0.12), Vector2(0.85, 0.3), Vector2(0.4, 0.42), Vector2(0.24, 0.55), Vector2(0.2, 0.95), Vector2(0.34, 1.05), Vector2(0.0, 1.12)]), 18)
	k.dye(CREAM, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.18, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.95, 0.0), Vector2(0.99, 0.04), Vector2(0.9, 0.09)]), 18)
	k.dye(GOLD, Stuff.GLOW)
	var tilt: Basis = Basis(Vector3.RIGHT, -0.32)
	k.slab(RoomModels._scaled(RoomModels._star(), 0.86), 0.34, Transform3D(tilt, Vector3(0.0, 1.82, 0.0)))
	k.dye(Color(1.0, 0.95, 0.72), Stuff.GLOW)
	k.slab(RoomModels._scaled(RoomModels._star(), 0.5), 0.46, Transform3D(tilt, Vector3(0.0, 1.82, 0.0)))
	k.dye(Color(0.2, 0.18, 0.24), Stuff.PLASTIC)
	k.cord(PackedVector3Array([Vector3(0.0, 0.08, 0.9), Vector3(0.35, 0.06, 1.25), Vector3(-0.2, 0.06, 1.5), Vector3(0.2, 0.06, 1.75)]), PackedFloat32Array([0.05, 0.05, 0.05, 0.05]), 5)
	return k


## A tin drum with its two sticks: who beats it calls somebody big.
static func drum() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.1, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.95, 0.0), Vector2(0.95, 1.1)]), 20)
	for y: float in [0.02, 1.08]:
		k.dye(GOLD, Stuff.METAL)
		k.lathe(Vector3(0.0, y, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.95, 0.0), Vector2(1.04, 0.03), Vector2(1.04, 0.18), Vector2(0.93, 0.21)]), 20)
	k.dye(CREAM, Stuff.CLOTH)
	k.lathe(Vector3(0.0, 1.2, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.95, 0.0), Vector2(0.9, 0.05), Vector2(0.0, 0.06)]), 20)
	k.dye(CREAM, Stuff.YARN)
	for n: int in 10:
		for way: float in [0.5, -0.5]:
			var a: float = TAU * float(n) / 10.0
			var b: float = a + TAU / 10.0 * way
			k.limb(Vector3(sin(a) * 0.99, 0.2, cos(a) * 0.99), Vector3(sin(b) * 0.99, 1.1, cos(b) * 0.99), 0.03, 0.03, 4)
	for side: float in [1.0, -1.0]:
		k.dye(PINE, Stuff.WOOD)
		k.limb(Vector3(-0.72 * side, 1.34, 0.18 * side), Vector3(0.62 * side, 2.1, -0.05), 0.065, 0.05, 7)
		k.dye(Color(1.0, 0.5, 0.2), Stuff.GLOW)
		k.ball(Vector3(-0.8 * side, 1.36, 0.19 * side), Vector3(0.17, 0.13, 0.13), 9, 6)
	return k


## A present that nobody asked for, with its lid half open.
static func present() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(TEAL, Stuff.CLOTH)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, 0.0)), Vector3(1.6, 1.0, 1.4), 0.05)
	k.dye(GOLD, Stuff.CLOTH)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, 0.0)), Vector3(0.3, 1.02, 1.44), 0.02)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.5, 0.0)), Vector3(1.64, 1.02, 0.3), 0.02)
	k.dye(Color(1.0, 0.92, 0.6), Stuff.GLOW)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 1.03, 0.0)), Vector3(1.45, 0.1, 1.25), 0.02)
	var lid: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, 0.06, 0.24)), Vector3(0.04, 1.33, 0.0))
	k.dye(TEAL.lightened(0.1), Stuff.CLOTH)
	k.bevel_box(lid, Vector3(1.74, 0.24, 1.54), 0.05)
	k.dye(GOLD, Stuff.CLOTH)
	k.bevel_box(lid, Vector3(0.3, 0.27, 1.57), 0.02)
	k.bevel_box(lid, Vector3(1.77, 0.27, 0.3), 0.02)
	for side: float in [1.0, -1.0]:
		var loop: PackedVector3Array = PackedVector3Array()
		for way: Vector3 in [Vector3(0.0, 0.14, 0.0), Vector3(0.36, 0.5, 0.1), Vector3(0.66, 0.44, 0.0), Vector3(0.5, 0.2, -0.1), Vector3(0.0, 0.16, 0.0)] as Array[Vector3]:
			loop.append(lid * Vector3(way.x * side, way.y, way.z))
		k.cord(loop, PackedFloat32Array([0.05, 0.13, 0.15, 0.13, 0.05]), 7, 3, 0.45)
	k.ball(lid * Vector3(0.0, 0.2, 0.0), Vector3(0.14, 0.12, 0.14), 9, 6)
	return k


## The spool that feeds the threads of the Marionetista, nailed to the rug by a needle.
static func cursed_spool() -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	k.dye(Color(0.36, 0.26, 0.3), Stuff.WOOD)
	for y: float in [0.0, 1.55]:
		k.lathe(Vector3(0.0, y, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.92, 0.0), Vector2(0.98, 0.06), Vector2(0.98, 0.2), Vector2(0.9, 0.26), Vector2(0.0, 0.27)]), 18)
	k.dye(Color(0.62, 0.2, 0.95), Stuff.GLOW)
	var wool: PackedVector2Array = PackedVector2Array()
	for n: int in 15:
		wool.append(Vector2(0.72 + (0.06 if n % 2 == 0 else 0.0) + 0.08 * sin(PI * float(n) / 14.0), 0.26 + 1.29 * float(n) / 14.0))
	k.lathe(Vector3.ZERO, Vector3.UP, wool, 16)
	k.dye(Color(0.78, 0.8, 0.88), Stuff.METAL)
	k.limb(Vector3(1.0, 0.0, 0.55), Vector3(-0.75, 2.55, -0.3), 0.02, 0.07, 7)
	k.dye(Color(0.72, 0.3, 1.0), Stuff.GLOW)
	k.cord(PackedVector3Array([Vector3(0.72, 1.3, -0.3), Vector3(0.3, 2.0, -0.7), Vector3(-0.7, 2.45, -0.3), Vector3(-1.15, 1.6, 0.1), Vector3(-1.0, 0.5, 0.6), Vector3(-1.35, 0.05, 0.9), Vector3(-0.9, 0.05, 1.3)]), PackedFloat32Array([0.035, 0.035, 0.035, 0.035, 0.035, 0.035, 0.02]), 5)
	return k
