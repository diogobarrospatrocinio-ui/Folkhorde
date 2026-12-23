class_name PropModels
extends RefCounted
## Scenery of the clearing, made of primitives (see MeshKit). ArenaScenery joins the copies.
## Kind TAIL = moved by the wind (weight 0 at the root, 1 at the top); GLOW = lights up.
## No purple and no magenta here: they belong to the enemies and to the magic of the Cuca.

const BARK: Color = Color(0.36, 0.27, 0.19)
const BARK_LIGHT: Color = Color(0.46, 0.36, 0.25)
const LEAF_DARK: Color = Color(0.11, 0.29, 0.16)
const LEAF_MID: Color = Color(0.17, 0.4, 0.19)
const LEAF_LIGHT: Color = Color(0.3, 0.53, 0.22)
const LEAF_YOUNG: Color = Color(0.46, 0.63, 0.24)
const STONE: Color = Color(0.5, 0.51, 0.48)
const STONE_DARK: Color = Color(0.36, 0.38, 0.36)
const STONE_LIGHT: Color = Color(0.63, 0.63, 0.57)
const MOSS: Color = Color(0.29, 0.44, 0.18)
const MOSS_LIGHT: Color = Color(0.41, 0.55, 0.23)
## The green light of the mushrooms of the Atlantic Forest (never cyan: that is the Luz).
const GLOW: Color = Color(0.5, 0.95, 0.38)


static func _kit() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.thin_leaves = true
	return k


## A mass of leaves: a crooked ball with a lighter one on its sunny side.
static func _crown(k: MeshKit, at: Vector3, radii: Vector3, turn: float, dark: Color, light: Color, weight: float) -> void:
	k.color(dark, MeshKit.Kind.TAIL).ball(at, radii, 7, 4, Vector3(6.0, turn, -7.0), weight)
	k.color(light, MeshKit.Kind.TAIL).ball(at + Vector3(radii.x * 0.16, radii.y * 0.42, -radii.z * 0.1), radii * Vector3(0.74, 0.66, 0.74), 6, 3, Vector3(-5.0, turn + 31.0, 8.0), weight)


## Giant of the forest: buttress roots, a huge crown and hanging lianas.
static func giant_tree() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(BARK).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.05, 1.1, 0.0), Vector3(-0.1, 3.2, 0.1), Vector3(0.1, 6.6, 0.0)]), PackedFloat32Array([1.05, 0.68, 0.52, 0.4]), 7)
	for n: int in 6:
		var a: float = TAU * (float(n) + 0.3 * float(n % 2)) / 6.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var side: Vector3 = Vector3(-dir.z, 0.0, dir.x) * 0.16
		var blade: PackedVector2Array = PackedVector2Array([Vector2(0.35, -0.1), Vector2(2.2 + 0.35 * float(n % 3), -0.1), Vector2(1.35, 0.35), Vector2(0.8, 1.15), Vector2(0.45, 2.3)])
		k.color(BARK_LIGHT if n % 2 == 0 else BARK).slab(blade, 0.3, Transform3D(Basis(dir, Vector3.UP, side.normalized()), Vector3.ZERO))
	k.color(MOSS).ball(Vector3(-0.4, 1.9, -0.28), Vector3(0.32, 0.75, 0.26), 6, 3)
	for f: Array in [[-0.05, 4.4, 0.05, -2.3, 6.4, 0.7, 0.24], [0.05, 4.9, 0.0, 2.2, 6.7, -0.5, 0.24], [0.0, 5.3, 0.0, 0.3, 6.9, 1.9, 0.2]]:
		k.color(BARK).limb(Vector3(f[0] as float, f[1] as float, f[2] as float), Vector3(f[3] as float, f[4] as float, f[5] as float), f[6] as float, 0.1, 4)
	_crown(k, Vector3(-2.4, 6.6, 0.8), Vector3(2.0, 1.15, 1.8), 12.0, LEAF_DARK, LEAF_MID, 0.7)
	_crown(k, Vector3(2.4, 6.9, -0.4), Vector3(2.1, 1.2, 1.9), 40.0, LEAF_DARK, LEAF_MID, 0.75)
	_crown(k, Vector3(0.3, 7.2, 2.0), Vector3(1.9, 1.05, 1.6), 70.0, LEAF_DARK, LEAF_MID, 0.75)
	_crown(k, Vector3(-0.2, 7.5, -1.6), Vector3(2.0, 1.1, 1.7), 25.0, LEAF_DARK, LEAF_MID, 0.8)
	_crown(k, Vector3(0.1, 8.5, 0.2), Vector3(2.3, 1.25, 2.1), 55.0, LEAF_MID, LEAF_LIGHT, 1.0)
	for f: Array in [[-3.3, 6.2, 1.2, 2.9], [-1.7, 6.0, 1.9, 3.6], [1.1, 6.4, 2.9, 3.0], [2.9, 6.3, 0.8, 3.7], [3.7, 6.5, -0.6, 2.4]]:
		var top: Vector3 = Vector3(f[0] as float, f[1] as float, f[2] as float)
		k.color(LEAF_YOUNG if (f[3] as float) > 3.0 else MOSS, MeshKit.Kind.TAIL).leaf(top, top + Vector3(0.1, -(f[3] as float), 0.0), 0.17, Vector3(0.2, 0.0, 1.0), 1.6)
	return k


