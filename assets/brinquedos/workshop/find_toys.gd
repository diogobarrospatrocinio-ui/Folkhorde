extends RefCounted
## What the finds put on the sock (SockFinds joins them to her own mesh): 12 pieces of the
## legendary ones and 12 that the others share, painted by each find (pure white = the colour of
## the find). At most 300 triangles each. Never over the mouth, never purple or pink.
##
## The sock looks along -Z. Where 0,0,0 is, by place:
##   head = on top of the head, behind the eyebrows; eyes = between the two eyes, X to the eye on
##   the right, -Z out of the face; neck, body = the middle of the leg (radius 0.29); back = the
##   back of the neck, +Z away from it.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const Sock: GDScript = preload("res://assets/brinquedos/workshop/sock_models.gd")
const Stuff := ToyKit.Stuff

const PAINT: Color = Color.WHITE
const GOLD: Color = Color(1.0, 0.76, 0.2)
const RED: Color = Color(0.92, 0.2, 0.16)
const TEAL: Color = Color(0.08, 0.66, 0.66)
const SKY: Color = Color(0.25, 0.62, 1.0)
const CREAM: Color = Color(0.98, 0.94, 0.82)
const STEEL: Color = Color(0.72, 0.8, 0.9)
const DARK: Color = Color(0.13, 0.12, 0.18)
const LEG: float = 0.3


static func ids() -> Array[StringName]:
	return [&"cartola", &"coroa", &"fone", &"raio_x", &"medalha_porquinho", &"meia_trocada", &"buzina", &"relogio", &"ima", &"capa", &"travesseiro", &"carretel",
		&"gorro", &"jornal", &"farolete", &"monoculo", &"contas", &"medalha", &"cachecol", &"cinto", &"broche", &"chave", &"mochila", &"bandeira"] as Array[StringName]


static func build(id: StringName) -> ToyKit:
	var k: ToyKit = ToyKit.new()
	match id:
		&"cartola": _top_hat(k)
		&"coroa": _crown(k)
		&"fone": _headphones(k)
		&"raio_x": _x_ray(k)
		&"medalha_porquinho": _pig_medal(k)
		&"meia_trocada": _odd_sock(k)
		&"buzina": _bike_horn(k)
		&"relogio": _watch(k)
		&"ima": _magnet(k)
		&"capa": _cape(k)
		&"travesseiro": _pillow(k)
		&"carretel": _spool(k)
		&"gorro": _nightcap(k)
		&"jornal": _newspaper(k)
		&"farolete": _headlamp(k)
		&"monoculo": _monocle(k)
		&"contas": _beads(k)
		&"medalha": _medal(k)
		&"cachecol": _scarf(k)
		&"cinto": _belt(k)
		&"broche": _badge(k)
		&"chave": _wind_up_key(k)
		&"mochila": _backpack(k)
		&"bandeira": _flag(k)
	return k


## A band around the leg or the head: [param thick] out of the cloth.
static func _band(k: ToyKit, base: Vector3, radius: float, tall: float, thick: float, sides: int = 14, axis: Vector3 = Vector3.UP) -> void:
	k.lathe(base, axis, PackedVector2Array([Vector2(radius, 0.0), Vector2(radius + thick, tall * 0.15), Vector2(radius + thick, tall * 0.85), Vector2(radius, tall)]), sides)


## A closed ring of wire or rope.
static func _hoop(k: ToyKit, center: Vector3, u: Vector3, v: Vector3, radii: Vector2, thick: float, points: int = 14, sides: int = 4) -> void:
	var line: PackedVector3Array = PackedVector3Array()
	var fat: PackedFloat32Array = PackedFloat32Array()
	for n: int in points + 1:
		var a: float = TAU * float(n) / float(points)
		line.append(center + u * cos(a) * radii.x + v * sin(a) * radii.y)
		fat.append(thick)
	k.tube(line, fat, sides)


# --- Head -------------------------------------------------------------------------------------

static func _top_hat(k: ToyKit) -> void:
	k.one_bone(Sock.HEAD)
	k.dye(DARK, Stuff.FELT)
	k.lathe(Vector3(0.0, -0.03, 0.0), Vector3.UP, PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.4, 0.02), Vector2(0.4, 0.06), Vector2(0.23, 0.07), Vector2(0.23, 0.12), Vector2(0.28, 0.52), Vector2(0.25, 0.54), Vector2(0.0, 0.54)]), 16)
	k.dye(RED, Stuff.CLOTH)
	_band(k, Vector3(0.0, 0.04, 0.0), 0.235, 0.1, 0.02, 14)


