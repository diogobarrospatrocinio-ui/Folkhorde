class_name UnitModels
extends RefCounted
## The six creatures of the folklore, made of primitives (see MeshKit). One mesh per type,
## with the veteran crown already inside: the shader hides it below level 2 (leaves) and 3
## (flower), so veterans cost no extra draw call.

const LEAF: Color = Color(0.35, 0.85, 0.3)
const PETAL: Color = Color(1.0, 0.97, 0.75)
const CAP_RED: Color = Color(0.95, 0.08, 0.08)
const FIRE: Color = Color(1.0, 0.42, 0.05)
const FIRE_CORE: Color = Color(1.0, 0.85, 0.3)
const EYE: Color = Color(0.05, 0.03, 0.03)


## [param simple] = the light version of the Low quality (Settings.quality).
static func build(id: StringName, simple: bool = false) -> MeshKit:
	MeshKit.simple = simple
	var kit: MeshKit = _build(id)
	MeshKit.simple = false
	return kit.drop_underside() if kit != null else null


static func _build(id: StringName) -> MeshKit:
	match id:
		&"sapo":
			return sapo()
		&"morcego":
			return morcego()
		&"onca":
			return onca()
		&"saci":
			return saci()
		&"curupira":
			return curupira()
		&"mula":
			return mula()
	return null


## Sapo-Cururu: a wide, chunky toad with big eyes on top.
static func sapo() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.44)
	k.team(0.95).ball(Vector3(0.0, 0.25, 0.06), Vector3(0.4, 0.25, 0.4), 9, 5)
	k.team(1.12).ball(Vector3(0.0, 0.29, -0.26), Vector3(0.34, 0.17, 0.24), 8, 4)
	# Wide mouth.
	k.team(0.3).box(Vector3(0.0, 0.235, -0.41), Vector3(0.44, 0.035, 0.16), Vector3.ZERO, 0.9)
	for side: float in [-1.0, 1.0]:
		k.team(1.25).ball(Vector3(0.2 * side, 0.45, -0.26), Vector3(0.115, 0.115, 0.115), 6, 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.225 * side, 0.485, -0.325), Vector3(0.075, 0.085, 0.07), 6, 2)
		# Folded back legs and big feet.
		k.team(0.8).ball(Vector3(0.38 * side, 0.17, 0.2), Vector3(0.13, 0.15, 0.24), 6, 3, Vector3(0.0, 18.0 * side, 0.0))
		k.team(0.7).box(Vector3(0.43 * side, 0.035, 0.06), Vector3(0.18, 0.07, 0.26), Vector3(0.0, -25.0 * side, 0.0), 0.7)
		k.team(0.8).limb(Vector3(0.28 * side, 0.2, -0.22), Vector3(0.36 * side, 0.02, -0.38), 0.07, 0.08, 4)
	# Warts.
	for wart: Vector3 in [] if MeshKit.simple else [Vector3(0.12, 0.47, 0.1), Vector3(-0.14, 0.45, 0.2), Vector3(0.02, 0.44, 0.29), Vector3(-0.2, 0.43, 0.02), Vector3(0.24, 0.39, 0.22)]:
		k.team(0.55).cone(wart, wart * 1.0 + Vector3(0.0, 0.07, 0.0), 0.065, 5)
	_crown(k, Vector3(0.0, 0.5, 0.0), 0.2)
	return k