## Broad tree: crooked trunk and three masses of leaves.
static func tree_broad() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(BARK).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.05, 0.6, 0.0), Vector3(-0.1, 2.0, 0.1), Vector3(0.1, 3.4, 0.0)]), PackedFloat32Array([0.55, 0.32, 0.25, 0.18]), 5)
	k.color(BARK_LIGHT).limb(Vector3(-0.05, 2.0, 0.05), Vector3(-1.0, 3.2, 0.3), 0.15, 0.08, 4)
	k.color(LEAF_DARK, MeshKit.Kind.TAIL).ball(Vector3(-1.1, 3.6, 0.3), Vector3(1.25, 0.95, 1.2), 6, 3, Vector3(0.0, 20.0, 8.0), 0.7)
	k.color(LEAF_MID, MeshKit.Kind.TAIL).ball(Vector3(0.75, 3.9, -0.35), Vector3(1.5, 1.15, 1.4), 7, 4, Vector3(0.0, 50.0, -6.0), 0.8)
	k.color(LEAF_LIGHT, MeshKit.Kind.TAIL).ball(Vector3(-0.1, 4.75, 0.2), Vector3(1.15, 0.85, 1.1), 6, 3, Vector3(0.0, 10.0, 0.0), 1.0)
	return k


## Tall tree with stacked crowns, for the back rows.
static func tree_tall() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(BARK).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.0, 0.7, 0.0), Vector3(0.1, 4.0, 0.0)]), PackedFloat32Array([0.6, 0.3, 0.2]), 5)
	k.color(LEAF_DARK, MeshKit.Kind.TAIL).ball(Vector3(0.0, 3.4, 0.0), Vector3(1.7, 0.8, 1.7), 6, 3, Vector3.ZERO, 0.5)
	k.color(LEAF_MID, MeshKit.Kind.TAIL).ball(Vector3(0.1, 4.6, 0.0), Vector3(1.35, 0.8, 1.35), 6, 3, Vector3(0.0, 25.0, 0.0), 0.8)
	k.color(LEAF_LIGHT, MeshKit.Kind.TAIL).ball(Vector3(0.1, 5.7, 0.0), Vector3(0.9, 0.8, 0.9), 6, 3, Vector3(0.0, 50.0, 0.0), 1.0)
	return k


## Palm: a leaning trunk and a star of long leaves.
static func palm() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(BARK_LIGHT).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.15, 1.6, 0.0), Vector3(0.5, 3.4, 0.0), Vector3(0.75, 4.6, 0.0)]), PackedFloat32Array([0.3, 0.2, 0.16, 0.14]), 4)
	var top: Vector3 = Vector3(0.75, 4.6, 0.0)
	for n: int in 9:
		var a: float = TAU * float(n) / 9.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var bend: Vector3 = top + dir * 1.15 + Vector3(0.0, 0.45, 0.0)
		k.color(LEAF_LIGHT if n % 2 == 0 else LEAF_MID, MeshKit.Kind.TAIL)
		k.leaf(top, bend, 0.5, Vector3.UP, 0.5)
		k.leaf(bend - dir * 0.35, top + dir * 2.3 + Vector3(0.0, -0.55, 0.0), 0.6, Vector3.UP, 1.0)
	k.color(Color(0.72, 0.42, 0.14)).ball(top + Vector3(0.0, -0.12, 0.0), Vector3(0.25, 0.2, 0.25), 6, 3)
	return k


