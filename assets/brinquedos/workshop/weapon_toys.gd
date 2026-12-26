extends RefCounted
## The weapons that float around the sock, what they throw and the pieces the holey sock sews on
## them. Everything here is seen from above and small (24 to 40 pixels on a phone): big shapes,
## two or three clear colours, never purple or pink (they belong to the Marionetista).
##
## A weapon looks at the camera like a picture: it lies on XY, its face to +Z and what it points
## at the enemy to +Y. Bones: 0 = the body, 1 and 2 = the parts that move (WeaponRing poses them).
## At most 250 triangles per weapon and 40 per thing that is thrown.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const Stuff := ToyKit.Stuff

const STEEL: Color = Color(0.66, 0.8, 0.95)
const GOLD: Color = Color(1.0, 0.76, 0.2)
const RED: Color = Color(0.95, 0.2, 0.14)
const ORANGE: Color = Color(1.0, 0.5, 0.1)
const YELLOW: Color = Color(1.0, 0.84, 0.18)
const LIME: Color = Color(0.5, 0.92, 0.2)
const GREEN: Color = Color(0.16, 0.7, 0.32)
const TEAL: Color = Color(0.08, 0.72, 0.7)
const SKY: Color = Color(0.22, 0.62, 1.0)
const CREAM: Color = Color(1.0, 0.95, 0.82)
const WOOD: Color = Color(0.86, 0.56, 0.28)
const DARK: Color = Color(0.14, 0.12, 0.16)


static func ids() -> Array[StringName]:
	return [&"agulha", &"tesoura", &"alfineteiro", &"fita", &"estilingue", &"ioio", &"cabide", &"gude", &"chocalho", &"tambor", &"corneta", &"caixinha",
		&"regua", &"vela", &"geleca", &"pistola", &"trenzinho"] as Array[StringName]


## Things that fly, roll or stay stuck in somebody. At most 40 triangles.
static func thrown_ids() -> Array[StringName]:
	return [&"agulha", &"alfinete", &"botao", &"bolha", &"bolinha", &"gota", &"nota", &"ioio", &"cera"] as Array[StringName]


## Pieces of toy (WeaponPartData.unit) sewn on a weapon, and the golden patch of the level III.
static func piece_ids() -> Array[StringName]:
	return [&"sapo", &"morcego", &"onca", &"saci", &"curupira", &"mula", &"ouro"] as Array[StringName]


static func build(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	match id:
		&"agulha": _needle(k)
		&"tesoura": _scissors(k)
		&"alfineteiro": _pincushion(k)
		&"fita": _tape(k)
		&"estilingue": _slingshot(k)
		&"ioio": _yoyo(k)
		&"cabide": _hanger(k)
		&"gude": _marbles(k)
		&"chocalho": _rattle(k)
		&"tambor": _drum(k)
		&"corneta": _horn(k)
		&"caixinha": _music_box(k)
		&"regua": _ruler(k)
		&"vela": _candle(k)
		&"geleca": _slime_pot(k)
		&"pistola": _water_gun(k)
		&"trenzinho": _engine(k)
	return k


# --- Tailoring --------------------------------------------------------------------------------

static func _needle(k: ToyKit) -> void:
	k.dye(STEEL, Stuff.METAL)
	k.tube(PackedVector3Array([Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.45, 0.0), Vector3(0.0, -0.5, 0.0)]), PackedFloat32Array([0.0, 0.1, 0.13]), 6)
	# The eye of the needle.
	for side: float in [-1.0, 1.0]:
		k.tube(PackedVector3Array([Vector3(0.05 * side, -0.48, 0.0), Vector3(0.17 * side, -0.72, 0.0), Vector3(0.0, -0.98, 0.0)]), PackedFloat32Array([0.07, 0.07, 0.07]), 4)
	# A loop of red yarn through it.
	k.dye(RED, Stuff.YARN)
	k.cord(PackedVector3Array([Vector3(0.0, -0.74, 0.1), Vector3(0.36, -0.62, 0.04), Vector3(0.52, -0.9, 0.0), Vector3(0.2, -1.12, 0.0), Vector3(-0.25, -0.95, -0.06), Vector3(-0.5, -1.15, 0.0)]), PackedFloat32Array([0.07, 0.075, 0.075, 0.075, 0.075, 0.05]), 4, 3)


