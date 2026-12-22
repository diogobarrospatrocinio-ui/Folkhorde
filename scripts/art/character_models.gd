class_name CharacterModels
extends RefCounted
## Guardian, bosses and cauldron, made of primitives (see MeshKit). Unique nodes, drawn with
## prop.gdshader; no skeletons: the walk, the wind and the flames are in the shader.

const SKIN: Color = Color(0.74, 0.46, 0.28)
const HAIR: Color = Color(0.13, 0.1, 0.12)
const CYAN: Color = Color(0.25, 0.95, 1.0)
const WHITE: Color = Color(0.95, 1.0, 1.0)
const RED: Color = Color(0.95, 0.15, 0.1)
const WOOD: Color = Color(0.42, 0.27, 0.15)
const BONE: Color = Color(1.0, 0.96, 0.82)
const EYE: Color = Color(1.0, 0.85, 0.2)


## Iberê: a young man with a headdress of glowing feathers and a staff of light.
static func guardian() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.5, 10)
	for side: float in [-1.0, 1.0]:
		k.color(SKIN, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.12 * side, 0.82, 0.0), Vector3(0.14 * side, 0.45, -0.03), Vector3(0.14 * side, 0.06, 0.02)]),
			PackedFloat32Array([0.12, 0.085, 0.07]), 6, PackedFloat32Array([0.0, 0.5 * side, side]))
		k.color(SKIN, MeshKit.Kind.LEG).box(Vector3(0.14 * side, 0.05, -0.06), Vector3(0.14, 0.1, 0.3), Vector3.ZERO, 0.7, side)
		k.color(WHITE, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.14 * side, 0.24, 0.0), Vector3(0.14 * side, 0.31, 0.0)]), PackedFloat32Array([0.095, 0.1]), 6, PackedFloat32Array([0.7 * side, 0.65 * side]))
	k.color(SKIN).tube(PackedVector3Array([Vector3(0.0, 0.76, 0.0), Vector3(0.0, 0.98, 0.0), Vector3(0.0, 1.22, 0.0), Vector3(0.0, 1.36, 0.0)]), PackedFloat32Array([0.18, 0.175, 0.23, 0.09]), 8)
	# Skirt of feathers and belt.
	for n: int in 9:
		var a: float = TAU * float(n) / 9.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(RED if n % 2 == 0 else WHITE, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.9, 0.0) + dir * 0.17, Vector3(0.0, 0.5, 0.0) + dir * 0.33, 0.17, dir, 0.5)
	k.color(BONE).tube(PackedVector3Array([Vector3(0.0, 0.86, 0.0), Vector3(0.0, 0.94, 0.0)]), PackedFloat32Array([0.2, 0.195]), 8)
	# Necklace and body paint.
	k.color(CYAN, MeshKit.Kind.GLOW).ball(Vector3(0.0, 1.16, -0.225), Vector3(0.06, 0.07, 0.03), 5, 3)
	k.color(RED).box(Vector3(0.0, 1.05, -0.17), Vector3(0.3, 0.035, 0.06))
	# Left arm swings, right arm holds the staff.
	k.color(SKIN, MeshKit.Kind.WING).tube(PackedVector3Array([Vector3(-0.23, 1.25, 0.0), Vector3(-0.36, 1.02, 0.0), Vector3(-0.36, 0.8, -0.08)]), PackedFloat32Array([0.08, 0.065, 0.06]), 5, PackedFloat32Array([0.0, 0.5, 1.0]))
	k.color(SKIN).tube(PackedVector3Array([Vector3(0.23, 1.25, 0.0), Vector3(0.4, 1.06, -0.04), Vector3(0.47, 1.1, -0.26)]), PackedFloat32Array([0.08, 0.065, 0.065]), 5)
	for side: float in [-1.0, 1.0]:
		k.color(WHITE).ball(Vector3(0.24 * side, 1.26, 0.0), Vector3(0.1, 0.07, 0.1), 6, 3)
	k.color(WOOD).tube(PackedVector3Array([Vector3(0.48, 0.02, -0.26), Vector3(0.46, 1.0, -0.28), Vector3(0.48, 1.86, -0.26)]), PackedFloat32Array([0.03, 0.04, 0.045]), 5)
	k.color(WHITE, MeshKit.Kind.GLOW).ball(Vector3(0.48, 2.04, -0.26), Vector3(0.13, 0.19, 0.13), 6, 4)
	for n: int in 3:
		var a: float = TAU * float(n) / 3.0 + 0.4
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(CYAN, MeshKit.Kind.TAIL).leaf(Vector3(0.48, 1.84, -0.26), Vector3(0.48, 1.58, -0.26) + dir * 0.2, 0.1, dir, 0.6)
	# Head.
	k.color(SKIN).ball(Vector3(0.0, 1.52, -0.01), Vector3(0.19, 0.21, 0.19), 8, 5)
	k.color(HAIR).ball(Vector3(0.0, 1.57, 0.045), Vector3(0.21, 0.2, 0.19), 8, 5)
	k.color(RED).box(Vector3(0.0, 1.5, -0.175), Vector3(0.27, 0.045, 0.05))
	for side: float in [-1.0, 1.0]:
		k.color(HAIR).ball(Vector3(0.075 * side, 1.55, -0.185), Vector3(0.035, 0.045, 0.03), 5, 3)
	# Headdress: a band and two rings of glowing feathers, longer at the back.
	k.color(RED).tube(PackedVector3Array([Vector3(0.0, 1.62, 0.02), Vector3(0.0, 1.7, 0.02)]), PackedFloat32Array([0.23, 0.225]), 8)
	for n: int in 13:
		var a: float = TAU * float(n) / 13.0 + PI * 0.5
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var back: float = 0.75 + 0.45 * maxf(dir.z, 0.0)
		k.color(CYAN if n % 2 == 0 else WHITE, MeshKit.Kind.GLOW)
		k.leaf(Vector3(0.0, 1.66, 0.02) + dir * 0.17, Vector3(0.0, 1.66 + 0.4 * back, 0.02) + dir * (0.3 + 0.32 * back), 0.2, (Vector3.UP * 0.7 - dir * 0.7).normalized())
	for n: int in 7:
		var a: float = PI * (0.12 + 0.76 * float(n) / 6.0)
		var dir: Vector3 = Vector3(cos(a), sin(a), 0.35)
		k.color(RED if n % 2 == 0 else CYAN, MeshKit.Kind.GLOW).leaf(Vector3(0.0, 1.66, 0.1), Vector3(0.0, 1.68, 0.12) + dir * 0.52, 0.15, Vector3(0.0, 0.4, -1.0).normalized())
	return k


