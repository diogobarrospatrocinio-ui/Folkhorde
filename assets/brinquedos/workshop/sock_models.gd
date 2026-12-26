extends RefCounted
## The heroine: a sock turned into a hand puppet. One body (cuff, leg, heel, two jaws made of
## the foot) and four versions. Looks along -Z, cuff on y = 0. Two bones per vertex, so the
## knit bends like cloth; the bones are listed in puppets/sock_puppet.gd.

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const Ring: GDScript = preload("res://assets/brinquedos/workshop/knit_ring.gd")
const Stuff := ToyKit.Stuff

const CUFF: int = 0
const LOW: int = 1
const MIDDLE: int = 2
const NECK: int = 3
const HEAD: int = 4
const UPPER: int = 5
const LOWER: int = 6
const TUFT: int = 7
const BROW_BIG: int = 8
const BROW_SMALL: int = 9
const EYE_BIG: int = 10
const EYE_SMALL: int = 11
const DANGLE: int = 12
const BONE_COUNT: int = 13

const SIDES: int = 24
## Stitches in a whole turn, and the height of a row.
const COLUMNS: int = 30
const ROW: float = 0.052

const CREAM: Color = Color(0.96, 0.9, 0.78)
const INK: Color = Color(0.1, 0.08, 0.1)
const LIP: Color = Color(0.5, 0.09, 0.1)
const LINING: Color = Color(0.62, 0.12, 0.12)
const TONGUE: Color = Color(0.95, 0.5, 0.45)
const GOLD: Color = Color(0.95, 0.72, 0.25)

## Shape of the version: height of the leg, width, size of the head.
var tall: float = 1.0
var fat: float = 1.0
var head: float = 1.0
var hinge: Vector3 = Vector3.ZERO
var hinge_row: float = 0.0
var toe_row: float = 0.0
var neck_row: float = 0.0
var joints: PackedVector3Array = PackedVector3Array()
## Knitting chart: one pixel per stitch (alpha 0 = a hole).
var chart: Image

var _k: ToyKit


static func versions() -> Array[StringName]:
	return [&"comum", &"general", &"furada", &"bebe"] as Array[StringName]


func build(version: StringName) -> ArrayMesh:
	_k = ToyKit.new()
	if version == &"bebe":
		tall = 0.4
		fat = 0.95
		head = 0.98
	_body()
	match version:
		&"comum":
			_common()
		&"general":
			_general()
		&"furada":
			_holed()
		&"bebe":
			_baby()
	var mesh: ArrayMesh = _k.finish(true)
	mesh.set_meta(&"joints", joints)
	return mesh


func triangles() -> int:
	return _k.triangle_count()


# --- The body ---------------------------------------------------------------------------------

