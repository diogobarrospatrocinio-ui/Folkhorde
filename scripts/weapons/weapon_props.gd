class_name WeaponProps
extends Node3D
## Draws what the weapons throw: the shots on their way (WeaponShots), the pins that stay stuck in
## somebody and the small things that fall or rise (a button that bounced off, a drop, a note).
## One MultiMesh per shape, fixed rows, nothing allocated while playing. Looks only; it is never
## left out in the Low quality, because it is the attack itself.

enum Shape { NONE, NEEDLE, PIN, BUTTON, BUBBLE, MARBLE, DROP, NOTE, YOYO, WAX }

const MESHES: Array[Mesh] = [
	null,
	preload("res://assets/brinquedos/models/tiro_agulha.res"),
	preload("res://assets/brinquedos/models/tiro_alfinete.res"),
	preload("res://assets/brinquedos/models/tiro_botao.res"),
	preload("res://assets/brinquedos/models/tiro_bolha.res"),
	preload("res://assets/brinquedos/models/tiro_bolinha.res"),
	preload("res://assets/brinquedos/models/tiro_gota.res"),
	preload("res://assets/brinquedos/models/tiro_nota.res"),
	preload("res://assets/brinquedos/models/tiro_ioio.res"),
	preload("res://assets/brinquedos/models/tiro_cera.res"),
]
const SHADER: Shader = preload("res://assets/brinquedos/shaders/weapon_prop.gdshader")
const FLOATS_PER_INSTANCE: int = 16
## Copies of one shape at once.
const ROWS: int = 48
## Over the horde, under the marks of the attacks (4 and 5) and the sock.
const PRIORITY: int = 3
const FLY_HEIGHT: float = 0.95
## Things stuck in an enemy and things falling: the oldest goes when all are taken. With the marks
## of HitMarks (56) never more than 80.
const STUCK_MOST: int = 24
const STUCK_MOST_LOW: int = 12
const LOOSE_MOST: int = 40
const LOOSE_MOST_LOW: int = 16
const GRAVITY: float = 16.0
const TUMBLE: float = 11.0

## Set by WeaponSystem.
var weapons: WeaponSystem
## Things shown so far (tests).
var stuck_total: int = 0

var _paint: ShaderMaterial
var _nodes: Array[MultiMeshInstance3D] = []
var _buffers: Array[PackedFloat32Array] = []
var _used: PackedInt32Array = PackedInt32Array()
var _shown: PackedInt32Array = PackedInt32Array()
## The camera looks down at this angle: everything turns its face to it.
var _face: Vector3 = Vector3(0.0, 0.82, 0.57).normalized()
var _zoom: float = 1.0
var _clock: float = 0.0

# --- Stuck in somebody ---
var _stuck_unit: PackedInt32Array = PackedInt32Array()
var _stuck_at: PackedVector3Array = PackedVector3Array()
var _stuck_way: PackedVector3Array = PackedVector3Array()
var _stuck_ends: PackedFloat32Array = PackedFloat32Array()
var _stuck_color: PackedColorArray = PackedColorArray()
var _stuck_size: PackedFloat32Array = PackedFloat32Array()
var _stuck_next: int = 0
# --- Loose things ---
var _loose_shape: PackedByteArray = PackedByteArray()
var _loose_at: PackedVector3Array = PackedVector3Array()
var _loose_speed: PackedVector3Array = PackedVector3Array()
var _loose_ends: PackedFloat32Array = PackedFloat32Array()
var _loose_life: PackedFloat32Array = PackedFloat32Array()
var _loose_size: PackedFloat32Array = PackedFloat32Array()
var _loose_weight: PackedFloat32Array = PackedFloat32Array()
var _loose_color: PackedColorArray = PackedColorArray()
var _loose_next: int = 0