## Morcego-Vampiro: small body, wide wings that flap in the shader.
static func morcego() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.34)
	k.team(0.85).ball(Vector3(0.0, 0.3, 0.05), Vector3(0.17, 0.17, 0.26), 7, 5)
	k.team(1.05).ball(Vector3(0.0, 0.4, -0.22), Vector3(0.16, 0.15, 0.15), 7, 4)
	for side: float in [-1.0, 1.0]:
		k.team(1.1).cone(Vector3(0.1 * side, 0.48, -0.2), Vector3(0.18 * side, 0.74, -0.17), 0.085, 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.075 * side, 0.44, -0.345), Vector3(0.05, 0.055, 0.04), 5, 2)
		if not MeshKit.simple:
			k.color(Color(1.0, 1.0, 0.95)).cone(Vector3(0.04 * side, 0.33, -0.34), Vector3(0.04 * side, 0.23, -0.35), 0.022, 3)
		# Membrane: a scalloped plate lying flat, wing bones on top.
		var at: Transform3D = Transform3D(Basis(Vector3(side, 0.0, 0.0), Vector3(0.0, 0.0, -1.0), Vector3(0.0, side, 0.0)), Vector3(0.1 * side, 0.34, 0.0))
		var shape: PackedVector2Array = PackedVector2Array([Vector2(0.0, 0.14), Vector2(0.36, 0.3), Vector2(0.78, 0.12), Vector2(0.72, -0.14), Vector2(0.5, -0.06), Vector2(0.44, -0.3), Vector2(0.24, -0.14), Vector2(0.0, -0.26)])
		if side < 0.0:
			shape.reverse()
		var weights: PackedFloat32Array = PackedFloat32Array()
		for p: Vector2 in shape:
			weights.append(clampf(p.x / 0.78, 0.0, 1.0))
		k.team(0.62, MeshKit.Kind.WING).slab(shape, 0.03, at, weights)
		if not MeshKit.simple:
			k.team(1.2, MeshKit.Kind.WING).tube(PackedVector3Array([Vector3(0.1 * side, 0.36, -0.13), Vector3(0.46 * side, 0.375, -0.3), Vector3(0.9 * side, 0.36, -0.12)]),
				PackedFloat32Array([0.045, 0.035, 0.0]), 4, PackedFloat32Array([0.0, 0.46, 1.0]))
	_crown(k, Vector3(0.0, 0.53, -0.2), 0.15)
	return k


## Onça-Pintada: a low, long cat with dark rosettes.
static func onca() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.5)
	k.team(1.0).tube(PackedVector3Array([Vector3(0.0, 0.42, 0.5), Vector3(0.0, 0.44, 0.38), Vector3(0.0, 0.43, 0.05), Vector3(0.0, 0.48, -0.3), Vector3(0.0, 0.52, -0.44)]),
		PackedFloat32Array([0.1, 0.2, 0.2, 0.24, 0.14]), 7)
	k.team(1.12).ball(Vector3(0.0, 0.6, -0.56), Vector3(0.2, 0.18, 0.2), 8, 4)
	k.team(1.5).box(Vector3(0.0, 0.54, -0.74), Vector3(0.17, 0.12, 0.14), Vector3.ZERO, 0.8)
	k.color(EYE).box(Vector3(0.0, 0.595, -0.81), Vector3(0.08, 0.04, 0.03))
	for side: float in [-1.0, 1.0]:
		k.team(0.8).cone(Vector3(0.13 * side, 0.7, -0.52), Vector3(0.18 * side, 0.86, -0.49), 0.075, 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.1 * side, 0.65, -0.72), Vector3(0.05, 0.05, 0.04), 5, 2)
		for front: float in [-1.0, 1.0]:
			# Diagonal legs move together.
			var w: float = side * front
			var z: float = 0.32 * front - 0.02
			k.team(0.92, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.15 * side, 0.42, z), Vector3(0.17 * side, 0.18, z + 0.02), Vector3(0.17 * side, 0.0, z - 0.03)]),
				PackedFloat32Array([0.1, 0.07, 0.085]), 4, PackedFloat32Array([0.0, 0.5 * w, w]))
	k.team(1.0, MeshKit.Kind.TAIL).tube(PackedVector3Array([Vector3(0.0, 0.46, 0.46), Vector3(0.0, 0.5, 0.7), Vector3(0.0, 0.68, 0.84), Vector3(0.0, 0.82, 0.8)]),
		PackedFloat32Array([0.06, 0.05, 0.05, 0.06]), 5, PackedFloat32Array([0.0, 0.4, 0.8, 1.0]))
	k.team(0.25, MeshKit.Kind.TAIL).ball(Vector3(0.0, 0.84, 0.79), Vector3(0.075, 0.075, 0.075), 5, 3, Vector3.ZERO, 1.0)
	# Rosettes: flat dark spots just above the fur.
	var spots: Array[Vector3] = [Vector3(0.08, 0.66, -0.28), Vector3(-0.1, 0.65, -0.18), Vector3(0.07, 0.625, -0.06), Vector3(-0.08, 0.62, 0.08), Vector3(0.09, 0.625, 0.16), Vector3(-0.06, 0.635, 0.28), Vector3(0.07, 0.62, 0.36),
			Vector3(0.185, 0.54, 0.02), Vector3(-0.185, 0.54, -0.04), Vector3(0.19, 0.53, 0.27), Vector3(-0.19, 0.53, 0.2), Vector3(0.21, 0.58, -0.2), Vector3(-0.21, 0.58, -0.32)]
	for n: int in (5 if MeshKit.simple else spots.size()):
		var spot: Vector3 = spots[n]
		var out: Vector3 = Vector3(spot.x, spot.y - 0.44, 0.0).normalized()
		k.team(0.18).cone(spot - out * 0.02, spot + out * 0.025, 0.06, 5)
	_crown(k, Vector3(0.0, 0.76, -0.55), 0.18)
	return k