func _body() -> void:
	var t: float = tall
	var plan: Array[Array] = [
		# y, z, tilt, width, depth, heel
		[0.0, 0.05, 0.0, 0.45, 0.43, 0.0], [0.05, 0.05, 0.0, 0.465, 0.445, 0.0], [0.15, 0.05, 0.0, 0.42, 0.4, 0.0], [0.27, 0.05, 0.0, 0.375, 0.36, 0.0],
		[0.3, 0.05, 0.0, 0.33, 0.32, 0.0], [0.5, 0.05, 0.0, 0.292, 0.285, 0.0], [0.7, 0.055, 0.0, 0.282, 0.275, 0.0], [0.88, 0.05, 8.0, 0.285, 0.28, 0.0],
		[1.04, 0.03, 25.0, 0.3, 0.3, 0.04], [1.17, -0.02, 46.0, 0.335, 0.33, 0.1], [1.265, -0.11, 68.0, 0.368, 0.345, 0.08], [1.31, -0.22, 90.0, 0.39, 0.35, 0.02]]
	var heights: PackedFloat32Array = PackedFloat32Array()
	var rows: PackedFloat32Array = PackedFloat32Array()
	var centers: PackedVector3Array = PackedVector3Array()
	var row: float = 0.0
	for n: int in plan.size():
		var y: float = plan[n][0]
		# Only the leg gets shorter; the cuff and the head keep their shape.
		if y > 0.3:
			y = 0.3 + (y - 0.3) * t if y <= 0.88 else y - 0.58 * (1.0 - t)
		var center: Vector3 = Vector3(0.0, y, plan[n][1] as float)
		if n > 0:
			row += (center - centers[n - 1]).length() * (1.25 if n > 8 else 1.0) / ROW
		centers.append(center)
		heights.append(y)
		rows.append(row)
	hinge = centers[plan.size() - 1]
	hinge_row = row
	neck_row = rows[8]
	joints = PackedVector3Array([Vector3(0.0, 0.0, 0.05), Vector3(0.0, heights[4], 0.05), Vector3(0.0, lerpf(heights[4], heights[7], 0.55), 0.05), Vector3(0.0, heights[7], 0.05),
		centers[9], hinge, hinge, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
	var rings: Array[Ring] = []
	for n: int in plan.size():
		var bone: float = _bone_at(heights[n]) if n < 9 else (3.6 if n == 9 else 4.0)
		var wide: float = fat if n < 8 else lerpf(fat, head, clampf(float(n - 7) / 3.0, 0.0, 1.0))
		rings.append(Ring.new(centers[n], deg_to_rad(plan[n][2] as float), Vector2(plan[n][3] as float, plan[n][4] as float) * wide, rows[n], bone, (plan[n][5] as float) * head))
	var first: int = _k._positions.size()
	_k.dye(Color.WHITE, Stuff.KNIT)
	_k.sweep(rings, SIDES, float(COLUMNS))
	# The two jaws: the upper and the lower half of the foot.
	for upper: bool in [true, false]:
		var from: float = 0.0 if upper else PI
		var outer: Array[Ring] = []
		var shares: PackedFloat32Array = PackedFloat32Array([0.0, 0.55, 1.0])
		for j: int in 8:
			var ring: Ring = _jaw_ring(float(j) / 7.0, upper, 1.0)
			ring.bone = float(HEAD) + (shares[j] if j < 3 else 1.0) * 0.9999
			outer.append(ring)
		_k.dye(Color.WHITE, Stuff.KNIT)
		_jaw_sweep(outer, from, UPPER if upper else LOWER, false)
	_weld(first)
	toe_row = _jaw_ring(1.0, true, 1.0).row
	for upper: bool in [true, false]:
		var inner: Array[Ring] = []
		for j: int in 8:
			var ring: Ring = _jaw_ring(float(j) / 7.0, upper, 0.9)
			ring.bone = float(HEAD) + ([0.0, 0.55, 1.0][mini(j, 2)] as float) * 0.9999
			ring.row = float(j) / 7.0
			inner.append(ring)
		_k.dye(LINING, Stuff.LINING)
		_jaw_sweep(inner, 0.0 if upper else PI, UPPER if upper else LOWER, true)
		_lip(upper)
	# The light she carries inside.
	var fan: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	for s: int in SIDES + 1:
		var a: float = TAU * float(s) / float(SIDES)
		fan[0].append(_jaw_ring(0.0, a <= PI, 0.9).point(a))
		fan[1].append(hinge + Vector3(cos(a) * 0.05, sin(a) * 0.05, 0.1))
	_k.dye(Color(1.0, 0.66, 0.24), Stuff.GLOW)
	_k.one_bone(HEAD)
	_k.sheet(fan, hinge + Vector3(0.0, 0.0, 2.0))
	# Tongue.
	_k.quiet = true
	_k.dye(TONGUE, Stuff.FELT)
	_k.one_bone(LOWER)
	_k.ball(hinge + Vector3(0.0, -0.12, -0.36) * head, Vector3(0.17, 0.045, 0.3) * head, 10, 5, Vector3(-9.0, 0.0, 0.0))
	_k.dye(TONGUE.darkened(0.25), Stuff.FELT)
	_k.ball(hinge + Vector3(0.0, -0.095, -0.35) * head, Vector3(0.012, 0.03, 0.22) * head, 4, 4, Vector3(-9.0, 0.0, 0.0))
	_k.quiet = false


## A ring of a jaw: [param u] 0 = the hinge, 1 = the tip of the toe. Only half of it is skin.
func _jaw_ring(u: float, upper: bool, inside: float) -> Ring:
	var angle: float = u * PI * 0.5
	var s: float = sin(angle)
	var round_off: float = pow(maxf(cos(angle), 0.0), 0.55) if u < 0.9999 else 0.0
	var reach: float = (0.8 if upper else 0.76) * head * s * (1.0 if inside > 0.99 else 0.96)
	var wide: float = 0.39 * head * round_off * (1.0 + 0.07 * sin(PI * s)) * (1.0 if upper else 0.99)
	var high: float = lerpf(0.35, 0.26, s) * round_off if upper else lerpf(0.35, 0.2, pow(s, 0.6)) * round_off
	# The line of the mouth goes down from its corners: a smile, from the front and from the side.
	var line: float = -(0.13 * pow(s, 1.3) + 0.035 * sin(PI * s)) * head
	var center: Vector3 = hinge + Vector3(0.0, line, -reach)
	var ring: Ring = Ring.new(center, PI * 0.5, Vector2(wide * inside, high * head * (inside if inside > 0.99 else 0.72)), hinge_row + s * 0.95 * head / ROW, 0.0)
	ring.bump = 0.02 * head * (1.0 - s) if upper and inside > 0.99 else 0.0
	return ring


func _jaw_sweep(rings: Array[Ring], from: float, bone: int, inside_out: bool) -> void:
	var first: int = _k._positions.size()
	var sides: int = int(SIDES / 2.0)
	for ring: Ring in rings:
		_k.bones(HEAD, bone, (ring.bone - float(HEAD)) / 0.9999)
		for s: int in sides + 1:
			var a: float = from + PI * float(s) / float(sides)
			_k.fabric = Vector2(a / TAU * float(COLUMNS), ring.row)
			_k._vertex(ring.point(a), 0.0)
	var wide: int = sides + 1
	for r: int in rings.size() - 1:
		var middle: Vector3 = (rings[r].center + rings[r + 1].center) * 0.5
		# The lining looks into the mouth.
		var behind: Vector3 = middle if not inside_out else middle + Vector3(0.0, 50.0 if from < 1.0 else -50.0, 0.0)
		for s: int in sides:
			var v: int = first + r * wide + s
			_k._face(v, v + wide, v + 1, behind)
			_k._face(v + 1, v + wide, v + wide + 1, behind)
	_k._finish(first)
	_k.one_bone(HEAD)
	_k.fabric = Vector2.ZERO


## Vertices in the same place share their normal: no line where two pieces of skin meet.
func _weld(first: int) -> void:
	var sums: Dictionary[Vector3i, Vector3] = {}
	for v: int in range(first, _k._positions.size()):
		var key: Vector3i = Vector3i((_k._positions[v] * 2000.0).round())
		sums[key] = (sums[key] if sums.has(key) else Vector3.ZERO) + _k._normals[v]
	for v: int in range(first, _k._positions.size()):
		var sum: Vector3 = sums[Vector3i((_k._positions[v] * 2000.0).round())]
		if sum.length_squared() > 0.000001:
			_k._normals[v] = sum.normalized()


## A cord sewn along the edge of a jaw: the mouth reads from far away.
func _lip(upper: bool) -> void:
	var points: PackedVector3Array = PackedVector3Array()
	var radii: PackedFloat32Array = PackedFloat32Array()
	for j: int in range(-7, 8):
		var ring: Ring = _jaw_ring(1.0 - absf(float(j)) / 7.0, upper, 1.0)
		var side: float = 1.0 if j < 0 else -1.0
		points.append(ring.center + Vector3(ring.radii.x * side * 0.985, 0.01 if upper else -0.01, 0.0))
		radii.append((0.03 if absi(j) < 7 else 0.018) * head)
	_k.dye(LIP, Stuff.YARN)
	_k.one_bone(UPPER if upper else LOWER)
	_k.cord(points, radii, 6, 2)


func _bone_at(y: float) -> float:
	# Whole numbers half way between two joints, so that each joint bends softly.
	var stops: PackedFloat32Array = PackedFloat32Array()
	for j: int in 4:
		stops.append((joints[j].y + joints[j + 1].y) * 0.5)
	if y <= stops[0]:
		return 0.0
	for j: int in 3:
		if y <= stops[j + 1]:
			return float(j) + (y - stops[j]) / (stops[j + 1] - stops[j])
	return 3.0


## A point of the upper jaw and which way it looks: [param u] 0..1 from hinge to toe, [param a]
## = angle (90° = the top).
func _on_jaw(u: float, a: float) -> Array[Vector3]:
	var at: Vector3 = _jaw_ring(u, true, 1.0).point(a)
	var ahead: Vector3 = _jaw_ring(u + 0.02, true, 1.0).point(a) - at
	var around: Vector3 = _jaw_ring(u, true, 1.0).point(a + 0.02) - at
	var normal: Vector3 = around.cross(ahead).normalized()
	if normal.dot(at - hinge - Vector3(0.0, 0.0, -0.2)) < 0.0:
		normal = -normal
	return [at, normal] as Array[Vector3]


# --- Face -------------------------------------------------------------------------------------

## A felt disc and a button: [param side] 1 = right of the sock.
func _eye(u: float, a: float, radius: float, felt: Color, body: Color, thread: Color, holes: int, bone: int, brow: Color, brow_bone: int, tilt: float) -> void:
	var spot: Array[Vector3] = _on_jaw(u, deg_to_rad(a))
	# Turned to the front and up: she looks at the player.
	var normal: Vector3 = (spot[1] * Vector3(0.62, 1.0, 1.0) + Vector3(0.0, 0.42, -0.95)).normalized()
	var at: Vector3 = spot[0] + normal * 0.01
	joints[bone] = at
	_k.one_bone(UPPER)
	_k.dye(felt, Stuff.FELT)
	_k.lathe(at - normal * 0.05 * head, normal, PackedVector2Array([Vector2(radius * 1.36, 0.0), Vector2(radius * 1.4, 0.05 * head), Vector2(radius * 1.3, 0.075 * head), Vector2(0.0, 0.085 * head)]), 16)
	_k.one_bone(bone)
	_k.button(at + normal * 0.03 * head, normal, Vector3.RIGHT.rotated(normal, 0.5), radius, body, thread, holes, 18)
	# Eyebrow: a thick piece of yarn behind the eye.
	var back: Vector3 = (Vector3(0.0, 0.55, 0.83) - normal * normal.dot(Vector3(0.0, 0.55, 0.83))).normalized()
	var across: Vector3 = normal.cross(back).normalized()
	if across.x < 0.0:
		across = -across
	var middle: Vector3 = at + back * radius * 1.62 + normal * 0.09 * head
	joints[brow_bone] = middle
	_k.dye(brow, Stuff.YARN)
	_k.one_bone(brow_bone)
	_k.cord(PackedVector3Array([middle - across * radius * 1.25 - back * radius * (0.3 + tilt), middle - across * radius * 0.5 + normal * 0.015, middle + across * radius * 0.5 + normal * 0.015, middle + across * radius * 1.25 - back * radius * (0.3 - tilt)]),
		PackedFloat32Array([0.022, 0.044, 0.044, 0.022]) if radius > 0.13 else PackedFloat32Array([0.018, 0.036, 0.036, 0.018]), 6)


## Strands of yarn that come out of the heel.
func _strands(count: int, length: float, thick: float, colors: Array[Color], spread: float, droop: float) -> void:
	var root: Vector3 = joints[TUFT]
	_k.one_bone(TUFT)
	for n: int in count:
		var a: float = TAU * float(n) * 0.618034
		var out: Vector3 = Vector3(cos(a), 0.0, sin(a)) * spread * sqrt((float(n) + 0.6) / float(count))
		var long: float = length * (0.8 + 0.35 * absf(sin(float(n) * 2.3)))
		var up: Vector3 = Vector3(0.0, 0.8, 0.35)
		var tip: Vector3 = root + up * long * (0.75 - out.length() * droop) + out * 1.5
		_k.dye(colors[n % colors.size()], Stuff.YARN)
		_k.cord(PackedVector3Array([root + out * 0.12, root + up * long * 0.45 + out * 0.45, root + up * long * 0.85 + out * 1.0, tip]), PackedFloat32Array([thick, thick, thick * 1.05, thick * 0.7]), 5, 2)


func _top_of_heel() -> Vector3:
	return joints[HEAD] + Vector3(0.0, 0.3, 0.27) * head


# --- Versions ---------------------------------------------------------------------------------

func _start_chart(base: Color) -> void:
	chart = Image.create(COLUMNS, 64, false, Image.FORMAT_RGBA8)
	chart.fill(base)


func _row_fill(from: float, to: float, c: Color) -> void:
	for y: int in range(maxi(roundi(from), 0), mini(roundi(to), 64)):
		for x: int in COLUMNS:
			chart.set_pixel(x, y, c)


## Heel and toe in another colour, like in a real sock.
func _heel_and_toe(heel: Color, toe: Color, toe_rows: float) -> void:
	for y: int in range(roundi(neck_row) - 2, roundi(hinge_row) + 2):
		var f: float = (float(y) - neck_row + 2.0) / (hinge_row - neck_row + 4.0)
		var half: float = 7.0 * sin(PI * clampf(f, 0.0, 1.0))
		for x: int in 16:
			if absf(float(x) + 0.5 - 7.5) <= half:
				chart.set_pixel(x, y, heel)
	_row_fill(toe_row - toe_rows, 64.0, toe)


## [param turn] = when this hole closes (0..1): the red of its pixels, read by the shader.
func _hole(column: float, row: float, radius: Vector2, turn: float) -> void:
	for y: int in 64:
		for x: int in COLUMNS:
			var dx: float = fposmod(float(x) + 0.5 - column + float(COLUMNS) * 0.5, float(COLUMNS)) - float(COLUMNS) * 0.5
			var d: float = Vector2(dx / radius.x, (float(y) + 0.5 - row) / radius.y).length()
			if d < 1.0:
				chart.set_pixel(x, y, Color(turn, 0.0, 0.0, 0.0))
			elif d < 1.45 and chart.get_pixel(x, y).a > 0.5:
				chart.set_pixel(x, y, chart.get_pixel(x, y).darkened(0.35))


## Comum: stripes, mustard yarn, one huge button and a tiny one.
func _common() -> void:
	var red: Color = Color(0.86, 0.24, 0.15)
	var teal: Color = Color(0.1, 0.5, 0.52)
	_start_chart(CREAM)
	_row_fill(0.0, 6.0, teal)
	_row_fill(2.0, 3.0, CREAM)
	for n: int in 8:
		_row_fill(8.0 + 5.0 * float(n), 10.0 + 5.0 * float(n), red)
	_heel_and_toe(teal, teal, 5.0)
	_eye(0.2, 50.0, 0.2, Color(1.0, 0.97, 0.88), Color(0.09, 0.08, 0.1), Color(1.0, 0.96, 0.85), 4, EYE_BIG, INK, BROW_BIG, 0.12)
	_eye(0.3, 131.0, 0.13, Color(1.0, 0.97, 0.88), Color(0.98, 0.72, 0.12), Color(0.35, 0.1, 0.08), 2, EYE_SMALL, INK, BROW_SMALL, -0.12)
	joints[TUFT] = _top_of_heel()
	_strands(11, 0.36, 0.036, [Color(0.98, 0.7, 0.16), Color(0.93, 0.56, 0.1)] as Array[Color], 0.2, 0.9)
	# A darned patch on the leg.
	_k.one_bone(MIDDLE)
	_flat_patch(Vector3(0.15, joints[MIDDLE].y + 0.04, -0.2), Vector3(0.62, 0.1, -0.78), 0.12, Color(0.98, 0.76, 0.3), Color(0.2, 0.12, 0.1))


func _flat_patch(at: Vector3, normal: Vector3, half: float, cloth: Color, thread: Color) -> void:
	var n: Vector3 = normal.normalized()
	var u: Vector3 = Vector3.UP.cross(n).normalized().rotated(n, 0.2)
	var v: Vector3 = n.cross(u)
	var rows: Array[PackedVector3Array] = []
	for r: int in 3:
		var row: PackedVector3Array = PackedVector3Array()
		for s: int in 3:
			var bend: float = 0.02 - 0.03 * absf(float(s) - 1.0)
			row.append(at + u * (float(s) - 1.0) * half + v * (float(r) - 1.0) * half + n * bend)
		rows.append(row)
	_k.dye(cloth, Stuff.CLOTH)
	var keep: float = _k.soft_bone
	_k.sheet(rows, at - n)
	_k.soft_bone = keep
	_k.dye(thread, Stuff.YARN)
	for side: int in 4:
		for m: int in 2:
			var f: float = float(m) - 0.5
			var edge: Vector3 = [v * -1.0 + u * f, u + v * f, v + u * f, u * -1.0 + v * f][side]
			var out: Vector3 = [v * -1.0, u, v, u * -1.0][side]
			_k.stitch(at + edge * half - out * half * 0.22 + n * 0.012, at + edge * half + out * half * 0.24, n, 0.014)


## General: navy wool, newspaper hat, moustache, epaulettes and a bottle-cap medal.
func _general() -> void:
	var navy: Color = Color(0.13, 0.22, 0.42)
	var red: Color = Color(0.8, 0.17, 0.14)
	_start_chart(navy)
	_row_fill(0.0, 6.0, red)
	_row_fill(5.0, 6.0, GOLD)
	_row_fill(8.0, 9.0, GOLD)
	# A zigzag of gold around the head, two rows of buttons down the chest.
	for x: int in COLUMNS:
		chart.set_pixel(x, roundi(toe_row - 8.0) + absi(x % 6 - 3), GOLD)
	_heel_and_toe(red, red, 4.0)
	_eye(0.2, 130.0, 0.18, Color(1.0, 0.95, 0.82), Color(0.09, 0.08, 0.1), GOLD, 4, EYE_BIG, Color(0.92, 0.9, 0.84), BROW_BIG, -0.3)
	_eye(0.26, 50.0, 0.14, Color(1.0, 0.95, 0.82), Color(0.8, 0.18, 0.14), CREAM, 4, EYE_SMALL, Color(0.92, 0.9, 0.84), BROW_SMALL, 0.3)
	# Moustache, wide enough to be seen from above.
	_k.one_bone(UPPER)
	var tip: Vector3 = _jaw_ring(0.8, true, 1.0).point(PI * 0.5) + Vector3(0.0, -0.09, -0.11)
	for side: float in [-1.0, 1.0]:
		_k.dye(Color(0.94, 0.92, 0.87), Stuff.YARN)
		_k.cord(PackedVector3Array([tip + Vector3(0.0, 0.0, 0.0), tip + Vector3(0.14 * side, 0.02, -0.02), tip + Vector3(0.29 * side, -0.03, 0.05), tip + Vector3(0.41 * side, 0.06, 0.12), tip + Vector3(0.42 * side, 0.17, 0.12)]),
			PackedFloat32Array([0.05, 0.075, 0.06, 0.035, 0.0]), 7)
	# Epaulettes: a gold pad and its fringe.
	for side: float in [-1.0, 1.0]:
		_k.one_bone(NECK)
		var at: Vector3 = joints[NECK] + Vector3(0.29 * side, 0.02, 0.0)
		_k.dye(GOLD, Stuff.YARN)
		_k.ball(at, Vector3(0.15, 0.06, 0.17), 10, 4, Vector3(0.0, 0.0, -18.0 * side))
		for n: int in 7:
			var a: float = PI * (float(n) / 6.0 - 0.5)
			var root: Vector3 = at + Vector3(cos(a) * 0.13 * side, -0.03, sin(a) * 0.15)
			_k.limb(root, root + Vector3(cos(a) * 0.05 * side, -0.13, sin(a) * 0.03), 0.024, 0.02, 4)
	# Medal: a ribbon and a bottle cap.
	_k.one_bone(MIDDLE)
	var chest: Vector3 = Vector3(-0.1, joints[MIDDLE].y + 0.12, -0.235)
	_k.dye(red, Stuff.CLOTH)
	_k.box(chest, Vector3(0.1, 0.15, 0.03), Vector3(0.0, 14.0, 0.0))
	_k.dye(CREAM, Stuff.CLOTH)
	_k.box(chest + Vector3(0.0, 0.0, -0.006), Vector3(0.03, 0.152, 0.03), Vector3(0.0, 14.0, 0.0))
	_k.dye(GOLD, Stuff.METAL)
	_k.lathe(chest + Vector3(0.0, -0.14, -0.0), Vector3(-0.25, 0.0, -1.0), PackedVector2Array([Vector2(0.115, 0.0), Vector2(0.1, 0.05), Vector2(0.075, 0.055), Vector2(0.0, 0.045)]), 14)
	for n: int in 5:
		_k.dye(red, Stuff.PLASTIC)
		var a: float = TAU * float(n) / 5.0
		_k.ball(chest + Vector3(-0.012, -0.14, -0.055) + Vector3(sin(a), cos(a), 0.0) * 0.045, Vector3(0.02, 0.02, 0.01), 5, 3)
	joints[TUFT] = joints[HEAD] + Vector3(0.0, 0.36, 0.05)
	_paper_hat(joints[TUFT] + Vector3(0.0, 0.03, 0.0))


## The hat folded from a sheet of newspaper.
func _paper_hat(at: Vector3) -> void:
	_k.one_bone(TUFT)
	_k.dye(Color(0.9, 0.88, 0.8), Stuff.PAPER)
	for face: float in [-1.0, 1.0]:
		var crown: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
		for s: int in 9:
			var x: float = float(s) / 4.0 - 1.0
			var open: float = 0.24 * sqrt(maxf(1.0 - x * x, 0.0))
			var peak: float = 0.5 * (1.0 - absf(x)) + 0.06
			crown[0].append(at + Vector3(x * 0.46, 0.02, open * face))
			crown[1].append(at + Vector3(x * 0.46, lerpf(0.02, peak, 0.5), open * 0.62 * face))
			crown[2].append(at + Vector3(x * 0.45, peak, 0.004 * face))
		_k.sheet(crown, at)
		# Upturned brim.
		var brim: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
		for s: int in 9:
			var x: float = float(s) / 4.0 - 1.0
			var open: float = 0.27 * sqrt(maxf(1.0 - x * x, 0.0))
			brim[0].append(at + Vector3(x * 0.5, -0.02, (open + 0.01) * face))
			brim[1].append(at + Vector3(x * 0.56, 0.16 + 0.07 * absf(x), (open * 0.92 + 0.035) * face))
		_k.dye(Color(0.99, 0.97, 0.9), Stuff.PAPER)
		_k.sheet(brim, at)
		_k.sheet(brim, at + Vector3(0.0, 0.0, 4.0 * face))
		_k.dye(Color(0.9, 0.88, 0.8), Stuff.PAPER)
	# A cockade.
	_k.dye(Color(0.8, 0.17, 0.14), Stuff.FELT)
	_k.lathe(at + Vector3(0.0, 0.1, -0.29), Vector3(0.0, 0.15, -1.0), PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.1, 0.02), Vector2(0.0, 0.03)]), 9)
	_k.dye(GOLD, Stuff.METAL)
	_k.lathe(at + Vector3(0.0, 0.103, -0.31), Vector3(0.0, 0.15, -1.0), PackedVector2Array([Vector2(0.05, 0.0), Vector2(0.045, 0.025), Vector2(0.0, 0.035)]), 8)


