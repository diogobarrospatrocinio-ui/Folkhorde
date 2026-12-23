extends RefCounted
## The bedroom, seen by somebody 20 centimetres tall: blocks, pencils and books as big as rocks,
## the bed at the back and the wall with the window. One mesh per thing, no text on anything.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const Stuff := ToyKit.Stuff

const PINE: Color = Color(0.8, 0.6, 0.38)
const OAK: Color = Color(0.5, 0.33, 0.21)
const MILK: Color = Color(0.93, 0.88, 0.76)
const RED: Color = Color(0.72, 0.22, 0.17)
const TEAL: Color = Color(0.14, 0.45, 0.48)
const MUSTARD: Color = Color(0.85, 0.6, 0.2)
const NAVY: Color = Color(0.16, 0.24, 0.42)
const GOLD: Color = Color(0.86, 0.66, 0.3)
const DARK: Color = Color(0.02, 0.02, 0.045)

const BLOCK: float = 3.4
const PENCIL: float = 12.0
## Must match night.gdshaderinc.
const WALL_Z: float = -52.0
const WINDOW: Rect2 = Rect2(-0.5, 20.5, 19.0, 21.0)
const BED_FRONT: float = -33.0


static func ids() -> Array[StringName]:
	return [&"bloco_estrela", &"bloco_lua", &"bloco_coracao", &"lapis_amarelo", &"lapis_vermelho", &"livro_verde", &"livro_vermelho", &"livro_aberto", &"cama", &"parede"] as Array[StringName]


static func build(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	k.one_bone(0)
	match id:
		&"bloco_estrela":
			_block(k, [_star(), _circle(), _moon()] as Array[PackedVector2Array], [RED, MUSTARD, TEAL] as Array[Color])
		&"bloco_lua":
			_block(k, [_moon(), _star(), _heart()] as Array[PackedVector2Array], [TEAL, NAVY, MUSTARD] as Array[Color])
		&"bloco_coracao":
			_block(k, [_heart(), _moon(), _circle()] as Array[PackedVector2Array], [MUSTARD, RED, NAVY] as Array[Color])
		&"lapis_amarelo":
			_pencil(k, Color(0.9, 0.62, 0.14))
		&"lapis_vermelho":
			_pencil(k, Color(0.75, 0.19, 0.14))
		&"livro_verde":
			_book(k, Color(0.15, 0.36, 0.33), _moon())
		&"livro_vermelho":
			_book(k, Color(0.55, 0.16, 0.14), _star())
		&"livro_aberto":
			_open_book(k)
		&"cama":
			_bed(k)
		&"parede":
			_wall(k)
	return k


# --- Shapes -----------------------------------------------------------------------------------

static func _star() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for n: int in 10:
		out.append(Vector2.from_angle(TAU * float(n) / 10.0 + PI * 0.5) * (1.0 if n % 2 == 0 else 0.48))
	return out


static func _circle() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for n: int in 16:
		out.append(Vector2.from_angle(TAU * float(n) / 16.0) * 0.78)
	return out


static func _moon() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for n: int in 13:
		out.append(Vector2.from_angle(lerpf(0.95, TAU - 0.95, float(n) / 12.0)) * 0.95)
	for n: int in range(1, 9):
		out.append(Vector2(0.42, 0.0) + Vector2.from_angle(lerpf(TAU - 1.42, 1.42, float(n) / 9.0)) * 0.78)
	return out


static func _heart() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for n: int in 20:
		var t: float = TAU * float(n) / 20.0
		out.append(Vector2(16.0 * pow(sin(t), 3.0), 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t) + 2.0) / 17.0)
	return out


static func _scaled(shape: PackedVector2Array, size: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in shape:
		out.append(p * size)
	return out


static func _square(half: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])


# --- Things on the rug ------------------------------------------------------------------------

## Stands on y = 0, centred.
static func _block(k: ToyKit, shapes: Array[PackedVector2Array], colors: Array[Color]) -> void:
	var middle: Vector3 = Vector3(0.0, BLOCK * 0.5, 0.0)
	k.dye(PINE, Stuff.WOOD)
	k.bevel_box(Transform3D(Basis.IDENTITY, middle), Vector3.ONE * BLOCK, 0.2)
	for side: int in 6:
		var turn: Basis = [Basis.IDENTITY, Basis(Vector3.UP, PI * 0.5), Basis(Vector3.UP, PI), Basis(Vector3.UP, -PI * 0.5), Basis(Vector3.RIGHT, -PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5)][side]
		var face: Transform3D = Transform3D(turn, middle + turn * Vector3(0.0, 0.0, BLOCK * 0.5))
		k.dye(colors[side % 3], Stuff.WOOD)
		k.slab(_square(BLOCK * 0.36), 0.08, face)
		k.dye(MILK, Stuff.WOOD)
		k.slab(_scaled(shapes[side % 3], BLOCK * 0.255), 0.22, face)