## Saci: red cap, pipe and only one leg.
static func saci() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.32)
	# The leg, right in the middle.
	k.team(0.8).tube(PackedVector3Array([Vector3(0.0, 0.42, 0.0), Vector3(0.0, 0.2, -0.03), Vector3(0.0, 0.03, 0.02)]), PackedFloat32Array([0.1, 0.075, 0.075]), 6)
	k.team(0.7).box(Vector3(0.0, 0.045, -0.08), Vector3(0.17, 0.09, 0.3), Vector3.ZERO, 0.75)
	k.color(CAP_RED, MeshKit.Kind.BODY, 0.85).tube(PackedVector3Array([Vector3(0.0, 0.36, 0.0), Vector3(0.0, 0.52, 0.0)]), PackedFloat32Array([0.17, 0.155]), 7)
	k.team(0.95).tube(PackedVector3Array([Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.66, 0.0), Vector3(0.0, 0.76, 0.0)]), PackedFloat32Array([0.14, 0.185, 0.1]), 7)
	k.team(1.05).ball(Vector3(0.0, 0.92, -0.02), Vector3(0.19, 0.19, 0.19), 8, 5)
	for side: float in [-1.0, 1.0]:
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.08 * side, 0.94, -0.185), Vector3(0.05, 0.055, 0.04), 5, 2)
		if not MeshKit.simple:
			k.team(0.95).ball(Vector3(0.19 * side, 0.91, 0.0), Vector3(0.04, 0.06, 0.05), 4, 3)
	# One hand on the hip, the other in the air.
	k.team(0.9).tube(PackedVector3Array([Vector3(0.17, 0.68, 0.0), Vector3(0.34, 0.56, 0.02), Vector3(0.2, 0.46, -0.03)]), PackedFloat32Array([0.065, 0.055, 0.05]), 5)
	k.team(0.9).tube(PackedVector3Array([Vector3(-0.17, 0.68, 0.0), Vector3(-0.34, 0.74, -0.05), Vector3(-0.4, 0.95, -0.08)]), PackedFloat32Array([0.065, 0.055, 0.06]), 5)
	# Pipe with a glowing ember.
	if not MeshKit.simple:
		k.color(Color(0.35, 0.2, 0.1)).limb(Vector3(0.05, 0.84, -0.18), Vector3(0.09, 0.8, -0.36), 0.02, 0.02, 4)
		k.color(Color(0.35, 0.2, 0.1)).limb(Vector3(0.09, 0.78, -0.37), Vector3(0.09, 0.88, -0.37), 0.045, 0.05, 5)
		k.color(FIRE_CORE, MeshKit.Kind.GLOW).cone(Vector3(0.09, 0.87, -0.37), Vector3(0.09, 0.92, -0.37), 0.04, 4)
	# The famous cap, folded back.
	k.color(CAP_RED, MeshKit.Kind.BODY, 1.0).tube(PackedVector3Array([Vector3(0.0, 0.97, 0.0), Vector3(0.0, 1.03, 0.0), Vector3(0.0, 1.2, 0.05), Vector3(0.0, 1.28, 0.2), Vector3(0.0, 1.2, 0.34)]),
		PackedFloat32Array([0.225, 0.225, 0.15, 0.09, 0.0]), 8)
	_crown(k, Vector3(0.0, 1.05, 0.0), 0.24)
	return k


