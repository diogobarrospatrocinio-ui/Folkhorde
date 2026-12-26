class_name WeaponRing
extends Node3D
## The weapons in the world: every weapon in hand floats around the sock with its own toy, sways,
## points at who it is going to hit and does the attack itself. The toys of all hands are joined in
## one mesh (two draw calls with the outline) with three bones each, posed here every frame from
## the state of each WeaponRuntime. The mesh is only built again when a hand changes.
## Looks only: with it switched off the run is the same.

const BODY_SHADER: Shader = preload("res://assets/brinquedos/shaders/weapon_ring.gdshader")
const LINE_SHADER: Shader = preload("res://assets/brinquedos/shaders/weapon_ring_outline.gdshader")
const GOLD_PATCH: Mesh = preload("res://assets/brinquedos/models/peca_ouro.res")
const PIECES: String = "res://assets/brinquedos/models/peca_%s.res"
const SLOTS: int = 6
const BONES: int = 3
## Over the horde and the drawings of light, under the marks of the attacks and the sock.
const PRIORITY: int = 3
const LINE_COLOR: Color = Color(0.09, 0.05, 0.14)
const LINE_WIDTH: float = 0.062

const RADIUS: Vector2 = Vector2(2.05, 1.75)
const HEIGHT: float = 0.95
## Bigger with the level.
const LEVEL_SIZE: Array[float] = [0.92, 1.08, 1.14, 1.22]
## Six weapons are drawn a little smaller than one.
const CROWDED: float = 0.03
## The camera moves away with the crew: the weapons grow so that they can still be seen.
const NEAR_CAMERA: float = 17.0
const MOST_ZOOM: float = 1.55
const TURN_SPEED: float = 10.0
const LOOK_EVERY: float = 0.12
const STANDING_LEAN: float = -0.55
## How high the sticks of the drum go (radians).
const STICK_LIFT: float = 1.15

## How many times bigger things are drawn because the camera is far.
var zoom: float = 1.0
## The holey sock: her weapons and what they shoot grow and shine with her bonus. Only looks.
var grown: float = 1.0
var shine: float = 0.0
## Times the mesh was put together (tests).
var built_total: int = 0

## Set by WeaponSystem.
var weapons: WeaponSystem

var _body: MeshInstance3D
var _line: MeshInstance3D
var _paint: ShaderMaterial
var _ink: ShaderMaterial
var _bones: Array[Projection] = []
var _gleam: PackedFloat32Array = PackedFloat32Array()
var _signature: Array[Variant] = []
var _clock: float = 0.0
var _look_rest: float = 0.0
var _face: Vector3 = Vector3(0.0, 0.82, 0.57).normalized()
## Where each weapon points now (it turns, it does not jump).
var _aim: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	name = "WeaponRing"
	top_level = true
	_bones.resize(SLOTS * BONES)
	_gleam.resize(SLOTS)
	_aim.resize(SLOTS)
	_aim.fill(Vector2(0.0, -1.0))
	_paint = ShaderMaterial.new()
	_paint.shader = BODY_SHADER
	_paint.render_priority = PRIORITY
	_paint.set_shader_parameter(&"rigged", 1.0)
	_paint.set_shader_parameter(&"night_brightness", 1.3)
	_paint.set_shader_parameter(&"shade_height", 0.1)
	_ink = ShaderMaterial.new()
	_ink.shader = LINE_SHADER
	_ink.render_priority = PRIORITY
	_ink.set_shader_parameter(&"rigged", 1.0)
	_ink.set_shader_parameter(&"outline_color", LINE_COLOR)
	_ink.set_shader_parameter(&"outline_width", LINE_WIDTH)
	_line = _part(_ink)
	_body = _part(_paint)


func _part(paint: ShaderMaterial) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.custom_aabb = AABB(Vector3(-45.0, -2.0, -45.0), Vector3(90.0, 12.0, 90.0))
	add_child(node)
	return node


## Place of a weapon around the sock: never behind her head nor in front of her face. The first
## ones go to the sides.
static func place_of(slot: int, count: int) -> Vector2:
	var degrees: float = 0.0
	match clampi(count, 1, SLOTS):
		1: degrees = -12.0
		2: degrees = [-8.0, 188.0][slot]
		3: degrees = [-14.0, 194.0, 90.0][slot]
		4: degrees = [-32.0, 212.0, 38.0, 142.0][slot]
		5: degrees = [-10.0, 190.0, 48.0, 132.0, -90.0][slot]
		_: degrees = [0.0, 180.0, 56.0, 124.0, -56.0, 236.0][slot % SLOTS]
	return Vector2.from_angle(deg_to_rad(degrees)) * RADIUS