static func _crown(k: ToyKit) -> void:
	k.one_bone(Sock.HEAD)
	k.dye(GOLD, Stuff.PAPER)
	_band(k, Vector3(0.0, -0.04, 0.0), 0.29, 0.16, 0.025, 14)
	for n: int in 7:
		var a: float = TAU * float(n) / 7.0
		var out: Vector3 = Vector3(sin(a), 0.0, -cos(a))
		var side: Vector3 = Vector3(cos(a), 0.0, sin(a))
		k.dye(GOLD, Stuff.PAPER)
		k.slab(PackedVector2Array([Vector2(-0.135, 0.0), Vector2(0.135, 0.0), Vector2(0.0, 0.25)]), 0.025, Transform3D(side, Vector3.UP, -out, out * 0.302 + Vector3(0.0, 0.1, 0.0)))
		k.dye([RED, TEAL, SKY][n % 3] as Color, Stuff.PLASTIC)
		k.ball(out * 0.325 + Vector3(0.0, 0.05, 0.0), Vector3.ONE * 0.045, 5, 3)


static func _headphones(k: ToyKit) -> void:
	k.one_bone(Sock.HEAD)
	var over: PackedVector3Array = PackedVector3Array()
	for n: int in 9:
		var a: float = PI * float(n) / 8.0
		over.append(Vector3(cos(a) * 0.47, -0.3 + sin(a) * 0.46, 0.03))
	k.dye(DARK, Stuff.PLASTIC)
	k.tube(over, PackedFloat32Array([0.045, 0.045, 0.05, 0.06, 0.06, 0.06, 0.05, 0.045, 0.045]), 6)
	for side: float in [-1.0, 1.0]:
		k.dye(TEAL, Stuff.PLASTIC)
		k.lathe(Vector3(0.37 * side, -0.31, 0.03), Vector3(side, 0.0, 0.0), PackedVector2Array([Vector2(0.2, 0.0), Vector2(0.22, 0.05), Vector2(0.18, 0.15), Vector2(0.0, 0.16)]), 12)
		k.dye(GOLD, Stuff.PLASTIC)
		k.lathe(Vector3(0.525 * side, -0.31, 0.03), Vector3(side, 0.0, 0.0), PackedVector2Array([Vector2(0.09, 0.0), Vector2(0.0, 0.02)]), 8)


static func _nightcap(k: ToyKit) -> void:
	k.one_bone(Sock.HEAD)
	k.dye(PAINT, Stuff.FELT)
	k.cord(PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.02, 0.2, 0.05), Vector3(0.16, 0.36, 0.18), Vector3(0.36, 0.24, 0.3)]), PackedFloat32Array([0.32, 0.25, 0.14, 0.05]), 9, 2)
	k.dye(CREAM, Stuff.FUR)
	_band(k, Vector3(0.0, -0.05, 0.0), 0.3, 0.12, 0.05, 12)
	k.ball(Vector3(0.41, 0.2, 0.33), Vector3.ONE * 0.1, 7, 5)


static func _newspaper(k: ToyKit) -> void:
	k.one_bone(Sock.HEAD)
	k.dye(PAINT, Stuff.PAPER)
	for face: float in [-1.0, 1.0]:
		var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
		for s: int in 7:
			var x: float = float(s) / 3.0 - 1.0
			var open: float = 0.26 * sqrt(maxf(1.0 - x * x, 0.0))
			rows[0].append(Vector3(x * 0.5, -0.02, open * face))
			rows[1].append(Vector3(x * 0.49, 0.14, open * 0.8 * face))
			rows[2].append(Vector3(x * 0.46, 0.44 * (1.0 - absf(x)) + 0.1, 0.004 * face))
		k.sheet(rows, Vector3.ZERO)
		var brim: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for s: int in 7:
			var x: float = float(s) / 3.0 - 1.0
			var open: float = 0.29 * sqrt(maxf(1.0 - x * x, 0.0)) + 0.02
			brim[0].append(Vector3(x * 0.54, -0.05, open * face))
			brim[1].append(Vector3(x * 0.6, 0.12 + 0.05 * absf(x), (open + 0.02) * face))
		k.sheet(brim, Vector3.ZERO)