## Low bush for the border of the clearing.
static func bush() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(LEAF_DARK, MeshKit.Kind.TAIL).ball(Vector3(-0.45, 0.35, 0.1), Vector3(0.65, 0.5, 0.6), 6, 3, Vector3.ZERO, 0.2)
	k.color(LEAF_MID, MeshKit.Kind.TAIL).ball(Vector3(0.4, 0.42, 0.0), Vector3(0.7, 0.6, 0.65), 6, 3, Vector3(0.0, 30.0, 0.0), 0.25)
	k.color(LEAF_LIGHT, MeshKit.Kind.TAIL).ball(Vector3(0.0, 0.62, -0.15), Vector3(0.45, 0.4, 0.45), 6, 3, Vector3.ZERO, 0.3)
	return k


## Big leaves of the undergrowth, only outside the clearing.
static func broad_leaves() -> MeshKit:
	var k: MeshKit = _kit()
	for n: int in 8:
		var a: float = TAU * (float(n) + 0.35 * float(n % 2)) / 8.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var high: float = 0.75 if n % 2 == 0 else 0.4
		k.color([LEAF_LIGHT, LEAF_MID, LEAF_YOUNG][n % 3] as Color, MeshKit.Kind.TAIL)
		k.leaf(Vector3(0.0, 0.05, 0.0), dir * 0.55 + Vector3(0.0, high, 0.0), 0.22, Vector3.UP, 0.25)
		k.leaf(dir * 0.42 + Vector3(0.0, high * 0.82, 0.0), dir * 1.15 + Vector3(0.0, high * 0.7, 0.0), 0.5, Vector3.UP, 0.4)
	return k


## Tuft of grass: thin blades.
static func grass() -> MeshKit:
	var k: MeshKit = _kit()
	for n: int in 6:
		var a: float = TAU * float(n) / 6.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color([LEAF_LIGHT, LEAF_MID, LEAF_YOUNG][n % 3] as Color, MeshKit.Kind.TAIL).leaf(dir * 0.05, dir * 0.24 + Vector3(0.0, 0.3 + 0.06 * float(n % 3), 0.0), 0.1, dir, 0.35)
	return k


## Fern: flat leaves around a point.
static func fern() -> MeshKit:
	var k: MeshKit = _kit()
	for n: int in 8:
		var a: float = TAU * float(n) / 8.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF_LIGHT if n % 2 == 0 else LEAF_MID, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.05, 0.0), dir * 0.6 + Vector3(0.0, 0.2, 0.0), 0.22, Vector3.UP, 0.2)
	return k


## Three small flowers on a cushion of leaves.
static func flowers(petal: Color, middle: Color) -> MeshKit:
	var k: MeshKit = _kit()
	for n: int in 4:
		var a: float = TAU * float(n) / 4.0 + 0.4
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF_MID if n % 2 == 0 else LEAF_LIGHT, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.02, 0.0), dir * 0.27 + Vector3(0.0, 0.08, 0.0), 0.13, Vector3.UP, 0.05)
	for f: Array in [[0.0, -0.05, 0.27, 0.115], [0.17, 0.08, 0.2, 0.095], [-0.14, 0.1, 0.16, 0.085]]:
		var top: Vector3 = Vector3(f[0] as float, f[2] as float, f[1] as float)
		var r: float = f[3] as float
		for n: int in 5:
			var a: float = TAU * float(n) / 5.0 + top.x * 9.0
			var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
			k.color(petal * (1.0 if n % 2 == 0 else 0.93), MeshKit.Kind.TAIL).leaf(top, top + dir * r + Vector3(0.0, r * 0.25, 0.0), r * 0.95, Vector3.UP, 0.25)
		k.color(middle, MeshKit.Kind.TAIL).cone(top + Vector3(0.0, -0.01, 0.0), top + Vector3(0.0, 0.045, 0.0), r * 0.4, 3, 0.25, 0.25)
	return k