## Furada: worn out, full of holes that let her light out; one eye hangs by a thread.
func _holed() -> void:
	var wool: Color = Color(0.6, 0.6, 0.55)
	var band: Color = Color(0.78, 0.6, 0.24)
	_start_chart(wool)
	_row_fill(0.0, 6.0, band)
	for n: int in 3:
		_row_fill(10.0 + 6.0 * float(n), 11.0 + 6.0 * float(n), band.darkened(0.15))
	_heel_and_toe(band, wool, 1.0)
	# The big toe came out of this one.
	_hole(9.6, toe_row - 6.5, Vector2(2.9, 3.0), 0.9)
	_hole(1.6, hinge_row + 6.5, Vector2(1.7, 1.9), 0.45)
	_hole(25.0, 15.0, Vector2(2.3, 2.6), 0.6)
	_hole(18.0, 10.5, Vector2(1.5, 1.7), 0.15)
	_hole(3.2, 12.5, Vector2(2.0, 2.2), 0.3)
	_hole(9.0, 17.0, Vector2(1.7, 1.8), 0.75)
	_eye(0.19, 50.0, 0.19, Color(0.86, 0.82, 0.7), Color(0.42, 0.24, 0.12), Color(0.95, 0.9, 0.75), 4, EYE_BIG, INK, BROW_BIG, 0.3)
	# Where the other eye was: a cross of thread. The button hangs beside the mouth.
	var spot: Array[Vector3] = _on_jaw(0.22, deg_to_rad(133.0))
	var n: Vector3 = spot[1]
	var u: Vector3 = Vector3(1.0, 0.0, 0.0) - n * n.x
	u = u.normalized()
	var v: Vector3 = n.cross(u)
	_k.one_bone(UPPER)
	_k.dye(INK, Stuff.YARN)
	_k.stitch(spot[0] - (u + v) * 0.08, spot[0] + (u + v) * 0.08, n, 0.02)
	_k.stitch(spot[0] - (u - v) * 0.08, spot[0] + (u - v) * 0.08, n, 0.022)
	joints[DANGLE] = spot[0]
	joints[EYE_SMALL] = spot[0]
	joints[BROW_SMALL] = spot[0]
	_k.one_bone(DANGLE)
	var low: Vector3 = Vector3(-0.47, spot[0].y - 0.34, spot[0].z - 0.1)
	_k.dye(INK, Stuff.YARN)
	_k.cord(PackedVector3Array([spot[0], Vector3(-0.41, spot[0].y - 0.03, spot[0].z - 0.02), Vector3(-0.47, spot[0].y - 0.16, spot[0].z - 0.07), low]), PackedFloat32Array([0.013, 0.013, 0.013, 0.013]), 4)
	_k.button(low + Vector3(0.0, -0.1, 0.0), Vector3(-0.75, 0.25, -0.62), Vector3.UP, 0.135, Color(0.2, 0.45, 0.6), INK, 2, 16)
	joints[TUFT] = _top_of_heel()
	_strands(5, 0.42, 0.026, [Color(0.5, 0.36, 0.2), wool.lightened(0.2)] as Array[Color], 0.24, 1.6)
	# A plaid patch on the forehead, badly sewn, and a safety pin that closes the heel.
	_k.one_bone(UPPER)
	var brow: Array[Vector3] = _on_jaw(0.52, deg_to_rad(62.0))
	_flat_patch(brow[0] + brow[1] * 0.0, brow[1], 0.13, Color(0.72, 0.25, 0.18), INK)
	_k.one_bone(NECK)
	var pin: Vector3 = Vector3(0.0, joints[NECK].y - 0.12, -0.27)
	_k.dye(Color(0.8, 0.82, 0.86), Stuff.METAL)
	_k.cord(PackedVector3Array([pin + Vector3(-0.15, 0.0, 0.0), pin + Vector3(0.12, 0.03, -0.02), pin + Vector3(0.17, 0.0, -0.02), pin + Vector3(0.12, -0.035, -0.02), pin + Vector3(-0.14, -0.05, -0.0)]), PackedFloat32Array([0.013, 0.013, 0.02, 0.013, 0.013]), 5)
	_k.dye(Color(0.8, 0.82, 0.86), Stuff.METAL)
	_k.ball(pin + Vector3(-0.16, -0.025, -0.005), Vector3(0.05, 0.045, 0.03), 7, 4)
	# Loose ends of wool.
	for loose: Array in [[0.29, 0.62, -0.08, 0.13, -0.16, LOW], [-0.27, 0.5, -0.1, -0.1, -0.2, LOW], [0.2, 0.35, -0.3, 0.08, -0.2, CUFF], [-0.25, 0.86, 0.12, -0.14, -0.14, MIDDLE]]:
		_k.one_bone(loose[5] as int)
		_k.dye(wool.lightened(0.15), Stuff.YARN)
		var a: Vector3 = Vector3(loose[0] as float, loose[1] as float, loose[2] as float)
		_k.quiet = true
		_k.cord(PackedVector3Array([a, a + Vector3((loose[3] as float) * 0.8, 0.03, -0.03), a + Vector3(loose[3] as float, (loose[4] as float) * 0.6, -0.05), a + Vector3((loose[3] as float) * 0.7, loose[4] as float, -0.02)]), PackedFloat32Array([0.016, 0.016, 0.015, 0.01]), 4)
		_k.quiet = false