static func _headlamp(k: ToyKit) -> void:
	k.one_bone(Sock.HEAD)
	k.dye(DARK, Stuff.CLOTH)
	_band(k, Vector3(0.0, -0.05, 0.02), 0.3, 0.1, 0.03, 14)
	var out: Vector3 = Vector3(0.0, 0.35, -0.94)
	k.dye(PAINT, Stuff.PLASTIC)
	k.lathe(Vector3(0.0, 0.04, -0.2), out, PackedVector2Array([Vector2(0.09, 0.0), Vector2(0.13, 0.08), Vector2(0.17, 0.2), Vector2(0.14, 0.21)]), 12)
	k.dye(Color(1.0, 0.86, 0.45), Stuff.GLOW)
	k.lathe(Vector3(0.0, 0.04, -0.2) + out * 0.17, out, PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.1, 0.04), Vector2(0.0, 0.05)]), 10)


# --- Eyes -------------------------------------------------------------------------------------

## Frames only: the eyes stay in sight.
static func _x_ray(k: ToyKit) -> void:
	k.one_bone(Sock.UPPER)
	for side: float in [-1.0, 1.0]:
		k.dye(RED if side < 0.0 else SKY, Stuff.PAPER)
		var at: Vector3 = Vector3(0.265 * side, 0.0, -0.1)
		_hoop(k, at, Vector3.RIGHT, Vector3.UP, Vector2(0.27, 0.27), 0.05, 12, 5)
		k.dye(CREAM, Stuff.PAPER)
		k.tube(PackedVector3Array([at + Vector3(0.25 * side, 0.05, 0.02), at + Vector3(0.24 * side, 0.03, 0.4)]), PackedFloat32Array([0.035, 0.03]), 4)
	k.dye(CREAM, Stuff.PAPER)


static func _monocle(k: ToyKit) -> void:
	k.one_bone(Sock.UPPER)
	k.dye(PAINT, Stuff.METAL)
	var at: Vector3 = Vector3(0.27, 0.0, -0.07)
	_hoop(k, at, Vector3.RIGHT, Vector3.UP, Vector2(0.28, 0.28), 0.045, 16, 5)
	k.dye(GOLD, Stuff.METAL)
	k.tube(PackedVector3Array([at + Vector3(0.28, -0.05, 0.0), Vector3(0.53, -0.24, 0.12), Vector3(0.44, -0.44, 0.3)]), PackedFloat32Array([0.018, 0.018, 0.018]), 4)


# --- Neck -------------------------------------------------------------------------------------

static func _pendant_ribbon(k: ToyKit, cloth: Color) -> void:
	k.one_bone(Sock.NECK)
	k.dye(cloth, Stuff.CLOTH)
	_hoop(k, Vector3(0.0, 0.0, 0.0), Vector3.RIGHT, Vector3(0.0, -0.28, -1.0).normalized(), Vector2(0.32, 0.335), 0.032, 14, 4)


static func _pig_medal(k: ToyKit) -> void:
	_pendant_ribbon(k, RED)
	var out: Vector3 = Vector3(0.0, 0.18, -0.98)
	var at: Vector3 = Vector3(0.0, -0.22, -0.32)
	k.dye(GOLD, Stuff.METAL)
	k.lathe(at, out, PackedVector2Array([Vector2(0.18, 0.0), Vector2(0.2, 0.025), Vector2(0.17, 0.05), Vector2(0.0, 0.05)]), 14)
	k.dye(Color(1.0, 0.62, 0.5), Stuff.PLASTIC)
	k.lathe(at + out * 0.05, out, PackedVector2Array([Vector2(0.12, 0.0), Vector2(0.1, 0.03), Vector2(0.0, 0.035)]), 10)
	k.lathe(at + out * 0.08 + Vector3(0.0, -0.02, 0.0), out, PackedVector2Array([Vector2(0.055, 0.0), Vector2(0.05, 0.03), Vector2(0.0, 0.03)]), 8)
	for side: float in [-1.0, 1.0]:
		k.cone(at + out * 0.06 + Vector3(0.075 * side, 0.08, 0.0), at + out * 0.08 + Vector3(0.1 * side, 0.17, 0.0), 0.04, 4)