func _ready() -> void:
	name = "WeaponProps"
	top_level = true
	_paint = ShaderMaterial.new()
	_paint.shader = SHADER
	_paint.render_priority = PRIORITY
	for mesh: Mesh in MESHES:
		var node: MultiMeshInstance3D = null
		var buffer: PackedFloat32Array = PackedFloat32Array()
		if mesh != null:
			buffer.resize(ROWS * FLOATS_PER_INSTANCE)
			buffer.fill(0.0)
			node = MultiMeshInstance3D.new()
			node.multimesh = MultiMesh.new()
			node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			node.multimesh.use_colors = true
			node.multimesh.mesh = mesh
			node.multimesh.instance_count = ROWS
			node.multimesh.visible_instance_count = 0
			node.multimesh.custom_aabb = AABB(Vector3(-45.0, -2.0, -45.0), Vector3(90.0, 14.0, 90.0))
			node.material_override = _paint
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			node.visible = false
			add_child(node)
		_nodes.append(node)
		_buffers.append(buffer)
	_used.resize(MESHES.size())
	_shown.resize(MESHES.size())
	_stuck_unit.resize(STUCK_MOST)
	_stuck_at.resize(STUCK_MOST)
	_stuck_way.resize(STUCK_MOST)
	_stuck_ends.resize(STUCK_MOST)
	_stuck_color.resize(STUCK_MOST)
	_stuck_size.resize(STUCK_MOST)
	_loose_shape.resize(LOOSE_MOST)
	_loose_at.resize(LOOSE_MOST)
	_loose_speed.resize(LOOSE_MOST)
	_loose_ends.resize(LOOSE_MOST)
	_loose_life.resize(LOOSE_MOST)
	_loose_size.resize(LOOSE_MOST)
	_loose_weight.resize(LOOSE_MOST)
	_loose_color.resize(LOOSE_MOST)


## A pin that stays in the enemy it hit and goes with him, up to a second.
func stick(index: int, way: Vector3, color: Color, size: float, seconds: float) -> void:
	if _stuck_unit.is_empty() or index < 0:
		return
	stuck_total += 1
	_stuck_next = (_stuck_next + 1) % (STUCK_MOST if Settings.quality == Settings.Quality.HIGH else STUCK_MOST_LOW)
	var k: int = _stuck_next
	var side: float = GameState.rng_cosmetic.randf_range(-0.7, 0.7)
	_stuck_unit[k] = index
	_stuck_way[k] = way.rotated(Vector3.UP, side)
	_stuck_at[k] = -_stuck_way[k] * 0.42 + Vector3(0.0, GameState.rng_cosmetic.randf_range(0.45, 0.95), 0.0)
	_stuck_ends[k] = _clock + minf(seconds, HitMarks.LONGEST)
	_stuck_color[k] = color
	_stuck_size[k] = size


## Something small that flies off: [param weight] 1 falls, 0 floats, below 0 rises.
func toss(shape: Shape, at: Vector3, speed: Vector3, seconds: float, color: Color, size: float, weight: float = 1.0) -> void:
	if _loose_at.is_empty() or shape == Shape.NONE:
		return
	_loose_next = (_loose_next + 1) % (LOOSE_MOST if Settings.quality == Settings.Quality.HIGH else LOOSE_MOST_LOW)
	var k: int = _loose_next
	_loose_shape[k] = shape
	_loose_at[k] = at
	_loose_speed[k] = speed
	_loose_life[k] = maxf(seconds, 0.05)
	_loose_ends[k] = _clock + _loose_life[k]
	_loose_color[k] = color
	_loose_size[k] = size
	_loose_weight[k] = weight


## A handful of small things thrown around a place.
func scatter(shape: Shape, at: Vector3, count: int, speed: float, seconds: float, color: Color, size: float, weight: float = 1.0) -> void:
	for n: int in count:
		var a: float = GameState.rng_cosmetic.randf() * TAU
		toss(shape, at, Vector3(cos(a) * speed, speed * GameState.rng_cosmetic.randf_range(0.7, 1.3), sin(a) * speed), seconds, color, size, weight)


## Drawn now, of every shape (tests, Low quality).
func shown_count(shape: Shape) -> int:
	return _shown[shape]


func _process(delta: float) -> void:
	if weapons == null:
		return
	var tp: int = PerfProbe.begin()
	_clock += delta
	_zoom = weapons.ring.zoom * weapons.ring.grown if weapons.ring != null else 1.0
	var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera != null:
		_face = camera.global_basis.z
	_used.fill(0)
	_write_shots()
	_write_stuck()
	_write_loose(delta)
	for shape: int in range(1, MESHES.size()):
		if _used[shape] == 0 and _shown[shape] == 0:
			continue
		var multimesh: MultiMesh = _nodes[shape].multimesh
		if _used[shape] > 0:
			multimesh.buffer = _buffers[shape]
		multimesh.visible_instance_count = _used[shape]
		_nodes[shape].visible = _used[shape] > 0
		_shown[shape] = _used[shape]
	PerfProbe.finish(PerfProbe.Slot.WEAPON_VISUALS, tp)