## De bebê: short and chubby, lace on the cuff, a satin bow and a dummy on a ribbon.
func _baby() -> void:
	var mint: Color = Color(0.62, 0.87, 0.78)
	var milk: Color = Color(1.0, 0.97, 0.9)
	var peach: Color = Color(1.0, 0.7, 0.52)
	_start_chart(mint)
	_row_fill(0.0, 5.0, milk)
	# Hearts of stitches around the cheeks and the leg.
	for spot: Vector2i in [Vector2i(3, 5), Vector2i(12, 5), Vector2i(7, 10), Vector2i(18, 4), Vector2i(26, 4), Vector2i(22, 9), Vector2i(17, -9), Vector2i(27, -9)] as Array[Vector2i]:
		for dot: Vector2i in [Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, -1)] as Array[Vector2i]:
			chart.set_pixel(posmod(spot.x + dot.x, COLUMNS), roundi(hinge_row) + spot.y + dot.y, Color(1.0, 0.55, 0.42))
	_heel_and_toe(milk, milk, 3.0)
	_eye(0.24, 49.0, 0.185, milk, Color(0.12, 0.1, 0.12), milk, 4, EYE_BIG, Color(0.45, 0.3, 0.22), BROW_BIG, -0.1)
	_eye(0.24, 131.0, 0.16, milk, Color(0.35, 0.6, 0.85), milk, 2, EYE_SMALL, Color(0.45, 0.3, 0.22), BROW_SMALL, 0.1)
	# Lace.
	_k.one_bone(CUFF)
	_k.dye(milk.darkened(0.14), Stuff.CLOTH)
	for layer: int in 2:
		var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
		for s: int in 49:
			var a: float = TAU * float(s) / 48.0
			var wave: float = 0.035 * sin(a * 12.0 + float(layer) * 1.5)
			for r: int in 3:
				var reach: float = 0.4 + 0.085 * float(r) + wave * float(r) * 0.6
				rows[r].append(Vector3(cos(a) * reach, 0.19 - 0.07 * float(layer) - 0.045 * float(r) + absf(wave) * 0.6, 0.05 + sin(a) * reach * 0.97))
		_k.sheet(rows, Vector3(0.0, -3.0, 0.05))
	# Bow.
	joints[TUFT] = _top_of_heel() + Vector3(0.0, -0.02, 0.0)
	_k.one_bone(TUFT)
	var knot: Vector3 = joints[TUFT] + Vector3(0.0, 0.05, 0.02)
	_k.dye(peach, Stuff.CLOTH)
	for side: float in [-1.0, 1.0]:
		_k.cord(PackedVector3Array([knot, knot + Vector3(0.12 * side, 0.09, 0.0), knot + Vector3(0.28 * side, 0.12, 0.02), knot + Vector3(0.35 * side, 0.03, 0.02), knot + Vector3(0.27 * side, -0.05, 0.02), knot + Vector3(0.1 * side, -0.02, 0.0), knot]),
			PackedFloat32Array([0.04, 0.06, 0.075, 0.08, 0.075, 0.055, 0.04]), 6, 2)
		_k.tube(PackedVector3Array([knot, knot + Vector3(0.1 * side, -0.05, 0.12), knot + Vector3(0.18 * side, -0.16, 0.2)]), PackedFloat32Array([0.03, 0.05, 0.06]), 4)
	_k.dye(peach.darkened(0.12), Stuff.CLOTH)
	_k.ball(knot, Vector3(0.075, 0.07, 0.075), 8, 5)
	# One tooth.
	_k.dye(Color.WHITE, Stuff.PLASTIC)
	_k.one_bone(LOWER)
	_k.box(_jaw_ring(0.86, false, 1.0).center + Vector3(0.05, 0.045, 0.02), Vector3(0.085, 0.09, 0.04), Vector3(0.0, 0.0, 4.0), 0.85)
	# Dummy: a ribbon around the neck, a shield, a ring.
	_k.one_bone(NECK)
	var neck: Vector3 = joints[NECK]
	_k.dye(peach, Stuff.CLOTH)
	var loop: PackedVector3Array = PackedVector3Array()
	var thick: PackedFloat32Array = PackedFloat32Array()
	for s: int in 17:
		var a: float = TAU * float(s) / 16.0
		loop.append(Vector3(cos(a) * 0.3, neck.y - 0.02 + 0.06 * sin(a), 0.05 + sin(a) * 0.29))
		thick.append(0.026)
	_k.tube(loop, thick, 5)
	_k.one_bone(DANGLE)
	joints[DANGLE] = Vector3(0.0, neck.y - 0.06, -0.26)
	var dummy: Vector3 = joints[DANGLE] + Vector3(0.0, -0.1, -0.06)
	_k.dye(Color(0.98, 0.8, 0.25), Stuff.PLASTIC)
	_k.lathe(dummy, Vector3(0.0, 0.1, -1.0), PackedVector2Array([Vector2(0.1, 0.0), Vector2(0.115, 0.02), Vector2(0.1, 0.04), Vector2(0.0, 0.045)]), 12)
	_k.dye(Color(0.35, 0.6, 0.85), Stuff.PLASTIC)
	var hoop: PackedVector3Array = PackedVector3Array()
	thick = PackedFloat32Array()
	for s: int in 11:
		var a: float = TAU * float(s) / 10.0
		hoop.append(dummy + Vector3(sin(a) * 0.075, -0.075 + cos(a) * 0.075, -0.065 - 0.02 * (1.0 - cos(a))))
		thick.append(0.017)
	_k.tube(hoop, thick, 5)