## A little sock of another pair worn as a scarf.
static func _odd_sock(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	k.dye(TEAL, Stuff.YARN)
	_hoop(k, Vector3(0.0, 0.0, 0.0), Vector3.RIGHT, Vector3(0.0, -0.12, -1.0).normalized(), Vector2(0.33, 0.33), 0.075, 14, 5)
	k.dye(GOLD, Stuff.YARN)
	k.tube(PackedVector3Array([Vector3(0.2, -0.02, -0.3), Vector3(0.27, -0.2, -0.36), Vector3(0.27, -0.36, -0.36)]), PackedFloat32Array([0.075, 0.09, 0.09]), 7, PackedFloat32Array(), true)
	k.dye(TEAL, Stuff.YARN)
	k.tube(PackedVector3Array([Vector3(0.27, -0.36, -0.36), Vector3(0.27, -0.45, -0.4), Vector3(0.25, -0.48, -0.56)]), PackedFloat32Array([0.092, 0.1, 0.07]), 7, PackedFloat32Array(), true)
	k.dye(GOLD, Stuff.YARN)
	k.ball(Vector3(0.25, -0.48, -0.58), Vector3(0.075, 0.07, 0.07), 6, 4)


static func _beads(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	for n: int in 9:
		var a: float = TAU * float(n) / 9.0
		k.dye(PAINT if n % 2 == 0 else CREAM, Stuff.PLASTIC)
		k.ball(Vector3(sin(a) * 0.32, -0.05 + 0.09 * cos(a) * -1.0, -cos(a) * 0.33), Vector3.ONE * (0.085 if absf(a - PI) > 1.0 else 0.06), 5, 4)


static func _medal(k: ToyKit) -> void:
	_pendant_ribbon(k, CREAM)
	var out: Vector3 = Vector3(0.0, 0.18, -0.98)
	k.dye(PAINT, Stuff.METAL)
	k.lathe(Vector3(0.0, -0.21, -0.32), out, PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.165, 0.03), Vector2(0.13, 0.055), Vector2(0.11, 0.04), Vector2(0.0, 0.04)]), 14)


static func _scarf(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	k.dye(PAINT, Stuff.YARN)
	_hoop(k, Vector3(0.0, 0.0, 0.0), Vector3.RIGHT, Vector3(0.0, -0.1, -1.0).normalized(), Vector2(0.33, 0.33), 0.085, 14, 6)
	k.box(Vector3(-0.17, -0.22, -0.34), Vector3(0.16, 0.36, 0.05), Vector3(8.0, 0.0, -6.0), 0.8)
	k.dye(CREAM, Stuff.YARN)
	k.box(Vector3(-0.2, -0.36, -0.365), Vector3(0.175, 0.07, 0.055), Vector3(8.0, 0.0, -6.0))
	k.box(Vector3(-0.185, -0.24, -0.35), Vector3(0.168, 0.05, 0.055), Vector3(8.0, 0.0, -6.0))


# --- Body -------------------------------------------------------------------------------------

static func _bike_horn(k: ToyKit) -> void:
	k.one_bone(Sock.MIDDLE)
	k.dye(DARK, Stuff.CLOTH)
	_band(k, Vector3(0.0, -0.05, 0.0), LEG - 0.005, 0.07, 0.02, 14)
	var at: Vector3 = Vector3(-0.36, -0.02, 0.02)
	k.dye(RED, Stuff.PLASTIC)
	k.ball(at + Vector3(0.0, 0.0, 0.2), Vector3(0.11, 0.11, 0.14), 8, 5, Vector3(90.0, 0.0, 0.0))
	k.dye(GOLD, Stuff.METAL)
	k.lathe(at + Vector3(0.0, 0.0, 0.1), Vector3(0.0, 0.1, -1.0), PackedVector2Array([Vector2(0.045, 0.0), Vector2(0.045, 0.14), Vector2(0.07, 0.26), Vector2(0.15, 0.36), Vector2(0.12, 0.35), Vector2(0.04, 0.24)]), 12)


static func _watch(k: ToyKit) -> void:
	k.one_bone(Sock.MIDDLE)
	k.dye(RED, Stuff.CLOTH)
	_band(k, Vector3(0.0, -0.07, 0.0), LEG - 0.005, 0.14, 0.02, 14)
	var out: Vector3 = Vector3(0.0, 0.12, -1.0).normalized()
	var at: Vector3 = Vector3(0.0, 0.0, -0.3)
	k.dye(GOLD, Stuff.METAL)
	k.lathe(at, out, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.19, 0.04), Vector2(0.17, 0.08), Vector2(0.14, 0.08)]), 14)
	k.dye(CREAM, Stuff.PAPER)
	k.lathe(at + out * 0.066, out, PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.0, 0.004)]), 12)
	k.dye(DARK, Stuff.PLASTIC)
	k.box(at + out * 0.08 + Vector3(0.0, 0.05, 0.0), Vector3(0.025, 0.12, 0.015))
	k.box(at + out * 0.08 + Vector3(-0.035, 0.0, 0.0), Vector3(0.09, 0.025, 0.015))