static func _scissors(k: ToyKit) -> void:
	for side: float in [-1.0, 1.0]:
		k.one_bone(1 if side < 0.0 else 2)
		var z: float = 0.04 * side
		k.dye(STEEL if side < 0.0 else STEEL.darkened(0.14), Stuff.METAL)
		k.slab(PackedVector2Array([Vector2(-0.13 * side, -0.12), Vector2(0.15 * side, -0.1), Vector2(0.17 * side, 0.3), Vector2(0.02 * side, 1.08), Vector2(-0.05 * side, 0.4)]), 0.08, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, z)))
		# Each blade goes on to the handle of the other side.
		k.dye(RED, Stuff.PLASTIC)
		k.tube(PackedVector3Array([Vector3(0.04 * side, 0.02, z), Vector3(-0.2 * side, -0.32, z)]), PackedFloat32Array([0.11, 0.09]), 5)
		var ring: PackedVector3Array = PackedVector3Array()
		var thick: PackedFloat32Array = PackedFloat32Array()
		for n: int in 9:
			var a: float = TAU * float(n) / 8.0
			ring.append(Vector3(-0.33 * side + cos(a) * 0.21, -0.6 + sin(a) * 0.3, z))
			thick.append(0.095)
		k.tube(ring, thick, 4)
	k.one_bone(0)
	k.dye(GOLD, Stuff.METAL)
	k.lathe(Vector3(0.0, 0.0, 0.06), Vector3.BACK, PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.08, 0.06), Vector2(0.0, 0.07)]), 6)


## The tomato every sewing box has, full of pins.
static func _pincushion(k: ToyKit) -> void:
	k.dye(RED, Stuff.CLOTH)
	k.ball(Vector3(0.0, -0.08, 0.0), Vector3(0.68, 0.52, 0.62), 9, 4)
	k.dye(GREEN, Stuff.FELT)
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0 + 0.3
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.leaf(Vector3(0.0, 0.46, 0.0), out * 0.46 + Vector3(0.0, 0.34, 0.0), 0.28, Vector3.UP)
	var heads: Array[Color] = [YELLOW, SKY, CREAM, LIME, ORANGE, SKY]
	for n: int in 6:
		var a: float = TAU * float(n) / 6.0
		var dir: Vector3 = Vector3(cos(a) * 0.8, 0.72, sin(a) * 0.8 + 0.12).normalized()
		var from: Vector3 = Vector3(0.0, -0.08, 0.0) + dir * 0.45
		k.dye(STEEL, Stuff.METAL)
		k.limb(from, from + dir * 0.42, 0.035, 0.035, 3)
		k.dye(heads[n], Stuff.PLASTIC)
		k.ball(from + dir * 0.46, Vector3.ONE * 0.13, 4, 3)


## A tape measure: the round case with its spring and the tongue that comes out.
static func _tape(k: ToyKit) -> void:
	k.dye(TEAL, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.2, -0.18), Vector3.BACK, PackedVector2Array([Vector2(0.56, 0.0), Vector2(0.62, 0.08), Vector2(0.62, 0.28), Vector2(0.5, 0.38), Vector2(0.0, 0.38)]), 12)
	k.dye(CREAM, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.2, 0.19), Vector3.BACK, PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.3, 0.05), Vector2(0.0, 0.05)]), 10)
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.2, 0.23), Vector3.BACK, PackedVector2Array([Vector2(0.14, 0.0), Vector2(0.0, 0.05)]), 6)
	k.one_bone(1)
	k.dye(YELLOW, Stuff.CLOTH)
	k.box(Vector3(0.34, 0.45, 0.0), Vector3(0.36, 1.0, 0.07))
	k.dye(DARK, Stuff.FELT)
	for n: int in 4:
		k.box(Vector3(0.25 if n % 2 == 0 else 0.3, 0.12 + 0.24 * float(n), 0.045), Vector3(0.18 if n % 2 == 0 else 0.28, 0.06, 0.02))
	k.dye(STEEL, Stuff.METAL)
	k.box(Vector3(0.34, 0.98, 0.0), Vector3(0.44, 0.1, 0.12))


# --- Throwing ---------------------------------------------------------------------------------

