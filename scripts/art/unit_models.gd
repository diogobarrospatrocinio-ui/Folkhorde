class_name UnitModels
extends RefCounted
## The six toys of the horde, made of primitives (see ToyKit). One mesh per type, with the paper
## crown of the veterans already inside: the shader hides it below level 2 (crown) and 3 (its
## jewel), so veterans cost no extra draw call. The ids are the ones the game has always used:
##   sapo = wind-up frog, morcego = paper plane, onca = plastic dinosaur, saci = spinning top,
##   curupira = cymbal monkey, mula = friction car.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const MassToys: GDScript = preload("res://assets/brinquedos/workshop/mass_toys.gd")

const GOLD_PAPER: Color = Color(1.0, 0.82, 0.24)
const JEWEL: Color = Color(0.95, 0.2, 0.14)
const PAPER: Color = Color(0.98, 0.97, 0.92)
const CROWN_POINTS: int = 4
const SPARK: Color = Color(1.0, 0.62, 0.12)


## [param simple] = the light version of the Low quality (Settings.quality).
static func build(id: StringName, simple: bool = false) -> ToyKit:
	MeshKit.simple = simple
	var k: ToyKit = ToyKit.new()
	match id:
		&"sapo":
			MassToys._frog(k)
			_crown(k, Vector3(0.0, 0.54, -0.1), 0.17)
		&"morcego":
			_plane(k)
			_crown(k, Vector3(0.0, 0.44, -0.18), 0.13)
		&"onca":
			MassToys._dinosaur(k)
			_crown(k, Vector3(0.0, 0.69, -0.6), 0.15)
		&"saci":
			MassToys._top(k)
			_crown(k, Vector3(0.0, 1.14, 0.02), 0.17)
		&"curupira":
			_monkey(k)
			_crown(k, Vector3(0.0, 1.13, 0.0), 0.17)
		&"mula":
			_car(k)
			_crown(k, Vector3(0.0, 1.04, 0.06), 0.24)
	MeshKit.simple = false
	k.drop_underside()
	return k


## A plane folded from a sheet of a school notebook: two wings over a keel, ruled in orange, with
## a face and a star drawn with crayons.
static func _plane(k: ToyKit) -> void:
	k.ground_shadow(0.36)
	var nose: Vector3 = Vector3(0.0, 0.34, -0.72)
	var tail: Vector3 = Vector3(0.0, 0.36, 0.5)
	# The keel, folded down.
	k.gloss(PAPER.darkened(0.14), 0.1)
	_fold(k, [nose, tail, Vector3(0.0, 0.1, 0.42)] as Array[Vector3], Vector3.RIGHT)
	for side: float in [-1.0, 1.0]:
		var root: Vector3 = Vector3(0.05 * side, 0.4, 0.5)
		var tip: Vector3 = Vector3(0.62 * side, 0.46, 0.46)
		# Inner half of the wing, turned up a little, and the outer one.
		var middle: Vector3 = Vector3(0.3 * side, 0.45, 0.5)
		k.gloss(PAPER, 0.1, MeshKit.Kind.WING)
		_wing(k, [nose, root, middle] as Array[Vector3], [0.0, 0.0, 0.4] as Array[float], true)
		k.gloss(Color(0.99, 0.93, 0.78), 0.1, MeshKit.Kind.WING)
		_wing(k, [nose, middle, tip] as Array[Vector3], [0.0, 0.4, 1.0] as Array[float], true)
		# Edge of the wing painted with a crayon, and the ruled lines of the page.
		k.gloss(Color(0.94, 0.26, 0.18), 0.2, MeshKit.Kind.WING)
		_wing(k, [tip + Vector3(0.02 * side, 0.012, 0.04), tip + Vector3(-0.16 * side, 0.012, 0.05), nose.lerp(tip, 0.72) + Vector3(0.0, 0.012, 0.0)] as Array[Vector3], [1.0, 0.8, 0.7] as Array[float])
		if not MeshKit.simple:
			k.gloss(Color(0.98, 0.62, 0.24), 0.1, MeshKit.Kind.WING)
			for n: int in 4:
				var u: float = 0.42 + 0.15 * float(n)
				var a: Vector3 = nose.lerp(root, u) + Vector3(0.0, 0.012, 0.0)
				var b: Vector3 = nose.lerp(middle, u) + Vector3(0.0, 0.014, 0.0)
				var c: Vector3 = nose.lerp(tip, u) + Vector3(0.0, 0.014, 0.0)
				_wing(k, [a, b, b + Vector3(0.0, 0.0, 0.028)] as Array[Vector3], [0.0, 0.4 * u, 0.4 * u] as Array[float])
				_wing(k, [b, c, c + Vector3(0.0, 0.0, 0.028)] as Array[Vector3], [0.4 * u, u, u] as Array[float])
	MassToys._eyes(k, Vector3(0.095, 0.43, -0.16), 0.085, Vector3(0.3, 0.75, -0.6))
	if not MeshKit.simple:
		# A star on each wing.
		for side: float in [-1.0, 1.0]:
			k.gloss(Color(1.0, 0.76, 0.16), 0.2, MeshKit.Kind.WING)
			_star(k, Vector3(0.3 * side, 0.475, 0.24), 0.1, 0.4)