## Jaci: a huntress with a moon crescent over the head, long hair and a glowing bow. Same
## height as Iberê; the silhouette (bow, hair, crescent) tells them apart.
static func jaci() -> MeshKit:
	var skin: Color = Color(0.62, 0.38, 0.25)
	var moon: Color = Color(0.8, 0.9, 1.0)
	var violet: Color = Color(0.6, 0.5, 1.0)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.5, 10)
	for side: float in [-1.0, 1.0]:
		k.color(skin, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.11 * side, 0.82, 0.0), Vector3(0.13 * side, 0.45, -0.03), Vector3(0.13 * side, 0.06, 0.02)]),
			PackedFloat32Array([0.115, 0.08, 0.065]), 6, PackedFloat32Array([0.0, 0.5 * side, side]))
		k.color(WHITE, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.13 * side, 0.06, 0.0), Vector3(0.13 * side, 0.36, -0.01)]), PackedFloat32Array([0.09, 0.1]), 6, PackedFloat32Array([side, 0.6 * side]))
		k.color(WHITE, MeshKit.Kind.LEG).box(Vector3(0.13 * side, 0.05, -0.06), Vector3(0.13, 0.1, 0.28), Vector3.ZERO, 0.7, side)
	k.color(violet).tube(PackedVector3Array([Vector3(0.0, 0.76, 0.0), Vector3(0.0, 0.96, 0.0), Vector3(0.0, 1.2, 0.0), Vector3(0.0, 1.35, 0.0)]), PackedFloat32Array([0.19, 0.15, 0.2, 0.08]), 8)
	for n: int in 8:
		var a: float = TAU * float(n) / 8.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(WHITE if n % 2 == 0 else violet, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.92, 0.0) + dir * 0.15, Vector3(0.0, 0.52, 0.0) + dir * 0.34, 0.2, dir, 0.5)
	# Necklace of the moon.
	k.color(moon, MeshKit.Kind.GLOW).ball(Vector3(0.0, 1.16, -0.19), Vector3(0.07, 0.07, 0.03), 6, 3)
	# Right arm drawn back, left arm holding the bow.
	k.color(skin).tube(PackedVector3Array([Vector3(0.21, 1.24, 0.0), Vector3(0.42, 1.2, 0.12), Vector3(0.22, 1.2, -0.12)]), PackedFloat32Array([0.075, 0.06, 0.055]), 5)
	k.color(skin).tube(PackedVector3Array([Vector3(-0.21, 1.24, 0.0), Vector3(-0.36, 1.2, -0.24), Vector3(-0.44, 1.2, -0.5)]), PackedFloat32Array([0.075, 0.06, 0.055]), 5)
	var bow: PackedVector3Array = PackedVector3Array()
	var girth: PackedFloat32Array = PackedFloat32Array()
	for n: int in 9:
		var t: float = float(n) / 4.0 - 1.0
		bow.append(Vector3(-0.44, 1.2 + 0.78 * t, -0.56 + 0.34 * t * t))
		girth.append(0.055 - 0.035 * absf(t))
	k.color(moon, MeshKit.Kind.GLOW).tube(bow, girth, 5)
	k.color(WHITE).limb(Vector3(-0.44, 1.98, -0.22), Vector3(-0.44, 0.42, -0.22), 0.012, 0.012, 3)
	k.color(CYAN, MeshKit.Kind.GLOW).limb(Vector3(-0.4, 1.2, -0.12), Vector3(-0.46, 1.2, -0.95), 0.025, 0.02, 4)
	k.color(WHITE, MeshKit.Kind.GLOW).cone(Vector3(-0.46, 1.2, -0.92), Vector3(-0.47, 1.2, -1.12), 0.06, 4)
	# Quiver on the back.
	k.color(WOOD).limb(Vector3(0.16, 0.92, 0.2), Vector3(-0.12, 1.38, 0.24), 0.08, 0.09, 6)
	for n: int in 3:
		k.color(CYAN, MeshKit.Kind.GLOW).cone(Vector3(-0.08 - 0.05 * float(n), 1.38, 0.24), Vector3(-0.14 - 0.06 * float(n), 1.6, 0.27), 0.04, 3)
	# Head, long hair and the paint of the moon on the face.
	k.color(skin).ball(Vector3(0.0, 1.52, -0.01), Vector3(0.18, 0.2, 0.18), 8, 5)
	k.color(HAIR).ball(Vector3(0.0, 1.57, 0.045), Vector3(0.2, 0.2, 0.18), 8, 5)
	k.color(HAIR, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 1.62, 0.15), Vector3(0.0, 1.3, 0.3), Vector3(0.0, 0.98, 0.36), Vector3(0.0, 0.66, 0.44)]), PackedFloat32Array([0.16, 0.17, 0.13, 0.02]), 6, PackedFloat32Array([0.0, 0.25, 0.6, 1.0]))
	k.color(WHITE).box(Vector3(0.0, 1.47, -0.17), Vector3(0.24, 0.035, 0.05))
	for side: float in [-1.0, 1.0]:
		k.color(HAIR).ball(Vector3(0.07 * side, 1.54, -0.175), Vector3(0.033, 0.042, 0.03), 5, 3)
	# Crescent over the head, seen from above and from the front.
	var arc: PackedVector3Array = PackedVector3Array()
	var width: PackedFloat32Array = PackedFloat32Array()
	for n: int in 11:
		var t: float = float(n) / 5.0 - 1.0
		var a: float = PI * 1.5 + t * 2.2
		arc.append(Vector3(cos(a) * 0.36, 2.02 + sin(a) * 0.3, 0.06 - 0.1 * absf(t)))
		width.append(0.105 * (1.0 - t * t) + 0.006)
	k.color(moon, MeshKit.Kind.GLOW).tube(arc, width, 6)
	for n: int in 5:
		var a: float = PI * (0.2 + 0.15 * float(n))
		k.color(violet if n % 2 == 0 else WHITE, MeshKit.Kind.TAIL).leaf(Vector3(cos(a) * 0.12, 1.66, 0.14), Vector3(cos(a) * 0.42, 1.7 + sin(a) * 0.12, 0.42), 0.13, Vector3.UP, 0.7)
	return k