## Lies along X on y = 0, six flat sides.
static func _pencil(k: ToyKit, paint: Color) -> void:
	var r: float = 0.62
	var up: float = r * cos(PI / 6.0)
	var stations: Array[Array] = [[0.0, 1.0, paint, Stuff.PLASTIC], [PENCIL - 2.0, 1.0, PINE.lightened(0.15), Stuff.WOOD], [PENCIL - 0.55, 0.27, Color(0.13, 0.12, 0.15), Stuff.FELT], [PENCIL, 0.02, paint, Stuff.FELT]]
	for n: int in 3:
		k.dye(stations[n][2] as Color, stations[n][3] as ToyKit.Stuff)
		for s: int in 6:
			var a: float = TAU * (float(s) + 0.5) / 6.0
			var b: float = TAU * (float(s) + 1.5) / 6.0
			var ra: float = r * (stations[n][1] as float)
			var rb: float = r * (stations[n + 1][1] as float)
			var xa: float = stations[n][0]
			var xb: float = stations[n + 1][0]
			k._quad(Transform3D(Basis.IDENTITY, Vector3(-PENCIL * 0.5, up, 0.0)), [Vector3(xa, sin(a) * ra, cos(a) * ra), Vector3(xb, sin(a) * rb, cos(a) * rb), Vector3(xb, sin(b) * rb, cos(b) * rb), Vector3(xa, sin(b) * ra, cos(b) * ra)] as Array[Vector3], Vector3((xa + xb) * 0.5 - PENCIL * 0.5, up, 0.0))
	k.dye(Color(0.75, 0.77, 0.8), Stuff.METAL)
	k.lathe(Vector3(-PENCIL * 0.5 + 0.1, up, 0.0), Vector3.LEFT, PackedVector2Array([Vector2(r * 1.0, 0.0), Vector2(r * 1.06, 0.15), Vector2(r * 1.0, 0.3), Vector2(r * 1.06, 0.45), Vector2(r * 1.0, 0.6), Vector2(r * 1.06, 0.75), Vector2(r * 1.0, 0.9)]), 12)
	k.dye(Color(0.85, 0.42, 0.34), Stuff.FELT)
	k.lathe(Vector3(-PENCIL * 0.5 - 0.75, up, 0.0), Vector3.LEFT, PackedVector2Array([Vector2(r * 0.96, 0.0), Vector2(r * 0.96, 0.75), Vector2(r * 0.8, 0.98), Vector2(0.0, 1.03)]), 12)


## A closed book, spine along X, on y = 0: 9 x 1.7 x 6.6.
static func _book(k: ToyKit, cover: Color, sign_shape: PackedVector2Array) -> void:
	var size: Vector3 = Vector3(9.0, 1.7, 6.6)
	k.dye(cover, Stuff.CLOTH)
	for y: float in [0.11, size.y - 0.11]:
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, y, 0.0)), Vector3(size.x, 0.22, size.z), 0.06)
	k.tube(PackedVector3Array([Vector3(-size.x * 0.5, size.y * 0.5, size.z * 0.5 - 0.3), Vector3(size.x * 0.5, size.y * 0.5, size.z * 0.5 - 0.3)]), PackedFloat32Array([size.y * 0.5, size.y * 0.5]), 14, PackedFloat32Array(), true)
	k.dye(GOLD, Stuff.METAL)
	for x: float in [-3.4, -2.9, 2.9, 3.4]:
		k.tube(PackedVector3Array([Vector3(x - 0.09, size.y * 0.5, size.z * 0.5 - 0.3), Vector3(x + 0.09, size.y * 0.5, size.z * 0.5 - 0.3)]), PackedFloat32Array([size.y * 0.52, size.y * 0.52]), 14)
	k.dye(MILK, Stuff.PAGE)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, size.y * 0.5, -0.15)), Vector3(size.x - 0.5, size.y - 0.44, size.z - 0.5), 0.02)
	# A gold frame and a gold sign on the cover.
	k.dye(GOLD, Stuff.METAL)
	var top: float = size.y + 0.01
	for z: float in [-2.7, 2.2]:
		k.box(Vector3(0.0, top, z), Vector3(7.9, 0.05, 0.12))
	for x: float in [-3.9, 3.9]:
		k.box(Vector3(x, top, -0.25), Vector3(0.12, 0.05, 5.0))
	k.slab(_scaled(sign_shape, 1.35), 0.07, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.0, top, -0.25)))