## A family of mushrooms. The ones of the dark forest glow.
static func mushrooms(cap: Color, glowing: bool) -> MeshKit:
	var k: MeshKit = _kit()
	for f: Array in [[0.0, 0.0, 0.26, 0.15], [0.2, 0.1, 0.17, 0.11], [-0.12, 0.18, 0.13, 0.09]]:
		var x: float = f[0] as float
		var z: float = f[1] as float
		var h: float = f[2] as float
		var r: float = f[3] as float
		k.color(Color(0.86, 0.83, 0.7)).limb(Vector3(x, 0.0, z), Vector3(x, h, z), 0.035, 0.028, 3)
		k.color(cap, MeshKit.Kind.GLOW if glowing else MeshKit.Kind.BODY).tube(PackedVector3Array([Vector3(x, h - 0.03, z), Vector3(x, h + 0.04, z), Vector3(x, h + r * 0.62, z)]), PackedFloat32Array([r, r * 0.82, 0.0]), 6)
	return k


## Reeds of the banks of the brook.
static func reeds() -> MeshKit:
	var k: MeshKit = _kit()
	for n: int in 6:
		var a: float = TAU * float(n) / 6.0 + 0.3
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF_YOUNG if n % 3 == 0 else LEAF_LIGHT, MeshKit.Kind.TAIL).leaf(dir * 0.07, dir * 0.2 + Vector3(0.0, 0.42 + 0.07 * float(n % 3), 0.0), 0.075, dir, 0.4)
	return k


## Water lilies: round leaves that float and one white flower.
static func lilies() -> MeshKit:
	var k: MeshKit = _kit()
	for f: Array in [[0.0, 0.0, 0.2], [0.34, 0.14, 0.15], [0.1, 0.35, 0.12]]:
		var at: Vector3 = Vector3(f[0] as float, 0.022, f[1] as float)
		k.color(LEAF_LIGHT if (f[2] as float) > 0.18 else LEAF_YOUNG).tube(PackedVector3Array([at, at + Vector3(0.0, 0.008, 0.0)]), PackedFloat32Array([f[2] as float, 0.0]), 7)
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0
		k.color(Color(0.97, 0.95, 0.88)).leaf(Vector3(0.05, 0.04, 0.03), Vector3(0.05 + cos(a) * 0.1, 0.09, 0.03 + sin(a) * 0.1), 0.08, Vector3.UP)
	return k


## Rock that fills a circle of radius 1 and is 1 high (the arena scales it to its obstacle).
static func rock(seed_number: int) -> MeshKit:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_number
	var k: MeshKit = _kit()
	k.color(Color(0.13, 0.2, 0.12)).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.05, 0.0)]), PackedFloat32Array([1.14, 1.0]), 10)
	var turn: float = rng.randf() * 60.0
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.38, 0.0), Vector3(0.08, 0.76, 0.05), Vector3(0.1, 0.96, 0.05)]), PackedFloat32Array([1.0, 0.95, 0.68, 0.3]), 8, PackedFloat32Array(), true)
	k.color(STONE_DARK).ball(Vector3(-0.42, 0.3, 0.38), Vector3(0.5, 0.42, 0.45), 6, 4, Vector3(0.0, turn, 12.0))
	k.color(STONE_LIGHT).ball(Vector3(0.45, 0.26, -0.4), Vector3(0.44, 0.36, 0.42), 6, 4, Vector3(10.0, turn, 0.0))
	k.color(STONE_LIGHT).ball(Vector3(0.5, 0.36, 0.42), Vector3(0.34, 0.3, 0.3), 5, 4, Vector3(0.0, turn + 20.0, -14.0))
	# Moss: a cap on the top that runs down one side, and tufts at the foot.
	k.color(MOSS).ball(Vector3(-0.08 + rng.randf_range(-0.06, 0.06), 0.84, rng.randf_range(-0.06, 0.06)), Vector3(0.7, 0.24, 0.62), 8, 4, Vector3(0.0, turn, 8.0))
	k.color(MOSS_LIGHT).ball(Vector3(-0.2, 0.93, 0.08), Vector3(0.36, 0.12, 0.32), 7, 3)
	k.color(MOSS).ball(Vector3(-0.62, 0.55, -0.2), Vector3(0.26, 0.34, 0.32), 6, 3, Vector3(0.0, 0.0, 28.0))
	for n: int in 5:
		var a: float = TAU * (float(n) + rng.randf() * 0.5) / 5.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF_LIGHT if n % 2 == 0 else LEAF_MID, MeshKit.Kind.TAIL).leaf(dir * 0.86, dir * 1.1 + Vector3(0.0, 0.34, 0.0), 0.2, dir, 0.2)
	return k