## A folded sheet seen from both sides.
static func _fold(k: ToyKit, corners: Array[Vector3], out: Vector3) -> void:
	for side: float in [-1.0, 1.0]:
		var first: int = k._positions.size()
		for c: Vector3 in corners:
			k._vertex(c + out * 0.012 * side, 0.0)
		k._face(first, first + 1, first + 2, corners[0] - out * side)
		k._finish(first)


## [param edge]: the normals lean outwards, so that the outline shows around the thin paper.
static func _wing(k: ToyKit, corners: Array[Vector3], weights: Array[float], edge: bool = false) -> void:
	for side: float in ([1.0] if MeshKit.simple else [-1.0, 1.0]):
		var first: int = k._positions.size()
		for n: int in 3:
			k._vertex(corners[n] + Vector3(0.0, 0.006 * side, 0.0), weights[n])
		k._face(first, first + 1, first + 2, corners[0] - Vector3(0.0, side * 5.0, 0.0))
		k._finish(first)
		if edge:
			for n: int in 3:
				var out: Vector3 = Vector3(corners[n].x * 1.6, 0.0, corners[n].z).normalized()
				k._normals[first + n] = (k._normals[first + n] * 0.7 + out).normalized()


## A flat star lying on a wing: 5 triangles and a pentagon.
static func _star(k: ToyKit, at: Vector3, size: float, weight: float) -> void:
	var first: int = k._positions.size()
	for n: int in 10:
		var a: float = TAU * float(n) / 10.0
		var r: float = size if n % 2 == 0 else size * 0.45
		k._vertex(at + Vector3(sin(a) * r, 0.0, -cos(a) * r), weight)
	var below: Vector3 = at - Vector3(0.0, 1.0, 0.0)
	for n: int in 5:
		k._face(first + n * 2, first + n * 2 + 1, first + (n * 2 + 9) % 10, below)
	for n: int in 3:
		k._face(first + 1, first + 3 + n * 2, first + 5 + n * 2 if n < 3 else first, below)
	k._finish(first)