## Open on y = 0: two curved halves with lines of print and a drawing.
static func _open_book(k: ToyKit) -> void:
	k.dye(NAVY, Stuff.CLOTH)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.1, 0.0)), Vector3(13.6, 0.2, 9.4), 0.06)
	for side: float in [-1.0, 1.0]:
		var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		var edge: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for n: int in 11:
			var u: float = float(n) / 10.0
			var y: float = 0.3 + 0.95 * pow(sin(PI * clampf(u * 0.86 + 0.07, 0.0, 1.0)), 0.7) * (1.0 - 0.35 * u)
			for z: int in 2:
				rows[z].append(Vector3(side * u * 6.45, y, (float(z) - 0.5) * 8.8))
			edge[0].append(Vector3(side * u * 6.45, y, 4.4))
			edge[1].append(Vector3(side * u * 6.45, 0.18, 4.4))
		k.dye(MILK, Stuff.PAPER)
		k.sheet(rows, Vector3(0.0, -20.0, 0.0))
		k.dye(MILK.darkened(0.12), Stuff.PAGE)
		k.sheet(edge, Vector3(0.0, 0.0, -20.0))
		k.box(Vector3(side * 6.4, 0.5, 0.0), Vector3(0.12, 0.62, 8.8))
		var back: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for p: Vector3 in edge[0]:
			back[0].append(Vector3(p.x, p.y, -4.4))
			back[1].append(Vector3(p.x, 0.18, -4.4))
		k.sheet(back, Vector3(0.0, 0.0, 20.0))


# --- The back of the room ---------------------------------------------------------------------

static func _bed(k: ToyKit) -> void:
	var left: float = -27.0
	var right: float = 21.0
	k.dye(OAK, Stuff.WOOD)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3((left + right) * 0.5, 5.4, BED_FRONT - 0.6)), Vector3(right - left, 2.0, 1.0), 0.2)
	for x: float in [left, right]:
		k.lathe(Vector3(x, 0.0, BED_FRONT - 0.8), Vector3.UP, PackedVector2Array([Vector2(0.75, 0.0), Vector2(0.95, 0.5), Vector2(0.7, 0.9), Vector2(1.1, 1.6), Vector2(1.2, 3.2), Vector2(0.85, 3.8), Vector2(1.25, 4.2), Vector2(1.25, 7.2), Vector2(0.9, 7.6), Vector2(1.15, 9.0), Vector2(0.8, 11.0 if x > 0.0 else 17.0), Vector2(1.2, 11.6 if x > 0.0 else 17.6), Vector2(1.0, 12.6 if x > 0.0 else 18.6), Vector2(0.0, 13.0 if x > 0.0 else 19.0)]), 14)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(left, 11.0, -42.0)), Vector3(1.0, 11.0, 16.0), 0.25)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(right, 8.0, -42.0)), Vector3(1.0, 6.0, 16.0), 0.25)
	k.dye(MILK, Stuff.CLOTH)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3((left + right) * 0.5, 7.6, -42.0)), Vector3(right - left - 1.6, 3.0, 16.6), 0.7)
	k.ball(Vector3(left + 6.5, 10.2, -41.5), Vector3(5.2, 1.7, 6.4), 18, 9)
	# The quilt: over the mattress and down in folds.
	var rows: Array[PackedVector3Array] = []
	var across: int = 72
	for r: int in 13:
		var row: PackedVector3Array = PackedVector3Array()
		for s: int in across + 1:
			var u: float = float(s) / float(across)
			var x: float = lerpf(left + 12.5, right - 1.2, u)
			var fall: float = clampf((float(r) - 5.0) / 7.0, 0.0, 1.0)
			var fold: float = sin(u * 58.0) * 0.6 + sin(u * 23.0 + 1.0) * 0.5
			if r <= 5:
				row.append(Vector3(x, 9.35 + 0.14 * sin(u * 31.0 + float(r)), lerpf(-50.0, BED_FRONT - 0.4, float(r) / 5.0)))
			else:
				row.append(Vector3(x + 0.4 * sin(u * 23.0) * fall, 9.2 - 6.6 * fall - 0.35 * sin(u * 58.0 + 0.6) * fall * fall, BED_FRONT + 0.45 + fold * fall * 0.75 + 0.3 * sin(PI * fall)))
		rows.append(row)
	k.dye(Color.WHITE, Stuff.QUILT)
	k.sheet(rows, Vector3(0.0, 4.0, -44.0))
	# The dark under the bed, and who lives there.
	k.dye(DARK, Stuff.GLOW)
	k.box(Vector3((left + right) * 0.5, 3.0, BED_FRONT - 5.0), Vector3(right - left, 6.4, 0.2))
	for eye: Array in [[-20.5, 1.5, 0.34], [-12.8, 1.25, 0.32], [0.3, 1.2, 0.4], [14.6, 1.35, 0.34]]:
		k.dye(Color(0.56, 0.18, 0.95), Stuff.GLOW)
		for side: float in [-1.0, 1.0]:
			var size: float = eye[2]
			k.ball(Vector3((eye[0] as float) + side * size * 1.7, eye[1] as float, BED_FRONT - 4.6), Vector3(size, size * 0.75, 0.15), 10, 6, Vector3(0.0, 0.0, -14.0 * side))