## Small stone for the border of the clearing.
static func pebble() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, -0.05, 0.0), Vector3(0.05, 0.55, 0.0), Vector3(0.1, 0.8, 0.05)]), PackedFloat32Array([1.0, 0.75, 0.0]), 6)
	k.color(MOSS).ball(Vector3(0.0, 0.6, 0.05), Vector3(0.6, 0.24, 0.55), 5, 2)
	return k


## Flat stone to cross the brook, almost at the level of the water.
static func stepping_stone() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(STONE_DARK).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.05, 0.0)]), PackedFloat32Array([0.5, 0.46]), 8)
	k.color(STONE_LIGHT).tube(PackedVector3Array([Vector3(0.0, 0.05, 0.0), Vector3(0.0, 0.065, 0.0)]), PackedFloat32Array([0.46, 0.0]), 8)
	return k


## Fallen log: 2 long (X), 1 high and 1 deep (the arena scales it to its obstacle).
static func fallen_log() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(BARK_LIGHT).tube(PackedVector3Array([Vector3(-1.0, 0.48, 0.0), Vector3(-0.3, 0.5, 0.03), Vector3(0.4, 0.48, -0.02), Vector3(1.0, 0.5, 0.0)]), PackedFloat32Array([0.52, 0.47, 0.5, 0.46]), 8)
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.74, 0.58, 0.36)).tube(PackedVector3Array([Vector3(0.99 * side, 0.49, 0.0), Vector3(1.01 * side, 0.49, 0.0)]), PackedFloat32Array([0.44, 0.42]), 8, PackedFloat32Array(), true)
		k.color(BARK_LIGHT).tube(PackedVector3Array([Vector3(1.012 * side, 0.49, 0.0), Vector3(1.02 * side, 0.49, 0.0)]), PackedFloat32Array([0.2, 0.18]), 6, PackedFloat32Array(), true)
	k.color(BARK_LIGHT).limb(Vector3(0.35, 0.8, 0.0), Vector3(0.55, 1.35, 0.25), 0.16, 0.09, 5)
	k.color(MOSS).ball(Vector3(-0.42, 0.9, 0.0), Vector3(0.46, 0.15, 0.38), 8, 3)
	k.color(MOSS_LIGHT).ball(Vector3(-0.5, 0.97, 0.05), Vector3(0.24, 0.1, 0.22), 6, 3)
	k.color(MOSS).ball(Vector3(0.72, 0.9, -0.1), Vector3(0.2, 0.12, 0.28), 6, 3)
	for f: Array in [[-0.05, 0.36, 0.13], [0.12, 0.44, 0.1], [0.22, 0.32, 0.08]]:
		var at: Vector3 = Vector3(f[0] as float, 0.72, f[1] as float)
		k.color(Color(0.86, 0.42, 0.18)).tube(PackedVector3Array([at, at + Vector3(0.0, 0.08, 0.0), at + Vector3(0.0, 0.2, 0.0)]), PackedFloat32Array([f[2] as float, (f[2] as float) * 0.8, 0.0]), 6)
	return k


## Moss, grass and lianas over an old stone.
static func _overgrow(k: MeshKit, at: Vector3, radius: float, lianas: int) -> void:
	k.color(MOSS).ball(at, Vector3(radius, radius * 0.3, radius), 6, 3)
	for n: int in lianas:
		var a: float = PI * 0.5 + (float(n) - float(lianas - 1) * 0.5) * 0.7
		var top: Vector3 = at + Vector3(cos(a), 0.0, sin(a)) * radius * 0.95
		k.color(LEAF_LIGHT if n % 2 == 0 else LEAF_YOUNG, MeshKit.Kind.TAIL).leaf(top, top + Vector3(0.05, -0.8 - 0.35 * float((n * 2) % 3), 0.06), 0.2, Vector3(0.0, 0.0, 1.0), 0.25)