## A little plush monkey of a music box band: dungarees, a bobble cap and two brass cymbals.
static func _monkey(k: ToyKit) -> void:
	var fur: Color = Color(0.62, 0.38, 0.2)
	var cream: Color = Color(0.97, 0.82, 0.6)
	var cloth: Color = Color(0.2, 0.6, 0.26)
	k.ground_shadow(0.36)
	for side: float in [-1.0, 1.0]:
		k.gloss(fur, 0.1, MeshKit.Kind.LEG)
		k.tube(PackedVector3Array([Vector3(0.12 * side, 0.3, 0.0), Vector3(0.15 * side, 0.06, -0.02)]), PackedFloat32Array([0.105, 0.09]), 5, PackedFloat32Array([0.0, side]))
		k.gloss(cream, 0.1, MeshKit.Kind.LEG)
		k.box(Vector3(0.15 * side, 0.045, -0.08), Vector3(0.17, 0.09, 0.28), Vector3(0.0, -10.0 * side, 0.0), 0.75, side)
	k.gloss(cloth, 0.2)
	k.ball(Vector3(0.0, 0.42, 0.02), Vector3(0.25, 0.24, 0.22), 8, 4)
	k.gloss(fur, 0.1)
	k.ball(Vector3(0.0, 0.83, 0.0), Vector3(0.235, 0.215, 0.215), 8, 4)
	k.gloss(cream, 0.1)
	k.ball(Vector3(0.0, 0.77, -0.15), Vector3(0.17, 0.13, 0.12), 7, 3)
	for side: float in [-1.0, 1.0]:
		k.gloss(cream, 0.1)
		k.ball(Vector3(0.255 * side, 0.84, 0.0), Vector3(0.085, 0.1, 0.05), 6, 3)
		if not MeshKit.simple:
			k.gloss(Color(1.0, 0.76, 0.16), 0.6)
			k.cone(Vector3(0.1 * side, 0.53, -0.16), Vector3(0.1 * side, 0.55, -0.23), 0.045, 5)
		# Arms open in front, a cymbal in each hand: they clap (KIND_CLAP).
		k.gloss(fur, 0.1)
		k.part(ToyKit.KIND_CLAP)
		k.tube(PackedVector3Array([Vector3(0.21 * side, 0.55, -0.02), Vector3(0.35 * side, 0.52, -0.2), Vector3(0.29 * side, 0.56, -0.36)]), PackedFloat32Array([0.075, 0.06, 0.06]), 4, PackedFloat32Array([0.0, 0.5, 1.0]))
		_cymbal(k, Vector3(0.24 * side, 0.58, -0.4), Vector3(-side, 0.22, 0.0).normalized())
	MassToys._eyes(k, Vector3(0.09, 0.88, -0.19), 0.072, Vector3(0.12, 0.35, -1.0))
	# The cap of the band and its bobble.
	k.gloss(Color(0.94, 0.66, 0.14), 0.2)
	k.tube(PackedVector3Array([Vector3(0.0, 0.95, 0.03), Vector3(0.0, 1.06, 0.04), Vector3(0.0, 1.12, 0.04)]), PackedFloat32Array([0.215, 0.15, 0.0]), 8)
	k.gloss(Color(0.98, 0.95, 0.86), 0.1)
	k.ball(Vector3(0.0, 1.13, 0.04), Vector3(0.065, 0.065, 0.065), 5, 2)


static func _cymbal(k: ToyKit, at: Vector3, out: Vector3) -> void:
	k.gloss(Color(1.0, 0.78, 0.28), 1.0)
	k.part(ToyKit.KIND_CLAP)
	var up: Vector3 = out
	var side: Vector3 = up.cross(Vector3.BACK).normalized()
	var other: Vector3 = up.cross(side)
	var sides: int = 6 if MeshKit.simple else 9
	for face: float in [-1.0, 1.0]:
		var first: int = k._positions.size()
		k._vertex(at + up * (0.05 if face > 0.0 else -0.02), 1.0)
		for s: int in sides:
			var a: float = TAU * float(s) / float(sides)
			k._vertex(at + (side * cos(a) + other * sin(a)) * 0.2 + up * 0.008 * face, 1.0)
		for s: int in sides:
			k._face(first, first + 1 + s, first + 1 + (s + 1) % sides, at - up * face)
		k._finish(first)