static func _wall(k: ToyKit) -> void:
	var from: float = -75.0
	var to: float = 75.0
	var top: float = 70.0
	k.dye(Color(0.36, 0.43, 0.52), Stuff.WALL)
	for r: Rect2 in [Rect2(from, 0.0, WINDOW.position.x - from, top), Rect2(WINDOW.end.x, 0.0, to - WINDOW.end.x, top), Rect2(WINDOW.position.x, 0.0, WINDOW.size.x, WINDOW.position.y), Rect2(WINDOW.position.x, WINDOW.end.y, WINDOW.size.x, top - WINDOW.end.y)] as Array[Rect2]:
		k._quad(Transform3D.IDENTITY, [Vector3(r.position.x, r.position.y, WALL_Z), Vector3(r.end.x, r.position.y, WALL_Z), Vector3(r.end.x, r.end.y, WALL_Z), Vector3(r.position.x, r.end.y, WALL_Z)] as Array[Vector3], Vector3(r.get_center().x, r.get_center().y, WALL_Z - 5.0))
	k.dye(MILK.darkened(0.2), Stuff.WOOD)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, 1.7, WALL_Z + 0.4)), Vector3(to - from, 3.4, 0.8), 0.25)
	# Night sky behind the glass.
	k.dye(Color(0.1, 0.17, 0.36), Stuff.SKY)
	k._quad(Transform3D.IDENTITY, [Vector3(WINDOW.position.x - 8.0, WINDOW.position.y - 8.0, WALL_Z - 6.0), Vector3(WINDOW.end.x + 8.0, WINDOW.position.y - 8.0, WALL_Z - 6.0), Vector3(WINDOW.end.x + 8.0, WINDOW.end.y + 8.0, WALL_Z - 6.0), Vector3(WINDOW.position.x - 8.0, WINDOW.end.y + 8.0, WALL_Z - 6.0)] as Array[Vector3], Vector3(9.0, 31.0, WALL_Z - 20.0))
	# Frame.
	k.dye(MILK, Stuff.WOOD)
	var c: Vector2 = WINDOW.get_center()
	for y: float in [WINDOW.position.y - 0.5, WINDOW.end.y + 0.5]:
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(c.x, y, WALL_Z + 0.3)), Vector3(WINDOW.size.x + 3.0, 1.3, 1.6), 0.2)
	for x: float in [WINDOW.position.x - 0.5, WINDOW.end.x + 0.5]:
		k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(x, c.y, WALL_Z + 0.3)), Vector3(1.3, WINDOW.size.y + 1.0, 1.4), 0.2)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(c.x, c.y, WALL_Z + 0.1)), Vector3(0.8, WINDOW.size.y, 0.8), 0.12)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(c.x, c.y + 1.5, WALL_Z + 0.1)), Vector3(WINDOW.size.x, 0.8, 0.8), 0.12)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(c.x, WINDOW.position.y - 1.4, WALL_Z + 1.2)), Vector3(WINDOW.size.x + 5.0, 0.7, 3.0), 0.2)
	# Curtains on a rod.
	k.dye(OAK, Stuff.WOOD)
	k.tube(PackedVector3Array([Vector3(WINDOW.position.x - 9.0, WINDOW.end.y + 3.4, WALL_Z + 1.8), Vector3(WINDOW.end.x + 9.0, WINDOW.end.y + 3.4, WALL_Z + 1.8)]), PackedFloat32Array([0.32, 0.32]), 8)
	for side: float in [-1.0, 1.0]:
		var hook: float = c.x + side * (WINDOW.size.x * 0.5 + 9.4)
		k.ball(Vector3(hook, WINDOW.end.y + 3.4, WALL_Z + 1.8), Vector3.ONE * 0.75, 10, 7)
		var rows: Array[PackedVector3Array] = []
		for r: int in 9:
			var row: PackedVector3Array = PackedVector3Array()
			var v: float = float(r) / 8.0
			# Gathered by a band at two thirds.
			var gather: float = 1.0 - 0.5 * exp(-pow((v - 0.68) * 5.0, 2.0))
			for s: int in 41:
				var u: float = float(s) / 40.0
				row.append(Vector3(c.x + side * (WINDOW.size.x * 0.5 + 8.6 - (1.0 - u) * 9.6 * gather), lerpf(WINDOW.end.y + 3.3, 13.0, v), WALL_Z + 1.8 + 0.55 * sin(u * 44.0) * gather))
			rows.append(row)
		k.dye(Color(0.45, 0.56, 0.62), Stuff.CLOTH)
		k.sheet(rows, Vector3(c.x + side * 14.0, 28.0, WALL_Z - 6.0))