## Old column with its capital.
static func column() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(STONE_DARK).box(Vector3(0.0, 0.16, 0.0), Vector3(1.3, 0.4, 1.3), Vector3.ZERO, 0.92)
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, 0.3, 0.0), Vector3(0.0, 1.45, 0.0)]), PackedFloat32Array([0.46, 0.43]), 8)
	k.color(STONE_LIGHT).tube(PackedVector3Array([Vector3(0.05, 1.45, 0.0), Vector3(0.05, 2.6, 0.02)]), PackedFloat32Array([0.44, 0.41]), 8)
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, 2.6, 0.0), Vector3(-0.03, 3.5, 0.0)]), PackedFloat32Array([0.42, 0.4]), 8)
	k.color(STONE_LIGHT).box(Vector3(-0.03, 3.65, 0.0), Vector3(1.15, 0.34, 1.15), Vector3(0.0, 4.0, 1.5))
	_overgrow(k, Vector3(0.0, 3.84, 0.05), 0.5, 3)
	k.color(MOSS).ball(Vector3(0.35, 0.42, 0.35), Vector3(0.4, 0.2, 0.36), 6, 3)
	return k


## Broken column, with its other half on the ground.
static func column_broken() -> MeshKit:
	var k: MeshKit = _kit()
	k.color(STONE_DARK).box(Vector3(0.0, 0.16, 0.0), Vector3(1.3, 0.4, 1.3), Vector3.ZERO, 0.92)
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, 0.3, 0.0), Vector3(0.0, 1.3, 0.0), Vector3(0.12, 1.75, 0.05)]), PackedFloat32Array([0.46, 0.43, 0.2]), 8, PackedFloat32Array(), true)
	k.color(STONE_LIGHT).tube(PackedVector3Array([Vector3(0.95, 0.4, 0.5), Vector3(2.5, 0.38, 1.0)]), PackedFloat32Array([0.42, 0.4]), 8, PackedFloat32Array(), true)
	_overgrow(k, Vector3(0.02, 1.52, 0.0), 0.38, 2)
	k.color(MOSS).ball(Vector3(1.7, 0.75, 0.74), Vector3(0.6, 0.14, 0.3), 6, 3, Vector3(0.0, -18.0, 0.0))
	return k


## Gate of the ruins: two pillars, a lintel with the face of a jaguar, moss and lianas.
static func gate() -> MeshKit:
	var k: MeshKit = _kit()
	for side: float in [-1.0, 1.0]:
		k.color(STONE_DARK).box(Vector3(2.1 * side, 0.2, 0.0), Vector3(1.7, 0.5, 1.6), Vector3.ZERO, 0.94)
		k.color(STONE).box(Vector3(2.1 * side, 1.15, 0.0), Vector3(1.25, 1.45, 1.2), Vector3(0.0, 2.0 * side, 0.0), 0.97)
		k.color(STONE_LIGHT).box(Vector3(2.08 * side, 2.55, 0.02), Vector3(1.18, 1.4, 1.12), Vector3(0.0, -2.0 * side, 0.0), 0.96)
		k.color(STONE_DARK).box(Vector3(2.1 * side, 2.0, 0.62), Vector3(0.7, 0.16, 0.12))
		k.color(MOSS).ball(Vector3(2.5 * side, 0.55, 0.6), Vector3(0.5, 0.24, 0.4), 6, 3)
	k.color(STONE).box(Vector3(0.0, 3.55, 0.0), Vector3(6.0, 0.75, 1.35), Vector3(0.0, 0.0, -1.2), 0.97)
	k.color(STONE_LIGHT).box(Vector3(0.0, 4.3, 0.0), Vector3(2.5, 1.1, 1.15), Vector3(0.0, 0.0, -1.2), 0.86)
	# The jaguar: ears, eyes that still shine, nose and teeth.
	for side: float in [-1.0, 1.0]:
		k.color(STONE).cone(Vector3(0.8 * side, 4.75, 0.1), Vector3(0.95 * side, 5.35, 0.1), 0.36, 4)
		k.color(GLOW, MeshKit.Kind.GLOW).box(Vector3(0.52 * side, 4.42, 0.58), Vector3(0.4, 0.15, 0.1), Vector3(0.0, 0.0, 14.0 * side))
		k.color(STONE_LIGHT).cone(Vector3(0.26 * side, 3.98, 0.66), Vector3(0.26 * side, 3.66, 0.72), 0.1, 4)
	k.color(STONE_DARK).box(Vector3(0.0, 4.14, 0.6), Vector3(0.42, 0.26, 0.16), Vector3.ZERO, 0.7)
	_overgrow(k, Vector3(-1.9, 3.98, 0.15), 0.75, 4)
	_overgrow(k, Vector3(2.2, 3.95, 0.1), 0.6, 3)
	k.color(MOSS_LIGHT).ball(Vector3(0.1, 4.9, 0.0), Vector3(0.8, 0.16, 0.45), 6, 3)
	return k