func triangle_count() -> int:
	if _body.mesh == null:
		return 0
	@warning_ignore("integer_division") # Three corners each: it is always exact.
	return (_body.mesh as ArrayMesh).surface_get_array_index_len(0) / 3


func _process(delta: float) -> void:
	if weapons == null:
		return
	var tp: int = PerfProbe.begin()
	_clock += delta
	_follow_hands()
	if _body.mesh != null:
		_look_around(delta)
		_pose(delta)
	PerfProbe.finish(PerfProbe.Slot.WEAPON_VISUALS, tp)


# --- The mesh -----------------------------------------------------------------------------------

func _follow_hands() -> void:
	var same: bool = _signature.size() == weapons.runtimes.size() * 3
	for n: int in weapons.runtimes.size():
		var runtime: WeaponRuntime = weapons.runtimes[n]
		same = same and _signature[n * 3] == runtime.data and _signature[n * 3 + 1] == runtime.level and _signature[n * 3 + 2] == runtime.part
	if same:
		return
	_signature.clear()
	for runtime: WeaponRuntime in weapons.runtimes:
		_signature.append_array([runtime.data, runtime.level, runtime.part])
	_build()


func _build() -> void:
	built_total += 1
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array()
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array()
	arrays[Mesh.ARRAY_CUSTOM0] = PackedByteArray()
	arrays[Mesh.ARRAY_CUSTOM1] = PackedFloat32Array()
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array()
	for slot: int in mini(weapons.runtimes.size(), SLOTS):
		var runtime: WeaponRuntime = weapons.runtimes[slot]
		var look: WeaponLookData = runtime.data.look
		if look == null or look.mesh == null:
			continue
		_join(arrays, look.mesh, slot, Transform3D.IDENTITY)
		if runtime.shown_level() >= 3:
			_join(arrays, GOLD_PATCH, slot, Transform3D(Basis.from_scale(Vector3.ONE * look.patch_size), look.patch_at))
		if runtime.part != null and runtime.part.unit != null:
			var piece: Mesh = load(PIECES % runtime.part.unit.id) as Mesh
			if piece != null:
				_join(arrays, piece, slot, Transform3D(Basis.from_scale(Vector3.ONE * look.piece_size), look.piece_at))
	if (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
		_body.mesh = null
		_line.mesh = null
		return
	var mesh: ArrayMesh = ArrayMesh.new()
	var flags: int = (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	_body.mesh = mesh
	_line.mesh = mesh


static func _join(into: Array, mesh: Mesh, slot: int, place: Transform3D) -> void:
	var from: Array = mesh.surface_get_arrays(0)
	var points: PackedVector3Array = into[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = into[Mesh.ARRAY_NORMAL]
	var skin: PackedFloat32Array = into[Mesh.ARRAY_CUSTOM1]
	var indices: PackedInt32Array = into[Mesh.ARRAY_INDEX]
	var first: int = points.size()
	for p: Vector3 in from[Mesh.ARRAY_VERTEX] as PackedVector3Array:
		points.append(place * p)
	normals.append_array(from[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	for kind: int in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0] as Array[int]:
		into[kind] = into[kind] + from[kind]
	var own: PackedFloat32Array = from[Mesh.ARRAY_CUSTOM1]
	for k: int in range(0, own.size(), 4):
		skin.append_array(PackedFloat32Array([own[k] + float(slot * BONES), own[k + 1] + float(slot * BONES), own[k + 2], own[k + 3]]))
	for index: int in from[Mesh.ARRAY_INDEX] as PackedInt32Array:
		indices.append(first + index)
	into[Mesh.ARRAY_VERTEX] = points
	into[Mesh.ARRAY_NORMAL] = normals
	into[Mesh.ARRAY_CUSTOM1] = skin
	into[Mesh.ARRAY_INDEX] = indices


# --- Movement -----------------------------------------------------------------------------------

## While it waits, each weapon looks for the enemy it would hit now.
func _look_around(delta: float) -> void:
	_look_rest -= delta
	if _look_rest > 0.0 or weapons.crowd == null:
		return
	_look_rest = LOOK_EVERY
	var here: Vector3 = weapons.guardian_position()
	var near: int = weapons.crowd.get_nearest(here, CrowdManager.TEAM_ENEMY, 12.0)
	var boss: Boss = weapons.boss_in_reach(here, 12.0)
	for runtime: WeaponRuntime in weapons.runtimes:
		if runtime.busy():
			continue
		runtime.has_aim = near >= 0 or boss != null
		if boss != null and (near < 0 or boss.edge_distance(here) < 4.0):
			runtime.aim = boss.global_position
		elif near >= 0:
			runtime.aim = weapons.crowd.get_unit_position(near)


func _pose(delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var here: Vector3 = weapons.shown_position()
	if camera != null:
		_face = camera.global_basis.z
		zoom = clampf(camera.global_position.distance_to(here) / NEAR_CAMERA, 1.0, MOST_ZOOM)
	var count: int = mini(weapons.runtimes.size(), SLOTS)
	for slot: int in SLOTS:
		if slot >= count or weapons.runtimes[slot].data.look == null:
			for bone: int in BONES:
				_bones[slot * BONES + bone] = Projection(Transform3D(Basis.from_scale(Vector3.ZERO), here))
			_gleam[slot] = 0.0
			continue
		_pose_one(slot, count, here, delta)
	for paint: ShaderMaterial in [_paint, _ink] as Array[ShaderMaterial]:
		paint.set_shader_parameter(&"bones", _bones)
	_paint.set_shader_parameter(&"gleam", _gleam)


## How far a movement has gone, from 0 to 1, soft at both ends.
static func _ease(from: float, to: float, t: float) -> float:
	return smoothstep(from, to, t)


func _pose_one(slot: int, count: int, here: Vector3, delta: float) -> void:
	var runtime: WeaponRuntime = weapons.runtimes[slot]
	var look: WeaponLookData = runtime.data.look
	var level: int = runtime.shown_level()
	var spread: float = 1.0 + (zoom * grown - 1.0) * 0.55
	var place: Vector2 = place_of(slot, count) * spread
	var beat: float = _clock * 2.1 + float(slot) * 1.9
	var hold: Vector3 = here + Vector3(place.x, HEIGHT + 0.09 * sin(beat), place.y)
	var size: float = look.size * LEVEL_SIZE[clampi(level, 1, 4) - 1] * (1.0 - CROWDED * float(count - 1)) * zoom * grown
	# It turns to who it is going to hit; with nobody around it points outwards.
	var wish: Vector2 = place.normalized()
	if runtime.has_aim:
		wish = Vector2(runtime.aim.x - hold.x, runtime.aim.z - hold.z)
		wish = wish.normalized() if wish.length_squared() > 0.05 else place.normalized()
	var angle: float = lerp_angle(_aim[slot].angle(), wish.angle(), 1.0 - exp(-TURN_SPEED * delta))
	_aim[slot] = Vector2.from_angle(angle)
	var t: float = runtime.since_blow
	# Getting ready: the last moments of its rest, only with somebody to hit.
	var ready_now: float = 0.0
	if runtime.has_aim and look.windup > 0.0 and runtime.cooldown < look.windup and not runtime.away:
		ready_now = clampf(1.0 - runtime.cooldown / look.windup, 0.0, 1.0)
		ready_now *= ready_now * (3.0 - 2.0 * ready_now)
	var way: Vector3 = Vector3(_aim[slot].x, 0.0, _aim[slot].y)
	var basis_now: Basis = _standing(0.12 * sin(beat * 0.7)) if look.upright else WeaponProps.facing_camera(way, _face).rotated(_face, 0.07 * sin(beat * 0.8))
	var at: Vector3 = hold
	var stretch: Vector3 = Vector3.ONE
	var one: Transform3D = Transform3D.IDENTITY
	var two: Transform3D = Transform3D.IDENTITY
	match look.act:
		WeaponLookData.Act.SHOOT:
			at -= way * 0.55 * ready_now
			if runtime.away:
				at = runtime.place + Vector3(0.0, WeaponProps.FLY_HEIGHT, 0.0)
				basis_now = WeaponProps.facing_camera(Vector3(runtime.heading.x, 0.0, runtime.heading.y), _face)
				# It comes back turning on itself.
				if runtime.returning:
					basis_now = basis_now.rotated(_face, _clock * 16.0)
		WeaponLookData.Act.LEAP:
			# Opens wide, jumps on the enemy, closes there and comes home.
			var open: float = 0.16 + 0.42 * ready_now
			var there: Vector3 = runtime.place + Vector3(0.0, HEIGHT, 0.0) - way * 0.75 * size
			if t < 0.34:
				var out: float = _ease(0.0, 0.07, t) * (1.0 - _ease(0.15, 0.34, t))
				at = hold.lerp(there, out)
				at.y += 0.5 * sin(PI * out) * (1.0 if t > 0.15 else 0.0)
				open = lerpf(0.62, 0.0, _ease(0.045, 0.085, t)) + 0.16 * _ease(0.18, 0.34, t)
				size *= 1.0 + 0.35 * out
			else:
				at -= way * 0.45 * ready_now
			one = Transform3D(Basis(Vector3.BACK, open), Vector3.ZERO)
			two = Transform3D(Basis(Vector3.BACK, -open), Vector3.ZERO)
		WeaponLookData.Act.SWELL:
			var burst: float = exp(-t * 14.0)
			stretch = Vector3.ONE * (1.0 + 0.3 * ready_now + 0.16 * burst) * Vector3(1.0 + 0.2 * burst, 1.0 - 0.3 * burst, 1.0 + 0.2 * burst)
		WeaponLookData.Act.TAPE:
			at += way * (0.4 * exp(-t * 9.0) - 0.3 * ready_now)
			one = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.55 * ready_now, 0.0))
			if t < 0.3:
				one = Transform3D(Basis.from_scale(Vector3(1.0, 0.25, 1.0)), Vector3.ZERO)
		WeaponLookData.Act.SLING:
			var wobble: float = exp(-t * 13.0) * cos(t * 70.0)
			one = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.95 * ready_now + 0.3 * wobble, 0.0))
			at -= way * 0.12 * ready_now
			at += way * 0.18 * exp(-t * 12.0)
			if t < 0.16:
				# The button has left: the pouch is empty until the next one.
				one.basis = Basis.from_scale(Vector3.ONE * 0.45)
		WeaponLookData.Act.YOYO:
			at.y += 0.35 * sin(ready_now * PI)
			basis_now = _standing(0.0).rotated(Vector3.RIGHT, 0.2)
			if runtime.away:
				at = runtime.place + Vector3(0.0, HEIGHT + 0.3 * sin(_clock * 21.0), 0.0)
				basis_now = basis_now.rotated(basis_now.z.normalized(), _clock * 24.0)
		WeaponLookData.Act.LOOP:
			basis_now = basis_now.rotated(_face, -0.9 * ready_now)
			if runtime.away:
				at = runtime.place + Vector3(0.0, HEIGHT, 0.0)
				basis_now = WeaponProps.facing_camera(Vector3.FORWARD, _face).rotated(_face, -_clock * 19.0)
				size *= 1.18
		WeaponLookData.Act.BAG:
			at.y += 0.35 * ready_now
			basis_now = basis_now.rotated(_face, 0.25 * sin(_clock * 34.0) * ready_now)
			var pour: float = _ease(0.0, 0.05, t) * (1.0 - _ease(0.18, 0.4, t))
			basis_now = basis_now.rotated(_face, -signf(way.x + 0.001) * 1.7 * pour)
			at += way * 0.4 * pour
		WeaponLookData.Act.SHAKE:
			var shaking: float = maxf(ready_now, 1.0 - _ease(0.15, 0.55, t))
			basis_now = basis_now.rotated(_face, 0.6 * sin(_clock * 46.0) * shaking)
			at.y += 0.4 * shaking
			stretch = Vector3.ONE * (1.0 + 0.22 * exp(-t * 9.0))
		WeaponLookData.Act.BEAT:
			# It is a clock, not an aim: the sticks go up with nobody in reach too. Both rise high,
			# the left one comes down, then the right one: that is the blow, and the wave starts there.
			var wind: float = clampf(1.0 - runtime.cooldown / maxf(look.windup, 0.01), 0.0, 1.0)
			var up: float = _ease(0.0, 0.45, wind)
			var first: float = _ease(0.62, 0.74, wind)
			var second: float = _ease(0.88, 1.0, wind)
			# They bounce on the skin once it is done.
			var bounce: float = 0.8 * exp(-t * 5.0)
			one = _hinge(Vector3(-1.32, 0.98, 0.3), Vector3.BACK, maxf(STICK_LIFT * up * (1.0 - first), bounce * absf(sin(t * 15.0))))
			two = _hinge(Vector3(1.32, 0.98, 0.3), Vector3.BACK, -maxf(STICK_LIFT * up * (1.0 - second), bounce * absf(sin(t * 15.0 + 1.0)) if t > 0.05 else 0.0))
			var tap: float = first * (1.0 - _ease(0.74, 0.88, wind))
			var hit: float = exp(-t * 9.0) + 0.45 * tap
			size *= 1.0 + 0.22 * up + 0.3 * exp(-t * 4.0)
			at.y += 0.25 * up * (1.0 - second)
			stretch = Vector3(1.0 + 0.24 * hit, 1.0 - 0.3 * hit, 1.0 + 0.24 * hit)
		WeaponLookData.Act.UNROLL:
			var out: float = _ease(0.0, 0.09, t) * (1.0 - _ease(0.3, 0.5, t))
			var reach: float = 0.18 + 2.3 * out
			one = Transform3D(Basis.from_scale(Vector3(1.0 + 0.25 * out, reach, 1.0)), Vector3(0.0, 0.08 * (1.0 - reach), 0.0))
			two = Transform3D(Basis.IDENTITY, Vector3(0.0, (reach - 1.0) * 1.0, 0.0))
			at -= way * 0.4 * ready_now
			stretch = Vector3.ONE * (1.0 + 0.18 * ready_now)
		WeaponLookData.Act.BOX:
			var open: float = 0.18 * sin(_clock * 18.0) * ready_now
			var tall: float = 0.0
			if runtime.away:
				at = runtime.place + Vector3(0.0, 0.62 * size, 0.0)
				open = 1.0
				tall = 1.0
				stretch.y = 1.0 + 0.05 * sin(_clock * 12.0)
			one = _hinge(Vector3(0.0, -0.12, -0.44), Vector3.RIGHT, -1.9 * clampf(open, 0.0, 1.0))
			two = Transform3D(Basis(Vector3.UP, _clock * 9.0).scaled(Vector3(tall, tall, tall) * 1.15), Vector3(0.0, 0.05, 0.0))
		WeaponLookData.Act.SWING:
			basis_now = basis_now.rotated(_face, 0.7 * ready_now)
			if runtime.away:
				var radial: Vector3 = Vector3(runtime.heading.x, 0.0, runtime.heading.y)
				size = runtime.reach_now / 2.9
				at = here + radial * (runtime.reach_now - 1.15 * size) + Vector3(0.0, HEIGHT, 0.0)
				basis_now = WeaponProps.facing_camera(radial, Vector3(0.0, 0.95, 0.31))
		WeaponLookData.Act.DRIP:
			var tip: float = exp(-t * 6.0)
			at.y -= 0.25 * tip
			basis_now = basis_now.rotated(_face, -signf(place.x + 0.001) * 0.9 * tip)
			var lick: float = 1.0 + 0.16 * sin(_clock * 17.0) + 0.1 * sin(_clock * 29.0) + 0.35 * tip
			one = Transform3D(Basis.from_scale(Vector3(1.0, lick, 1.0)), Vector3(0.0, 0.2 * (1.0 - lick), 0.0))
		WeaponLookData.Act.TIP:
			var over: float = _ease(0.0, 0.06, t) * (1.0 - _ease(0.28, 0.55, t))
			var side: float = -signf(way.x + 0.001)
			basis_now = basis_now.rotated(_face, side * (1.75 * over - 0.4 * ready_now))
			at += way * 0.35 * over + Vector3(0.0, 0.4 * over, 0.0)
			var bubble: float = ready_now if t > 0.3 else 0.0
			one = Transform3D(Basis.from_scale(Vector3.ONE * (0.3 + 1.1 * bubble)), Vector3(0.0, 0.35 * (1.0 - bubble), 0.0))
		WeaponLookData.Act.SPRAY:
			at -= way * 0.18 * ready_now
			if runtime.busy():
				at -= way * (0.12 + 0.05 * sin(_clock * 60.0))
				basis_now = WeaponProps.facing_camera(Vector3(runtime.heading.x, 0.0, runtime.heading.y), _face)
		WeaponLookData.Act.RIDE:
			if runtime.away:
				at = runtime.place + Vector3(0.0, 0.55 * size, 0.0)
				basis_now = WeaponProps.facing_camera(Vector3(runtime.heading.x, 0.0, runtime.heading.y), Vector3(0.0, 0.97, 0.24))
	var body: Transform3D = Transform3D(basis_now * Basis.from_scale(stretch * size), at)
	_bones[slot * BONES] = Projection(body)
	_bones[slot * BONES + 1] = Projection(body * one)
	_bones[slot * BONES + 2] = Projection(body * two)
	_gleam[slot] = maxf(1.0 if level >= 4 else 0.0, shine)


## A thing that stands, seen a little from above.
func _standing(sway: float) -> Basis:
	return Basis(Vector3.RIGHT, STANDING_LEAN).rotated(Vector3.BACK, sway)


static func _hinge(at: Vector3, axis: Vector3, angle: float) -> Transform3D:
	var turn: Basis = Basis(axis, angle)
	return Transform3D(turn, at - turn * at)