## Lobisomem: a hunched werewolf, all shoulders, claws and mane.
static func lobisomem() -> MeshKit:
	var fur: Color = Color(0.46, 0.3, 0.62)
	var dark: Color = Color(0.29, 0.17, 0.44)
	var light: Color = Color(0.72, 0.56, 0.82)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.5, 12)
	for side: float in [-1.0, 1.0]:
		k.color(fur, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.42 * side, 1.6, 0.2), Vector3(0.6 * side, 0.95, -0.15), Vector3(0.6 * side, 0.42, 0.32), Vector3(0.6 * side, 0.1, 0.05)]),
			PackedFloat32Array([0.42, 0.32, 0.17, 0.2]), 7, PackedFloat32Array([0.0, 0.4 * side, 0.7 * side, side]))
		k.color(dark, MeshKit.Kind.LEG).box(Vector3(0.6 * side, 0.12, -0.2), Vector3(0.44, 0.24, 0.75), Vector3.ZERO, 0.7, side)
		# Long arms with claws.
		k.color(fur, MeshKit.Kind.WING).tube(PackedVector3Array([Vector3(0.72 * side, 2.75, -0.25), Vector3(1.3 * side, 2.05, -0.2), Vector3(1.22 * side, 1.15, -0.72)]),
			PackedFloat32Array([0.4, 0.28, 0.24]), 7, PackedFloat32Array([0.0, 0.5 * side, side]))
		k.color(dark, MeshKit.Kind.WING).ball(Vector3(1.2 * side, 1.02, -0.8), Vector3(0.3, 0.24, 0.32), 7, 4, Vector3.ZERO, side)
		for n: int in 3:
			var x: float = (1.05 + 0.15 * float(n)) * side
			k.color(BONE, MeshKit.Kind.WING).limb(Vector3(x, 0.95, -1.02), Vector3(x, 0.68, -1.3), 0.07, 0.0, 4, side, side)
			k.color(BONE, MeshKit.Kind.LEG).limb(Vector3((0.45 + 0.15 * float(n)) * side, 0.1, -0.54), Vector3((0.45 + 0.15 * float(n)) * side, 0.02, -0.74), 0.06, 0.0, 4, side, side)
		k.color(dark).cone(Vector3(0.27 * side, 3.45, -0.75), Vector3(0.42 * side, 4.1, -0.6), 0.19, 4)
		k.color(Color(0.95, 0.3, 0.7)).cone(Vector3(0.28 * side, 3.48, -0.82), Vector3(0.39 * side, 3.92, -0.7), 0.1, 3)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.21 * side, 3.33, -1.27), Vector3(0.115, 0.09, 0.09), 6, 4)
	k.color(fur).tube(PackedVector3Array([Vector3(0.0, 1.45, 0.25), Vector3(0.0, 1.95, 0.05), Vector3(0.0, 2.6, -0.15), Vector3(0.0, 3.05, -0.45)]), PackedFloat32Array([0.5, 0.58, 0.92, 0.5]), 9)
	k.color(light).ball(Vector3(0.0, 2.35, -0.72), Vector3(0.55, 0.62, 0.35), 8, 5)
	k.color(fur).ball(Vector3(0.0, 3.2, -0.85), Vector3(0.48, 0.44, 0.52), 8, 5)
	k.color(light).box(Vector3(0.0, 3.1, -1.42), Vector3(0.42, 0.26, 0.66), Vector3.ZERO, 0.75)
	k.color(dark).box(Vector3(0.0, 2.86, -1.3), Vector3(0.34, 0.12, 0.56), Vector3(12.0, 0.0, 0.0))
	k.color(HAIR).ball(Vector3(0.0, 3.21, -1.76), Vector3(0.1, 0.08, 0.08), 5, 3)
	for n: int in 6:
		var x: float = -0.16 + 0.064 * float(n)
		k.color(BONE).cone(Vector3(x, 3.0, -1.68), Vector3(x, 2.88, -1.69), 0.035, 3)
	# Mane: spikes from the head down the back.
	for f: Array in [[0.0, 3.5, -0.6, 0.0, 4.05, 0.1, 0.3], [0.3, 3.35, -0.45, 0.62, 3.75, 0.2, 0.28], [-0.3, 3.35, -0.45, -0.62, 3.75, 0.2, 0.28], [0.0, 3.2, -0.1, 0.0, 3.6, 0.65, 0.32],
			[0.4, 2.95, 0.1, 0.75, 3.2, 0.7, 0.28], [-0.4, 2.95, 0.1, -0.75, 3.2, 0.7, 0.28], [0.0, 2.7, 0.35, 0.0, 2.95, 0.98, 0.3], [0.0, 2.2, 0.45, 0.0, 2.35, 0.95, 0.24]]:
		k.color(dark).cone(Vector3(f[0] as float, f[1] as float, f[2] as float), Vector3(f[3] as float, f[4] as float, f[5] as float), f[6] as float, 5)
	k.color(fur, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 1.6, 0.6), Vector3(0.0, 1.4, 1.1), Vector3(0.0, 1.6, 1.6), Vector3(0.0, 2.0, 1.9)]), PackedFloat32Array([0.16, 0.24, 0.26, 0.0]), 6, PackedFloat32Array([0.0, 0.3, 0.7, 1.0]))
	return k