static func _slingshot(k: ToyKit) -> void:
	k.dye(WOOD, Stuff.WOOD)
	k.tube(PackedVector3Array([Vector3(0.0, -1.0, 0.0), Vector3(0.0, -0.6, 0.0), Vector3(0.0, -0.12, 0.0)]), PackedFloat32Array([0.14, 0.17, 0.16]), 6, PackedFloat32Array(), true)
	for side: float in [-1.0, 1.0]:
		k.tube(PackedVector3Array([Vector3(0.0, -0.16, 0.0), Vector3(0.36 * side, 0.12, 0.0), Vector3(0.44 * side, 0.66, 0.0)]), PackedFloat32Array([0.15, 0.15, 0.13]), 6, PackedFloat32Array(), true)
	k.dye(TEAL, Stuff.YARN)
	k.tube(PackedVector3Array([Vector3(0.0, -0.86, 0.0), Vector3(0.0, -0.5, 0.0)]), PackedFloat32Array([0.19, 0.2]), 6)
	# The rubber goes from the tips of the fork to the pouch (bone 1), which is pulled back.
	k.dye(RED, Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		k.bones(0, 1, 0.0)
		var tip: Vector3 = Vector3(0.44 * side, 0.6, 0.12)
		var pouch: Vector3 = Vector3(0.12 * side, 0.34, 0.14)
		_rubber(k, tip, pouch)
	k.one_bone(1)
	k.dye(YELLOW, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.32, 0.06), Vector3.BACK, PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.24, 0.12), Vector2(0.0, 0.12)]), 8)


## A strip whose first end follows bone 0 and whose second end follows bone 1.
static func _rubber(k: ToyKit, from: Vector3, to: Vector3) -> void:
	var first: int = k._positions.size()
	var side: Vector3 = Vector3(to.y - from.y, from.x - to.x, 0.0).normalized() * 0.07
	k.bones(0, 1, 0.0)
	k._vertex(from + side, 0.0)
	k._vertex(from - side, 0.0)
	k.bones(0, 1, 1.0)
	k._vertex(to - side, 0.0)
	k._vertex(to + side, 0.0)
	k._face(first, first + 1, first + 2, (from + to) * 0.5 - Vector3(0.0, 0.0, 1.0))
	k._face(first, first + 2, first + 3, (from + to) * 0.5 - Vector3(0.0, 0.0, 1.0))
	k._finish(first)


static func _yoyo(k: ToyKit) -> void:
	k.dye(SKY, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.0, -0.2), Vector3.BACK, PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.62, 0.08), Vector2(0.62, 0.3), Vector2(0.48, 0.42), Vector2(0.0, 0.42)]), 12)
	k.dye(YELLOW, Stuff.PLASTIC)
	k.slab(_star(0.42, 0.19), 0.1, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.24)))
	k.dye(CREAM, Stuff.YARN)
	k.cord(PackedVector3Array([Vector3(0.0, -0.55, 0.0), Vector3(0.12, -0.8, 0.0), Vector3(-0.1, -1.0, 0.0), Vector3(0.05, -1.18, 0.0)]), PackedFloat32Array([0.05, 0.05, 0.05, 0.05]), 4, 2)
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(Vector3(0.05, -1.24, -0.05), Vector3.BACK, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.17, 0.1), Vector2(0.0, 0.1)]), 7)


static func _hanger(k: ToyKit) -> void:
	k.dye(ORANGE, Stuff.WOOD)
	k.slab(PackedVector2Array([Vector2(-0.98, -0.34), Vector2(-0.9, -0.52), Vector2(-0.1, -0.1), Vector2(0.1, -0.1), Vector2(0.9, -0.52), Vector2(0.98, -0.34), Vector2(0.14, 0.2), Vector2(-0.14, 0.2)]), 0.2, Transform3D.IDENTITY)
	k.dye(CREAM, Stuff.WOOD)
	k.box(Vector3(0.0, -0.5, 0.0), Vector3(1.72, 0.13, 0.13))
	k.dye(STEEL, Stuff.METAL)
	var hook: PackedVector3Array = PackedVector3Array([Vector3(0.0, 0.16, 0.0), Vector3(0.0, 0.36, 0.0)])
	var thick: PackedFloat32Array = PackedFloat32Array([0.08, 0.08])
	for n: int in 6:
		var a: float = lerpf(-0.9, 3.5, float(n) / 5.0)
		hook.append(Vector3(cos(a) * 0.22, 0.62 + sin(a) * 0.24, 0.0))
		thick.append(0.08)
	k.tube(hook, thick, 5)


## A little cloth bag with the marbles looking out.
static func _marbles(k: ToyKit) -> void:
	k.dye(GREEN, Stuff.CLOTH)
	k.lathe(Vector3(0.0, -0.86, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.44, 0.06), Vector2(0.6, 0.42), Vector2(0.42, 0.84), Vector2(0.56, 1.04)]), 9)
	k.dye(GOLD, Stuff.YARN)
	k.lathe(Vector3(0.0, -0.08, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.5, 0.06), Vector2(0.45, 0.12)]), 8)
	var colors: Array[Color] = [SKY, ORANGE, LIME]
	for n: int in 3:
		k.dye(colors[n], Stuff.PLASTIC)
		k.ball([Vector3(-0.26, 0.3, 0.06), Vector3(0.27, 0.32, 0.02), Vector3(0.0, 0.56, -0.05)][n] as Vector3, Vector3.ONE * 0.29, 7, 4)


