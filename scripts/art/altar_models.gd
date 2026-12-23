class_name AltarModels
extends RefCounted
## The Altares da Mata and the baú, made of primitives (see MeshKit). About 2 m tall; kinds
## GLOW and FLAME make their own light.

const STONE: Color = Color(0.54, 0.55, 0.51)
const STONE_DARK: Color = Color(0.36, 0.38, 0.36)
const MOSS: Color = Color(0.29, 0.44, 0.18)
const GOLD: Color = Color(1.0, 0.82, 0.3)
const WOOD: Color = Color(0.5, 0.32, 0.2)


static func _base(k: MeshKit, stone: Color) -> MeshKit:
	k.ground_shadow(1.3, 10)
	k.color(stone).tube(PackedVector3Array([Vector3(0.0, -0.05, 0.0), Vector3(0.0, 0.28, 0.0)]), PackedFloat32Array([1.15, 1.05]), 8, PackedFloat32Array(), true)
	k.color(stone * 1.12).tube(PackedVector3Array([Vector3(0.0, 0.28, 0.0), Vector3(0.0, 0.5, 0.0)]), PackedFloat32Array([0.8, 0.72]), 8, PackedFloat32Array(), true)
	return k


## Altar de Luz: a mossy column with a golden sun crystal over it.
static func light() -> MeshKit:
	var k: MeshKit = _base(MeshKit.new(), STONE)
	k.color(STONE).tube(PackedVector3Array([Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.7, 0.0), Vector3(0.0, 1.2, 0.0), Vector3(0.0, 1.35, 0.0)]), PackedFloat32Array([0.5, 0.36, 0.36, 0.55]), 6, PackedFloat32Array(), true)
	k.color(MOSS).ball(Vector3(0.5, 0.52, 0.45), Vector3(0.34, 0.14, 0.3), 6, 3)
	k.color(MOSS).ball(Vector3(-0.7, 0.3, 0.3), Vector3(0.3, 0.12, 0.26), 6, 3)
	k.color(GOLD, MeshKit.Kind.GLOW).cone(Vector3(0.0, 1.95, 0.0), Vector3(0.0, 2.5, 0.0), 0.34, 6)
	k.color(GOLD, MeshKit.Kind.GLOW).cone(Vector3(0.0, 1.95, 0.0), Vector3(0.0, 1.5, 0.0), 0.34, 6)
	for n: int in 6:
		var a: float = TAU * float(n) / 6.0
		var d: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(Color(1.0, 0.94, 0.6), MeshKit.Kind.GLOW).cone(d * 0.52 + Vector3(0.0, 1.95, 0.0), d * 0.82 + Vector3(0.0, 1.95, 0.0), 0.08, 4)
	return k


## Altar do Desafio: crossed bordunas over a brazier.
static func challenge() -> MeshKit:
	var k: MeshKit = _base(MeshKit.new(), Color(0.52, 0.47, 0.42))
	k.color(Color(0.32, 0.28, 0.25)).tube(PackedVector3Array([Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.75, 0.0), Vector3(0.0, 1.05, 0.0)]), PackedFloat32Array([0.26, 0.4, 0.62]), 8)
	for side: float in [-1.0, 1.0]:
		k.color(WOOD).limb(Vector3(0.75 * side, 0.4, 0.1), Vector3(-0.72 * side, 2.1, 0.1), 0.09, 0.17, 5)
		k.color(Color(0.9, 0.2, 0.15)).ball(Vector3(-0.8 * side, 2.2, 0.1), Vector3(0.24, 0.24, 0.24), 6, 4)
		k.color(Color(0.98, 0.9, 0.75)).cone(Vector3(-0.8 * side, 2.38, 0.1), Vector3(-0.98 * side, 2.68, 0.1), 0.08, 4)
	k.color(Color(1.0, 0.45, 0.15)).flame(Vector3(0.0, 1.0, 0.0), Vector3(0.05, 2.0, 0.0), 0.42, 6)
	k.color(Color(1.0, 0.8, 0.3)).flame(Vector3(0.0, 1.0, 0.1), Vector3(-0.03, 1.6, 0.1), 0.25, 5)
	return k


## Baú do Malasartes: a crooked chest full of gold with his patched hat on top.
static func chest() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.25, 10)
	k.color(WOOD).box(Vector3(0.0, 0.42, 0.0), Vector3(1.7, 0.84, 1.05), Vector3(0.0, 8.0, 0.0), 1.06)
	k.color(GOLD).box(Vector3(0.0, 0.42, 0.0), Vector3(0.22, 0.9, 1.12), Vector3(0.0, 8.0, 0.0), 1.06)
	k.color(GOLD, MeshKit.Kind.GLOW).ball(Vector3(0.0, 0.86, 0.05), Vector3(0.7, 0.22, 0.4), 8, 4)
	k.color(WOOD * 1.15).box(Vector3(-0.05, 1.22, -0.42), Vector3(1.75, 0.34, 0.95), Vector3(-52.0, 8.0, 0.0), 0.8)
	k.color(GOLD).box(Vector3(-0.05, 1.23, -0.41), Vector3(0.22, 0.38, 0.98), Vector3(-52.0, 8.0, 0.0), 0.8)
	# The hat, thrown on the corner of the lid.
	k.color(Color(0.78, 0.62, 0.3)).tube(PackedVector3Array([Vector3(0.62, 1.62, -0.55), Vector3(0.64, 1.68, -0.55)]), PackedFloat32Array([0.5, 0.48]), 9, PackedFloat32Array(), true)
	k.color(Color(0.72, 0.56, 0.26)).tube(PackedVector3Array([Vector3(0.64, 1.68, -0.55), Vector3(0.7, 2.02, -0.55), Vector3(0.72, 2.1, -0.55)]), PackedFloat32Array([0.3, 0.24, 0.1]), 8, PackedFloat32Array(), true)
	k.color(Color(0.85, 0.2, 0.2)).tube(PackedVector3Array([Vector3(0.65, 1.7, -0.55), Vector3(0.67, 1.8, -0.55)]), PackedFloat32Array([0.32, 0.31]), 8)
	return k


## Altar Corrompido: a broken stone eaten by purple crystals.
static func corrupted() -> MeshKit:
	var k: MeshKit = _base(MeshKit.new(), STONE_DARK)
	var crystal: Color = Color(0.8, 0.25, 1.0)
	k.color(STONE_DARK).tube(PackedVector3Array([Vector3(0.0, 0.5, 0.0), Vector3(0.12, 1.0, 0.0), Vector3(-0.08, 1.5, 0.05)]), PackedFloat32Array([0.5, 0.4, 0.22]), 5, PackedFloat32Array(), true)
	for c: Array in [[0.0, 2.45, 0.05, 0.26, 0.0, 1.35], [0.75, 1.65, 0.2, 0.2, 0.4, 0.55], [-0.7, 1.8, -0.15, 0.22, -0.4, 0.6], [0.2, 1.35, 0.75, 0.17, 0.15, 0.5], [-0.25, 1.25, -0.8, 0.17, -0.15, 0.45]]:
		k.color(crystal, MeshKit.Kind.GLOW).cone(Vector3(c[4] as float, c[5] as float, (c[2] as float) * 0.5), Vector3(c[0] as float, c[1] as float, c[2] as float), c[3] as float, 5)
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0 + 0.4
		k.color(Color(0.3, 0.16, 0.36)).cone(Vector3(cos(a), 0.2, sin(a)) * 0.95, Vector3(cos(a) * 1.35, 0.75, sin(a) * 1.35), 0.13, 4)
	return k