## Boitatá, the head: a serpent skull wrapped in fire.
static func boitata_head() -> MeshKit:
	var skin: Color = Color(0.85, 0.12, 0.55)
	var dark: Color = Color(0.42, 0.05, 0.4)
	var fire: Color = Color(1.0, 0.3, 0.55)
	var k: MeshKit = MeshKit.new()
	k.color(skin).ball(Vector3(0.0, 1.05, 0.1), Vector3(1.0, 0.72, 1.1), 10, 6)
	k.color(skin).box(Vector3(0.0, 1.02, -1.15), Vector3(1.15, 0.5, 1.5), Vector3(4.0, 0.0, 0.0), 0.72)
	k.color(dark).box(Vector3(0.0, 0.5, -1.0), Vector3(0.95, 0.24, 1.45), Vector3(14.0, 0.0, 0.0), 0.9)
	k.color(Color(1.0, 0.75, 0.3), MeshKit.Kind.GLOW).box(Vector3(0.0, 0.72, -0.95), Vector3(0.8, 0.12, 1.3))
	for side: float in [-1.0, 1.0]:
		k.color(BONE).cone(Vector3(0.4 * side, 0.8, -1.72), Vector3(0.38 * side, 0.2, -1.78), 0.12, 5)
		k.color(BONE).cone(Vector3(0.44 * side, 0.8, -1.25), Vector3(0.44 * side, 0.45, -1.28), 0.08, 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.58 * side, 1.4, -0.62), Vector3(0.25, 0.22, 0.25), 7, 4)
		k.color(dark).ball(Vector3(0.6 * side, 1.52, -0.45), Vector3(0.34, 0.2, 0.38), 6, 4)
		k.color(fire).flame(Vector3(0.7 * side, 1.4, 0.2), Vector3(1.35 * side, 2.3, 0.9), 0.32, 6)
		k.color(fire).flame(Vector3(0.9 * side, 1.0, 0.3), Vector3(1.75 * side, 1.35, 1.0), 0.28, 6)
		k.color(fire).flame(Vector3(0.35 * side, 1.65, 0.1), Vector3(0.6 * side, 2.75, 0.6), 0.32, 6)
	k.color(Color(1.0, 0.8, 0.4)).flame(Vector3(0.0, 1.65, -0.1), Vector3(0.0, 3.0, 0.45), 0.36, 6)
	k.color(fire).flame(Vector3(0.0, 1.5, 0.6), Vector3(0.0, 2.35, 1.4), 0.34, 6)
	return k