## Piece of an old wall, in steps.
static func wall() -> MeshKit:
	var k: MeshKit = _kit()
	for f: Array in [[-1.7, 0.4, 1.5, 0.9, 0], [-0.1, 0.42, 1.55, 0.95, 1], [1.5, 0.38, 1.5, 0.85, 2], [-1.0, 1.25, 1.6, 0.8, 1], [0.62, 1.28, 1.5, 0.85, 0], [-1.45, 2.0, 1.2, 0.72, 2]]:
		var tone: Color = [STONE, STONE_LIGHT, STONE_DARK][f[4] as int] as Color
		k.color(tone).box(Vector3(f[0] as float, f[1] as float, 0.0), Vector3((f[2] as float), f[3] as float, 0.85), Vector3(0.0, 3.0 * float((f[4] as int) - 1), 0.0), 0.97)
	_overgrow(k, Vector3(-1.45, 2.4, 0.05), 0.5, 3)
	_overgrow(k, Vector3(0.75, 1.74, 0.05), 0.55, 3)
	k.color(MOSS).ball(Vector3(1.7, 0.82, 0.0), Vector3(0.55, 0.16, 0.4), 6, 3)
	return k


## Guardian of stone: a frog, like the green amulets of the Amazon (muiraquitã).
static func idol() -> MeshKit:
	var k: MeshKit = _kit()
	var jade: Color = Color(0.36, 0.52, 0.4)
	k.color(STONE_DARK).box(Vector3(0.0, 0.3, 0.0), Vector3(2.2, 0.7, 2.0), Vector3.ZERO, 0.9)
	k.color(jade).ball(Vector3(0.0, 1.35, -0.1), Vector3(0.95, 0.85, 0.9), 8, 5)
	k.color(jade * 1.1).ball(Vector3(0.0, 1.95, 0.35), Vector3(0.8, 0.48, 0.62), 8, 4)
	for side: float in [-1.0, 1.0]:
		k.color(jade * 1.1).ball(Vector3(0.46 * side, 2.32, 0.38), Vector3(0.28, 0.28, 0.28), 6, 4)
		k.color(GLOW, MeshKit.Kind.GLOW).ball(Vector3(0.5 * side, 2.36, 0.6), Vector3(0.13, 0.13, 0.08), 6, 3)
		k.color(jade * 0.85).ball(Vector3(0.92 * side, 0.95, 0.15), Vector3(0.4, 0.42, 0.72), 6, 4)
		k.color(jade).limb(Vector3(0.55 * side, 1.35, 0.6), Vector3(0.6 * side, 0.66, 0.95), 0.2, 0.17, 5)
	k.color(jade * 0.6).box(Vector3(0.0, 1.86, 0.93), Vector3(0.95, 0.07, 0.1))
	_overgrow(k, Vector3(-0.3, 2.12, -0.35), 0.55, 0)
	k.color(MOSS).ball(Vector3(0.8, 0.66, 0.8), Vector3(0.45, 0.14, 0.4), 6, 3)
	return k