static func _magnet(k: ToyKit) -> void:
	k.one_bone(Sock.MIDDLE)
	var bow: PackedVector3Array = PackedVector3Array()
	for n: int in 7:
		var a: float = PI + PI * float(n) / 6.0
		bow.append(Vector3(cos(a) * 0.13, sin(a) * 0.13 - 0.02, -0.33 - 0.02 * sin(a)))
	k.dye(RED, Stuff.PLASTIC)
	k.tube(bow, PackedFloat32Array([0.055, 0.055, 0.055, 0.055, 0.055, 0.055, 0.055]), 6)
	for side: float in [-1.0, 1.0]:
		k.tube(PackedVector3Array([Vector3(0.13 * side, -0.03, -0.33), Vector3(0.13 * side, 0.07, -0.33)]), PackedFloat32Array([0.055, 0.055]), 6)
		k.dye(STEEL, Stuff.METAL)
		k.tube(PackedVector3Array([Vector3(0.13 * side, 0.07, -0.33), Vector3(0.13 * side, 0.15, -0.33)]), PackedFloat32Array([0.057, 0.057]), 6, PackedFloat32Array(), true)
		k.dye(RED, Stuff.PLASTIC)


static func _belt(k: ToyKit) -> void:
	k.one_bone(Sock.MIDDLE)
	k.dye(PAINT, Stuff.YARN)
	for n: int in 2:
		_hoop(k, Vector3(0.0, -0.05 + 0.085 * float(n), 0.0), Vector3(1.0, 0.09 - 0.18 * float(n), 0.0), Vector3(0.0, 0.0, 1.0), Vector2(0.32, 0.31), 0.045, 14, 4)
	k.dye(CREAM, Stuff.WOOD)
	k.tube(PackedVector3Array([Vector3(0.13, -0.02, -0.32), Vector3(0.17, -0.2, -0.36)]), PackedFloat32Array([0.05, 0.06]), 6, PackedFloat32Array(), true)


static func _badge(k: ToyKit) -> void:
	k.one_bone(Sock.MIDDLE)
	var out: Vector3 = Vector3(-0.45, 0.15, -0.9).normalized()
	var at: Vector3 = Vector3(-0.13, 0.03, -0.25)
	k.dye(CREAM, Stuff.METAL)
	k.lathe(at, out, PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.18, 0.03), Vector2(0.14, 0.055)]), 14)
	k.dye(PAINT, Stuff.PLASTIC)
	k.lathe(at + out * 0.05, out, PackedVector2Array([Vector2(0.145, 0.0), Vector2(0.09, 0.03), Vector2(0.0, 0.035)]), 12)


# --- Back -------------------------------------------------------------------------------------

## Tied at the neck; the cloth follows the bones down to the cuff.
static func _cape(k: ToyKit) -> void:
	var rows: Array[PackedVector3Array] = []
	var soft: PackedFloat32Array = PackedFloat32Array()
	for r: int in 5:
		var f: float = float(r) / 4.0
		var row: PackedVector3Array = PackedVector3Array()
		for s: int in 7:
			var x: float = float(s) / 3.0 - 1.0
			var a: float = x * lerpf(1.5, 0.95, f)
			var far: float = lerpf(0.33, 0.5, f) + 0.03 * cos(float(s) * PI) * f
			row.append(Vector3(sin(a) * far * lerpf(1.0, 1.15, f), 0.03 - f * 0.72, -0.28 + cos(a) * far + 0.1 * f))
		rows.append(row)
		soft.append(lerpf(3.0, 1.0, f))
	k.dye(RED, Stuff.CLOTH)
	k.sheet(rows, Vector3(0.0, -0.3, -0.4), soft)
	k.one_bone(Sock.NECK)
	k.dye(GOLD, Stuff.CLOTH)
	_hoop(k, Vector3(0.0, 0.03, -0.28), Vector3.RIGHT, Vector3(0.0, -0.1, -1.0).normalized(), Vector2(0.32, 0.32), 0.045, 14, 4)
	k.ball(Vector3(0.0, 0.0, -0.61), Vector3(0.07, 0.07, 0.05), 7, 4)