## Boitatá, one ring of the body (radius 1, looks along -Z).
static func boitata_segment() -> MeshKit:
	var skin: Color = Color(0.85, 0.12, 0.55)
	var k: MeshKit = MeshKit.new()
	k.color(skin).ball(Vector3.ZERO, Vector3(0.98, 0.9, 1.25), 8, 5)
	k.color(Color(1.0, 0.6, 0.35), MeshKit.Kind.GLOW).ball(Vector3(0.0, 0.24, 0.0), Vector3(0.55, 0.76, 0.7), 6, 4)
	k.color(Color(1.0, 0.3, 0.55)).flame(Vector3(0.0, 0.7, -0.1), Vector3(0.0, 1.9, 0.8), 0.36, 5)
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.42, 0.05, 0.4)).cone(Vector3(0.75 * side, 0.3, 0.0), Vector3(1.45 * side, 0.55, 0.55), 0.3, 4)
	return k


## Cuca: the witch with the head of an alligator, blond hair and a crooked hat.
static func cuca() -> MeshKit:
	var skin: Color = Color(0.4, 0.72, 0.28)
	var belly: Color = Color(0.72, 0.8, 0.4)
	var robe: Color = Color(0.5, 0.16, 0.66)
	var trim: Color = Color(0.95, 0.2, 0.75)
	var hair: Color = Color(1.0, 0.82, 0.25)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.5, 12)
	k.color(robe).tube(PackedVector3Array([Vector3(0.0, 0.05, 0.05), Vector3(0.0, 0.9, 0.05), Vector3(0.0, 1.8, 0.0), Vector3(0.0, 2.5, -0.05), Vector3(0.0, 2.75, -0.05)]), PackedFloat32Array([1.35, 1.0, 0.68, 0.72, 0.4]), 10)
	for n: int in 10:
		var a: float = TAU * (float(n) + 0.5) / 10.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(trim, MeshKit.Kind.TAIL).leaf(Vector3(0.0, 0.5, 0.05) + dir * 1.12, Vector3(0.0, 0.02, 0.05) + dir * 1.55, 0.6, (dir + Vector3.UP * 0.5).normalized(), 0.3)
	k.color(trim).tube(PackedVector3Array([Vector3(0.0, 1.72, 0.0), Vector3(0.0, 1.9, 0.0)]), PackedFloat32Array([0.74, 0.72]), 10)
	k.color(EYE, MeshKit.Kind.GLOW).box(Vector3(0.0, 1.81, -0.72), Vector3(0.26, 0.24, 0.1))
	for side: float in [-1.0, 1.0]:
		# Wide sleeves and clawed hands in the air.
		k.color(robe, MeshKit.Kind.WING).tube(PackedVector3Array([Vector3(0.5 * side, 2.45, -0.05), Vector3(1.05 * side, 2.1, -0.35), Vector3(1.35 * side, 2.35, -0.75)]), PackedFloat32Array([0.28, 0.3, 0.42]), 7, PackedFloat32Array([0.0, 0.4 * side, 0.6 * side]))
		k.color(skin, MeshKit.Kind.WING).ball(Vector3(1.42 * side, 2.48, -0.92), Vector3(0.2, 0.2, 0.22), 6, 4, Vector3.ZERO, 0.7 * side)
		for n: int in 3:
			var spread: float = (float(n) - 1.0) * 0.16
			k.color(BONE, MeshKit.Kind.WING).limb(Vector3((1.44 + spread) * side, 2.55, -1.08), Vector3((1.5 + spread * 2.2) * side, 2.6, -1.52 + 0.08 * absf(float(n) - 1.0)), 0.07, 0.0, 4, 0.7 * side, 0.7 * side)
		# Eyes on top of the head, like an alligator.
		k.color(skin).ball(Vector3(0.32 * side, 3.5, -0.62), Vector3(0.27, 0.24, 0.27), 7, 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.34 * side, 3.57, -0.79), Vector3(0.2, 0.2, 0.16), 6, 4)
		k.color(HAIR).box(Vector3(0.34 * side, 3.6, -0.94), Vector3(0.06, 0.24, 0.06), Vector3(-25.0, 0.0, 0.0))
		# Hair: heavy blond locks.
		for f: Array in [[0.45, 3.5, 0.05, 0.95, 2.85, 0.15, 0.95, 2.1, 0.0, 0.3], [0.3, 3.5, 0.35, 0.6, 2.8, 0.75, 0.65, 1.9, 0.85, 0.34]]:
			k.color(hair, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3((f[0] as float) * side, f[1] as float, f[2] as float), Vector3((f[3] as float) * side, f[4] as float, f[5] as float), Vector3((f[6] as float) * side, f[7] as float, f[8] as float)]),
				PackedFloat32Array([f[9] as float, (f[9] as float) * 1.1, 0.0]), 6, PackedFloat32Array([0.0, 0.3, 1.0]))
	k.color(hair).ball(Vector3(0.0, 3.4, 0.2), Vector3(0.68, 0.5, 0.55), 8, 5)
	k.color(hair, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 3.4, 0.45), Vector3(0.0, 2.7, 0.95), Vector3(0.0, 1.7, 1.0)]), PackedFloat32Array([0.4, 0.42, 0.0]), 6, PackedFloat32Array([0.0, 0.3, 1.0]))
	k.color(skin).ball(Vector3(0.0, 3.15, -0.25), Vector3(0.58, 0.46, 0.55), 9, 5)
	k.color(skin).box(Vector3(0.0, 3.14, -1.12), Vector3(0.72, 0.28, 1.35), Vector3(-5.0, 0.0, 0.0), 0.7)
	# Bony plates along the snout.
	for n: int in 3:
		for side: float in [-1.0, 1.0]:
			k.color(skin * 0.8).ball(Vector3(0.15 * side, 3.26 - 0.03 * float(n), -0.95 - 0.24 * float(n)), Vector3(0.08, 0.07, 0.1), 4, 3)
	k.color(belly).box(Vector3(0.0, 2.84, -0.98), Vector3(0.6, 0.18, 1.15), Vector3(12.0, 0.0, 0.0), 0.9)
	for n: int in 5:
		for side: float in [-1.0, 1.0]:
			var z: float = -0.75 - 0.23 * float(n)
			k.color(BONE).cone(Vector3(0.31 * side, 3.02, z), Vector3(0.32 * side, 2.86, z), 0.055, 3)
	for side: float in [-1.0, 1.0]:
		k.color(HAIR).ball(Vector3(0.14 * side, 3.32, -1.7), Vector3(0.06, 0.05, 0.07), 4, 3)
	# Crooked hat.
	k.color(robe).tube(PackedVector3Array([Vector3(0.0, 3.72, 0.3), Vector3(0.0, 3.8, 0.32)]), PackedFloat32Array([0.9, 0.84]), 12, PackedFloat32Array(), true)
	k.color(robe).tube(PackedVector3Array([Vector3(0.0, 3.78, 0.32), Vector3(0.05, 4.4, 0.42), Vector3(0.22, 4.85, 0.62), Vector3(0.55, 5.05, 0.95)]), PackedFloat32Array([0.6, 0.42, 0.22, 0.0]), 9)
	k.color(trim).tube(PackedVector3Array([Vector3(0.0, 3.8, 0.32), Vector3(0.01, 4.0, 0.34)]), PackedFloat32Array([0.63, 0.56]), 9)
	k.color(EYE, MeshKit.Kind.GLOW).box(Vector3(0.0, 3.92, -0.25), Vector3(0.24, 0.22, 0.12), Vector3(-10.0, 0.0, 0.0))
	# Alligator tail.
	k.color(skin, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 0.5, 0.9), Vector3(0.1, 0.35, 1.7), Vector3(0.35, 0.25, 2.4), Vector3(0.8, 0.2, 2.9)]), PackedFloat32Array([0.42, 0.32, 0.18, 0.0]), 7, PackedFloat32Array([0.0, 0.3, 0.7, 1.0]))
	for n: int in 4:
		var u: float = float(n) / 3.0
		k.color(robe, MeshKit.Kind.TAIL).cone(Vector3(0.3 * u * u, 0.82 - 0.35 * u, 1.15 + 1.1 * u), Vector3(0.3 * u * u, 1.15 - 0.45 * u, 1.3 + 1.1 * u), 0.16, 4, 0.7 * u, 0.7 * u)
	return k