# --- Noise ------------------------------------------------------------------------------------

static func _rattle(k: ToyKit) -> void:
	k.dye(YELLOW, Stuff.PLASTIC)
	k.ball(Vector3(0.0, 0.46, 0.0), Vector3(0.52, 0.5, 0.5), 10, 5)
	k.dye(TEAL, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.36, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.56, 0.1), Vector2(0.52, 0.2)]), 10)
	k.dye(CREAM, Stuff.PLASTIC)
	k.tube(PackedVector3Array([Vector3(0.0, 0.02, 0.0), Vector3(0.0, -0.62, 0.0)]), PackedFloat32Array([0.13, 0.13]), 6)
	k.dye(RED, Stuff.PLASTIC)
	var ring: PackedVector3Array = PackedVector3Array()
	var thick: PackedFloat32Array = PackedFloat32Array()
	for n: int in 9:
		var a: float = TAU * float(n) / 8.0
		ring.append(Vector3(cos(a) * 0.24, -0.82 + sin(a) * 0.24, 0.0))
		thick.append(0.1)
	k.tube(ring, thick, 5)


static func _drum(k: ToyKit) -> void:
	k.dye(RED, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.62, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.62, 0.0), Vector2(0.62, 0.8)]), 10)
	k.dye(GOLD, Stuff.METAL)
	for y: float in [-0.68, 0.1]:
		k.lathe(Vector3(0.0, y, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.62, 0.0), Vector2(0.7, 0.07), Vector2(0.62, 0.14)]), 10)
	k.dye(CREAM, Stuff.FELT)
	k.lathe(Vector3(0.0, 0.2, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.62, 0.0), Vector2(0.0, 0.04)]), 10)
	for n: int in 5:
		var a: float = PI * (0.1 + 0.2 * float(n))
		var b: float = PI * (0.2 + 0.2 * float(n))
		k.limb(Vector3(cos(a) * 0.64, -0.5, sin(a) * 0.64), Vector3(cos(b) * 0.64, 0.06, sin(b) * 0.64), 0.045, 0.045, 3)
	for side: float in [-1.0, 1.0]:
		k.one_bone(1 if side < 0.0 else 2)
		k.dye(WOOD, Stuff.WOOD)
		# As long as the drum is wide, with big yellow heads: they are what tells of the blow.
		k.limb(Vector3(1.32 * side, 0.98, 0.3), Vector3(0.28 * side, 0.42, 0.08), 0.11, 0.09, 4)
		k.dye(YELLOW, Stuff.FELT)
		k.ball(Vector3(0.24 * side, 0.42, 0.07), Vector3.ONE * 0.25, 6, 4)


## A blow-out: the mouthpiece is the body, the curled paper tongue is bone 1 (it unrolls).
static func _horn(k: ToyKit) -> void:
	k.dye(ORANGE, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.95, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.15, 0.36), Vector2(0.3, 0.92), Vector2(0.42, 1.0)]), 9)
	k.dye(CREAM, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.5, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.27, 0.14)]), 9)
	k.dye(YELLOW, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.0, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.46, 0.08), Vector2(0.3, 0.1)]), 9)
	k.one_bone(1)
	# Five bands of paper, one after the other: the ring shows them short, the blow stretches them.
	for n: int in 5:
		k.dye(LIME if n % 2 == 0 else RED, Stuff.CLOTH)
		var from: float = 0.08 + 0.2 * float(n)
		k.box(Vector3(0.0, from + 0.1, 0.0), Vector3(0.3, 0.2, 0.16))
	k.one_bone(2)
	k.dye(LIME, Stuff.CLOTH)
	k.lathe(Vector3(0.0, 1.16, -0.1), Vector3.BACK, PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.24, 0.2), Vector2(0.0, 0.2)]), 8)
	k.dye(RED, Stuff.CLOTH)
	k.lathe(Vector3(0.0, 1.16, 0.11), Vector3.BACK, PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.0, 0.04)]), 6)