static func _straps(k: ToyKit, cloth: Color) -> void:
	k.dye(cloth, Stuff.CLOTH)
	for side: float in [-1.0, 1.0]:
		k.tube(PackedVector3Array([Vector3(0.15 * side, 0.02, 0.02), Vector3(0.27 * side, 0.04, -0.16), Vector3(0.29 * side, -0.06, -0.36), Vector3(0.24 * side, -0.26, -0.44), Vector3(0.27 * side, -0.34, -0.2), Vector3(0.16 * side, -0.34, 0.02)]),
			PackedFloat32Array([0.03, 0.03, 0.03, 0.03, 0.03, 0.03]), 4)


static func _pillow(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	_straps(k, TEAL)
	k.dye(CREAM, Stuff.CLOTH)
	k.ball(Vector3(0.0, -0.12, 0.16), Vector3(0.4, 0.27, 0.17), 10, 6)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			k.cone(Vector3(0.26 * x, -0.12 + 0.17 * y, 0.16), Vector3(0.43 * x, -0.12 + 0.3 * y, 0.16), 0.09, 5)


static func _spool(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	_straps(k, DARK)
	k.dye(Color(0.87, 0.6, 0.34), Stuff.WOOD)
	for end: float in [-1.0, 1.0]:
		k.lathe(Vector3(0.29 * end, -0.14, 0.18), Vector3(end, 0.0, 0.0), PackedVector2Array([Vector2(0.2, -0.03), Vector2(0.22, 0.0), Vector2(0.2, 0.05), Vector2(0.0, 0.05)]), 12)
	k.dye(GOLD, Stuff.YARN)
	k.lathe(Vector3(-0.28, -0.14, 0.18), Vector3.RIGHT, PackedVector2Array([Vector2(0.15, 0.0), Vector2(0.18, 0.14), Vector2(0.18, 0.42), Vector2(0.15, 0.56)]), 12)


static func _wind_up_key(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	k.dye(PAINT, Stuff.METAL)
	k.tube(PackedVector3Array([Vector3(0.0, -0.12, -0.03), Vector3(0.0, -0.12, 0.2)]), PackedFloat32Array([0.05, 0.05]), 7)
	for side: float in [-1.0, 1.0]:
		_hoop(k, Vector3(0.15 * side, -0.12, 0.25), Vector3.RIGHT, Vector3.UP, Vector2(0.13, 0.14), 0.042, 10, 5)
	k.ball(Vector3(0.0, -0.12, 0.24), Vector3.ONE * 0.075, 7, 4)


static func _backpack(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	_straps(k, CREAM)
	k.dye(PAINT, Stuff.CLOTH)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, -0.18, 0.16)), Vector3(0.42, 0.46, 0.26), 0.07)
	k.dye(CREAM, Stuff.CLOTH)
	k.bevel_box(Transform3D(Basis.IDENTITY, Vector3(0.0, -0.26, 0.3)), Vector3(0.28, 0.2, 0.08), 0.03)
	k.dye(GOLD, Stuff.PLASTIC)
	k.ball(Vector3(0.0, -0.05, 0.31), Vector3(0.05, 0.05, 0.03), 7, 4)


static func _flag(k: ToyKit) -> void:
	k.one_bone(Sock.NECK)
	k.dye(Color(0.87, 0.6, 0.34), Stuff.WOOD)
	k.tube(PackedVector3Array([Vector3(0.12, -0.4, 0.04), Vector3(0.16, 0.3, 0.12), Vector3(0.2, 0.95, 0.2)]), PackedFloat32Array([0.03, 0.03, 0.03]), 5, PackedFloat32Array(), true)
	k.dye(PAINT, Stuff.CLOTH)
	var front: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for s: int in 5:
		var f: float = float(s) / 4.0
		for r: int in 3:
			var tall: float = (float(r) - 1.0) * 0.17 * (1.0 - 0.35 * f)
			front[r].append(Vector3(0.19 + 0.46 * f, 0.72 + tall, 0.19 + 0.06 * sin(f * 5.0)))
	k.sheet(front, Vector3(0.4, 0.72, 5.0))
	k.sheet(front, Vector3(0.4, 0.72, -5.0))
	k.dye(CREAM, Stuff.CLOTH)
	k.ball(Vector3(0.2, 0.97, 0.2), Vector3.ONE * 0.055, 6, 4)