## The iron pot of a cauldron (radius 1).
static func cauldron_pot() -> MeshKit:
	var iron: Color = Color(0.32, 0.27, 0.4)
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(1.15, 10)
	k.color(iron).tube(PackedVector3Array([Vector3(0.0, 0.3, 0.0), Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.95, 0.0), Vector3(0.0, 1.45, 0.0), Vector3(0.0, 1.62, 0.0)]), PackedFloat32Array([0.45, 0.8, 1.0, 0.86, 0.78]), 10, PackedFloat32Array(), true)
	k.color(Color(0.36, 0.3, 0.46)).tube(PackedVector3Array([Vector3(0.0, 1.55, 0.0), Vector3(0.0, 1.74, 0.0)]), PackedFloat32Array([0.92, 0.95]), 10)
	for n: int in 3:
		var a: float = TAU * float(n) / 3.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(iron).limb(dir * 0.6 + Vector3(0.0, 0.55, 0.0), dir * 0.85, 0.14, 0.09, 5)
	for side: float in [-1.0, 1.0]:
		k.color(Color(0.36, 0.3, 0.46)).tube(PackedVector3Array([Vector3(0.9 * side, 1.4, -0.22), Vector3(1.2 * side, 1.3, 0.0), Vector3(0.9 * side, 1.4, 0.22)]), PackedFloat32Array([0.07, 0.07, 0.07]), 4)
	return k