static func _music_box(k: ToyKit) -> void:
	k.dye(TEAL, Stuff.WOOD)
	k.box(Vector3(0.0, -0.45, 0.0), Vector3(1.2, 0.6, 0.86))
	k.dye(GOLD, Stuff.METAL)
	k.box(Vector3(0.0, -0.17, 0.0), Vector3(1.28, 0.1, 0.94))
	k.box(Vector3(0.0, -0.42, 0.46), Vector3(0.26, 0.24, 0.06))
	# The crank.
	k.limb(Vector3(0.6, -0.5, 0.1), Vector3(0.84, -0.5, 0.1), 0.05, 0.05, 4)
	k.limb(Vector3(0.84, -0.5, 0.1), Vector3(0.84, -0.2, 0.1), 0.05, 0.05, 4)
	k.dye(RED, Stuff.PLASTIC)
	k.ball(Vector3(0.84, -0.14, 0.1), Vector3.ONE * 0.1, 5, 3)
	k.one_bone(1)
	# The lid turns on the back edge.
	k.dye(TEAL.lightened(0.12), Stuff.WOOD)
	k.box(Vector3(0.0, -0.06, 0.0), Vector3(1.22, 0.14, 0.88))
	k.dye(YELLOW, Stuff.PLASTIC)
	k.slab(_star(0.27, 0.12), 0.08, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, 0.03, 0.0)))
	k.one_bone(2)
	_ballerina(k)


## She stands on the bottom of the box and is as tall as the lid lets her be: bone 2 raises her.
static func _ballerina(k: ToyKit) -> void:
	k.dye(CREAM, Stuff.PLASTIC)
	k.limb(Vector3(0.0, -0.1, 0.0), Vector3(0.0, 0.42, 0.0), 0.05, 0.07, 4)
	k.dye(RED, Stuff.CLOTH)
	k.lathe(Vector3(0.0, 0.36, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.1, 0.16)]), 8)
	k.limb(Vector3(0.0, 0.46, 0.0), Vector3(0.0, 0.76, 0.0), 0.1, 0.13, 5)
	k.dye(CREAM, Stuff.PLASTIC)
	k.ball(Vector3(0.0, 0.96, 0.0), Vector3.ONE * 0.19, 6, 4)
	for side: float in [-1.0, 1.0]:
		k.limb(Vector3(0.1 * side, 0.72, 0.0), Vector3(0.34 * side, 1.16, 0.0), 0.05, 0.04, 3)
	k.dye(GOLD, Stuff.METAL)
	k.ball(Vector3(0.0, 1.16, 0.0), Vector3.ONE * 0.1, 5, 3)


# --- Mess -------------------------------------------------------------------------------------

static func _ruler(k: ToyKit) -> void:
	k.dye(YELLOW, Stuff.WOOD)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3.ZERO), Vector3(0.44, 2.3, 0.14), 0.04)
	k.dye(DARK, Stuff.FELT)
	for n: int in 9:
		var long: bool = n % 2 == 0
		k.box(Vector3(0.2 - (0.13 if long else 0.08), -0.96 + 0.24 * float(n), 0.075), Vector3(0.26 if long else 0.16, 0.06, 0.015))
	k.dye(RED, Stuff.PLASTIC)
	k.box(Vector3(0.0, -1.12, 0.0), Vector3(0.48, 0.16, 0.18))


static func _candle(k: ToyKit) -> void:
	k.dye(GOLD, Stuff.METAL)
	k.lathe(Vector3(0.0, -0.72, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.4, 0.0), Vector2(0.58, 0.16), Vector2(0.36, 0.1)]), 10)
	k.tube(PackedVector3Array([Vector3(0.5, -0.62, 0.0), Vector3(0.78, -0.46, 0.0), Vector3(0.74, -0.76, 0.0), Vector3(0.48, -0.66, 0.0)]), PackedFloat32Array([0.06, 0.06, 0.06, 0.06]), 4)
	k.dye(CREAM, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.64, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.32, 0.0), Vector2(0.27, 0.84), Vector2(0.2, 0.9), Vector2(0.0, 0.84)]), 8)
	# Wax that ran down.
	for n: int in 3:
		var a: float = 0.5 + 1.1 * float(n)
		var out: Vector3 = Vector3(cos(a) * 0.29, 0.0, sin(a) * 0.29)
		k.limb(out + Vector3(0.0, 0.2, 0.0), out * 1.08 + Vector3(0.0, -0.06 - 0.12 * float(n), 0.0), 0.06, 0.09, 4)
	k.one_bone(1)
	k.dye(Color(1.0, 0.5, 0.08), Stuff.GLOW)
	k.tube(PackedVector3Array([Vector3(0.0, 0.2, 0.0), Vector3(0.0, 0.5, 0.0), Vector3(0.0, 1.05, 0.0)]), PackedFloat32Array([0.1, 0.24, 0.0]), 7)
	k.dye(Color(1.0, 0.95, 0.5), Stuff.GLOW)
	k.tube(PackedVector3Array([Vector3(0.0, 0.24, 0.12), Vector3(0.0, 0.44, 0.16), Vector3(0.0, 0.74, 0.1)]), PackedFloat32Array([0.06, 0.14, 0.0]), 5)