## Curupira: hair of fire and feet turned backwards.
static func curupira() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.34)
	for side: float in [-1.0, 1.0]:
		k.team(0.85, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.09 * side, 0.4, 0.0), Vector3(0.12 * side, 0.22, -0.03), Vector3(0.12 * side, 0.05, 0.0)]),
			PackedFloat32Array([0.085, 0.07, 0.06]), 4, PackedFloat32Array([0.0, 0.5 * side, side]))
		# Big feet pointing to its back.
		k.team(1.25, MeshKit.Kind.LEG).box(Vector3(0.13 * side, 0.05, 0.14), Vector3(0.17, 0.1, 0.4), Vector3(0.0, 8.0 * side, 0.0), 0.75, side)
		k.team(0.95).tube(PackedVector3Array([Vector3(0.16 * side, 0.6, 0.0), Vector3(0.31 * side, 0.45, -0.05), Vector3(0.28 * side, 0.32, -0.16)]), PackedFloat32Array([0.06, 0.05, 0.055]), 4)
		k.color(EYE, MeshKit.Kind.EYE).ball(Vector3(0.085 * side, 0.8, -0.18), Vector3(0.055, 0.06, 0.04), 5, 2)
		k.team(1.1).cone(Vector3(0.17 * side, 0.78, 0.0), Vector3(0.32 * side, 0.86, 0.03), 0.06, 4)
	k.team(1.0).tube(PackedVector3Array([Vector3(0.0, 0.36, 0.0), Vector3(0.0, 0.52, 0.0), Vector3(0.0, 0.68, 0.0)]), PackedFloat32Array([0.15, 0.17, 0.09]), 7)
	# Skirt of leaves.
	for n: int in 6:
		var a: float = TAU * float(n) / 6.0
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(LEAF * 0.7, MeshKit.Kind.BODY, 0.8).leaf(Vector3(0.0, 0.42, 0.0) + dir * 0.13, Vector3(0.0, 0.24, 0.0) + dir * 0.23, 0.14, dir)
	k.team(1.1).ball(Vector3(0.0, 0.78, 0.0), Vector3(0.18, 0.17, 0.18), 8, 5)
	# Hair of fire: a mane of flames swept back.
	k.color(FIRE, MeshKit.Kind.FLAME)
	for f: Array in [[0.0, 0.02, 0.0, 1.32, 0.1, 0.13], [0.13, 0.04, 0.2, 1.2, 0.12, 0.1], [-0.13, 0.04, -0.2, 1.2, 0.12, 0.1], [0.08, 0.13, 0.12, 1.12, 0.32, 0.1], [-0.08, 0.13, -0.12, 1.12, 0.32, 0.1], [0.0, 0.16, 0.0, 0.98, 0.42, 0.1]]:
		k.flame(Vector3(f[0] as float, 0.86, f[1] as float), Vector3(f[2] as float, f[3] as float, f[4] as float), f[5] as float)
	k.color(FIRE_CORE, MeshKit.Kind.FLAME).flame(Vector3(0.0, 0.9, -0.09), Vector3(0.0, 1.2, -0.08), 0.09)
	_crown(k, Vector3(0.0, 0.9, 0.0), 0.24)
	return k