## A tin friction car, red and yellow (blue and purple belong to the enemies): it is pulled back and shoots away. Headlights for eyes.
static func _car(k: ToyKit) -> void:
	var red: Color = Color(0.93, 0.13, 0.07)
	var yellow: Color = Color(1.0, 0.78, 0.1)
	var rubber: Color = Color(0.13, 0.12, 0.15)
	k.ground_shadow(0.62)
	# The body, rounded like pressed tin: rows of points from the nose to the tail.
	k.gloss(red, 0.8)
	_shell(k, [[-0.8, 0.26, 0.48, 0.36], [0.0, 0.22, 0.7, 0.48], [0.8, 0.3, 0.56, 0.36]] if MeshKit.simple else [[-0.82, 0.3, 0.42, 0.3], [-0.72, 0.24, 0.6, 0.42], [0.0, 0.22, 0.68, 0.48], [0.7, 0.26, 0.66, 0.42], [0.82, 0.34, 0.54, 0.3]])
	# The cabin.
	k.gloss(Color(1.0, 0.9, 0.56), 1.0)
	_shell(k, [[-0.28, 0.62, 0.7, 0.35], [0.12, 0.62, 0.94, 0.34], [0.58, 0.62, 0.7, 0.34]] if MeshKit.simple else [[-0.3, 0.62, 0.66, 0.36], [-0.12, 0.62, 0.92, 0.33], [0.34, 0.62, 0.94, 0.33], [0.6, 0.62, 0.68, 0.34]])
	k.gloss(yellow, 0.7)
	k.box(Vector3(0.0, 0.955, 0.12), Vector3(0.54, 0.07, 0.5), Vector3.ZERO, 0.86)
	# A stripe and a number plate of a race that nobody remembers.
	k.box(Vector3(0.0, 0.645, -0.5), Vector3(0.17, 0.03, 0.46), Vector3(-7.0, 0.0, 0.0))
	if not MeshKit.simple:
		k.gloss(Color(0.86, 0.88, 0.92), 1.0)
		k.box(Vector3(0.0, 0.27, -0.84), Vector3(0.74, 0.09, 0.07))
		k.box(Vector3(0.0, 0.29, 0.84), Vector3(0.7, 0.09, 0.07))
		# Pull-back wing.
		k.gloss(yellow, 0.7)
		k.box(Vector3(0.0, 0.82, 0.74), Vector3(0.78, 0.04, 0.18), Vector3(8.0, 0.0, 0.0))
		for side: float in [-1.0, 1.0]:
			k.box(Vector3(0.28 * side, 0.73, 0.72), Vector3(0.04, 0.16, 0.1))
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.46, 0.46]:
			k.gloss(rubber, 0.15)
			k.part(ToyKit.KIND_WHEEL)
			_wheel(k, Vector3(0.44 * side, 0.2, z), side, 0.2)
	MassToys._eyes(k, Vector3(0.25, 0.47, -0.76), 0.115, Vector3(0.1, 0.3, -1.0))
	# Sparks of the friction motor.
	k.color(SPARK, MeshKit.Kind.FLAME)
	for side: float in ([1.0] if MeshKit.simple else [-1.0, 1.0]):
		k.flame(Vector3(0.2 * side, 0.24, 0.84), Vector3(0.24 * side, 0.3, 1.2), 0.07, 4)


## Smooth hull through rows [z, bottom, top, half width]: sides, bevel and roof.
static func _shell(k: ToyKit, rows: Array) -> void:
	var first: int = k._positions.size()
	for row: Array in rows:
		var z: float = row[0]
		var low: float = row[1]
		var high: float = row[2]
		var wide: float = row[3]
		for p: Vector2 in [Vector2(-wide, low), Vector2(-wide, lerpf(low, high, 0.62)), Vector2(-wide * 0.72, high), Vector2(wide * 0.72, high), Vector2(wide, lerpf(low, high, 0.62)), Vector2(wide, low)] as Array[Vector2]:
			k._vertex(Vector3(p.x, p.y, z), 0.0)
	for r: int in rows.size() - 1:
		var a: Array = rows[r]
		var b: Array = rows[r + 1]
		var inside: Vector3 = Vector3(0.0, ((a[1] as float) + (b[1] as float) + (a[2] as float) + (b[2] as float)) * 0.25, ((a[0] as float) + (b[0] as float)) * 0.5)
		for s: int in 5:
			var v: int = first + r * 6 + s
			k._face(v, v + 6, v + 1, inside)
			k._face(v + 1, v + 6, v + 7, inside)
	for end: int in 2:
		var v: int = first if end == 0 else first + (rows.size() - 1) * 6
		var next: Array = rows[1] if end == 0 else rows[rows.size() - 2]
		var inside: Vector3 = Vector3(0.0, ((next[1] as float) + (next[2] as float)) * 0.5, next[0] as float)
		for s: int in range(1, 5):
			k._face(v, v + s, v + s + 1, inside)
	k._finish(first)