static func _slime_pot(k: ToyKit) -> void:
	k.dye(SKY, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.72, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.46, 0.0), Vector2(0.56, 0.16), Vector2(0.56, 0.78), Vector2(0.48, 0.92)]), 10)
	k.dye(CREAM, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, -0.5, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.575, 0.0), Vector2(0.575, 0.36)]), 10)
	# A wide rim: from above it is still a pot, not a green ball.
	k.lathe(Vector3(0.0, 0.12, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.6, 0.0), Vector2(0.72, 0.08), Vector2(0.7, 0.2), Vector2(0.5, 0.18)]), 10)
	k.dye(LIME, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.26, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.34, 0.1), Vector2(0.0, 0.14)]), 9)
	# It runs over the edge.
	for n: int in 3:
		var a: float = 0.45 + 1.15 * float(n)
		var out: Vector3 = Vector3(cos(a) * 0.68, 0.0, sin(a) * 0.68)
		k.limb(out + Vector3(0.0, 0.34, 0.0), out + Vector3(0.0, -0.1 - 0.16 * float((n + 1) % 3), 0.0), 0.11, 0.13, 4)
	k.one_bone(1)
	k.dye(LIME.lightened(0.2), Stuff.PLASTIC)
	k.ball(Vector3(0.05, 0.5, 0.0), Vector3.ONE * 0.22, 6, 4)


## A water toy: fat, round, orange, with its tank.
static func _water_gun(k: ToyKit) -> void:
	k.dye(ORANGE, Stuff.PLASTIC)
	k.tube(PackedVector3Array([Vector3(0.0, -0.62, 0.0), Vector3(0.0, -0.5, 0.0), Vector3(0.0, 0.35, 0.0), Vector3(0.0, 0.46, 0.0)]), PackedFloat32Array([0.14, 0.26, 0.24, 0.15]), 8, PackedFloat32Array(), true)
	k.dye(LIME, Stuff.PLASTIC)
	k.tube(PackedVector3Array([Vector3(0.0, 0.42, 0.0), Vector3(0.0, 0.84, 0.0)]), PackedFloat32Array([0.14, 0.12]), 7, PackedFloat32Array(), true)
	k.lathe(Vector3(0.0, 0.8, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.2, 0.12), Vector2(0.0, 0.12)]), 7)
	k.tube(PackedVector3Array([Vector3(0.12, -0.3, 0.0), Vector3(0.62, -0.62, 0.0)]), PackedFloat32Array([0.17, 0.15]), 6, PackedFloat32Array(), true)
	k.dye(SKY, Stuff.PLASTIC)
	k.ball(Vector3(-0.36, -0.12, 0.05), Vector3(0.3, 0.42, 0.3), 9, 5)
	k.dye(CREAM, Stuff.PLASTIC)
	k.lathe(Vector3(-0.36, 0.27, 0.05), Vector3.UP, PackedVector2Array([Vector2(0.14, 0.0), Vector2(0.14, 0.1), Vector2(0.0, 0.1)]), 6)


## The little engine of the Trem de Faíscas. It runs along +Y like everything here.
static func _engine(k: ToyKit) -> void:
	k.dye(RED, Stuff.PLASTIC)
	k.box(Vector3(0.0, -0.5, 0.18), Vector3(0.7, 0.62, 0.8))
	k.dye(DARK, Stuff.METAL)
	k.box(Vector3(0.0, 0.0, -0.2), Vector3(0.66, 1.7, 0.16))
	k.dye(GREEN, Stuff.PLASTIC)
	k.tube(PackedVector3Array([Vector3(0.0, -0.3, 0.12), Vector3(0.0, 0.66, 0.12)]), PackedFloat32Array([0.29, 0.29]), 8, PackedFloat32Array(), true)
	k.dye(GOLD, Stuff.METAL)
	k.tube(PackedVector3Array([Vector3(0.0, 0.62, 0.12), Vector3(0.0, 0.76, 0.12)]), PackedFloat32Array([0.33, 0.2]), 8, PackedFloat32Array(), true)
	k.lathe(Vector3(0.0, 0.42, 0.36), Vector3.BACK, PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.17, 0.3), Vector2(0.0, 0.3)]), 6)
	k.dye(YELLOW, Stuff.PLASTIC)
	for side: float in [-1.0, 1.0]:
		for y: float in [-0.5, 0.4]:
			k.lathe(Vector3(0.32 * side, y, -0.18), Vector3(side, 0.0, 0.0), PackedVector2Array([Vector2(0.25, 0.0), Vector2(0.25, 0.1), Vector2(0.0, 0.1)]), 7)