func _write_shots() -> void:
	var shots: WeaponShots = weapons.shots
	for k: int in shots.count:
		var shape: int = shots.shape[k]
		var p: Vector3 = shots.at[k]
		var way: Vector3 = shots.heading[k]
		var turn: float = 0.0
		var size: float = shots.size[k]
		match shape:
			Shape.NONE:
				continue
			Shape.BUBBLE:
				# It wobbles and flies in an arc.
				p.y = FLY_HEIGHT + shots.height_of(k)
				size *= 1.0 + 0.12 * sin(_clock * 26.0)
			Shape.MARBLE:
				p.y = 0.45 * size
				turn = shots.gone[k] / 0.5
			Shape.BUTTON:
				p.y = FLY_HEIGHT
				turn = _clock * 14.0 + float(k)
			_:
				p.y = FLY_HEIGHT
		if shape == Shape.MARBLE:
			_put(shape, Transform3D(Basis(Vector3(way.z, 0.0, -way.x), turn), p), size * _grown(), shots.color[k])
		elif shape == Shape.BUTTON or shape == Shape.BUBBLE:
			_put(shape, Transform3D(facing(way).rotated(_face.normalized(), turn), p), size * _grown(), shots.color[k])
		else:
			_put(shape, Transform3D(facing(way), p), size * _grown(), shots.color[k])


func _write_stuck() -> void:
	var crowd: CrowdManager = weapons.crowd
	for k: int in _stuck_ends.size():
		var left: float = _stuck_ends[k] - _clock
		if left <= 0.0 or crowd == null:
			continue
		var j: int = _stuck_unit[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			# Whoever is set free loses the pins: they pop off.
			_stuck_ends[k] = 0.0
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		var at: Vector3 = Vector3(p.x, 0.0, p.z) + _stuck_at[k]
		_put(Shape.PIN, Transform3D(facing(_stuck_way[k] + Vector3(0.0, -0.45, 0.0)), at), _stuck_size[k] * _grown() * minf(left * 6.0, 1.0), _stuck_color[k])


func _write_loose(delta: float) -> void:
	for k: int in _loose_ends.size():
		var left: float = _loose_ends[k] - _clock
		if left <= 0.0:
			continue
		var speed: Vector3 = _loose_speed[k]
		var p: Vector3 = _loose_at[k] + speed * delta
		speed.y -= GRAVITY * _loose_weight[k] * delta
		if p.y < 0.12:
			# On the floor: one small bounce, then it lies there.
			p.y = 0.12
			speed = Vector3(speed.x * 0.35, absf(speed.y) * 0.3 if absf(speed.y) > 1.5 else 0.0, speed.z * 0.35)
		_loose_speed[k] = speed
		_loose_at[k] = p
		var size: float = _loose_size[k] * _grown() * minf(left * 5.0, 1.0)
		var turn: float = (_clock * TUMBLE + float(k)) if speed.length_squared() > 0.4 and _loose_weight[k] > 0.0 else float(k)
		if _loose_shape[k] == Shape.NOTE:
			turn = 0.35 * sin(_clock * 7.0 + float(k))
		_put(_loose_shape[k], Transform3D(facing(Vector3.FORWARD).rotated(_face.normalized(), turn), p), size, _loose_color[k])


## Seen from far away everything is drawn a little bigger.
func _grown() -> float:
	return _zoom


## +Y goes [param way] and +Z looks at the camera.
func facing(way: Vector3) -> Basis:
	return facing_camera(way, _face)


static func facing_camera(way: Vector3, face: Vector3) -> Basis:
	var ahead: Vector3 = way - face * way.dot(face)
	if ahead.length_squared() < 0.0001:
		ahead = Vector3.UP - face * face.y
	ahead = ahead.normalized()
	return Basis(ahead.cross(face), ahead, face)


func _put(shape: int, place: Transform3D, size: float, color: Color) -> void:
	var row: int = _used[shape]
	if row >= ROWS or size <= 0.0:
		return
	_used[shape] = row + 1
	var o: int = row * FLOATS_PER_INSTANCE
	var b: Basis = place.basis
	var buffer: PackedFloat32Array = _buffers[shape]
	_buffers[shape] = PackedFloat32Array()
	buffer[o + 0] = b.x.x * size
	buffer[o + 1] = b.y.x * size
	buffer[o + 2] = b.z.x * size
	buffer[o + 3] = place.origin.x
	buffer[o + 4] = b.x.y * size
	buffer[o + 5] = b.y.y * size
	buffer[o + 6] = b.z.y * size
	buffer[o + 7] = place.origin.y
	buffer[o + 8] = b.x.z * size
	buffer[o + 9] = b.y.z * size
	buffer[o + 10] = b.z.z * size
	buffer[o + 11] = place.origin.z
	buffer[o + 12] = color.r
	buffer[o + 13] = color.g
	buffer[o + 14] = color.b
	buffer[o + 15] = 1.0
	_buffers[shape] = buffer
