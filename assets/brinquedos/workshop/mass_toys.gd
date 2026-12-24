extends RefCounted
## The toys of the horde: wind-up frog, spinning top and plastic dinosaur. One mesh each, no
## skeleton, 400 triangles at most, with the same vertex data as the units of the game (so
## CrowdManager could draw them as they are). Look along -Z, feet on y = 0. Allies and enemies
## are the same mesh: toy_unit.gdshader paints the team.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")

## Hidden while the toy is an enemy: its eyes are only purple light.
const KIND_PUPIL: int = 12

const WHITE: Color = Color(1.0, 0.98, 0.92)
const BLACK: Color = Color(0.06, 0.05, 0.07)
const BRASS: Color = Color(0.96, 0.76, 0.34)
const TIN: float = 0.75
const POLISHED: float = 1.0
const MATT: float = 0.12


static func ids() -> Array[StringName]:
	return [&"sapo_de_corda", &"piao", &"dinossauro"] as Array[StringName]


## Height of the body: the game places a unit by the middle of it.
static func height(id: StringName) -> float:
	return {&"sapo_de_corda": 0.62, &"piao": 1.12, &"dinossauro": 0.86}[id]


static func build(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	match id:
		&"sapo_de_corda":
			_frog(k)
		&"piao":
			_top(k)
		&"dinossauro":
			_dinosaur(k)
	k.drop_underside()
	return k


static func _eyes(k: ToyKit, at: Vector3, radius: float, look: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		var c: Vector3 = Vector3(at.x * side, at.y, at.z)
		var dir: Vector3 = Vector3(look.x * side, look.y, look.z).normalized()
		k.gloss(WHITE, TIN, MeshKit.Kind.EYE)
		k.ball(c, Vector3(radius, radius * 1.1, radius), 6, 3)
		# The pupil: a painted disc just over the eye.
		k.gloss(BLACK, POLISHED)
		k.part(KIND_PUPIL)
		k.lathe(c + dir * radius * 0.86, dir, PackedVector2Array([Vector2(radius * 0.62, 0.0), Vector2(0.0, radius * 0.24)]), 6)


## Painted tin, big eyes and a brass key that never stops turning.
static func _frog(k: ToyKit) -> void:
	var green: Color = Color(0.3, 0.74, 0.2)
	k.ground_shadow(0.44)
	k.gloss(green, TIN)
	k.ball(Vector3(0.0, 0.27, 0.06), Vector3(0.36, 0.25, 0.38), 10, 5)
	k.ball(Vector3(0.0, 0.35, -0.24), Vector3(0.32, 0.17, 0.25), 9, 4)
	# The lower half of the tin mould: belly and mouth.
	k.gloss(Color(1.0, 0.9, 0.52), TIN)
	k.ball(Vector3(0.0, 0.2, -0.22), Vector3(0.31, 0.13, 0.26), 8, 3)
	for side: float in [-1.0, 1.0]:
		k.gloss(green.lightened(0.1), TIN)
		k.ball(Vector3(0.19 * side, 0.5, -0.24), Vector3(0.13, 0.12, 0.12), 6, 3)
		k.ball(Vector3(0.36 * side, 0.17, 0.2), Vector3(0.12, 0.15, 0.22), 6, 3, Vector3(0.0, 18.0 * side, 0.0))
		k.gloss(Color(1.0, 0.62, 0.14), TIN)
		k.box(Vector3(0.44 * side, 0.03, 0.02), Vector3(0.2, 0.06, 0.28), Vector3(0.0, -25.0 * side, 0.0), 0.7)
		k.limb(Vector3(0.26 * side, 0.2, -0.24), Vector3(0.35 * side, 0.02, -0.42), 0.06, 0.09, 4)
	_eyes(k, Vector3(0.205, 0.54, -0.305), 0.1, Vector3(0.25, 0.5, -0.9))
	# Painted spots.
	k.gloss(Color(1.0, 0.86, 0.25), TIN)
	for spot: Vector3 in ([] if MeshKit.simple else [Vector3(0.17, 0.0, 0.05), Vector3(-0.2, 0.0, 0.0)]) as Array[Vector3]:
		var top: Vector3 = ToyKit.on_ball(Vector3(0.0, 0.27, 0.06), Vector3(0.36, 0.25, 0.38), Vector3(spot.x, 0.24, spot.z))
		k.cone(top - Vector3(0.0, 0.03, 0.0), top + Vector3(0.0, 0.012, 0.0), 0.085, 6)
	_key(k, Vector3(0.0, 0.47, 0.24), Vector3(0.0, 0.72, 0.69))


static func _key(k: ToyKit, at: Vector3, axis: Vector3) -> void:
	var up: Vector3 = axis.normalized()
	var across: Vector3 = Vector3.RIGHT
	k.gloss(BRASS, POLISHED)
	k.part(ToyKit.KIND_KEY)
	k.limb(at - up * 0.05, at + up * 0.17, 0.035, 0.035, 4)
	for side: float in [-1.0, 1.0]:
		var shape: PackedVector2Array = PackedVector2Array()
		for n: int in 6:
			var a: float = TAU * float(n) / 6.0
			shape.append(Vector2(cos(a) * 0.115 + 0.105 * side, sin(a) * 0.095))
		k.slab(shape, 0.035, Transform3D(Basis(across, up, across.cross(up)), at + up * 0.24))


## Painted wood: the shoulder of coloured wedges turns, the little head with the eyes does not.
static func _top(k: ToyKit) -> void:
	var red: Color = Color(0.92, 0.17, 0.12)
	var colors: Array[Color] = [red, Color(1.0, 0.8, 0.2), Color(0.98, 0.93, 0.8), Color(0.14, 0.64, 0.24)]
	k.ground_shadow(0.36)
	k.gloss(Color(0.8, 0.82, 0.85), POLISHED)
	k.cone(Vector3(0.0, 0.18, 0.0), Vector3(0.0, 0.0, 0.0), 0.07, 6)
	var cone: PackedVector2Array = PackedVector2Array([Vector2(0.055, 0.14), Vector2(0.17, 0.3), Vector2(0.23, 0.38), Vector2(0.38, 0.56), Vector2(0.43, 0.65)])
	var bands: Array[Color] = [Color(0.95, 0.76, 0.5), Color(0.14, 0.64, 0.24), Color(0.95, 0.76, 0.5), red]
	for n: int in bands.size():
		k.gloss(bands[n], 0.5)
		k.tube(PackedVector3Array([Vector3(0.0, cone[n].y, 0.0), Vector3(0.0, cone[n + 1].y, 0.0)]), PackedFloat32Array([cone[n].x, cone[n + 1].x]), 10)
	_wedges(k, PackedVector2Array([Vector2(0.43, 0.65), Vector2(0.37, 0.76), Vector2(0.1, 0.83)]), 8 if MeshKit.simple else 12, colors)
	var wood: Color = Color(0.95, 0.76, 0.5)
	k.gloss(wood, 0.45)
	k.tube(PackedVector3Array([Vector3(0.0, 0.81, 0.0), Vector3(0.0, 0.9, 0.0)]), PackedFloat32Array([0.1, 0.07]), 7)
	k.ball(Vector3(0.0, 1.01, 0.0), Vector3(0.18, 0.16, 0.18), 9, 5)
	# A turned cap, in one piece with the head.
	k.gloss(red, TIN)
	k.tube(PackedVector3Array([Vector3(0.0, 1.07, 0.02), Vector3(0.0, 1.16, 0.03), Vector3(0.0, 1.21, 0.03)]), PackedFloat32Array([0.185, 0.115, 0.0]), 8)
	k.ball(Vector3(0.0, 1.22, 0.03), Vector3(0.05, 0.05, 0.05), 5, 3)
	_eyes(k, Vector3(0.088, 1.03, -0.13), 0.078, Vector3(0.15, 0.3, -1.0))


static func _wedges(k: ToyKit, profile: PackedVector2Array, sides: int, colors: Array[Color]) -> void:
	for s: int in sides:
		k.gloss(colors[int(s * 0.5) % colors.size()], 0.6)
		k.part(ToyKit.KIND_SPIN)
		var first: int = k._positions.size()
		for p: Vector2 in profile:
			for edge: int in 2:
				var a: float = TAU * float(s + edge) / float(sides)
				k._vertex(Vector3(cos(a) * p.x, p.y, sin(a) * p.x), 0.0)
		for r: int in profile.size() - 1:
			var v: int = first + r * 2
			var inside: Vector3 = Vector3(0.0, (profile[r].y + profile[r + 1].y) * 0.5, 0.0)
			k._face(v, v + 2, v + 1, inside)
			k._face(v + 1, v + 2, v + 3, inside)
		k._finish(first)
		# Round, whatever the wedge.
		for r: int in profile.size():
			var before: Vector2 = profile[maxi(r - 1, 0)]
			var after: Vector2 = profile[mini(r + 1, profile.size() - 1)]
			var out: Vector2 = Vector2(after.y - before.y, before.x - after.x).normalized()
			for edge: int in 2:
				var a: float = TAU * float(s + edge) / float(sides)
				k._normals[first + r * 2 + edge] = Vector3(cos(a) * out.x, out.y, sin(a) * out.x)


## Moulded plastic with a row of plates on its back.
static func _dinosaur(k: ToyKit) -> void:
	var orange: Color = Color(1.0, 0.5, 0.12)
	var green: Color = Color(0.2, 0.64, 0.2)
	k.ground_shadow(0.5)
	k.gloss(orange, 0.8)
	k.tube(PackedVector3Array([Vector3(0.0, 0.47, 0.86), Vector3(0.0, 0.33, 0.62), Vector3(0.0, 0.42, 0.32), Vector3(0.0, 0.47, 0.02), Vector3(0.0, 0.42, -0.26), Vector3(0.0, 0.46, -0.46)]),
		PackedFloat32Array([0.0, 0.1, 0.23, 0.29, 0.23, 0.13]), 8)
	k.ball(Vector3(0.0, 0.54, -0.6), Vector3(0.2, 0.175, 0.2), 8, 4)
	k.gloss(Color(1.0, 0.82, 0.4), 0.8)
	k.ball(Vector3(0.0, 0.48, -0.77), Vector3(0.14, 0.1, 0.13), 7, 3)
	for side: float in [-1.0, 1.0]:
		for front: float in [-1.0, 1.0]:
			var w: float = side * front
			var z: float = -0.24 if front < 0.0 else 0.3
			k.gloss(orange.darkened(0.12), 0.8, MeshKit.Kind.LEG)
			k.tube(PackedVector3Array([Vector3(0.16 * side, 0.36, z), Vector3(0.22 * side, 0.0, z)]), PackedFloat32Array([0.11, 0.12]), 6, PackedFloat32Array([0.0, w]))
	_eyes(k, Vector3(0.125, 0.6, -0.7), 0.078, Vector3(0.55, 0.35, -0.8))
	var plates: int = 4 if MeshKit.simple else 6
	for n: int in plates:
		var u: float = float(n) / float(plates - 1)
		var z: float = lerpf(-0.4, 0.62, u)
		var size: float = 0.11 + 0.15 * sin(PI * clampf(u * 0.9 + 0.08, 0.0, 1.0))
		var y: float = 0.53 + 0.2 * sin(PI * clampf(u * 0.86 + 0.1, 0.0, 1.0)) - 0.1 * u
		var lean: float = 0.42 if n % 2 == 0 else -0.42
		k.gloss(green, 0.8)
		k.slab(PackedVector2Array([Vector2(-size * 0.55, 0.0), Vector2(-size * 0.75, size * 0.75), Vector2(0.0, size * 1.55), Vector2(size * 0.75, size * 0.75), Vector2(size * 0.55, 0.0)]), 0.05,
			Transform3D(Basis(Vector3.BACK, Vector3(lean, 1.0, 0.0).normalized(), Vector3(-1.0, lean, 0.0).normalized()), Vector3(0.05 * signf(lean), y - 0.05, z)))
	k.gloss(WHITE, 0.8)
	for side: float in [-1.0, 1.0]:
		k.cone(Vector3(0.04 * side, 0.38, 0.68), Vector3(0.24 * side, 0.52, 0.8), 0.045, 4)