## Mula sem Cabeça: a mule with flames where the head should be.
static func mula() -> MeshKit:
	var k: MeshKit = MeshKit.new()
	k.ground_shadow(0.52)
	k.team(0.9).tube(PackedVector3Array([Vector3(0.0, 0.74, 0.56), Vector3(0.0, 0.76, 0.42), Vector3(0.0, 0.72, 0.05), Vector3(0.0, 0.76, -0.32), Vector3(0.0, 0.8, -0.46)]),
		PackedFloat32Array([0.14, 0.26, 0.25, 0.27, 0.16]), 8)
	k.team(1.0).tube(PackedVector3Array([Vector3(0.0, 0.82, -0.34), Vector3(0.0, 1.02, -0.52), Vector3(0.0, 1.14, -0.6)]), PackedFloat32Array([0.19, 0.13, 0.12]), 7)
	for side: float in [-1.0, 1.0]:
		for front: float in [-1.0, 1.0]:
			var w: float = side * front
			var z: float = 0.36 * front - 0.02
			k.team(0.8, MeshKit.Kind.LEG).tube(PackedVector3Array([Vector3(0.17 * side, 0.68, z), Vector3(0.18 * side, 0.36, z + 0.03 * front), Vector3(0.18 * side, 0.12, z)]),
				PackedFloat32Array([0.12, 0.07, 0.06]), 4, PackedFloat32Array([0.0, 0.5 * w, 0.9 * w]))
			k.color(FIRE, MeshKit.Kind.LEG, 0.9).tube(PackedVector3Array([Vector3(0.18 * side, 0.13, z), Vector3(0.18 * side, 0.0, z - 0.02)]), PackedFloat32Array([0.07, 0.1]), 5, PackedFloat32Array([0.9 * w, w]))
	# Head of fire.
	k.color(FIRE, MeshKit.Kind.FLAME)
	for f: Array in [[0.0, -0.6, 0.0, 1.78, -0.62, 0.2], [0.09, -0.66, 0.2, 1.56, -0.8, 0.14], [-0.09, -0.66, -0.2, 1.56, -0.8, 0.14], [0.0, -0.7, 0.0, 1.42, -1.04, 0.15], [0.0, -0.52, 0.0, 1.5, -0.34, 0.14]]:
		k.flame(Vector3(f[0] as float, 1.1, f[1] as float), Vector3(f[2] as float, f[3] as float, f[4] as float), f[5] as float, 6)
	k.color(FIRE_CORE, MeshKit.Kind.FLAME).flame(Vector3(0.0, 1.12, -0.68), Vector3(0.0, 1.5, -0.74), 0.13, 6)
	# Mane and tail.
	k.color(FIRE, MeshKit.Kind.FLAME)
	k.flame(Vector3(0.0, 0.98, -0.34), Vector3(0.0, 1.22, -0.12), 0.09)
	k.flame(Vector3(0.0, 0.92, -0.2), Vector3(0.0, 1.12, 0.06), 0.08)
	k.flame(Vector3(0.0, 0.8, 0.52), Vector3(0.0, 0.72, 1.05), 0.13)
	_crown(k, Vector3(0.0, 1.0, -0.42), 0.27)
	return k


## Veterans: a crown of leaves (level 2 and up) and, at level 3, a flower that glows.
static func _crown(k: MeshKit, at: Vector3, radius: float) -> void:
	var leaves: int = 4 if MeshKit.simple else 5
	for n: int in leaves:
		var a: float = TAU * (float(n) + 0.5) / float(leaves)
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		var up: Vector3 = (Vector3.UP - dir * 0.6).normalized()
		k.color(LEAF, MeshKit.Kind.CROWN).leaf(at + dir * radius * 0.45, at + dir * radius * 1.45 + Vector3(0.0, radius * 0.75, 0.0), radius * 0.85, up)
	var petals: int = 3 if MeshKit.simple else 5
	for n: int in petals:
		var a: float = TAU * float(n) / float(petals)
		var dir: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.color(PETAL, MeshKit.Kind.BLOOM).leaf(at + Vector3(0.0, radius * 0.5, 0.0), at + dir * radius * 0.95 + Vector3(0.0, radius * 1.5, 0.0), radius * 0.8, (Vector3.UP - dir).normalized())
	k.color(FIRE_CORE, MeshKit.Kind.BLOOM).cone(at + Vector3(0.0, radius * 0.7, 0.0), at + Vector3(0.0, radius * 1.25, 0.0), radius * 0.35, 4)