## [param at]: the hub. The weight of every vertex says where the axle is (KIND_WHEEL).
static func _wheel(k: ToyKit, at: Vector3, side: float, radius: float) -> void:
	var sides: int = 5 if MeshKit.simple else 8
	var first: int = k._positions.size()
	for ring: Vector2 in [Vector2(-0.09, radius), Vector2(0.07, radius), Vector2(0.09, radius * 0.6)] as Array[Vector2]:
		for s: int in sides:
			var a: float = TAU * float(s) / float(sides)
			k._vertex(at + Vector3(ring.x * side, cos(a) * ring.y, sin(a) * ring.y), at.z)
	for r: int in 2:
		for s: int in sides:
			var next: int = (s + 1) % sides
			var v: int = first + r * sides
			k._face(v + s, v + sides + s, v + next, at - Vector3(0.1 * side, 0.0, 0.0))
			k._face(v + next, v + sides + s, v + sides + next, at - Vector3(0.1 * side, 0.0, 0.0))
	k._finish(first)
	if MeshKit.simple:
		return
	# The hub cap: two colours, so that the turn is seen.
	var hub: int = 0
	for paint: Color in [Color(0.96, 0.7, 0.14), Color(1.0, 0.93, 0.76)] as Array[Color]:
		k.gloss(paint, 0.9)
		k.part(ToyKit.KIND_WHEEL)
		for n: int in 2:
			first = k._positions.size()
			k._vertex(at + Vector3(0.12 * side, 0.0, 0.0), at.z)
			for e: int in 2:
				var a: float = TAU * float(hub + e + n * 2) / 4.0
				k._vertex(at + Vector3(0.09 * side, cos(a) * radius * 0.62, sin(a) * radius * 0.62), at.z)
			k._face(first, first + 1, first + 2, at)
			k._finish(first)
		hub += 1


## Veterans: a crown cut from golden paper (level 2 and up) and, at level 3, its red jewels.
static func _crown(k: ToyKit, at: Vector3, radius: float) -> void:
	k.gloss(GOLD_PAPER, 0.5, MeshKit.Kind.CROWN)
	# A band and one triangle per point, seen from both sides: every toy of the horde carries it
	# folded away, so each triangle here is counted hundreds of times.
	for face: float in [-1.0, 1.0]:
		var first: int = k._positions.size()
		for n: int in CROWN_POINTS:
			for share: float in [0.0, 0.5]:
				var a: float = TAU * (float(n) + share) / float(CROWN_POINTS)
				var dir: Vector3 = Vector3(sin(a), 0.0, -cos(a))
				if share > 0.0:
					k._vertex(at + dir * (radius * 1.2 + 0.004 * face) + Vector3(0.0, radius * 1.1, 0.0), 0.0)
				else:
					k._vertex(at + dir * (radius * 1.06 + 0.004 * face), 0.0)
					k._vertex(at + dir * (radius * 1.22 + 0.004 * face) + Vector3(0.0, radius * 0.5, 0.0), 0.0)
		for n: int in CROWN_POINTS:
			var v: int = first + n * 3
			var w: int = first + ((n + 1) % CROWN_POINTS) * 3
			var middle: Vector3 = (k._positions[v] + k._positions[w]) * 0.5
			var behind: Vector3 = middle - (middle - at) * face * 0.5
			k._face(v, w, v + 1, behind)
			k._face(w, w + 1, v + 1, behind)
			k._face(v + 1, w + 1, v + 2, behind)
		k._finish(first)
	k.gloss(JEWEL, 1.0, MeshKit.Kind.BLOOM)
	for n: int in (2 if MeshKit.simple else 3):
		var a: float = TAU * float(n) / 3.0
		var gem: Vector3 = at + Vector3(sin(a), 0.0, -cos(a)) * radius * 1.12 + Vector3(0.0, radius * 1.02, 0.0)
		k.cone(gem, gem + Vector3(0.0, radius * 0.4, 0.0), radius * 0.28, 4)
	# Only the upper half: the camera never sees the other one, and every toy of the horde carries
	# these triangles folded away.
	k.cone(at + Vector3(0.0, radius * 0.6, 0.0), at + Vector3(0.0, radius * 1.3, 0.0), radius * 0.6, 5)
