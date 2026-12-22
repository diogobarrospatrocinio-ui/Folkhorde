class_name PropModels
extends RefCounted
## Scenery of the clearing, made of primitives (see MeshKit). Drawn with MultiMesh.
## Kind TAIL = moved by the wind (weight 0 at the root, 1 at the top).

const BARK: Color = Color(0.4, 0.3, 0.28)
const LEAF_DARK: Color = Color(0.1, 0.34, 0.29)
const LEAF_MID: Color = Color(0.15, 0.45, 0.34)
const LEAF_LIGHT: Color = Color(0.25, 0.58, 0.38)
const STONE: Color = Color(0.48, 0.52, 0.6)
const MOSS: Color = Color(0.24, 0.55, 0.34)
const GLOW: Color = Color(0.3, 0.95, 0.85)


## Broad tree: crooked trunk and three masses of leaves.
static func tree_broad() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.color(BARK).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.05, 0.6, 0.0), Vector3(-0.1, 2.0, 0.1), Vector3(0.1, 3.4, 0.0)]), PackedFloat32Array([0.55, 0.32, 0.25, 0.18]), 5)
	k.color(BARK).limb(Vector3(-0.05, 2.0, 0.05), Vector3(-1.0, 3.2, 0.3), 0.15, 0.08, 4)
	k.color(LEAF_DARK, MeshKit.Kind.TAIL).ball(Vector3(-1.1, 3.6, 0.3), Vector3(1.25, 0.95, 1.2), 6, 3, Vector3(0.0, 20.0, 8.0), 0.7)
	k.color(LEAF_MID, MeshKit.Kind.TAIL).ball(Vector3(0.75, 3.9, -0.35), Vector3(1.5, 1.15, 1.4), 6, 3, Vector3(0.0, 50.0, -6.0), 0.8)
	k.color(LEAF_LIGHT, MeshKit.Kind.TAIL).ball(Vector3(-0.1, 4.75, 0.2), Vector3(1.15, 0.85, 1.1), 6, 3, Vector3(0.0, 10.0, 0.0), 1.0)
	return k


## Tall tree with stacked crowns, for the back rows.
static func tree_tall() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.color(BARK).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.0, 0.7, 0.0), Vector3(0.1, 4.0, 0.0)]), PackedFloat32Array([0.6, 0.3, 0.2]), 5)
	k.color(LEAF_DARK, MeshKit.Kind.TAIL).ball(Vector3(0.0, 3.4, 0.0), Vector3(1.7, 0.8, 1.7), 6, 3, Vector3.ZERO, 0.5)
	k.color(LEAF_MID, MeshKit.Kind.TAIL).ball(Vector3(0.1, 4.6, 0.0), Vector3(1.35, 0.8, 1.35), 6, 3, Vector3(0.0, 25.0, 0.0), 0.8)
	k.color(LEAF_LIGHT, MeshKit.Kind.TAIL).ball(Vector3(0.1, 5.7, 0.0), Vector3(0.9, 0.8, 0.9), 6, 3, Vector3(0.0, 50.0, 0.0), 1.0)
	return k


## Palm: a leaning trunk and a star of long leaves.
static func palm() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.color(Color(0.48, 0.38, 0.32)).tube(PackedVector3Array([Vector3(0.0, -0.1, 0.0), Vector3(0.15, 1.6, 0.0), Vector3(0.5, 3.4, 0.0), Vector3(0.75, 4.6, 0.0)]), PackedFloat32Array([0.3, 0.2, 0.16, 0.14]), 4)
	var top: Vector3 = Vector3(0.75, 4.6, 0.0)
	for n: int in 9:
		var a: float = TAU * float(n) / 9.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var bend: Vector3 = top + dir * 1.15 + Vector3(0.0, 0.45, 0.0)
		k.color(LEAF_LIGHT if n % 2 == 0 else LEAF_MID, MeshKit.Kind.TAIL)
		k.leaf(top, bend, 0.5, Vector3.UP, 0.5)
		k.leaf(bend - dir * 0.35, top + dir * 2.3 + Vector3(0.0, -0.55, 0.0), 0.6, Vector3.UP, 1.0)
	k.color(Color(0.5, 0.2, 0.5)).ball(top + Vector3(0.0, -0.12, 0.0), Vector3(0.25, 0.2, 0.25), 6, 3)
	return k


## Low bush for the border of the clearing.
static func bush() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.color(LEAF_DARK, MeshKit.Kind.TAIL).ball(Vector3(-0.45, 0.35, 0.1), Vector3(0.65, 0.5, 0.6), 6, 3, Vector3.ZERO, 0.2)
	k.color(LEAF_MID, MeshKit.Kind.TAIL).ball(Vector3(0.4, 0.42, 0.0), Vector3(0.7, 0.6, 0.65), 6, 3, Vector3(0.0, 30.0, 0.0), 0.25)
	k.color(LEAF_LIGHT, MeshKit.Kind.TAIL).ball(Vector3(0.0, 0.62, -0.15), Vector3(0.45, 0.4, 0.45), 6, 3, Vector3.ZERO, 0.3)
	return k