## What burns while a cauldron is lit: the brew, its bubbles and the fire below.
static func cauldron_brew() -> MeshKit:
	var brew: Color = Color(0.8, 0.2, 1.0)
	var k: MeshKit = MeshKit.new()
	k.color(brew, MeshKit.Kind.GLOW).tube(PackedVector3Array([Vector3(0.0, 1.5, 0.0), Vector3(0.0, 1.7, 0.0)]), PackedFloat32Array([0.8, 0.86]), 10, PackedFloat32Array(), true)
	for f: Array in [[0.3, 0.2, 0.2], [-0.35, -0.1, 0.16], [0.05, -0.4, 0.13], [-0.1, 0.42, 0.18]]:
		k.color(Color(1.0, 0.65, 1.0), MeshKit.Kind.GLOW).ball(Vector3(f[0] as float, 1.74, f[1] as float), Vector3.ONE * (f[2] as float), 6, 4)
	k.color(brew)
	k.flame(Vector3(0.0, 1.7, 0.0), Vector3(0.1, 2.5, 0.0), 0.28, 5)
	k.flame(Vector3(0.35, 1.7, 0.1), Vector3(0.45, 2.2, 0.1), 0.18, 5)
	k.flame(Vector3(-0.35, 1.7, -0.1), Vector3(-0.42, 2.25, -0.1), 0.18, 5)
	for n: int in 5:
		var a: float = TAU * float(n) / 5.0
		k.color(Color(1.0, 0.25, 0.75)).flame(Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.5), Vector3(cos(a) * 0.8, 0.75, sin(a) * 0.8), 0.18, 5)
	return k