# --- Things that are thrown ---------------------------------------------------------------------

## Along +Y the way they fly, face to +Z; white where the copy brings its colour.
static func build_thrown(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	match id:
		&"agulha":
			k.dye(STEEL, Stuff.METAL)
			k.tube(PackedVector3Array([Vector3(0.0, 0.9, 0.0), Vector3(0.0, 0.3, 0.0), Vector3(0.0, -0.7, 0.0)]), PackedFloat32Array([0.0, 0.1, 0.13]), 5)
			k.dye(RED, Stuff.YARN)
			k.lathe(Vector3(0.0, -0.75, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.22, 0.12), Vector2(0.0, 0.24)]), 6)
		&"alfinete":
			k.dye(STEEL, Stuff.METAL)
			k.tube(PackedVector3Array([Vector3(0.0, 0.5, 0.0), Vector3(0.0, -0.32, 0.0)]), PackedFloat32Array([0.0, 0.07]), 3)
			k.dye(Color.WHITE, Stuff.PLASTIC)
			k.ball(Vector3(0.0, -0.4, 0.0), Vector3.ONE * 0.22, 6, 3)
		&"botao":
			k.dye(Color.WHITE, Stuff.PLASTIC)
			k.lathe(Vector3(0.0, 0.0, -0.05), Vector3.BACK, PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.4, 0.12), Vector2(0.0, 0.07)]), 8)
			k.dye(DARK, Stuff.FELT)
			for side: float in [-1.0, 1.0]:
				k.slab(PackedVector2Array([Vector2(-0.07, -0.07), Vector2(0.07, -0.07), Vector2(0.0, 0.09)]), 0.01, Transform3D(Basis.IDENTITY, Vector3(0.12 * side, 0.0, 0.05)))
			k._indices = _facing_front(k)
		&"bolha":
			k.dye(LIME, Stuff.PLASTIC)
			k.ball(Vector3.ZERO, Vector3(0.42, 0.46, 0.42), 6, 4)
		&"bolinha":
			k.dye(Color.WHITE, Stuff.PLASTIC)
			k.ball(Vector3.ZERO, Vector3.ONE * 0.5, 7, 3)
			k.dye(YELLOW, Stuff.PLASTIC)
			k.tube(PackedVector3Array([Vector3(-0.3, -0.36, 0.2), Vector3(0.0, 0.0, 0.54), Vector3(0.3, 0.36, 0.2)]), PackedFloat32Array([0.0, 0.14, 0.0]), 4)
		&"gota":
			k.dye(Color(0.5, 0.85, 1.0), Stuff.PLASTIC)
			k.tube(PackedVector3Array([Vector3(0.0, 0.34, 0.0), Vector3(0.0, 0.12, 0.0), Vector3(0.0, -0.5, 0.0)]), PackedFloat32Array([0.06, 0.2, 0.0]), 5, PackedFloat32Array(), true)
		&"nota":
			k.dye(Color.WHITE, Stuff.PLASTIC)
			k.slab(PackedVector2Array([Vector2(-0.3, -0.42), Vector2(-0.1, -0.3), Vector2(0.0, -0.34), Vector2(0.0, 0.5), Vector2(0.36, 0.34), Vector2(0.3, 0.1), Vector2(0.12, 0.24), Vector2(0.12, -0.42), Vector2(-0.08, -0.6)]), 0.1, Transform3D.IDENTITY)
			k._indices = _facing_front(k)
		&"ioio":
			k.dye(SKY, Stuff.PLASTIC)
			k.lathe(Vector3(0.0, 0.0, -0.12), Vector3.BACK, PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.44, 0.24), Vector2(0.0, 0.26)]), 7)
			k.dye(YELLOW, Stuff.PLASTIC)
			k.slab(PackedVector2Array([Vector2(0.0, 0.32), Vector2(0.28, -0.16), Vector2(-0.28, -0.16)]), 0.02, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.16)))
			k._indices = _facing_front(k)
		&"cera":
			k.dye(Color(1.0, 0.72, 0.26), Stuff.GLOW)
			k.ball(Vector3.ZERO, Vector3(0.16, 0.26, 0.16), 5, 3)
	return k