## Tuft of grass: thin blades.
static func grass() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF_MID if n % 2 == 0 else LEAF_LIGHT, MeshKit.Kind.TAIL).leaf(dir * 0.05, dir * 0.24 + Vector3(0.0, 0.36 + 0.06 * float(n % 3), 0.0), 0.1, dir, 0.35)
	return k


## Fern: flat leaves around a point.
static func fern() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	for n: int in 7:
		var a: float = TAU * float(n) / 7.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF_MID if n % 2 == 0 else LEAF_DARK, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.05, 0.0), dir * 0.6 + Vector3(0.0, 0.22, 0.0), 0.24, Vector3.UP, 0.2)
	return k


## Mushrooms that glow in the night.
static func mushrooms() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	for f: Array in [[0.0, 0.0, 0.3, 0.15], [0.2, 0.1, 0.2, 0.11], [-0.12, 0.18, 0.16, 0.09]]:
		var x: float = f[0] as float
		var z: float = f[1] as float
		var h: float = f[2] as float
		var r: float = f[3] as float
		k.color(Color(0.75, 0.8, 0.8)).limb(Vector3(x, 0.0, z), Vector3(x, h, z), 0.03, 0.025, 4)
		k.color(GLOW, MeshKit.Kind.GLOW).tube(PackedVector3Array([Vector3(x, h - 0.03, z), Vector3(x, h + 0.04, z), Vector3(x, h + r * 0.7, z)]), PackedFloat32Array([r, r * 0.8, 0.0]), 6)
	return k


## Rock that fills a circle of radius 1 and is 1 high (the arena scales it to its obstacle).
static func rock(seed_number: int) -> MeshKit:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_number
	var k: MeshKit = MeshKit.new()
	k.color(Color(0.1, 0.2, 0.22)).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.05, 0.0)]), PackedFloat32Array([1.14, 1.0]), 10)
	var turn: float = rng.randf() * 60.0
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.38, 0.0), Vector3(0.08, 0.76, 0.05), Vector3(0.1, 0.96, 0.05)]), PackedFloat32Array([1.0, 0.95, 0.68, 0.3]), 7, PackedFloat32Array(), true)
	k.color(STONE * 0.8).ball(Vector3(-0.42, 0.3, 0.38), Vector3(0.5, 0.42, 0.45), 6, 4, Vector3(0.0, turn, 12.0))
	k.color(STONE * 1.15).ball(Vector3(0.45, 0.26, -0.4), Vector3(0.44, 0.36, 0.42), 6, 4, Vector3(10.0, turn, 0.0))
	k.color(MOSS).ball(Vector3(0.05 + rng.randf_range(-0.1, 0.1), 0.86, rng.randf_range(-0.1, 0.1)), Vector3(0.5, 0.15, 0.42), 7, 3)
	return k


## Small stone for the border of the clearing.
static func pebble() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.color(STONE * 0.85).tube(PackedVector3Array([Vector3(0.0, -0.05, 0.0), Vector3(0.05, 0.55, 0.0), Vector3(0.1, 0.8, 0.05)]), PackedFloat32Array([1.0, 0.75, 0.0]), 6)
	return k


## Fallen log: 2 long (X), 1 high and 1 deep (the arena scales it to its obstacle).
static func fallen_log() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.color(Color(0.5, 0.35, 0.27)).tube(PackedVector3Array([Vector3(-1.0, 0.48, 0.0), Vector3(-0.3, 0.5, 0.03), Vector3(0.4, 0.48, -0.02), Vector3(1.0, 0.5, 0.0)]), PackedFloat32Array([0.52, 0.47, 0.5, 0.46]), 8)
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.72, 0.55, 0.36)).tube(PackedVector3Array([Vector3(0.99 * side, 0.49, 0.0), Vector3(1.01 * side, 0.49, 0.0)]), PackedFloat32Array([0.44, 0.42]), 8, PackedFloat32Array(), true)
	k.color(Color(0.5, 0.35, 0.27)).limb(Vector3(0.35, 0.8, 0.0), Vector3(0.55, 1.35, 0.25), 0.16, 0.09, 5)
	k.color(MOSS).ball(Vector3(-0.4, 0.9, 0.0), Vector3(0.42, 0.14, 0.34), 7, 3)
	for f: Array in [[-0.55, 0.35], [-0.35, 0.42]]:
		k.color(GLOW, MeshKit.Kind.GLOW).tube(PackedVector3Array([Vector3(f[0] as float, 0.72, f[1] as float), Vector3(f[0] as float, 0.8, f[1] as float), Vector3(f[0] as float, 0.9, f[1] as float)]), PackedFloat32Array([0.1, 0.08, 0.0]), 5)
	return k