## Flat things are only seen from the front: their backs are left out.
static func _facing_front(k: ToyKit) -> PackedInt32Array:
	var kept: PackedInt32Array = PackedInt32Array()
	for n: int in range(0, k._indices.size(), 3):
		var a: Vector3 = k._positions[k._indices[n]]
		var normal: Vector3 = (a - k._positions[k._indices[n + 2]]).cross(a - k._positions[k._indices[n + 1]]).normalized()
		if normal.z > -0.5:
			kept.append_array(k._indices.slice(n, n + 3))
	return kept


# --- Pieces sewn on a weapon --------------------------------------------------------------------

## About half a metre wide, face to +Z, sewn at WeaponLookData.piece_at.
static func build_piece(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	match id:
		&"sapo":
			# The two eyes of the frog.
			for side: float in [-1.0, 1.0]:
				k.dye(LIME, Stuff.PLASTIC)
				k.ball(Vector3(0.17 * side, 0.0, 0.0), Vector3.ONE * 0.2, 5, 3)
				k.dye(DARK, Stuff.FELT)
				k.cone(Vector3(0.17 * side, 0.02, 0.15), Vector3(0.17 * side, 0.02, 0.24), 0.1, 4)
		&"morcego":
			# The wings of the paper plane.
			k.dye(CREAM, Stuff.PAPER)
			for side: float in [-1.0, 1.0]:
				k.slab(PackedVector2Array([Vector2(0.0, 0.34), Vector2(0.48 * side, -0.3), Vector2(0.06 * side, -0.16)]), 0.05, Transform3D(Basis(Vector3.UP, -0.5 * side), Vector3.ZERO))
		&"onca":
			# The spikes of the dinosaur.
			k.dye(ORANGE, Stuff.PLASTIC)
			for n: int in 3:
				k.cone(Vector3(-0.24 + 0.24 * float(n), -0.14, 0.0), Vector3(-0.24 + 0.24 * float(n), 0.3 + 0.08 * float(n % 2), 0.06), 0.15, 4)
		&"saci":
			k.dye(RED, Stuff.PLASTIC)
			k.lathe(Vector3(0.0, -0.3, 0.04), Vector3.UP, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.28, 0.3), Vector2(0.24, 0.42), Vector2(0.06, 0.46), Vector2(0.06, 0.62), Vector2(0.0, 0.62)]), 6)
		&"curupira":
			k.dye(GOLD, Stuff.METAL)
			k.lathe(Vector3(0.0, 0.0, 0.0), Vector3.BACK, PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.12, 0.06), Vector2(0.1, 0.14), Vector2(0.0, 0.16)]), 9)
		&"mula":
			k.dye(DARK, Stuff.PLASTIC)
			k.lathe(Vector3(0.0, 0.0, -0.08), Vector3.BACK, PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.3, 0.18), Vector2(0.18, 0.2)]), 8)
			k.dye(YELLOW, Stuff.PLASTIC)
			k.lathe(Vector3(0.0, 0.0, 0.1), Vector3.BACK, PackedVector2Array([Vector2(0.18, 0.0), Vector2(0.0, 0.05)]), 6)
		&"ouro":
			# The golden patch of the level III, with its stitches.
			k.quiet = true
			k.dye(GOLD, Stuff.METAL)
			k.slab(PackedVector2Array([Vector2(-0.24, -0.2), Vector2(0.22, -0.24), Vector2(0.25, 0.2), Vector2(-0.2, 0.24)]), 0.05, Transform3D.IDENTITY)
			k.dye(CREAM, Stuff.YARN)
			for n: int in 4:
				var a: float = TAU * float(n) / 4.0
				var at: Vector3 = Vector3(cos(a), sin(a), 0.0) * 0.23 + Vector3(0.0, 0.0, 0.04)
				k.leaf(at - at * 0.3, at + Vector3(cos(a), sin(a), 0.0) * 0.12, 0.09, Vector3.BACK)
			k._indices = _facing_front(k)
	return k


static func _star(outside: float, inside: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for n: int in 10:
		out.append(Vector2.from_angle(TAU * float(n) / 10.0 + PI * 0.5) * (outside if n % 2 == 0 else inside))
	return out
