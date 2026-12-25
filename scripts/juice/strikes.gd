class_name Strikes
extends Node3D
## Pooled flat drawings of light on the ground or at the height of a blow: the streak of a
## dart, the cut of the Borduna, the star of an impact, the flower that opens under a purified
## creature, the great waves of the Onda de Purificação and of the Oferendas, the dust of a
## charge. Two MultiMeshes of quads reused in a ring (one over the horde, one on the ground
## under it); the shader draws and fades them, so the CPU only writes a row when one is born.
## Always drawn under the marks of the attacks (HazardSystem), so it never hides one. Looks only.

enum Kind { STREAK, SPIN, STAR, FLOWER, WAVE, CLAWS, DUST, SWIRL, HANGER, CONE, CLOUD, RING, PULL, THREAD, TAPE, JET, QUAKE }

const FLOATS_PER_INSTANCE: int = 16
const OVER_SHADER: Shader = preload("res://assets/shaders/strike.gdshader")
const GROUND_SHADER: Shader = preload("res://assets/shaders/strike_ground.gdshader")
const PARAM_NOW: StringName = &"now"
## Below the telegraphs of the bosses (4) and the marks of the attacks (5).
const PRIORITY: int = 2
const GROUND_HEIGHT: float = 0.09


## One MultiMesh and its ring of rows.
class Layer:
	extends RefCounted
	var next: int = 0
	var dirty: bool = false
	var buffer: PackedFloat32Array = PackedFloat32Array()
	var multimesh: MultiMesh
	var material: ShaderMaterial


@export var config: JuiceConfig

## Drawings started and skipped by the per-tick cap of the flowers (tests).
var drawn_total: int = 0
var skipped_total: int = 0
var clock: float = 0.0

var _count: int = 0
var _flowers_this_tick: int = 0
var _over: Layer
var _ground: Layer


func _ready() -> void:
	if config == null:
		config = JuiceConfig.new()
	_count = config.strike_pool
	_over = _make_layer("Strikes", OVER_SHADER)
	_ground = _make_layer("GroundStrikes", GROUND_SHADER)


func _make_layer(layer_name: String, shader: Shader) -> Layer:
	var layer: Layer = Layer.new()
	layer.buffer.resize(_count * FLOATS_PER_INSTANCE)
	layer.buffer.fill(0.0)
	for k: int in _count:
		layer.buffer[k * FLOATS_PER_INSTANCE + 1] = -1000.0
	layer.material = ShaderMaterial.new()
	layer.material.shader = shader
	layer.material.render_priority = PRIORITY
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = Vector2(2.0, 2.0)
	mesh.material = layer.material
	layer.multimesh = MultiMesh.new()
	layer.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	layer.multimesh.use_colors = true
	layer.multimesh.mesh = mesh
	layer.multimesh.instance_count = _count
	layer.multimesh.custom_aabb = AABB(Vector3(-45.0, -2.0, -45.0), Vector3(90.0, 12.0, 90.0))
	layer.multimesh.buffer = layer.buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = layer_name
	instance.multimesh = layer.multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)
	return layer


func _physics_process(_delta: float) -> void:
	_flowers_this_tick = 0


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	clock += delta
	_upload(_over)
	_upload(_ground)
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)


func _upload(layer: Layer) -> void:
	layer.material.set_shader_parameter(PARAM_NOW, clock)
	if layer.dirty:
		layer.dirty = false
		layer.multimesh.buffer = layer.buffer


## The trail of a shot between two places, thinner at its tail.
func streak(from: Vector3, to: Vector3, color: Color, width: float, seconds: float) -> void:
	var along: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var length: float = along.length()
	if length < 0.05:
		return
	along /= length
	var across: Vector3 = Vector3(-along.z, 0.0, along.x)
	_write(Kind.STREAK, (from + to) * 0.5, across * width * 0.5, along * length * 0.5, color, seconds)


## A piece of yarn between two places, as strong at its end as at its start. Returns its row.
func thread(from: Vector3, to: Vector3, color: Color, width: float, seconds: float) -> int:
	var half: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z) * 0.5
	var across: Vector3 = Vector3(-half.z, 0.0, half.x).normalized() * width * 0.5
	# A little longer than the step, so that the pieces join.
	return _write(Kind.THREAD, (from + to) * 0.5, across, half * 1.25, color, seconds)


## A line between two places that goes on being pulled (stretch): the thread of the needle, the
## string of the yo-yo, the tape, the jet of water. Returns its row.
func line(kind: Kind, from: Vector3, to: Vector3, color: Color, width: float, seconds: float) -> int:
	var half: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z) * 0.5
	if half.length_squared() < 0.0001:
		half = Vector3(0.0, 0.0, 0.01)
	return _write(kind, (from + to) * 0.5, Vector3(-half.z, 0.0, half.x).normalized() * width * 0.5, half, color, seconds)


## The same line between two other places, with [param seconds] left from now.
func stretch(index: int, from: Vector3, to: Vector3, width: float, seconds: float) -> void:
	var half: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z) * 0.5
	if half.length_squared() < 0.0001:
		half = Vector3(0.0, 0.0, 0.01)
	var across: Vector3 = Vector3(-half.z, 0.0, half.x).normalized() * width * 0.5
	var o: int = index * FLOATS_PER_INSTANCE
	var buffer: PackedFloat32Array = _over.buffer
	buffer[o + 0] = across.x
	buffer[o + 8] = across.z
	buffer[o + 2] = half.x
	buffer[o + 10] = half.z
	buffer[o + 5] = maxf(clock - buffer[o + 1] + seconds, 0.02)
	_over.buffer = buffer
	move(index, (from + to) * 0.5)


## A drawing of [param radius] metres around [param at]; [param facing] turns it.
func draw(kind: Kind, at: Vector3, radius: float, color: Color, seconds: float, facing: Vector2 = Vector2.ZERO) -> int:
	var z: Vector3 = Vector3(facing.x, 0.0, facing.y) if facing != Vector2.ZERO else _any_direction()
	return _write(kind, at, Vector3(z.z, 0.0, -z.x) * radius, z * radius, color, seconds)


## The flower of light under a creature that changed sides. Capped per tick: a great wave
## already has its own drawing.
func flower(at: Vector3, radius: float, color: Color, seconds: float) -> bool:
	if _flowers_this_tick >= config.flowers_per_tick:
		skipped_total += 1
		return false
	_flowers_this_tick += 1
	draw(Kind.FLOWER, Vector3(at.x, GROUND_HEIGHT, at.z), radius, color, seconds)
	return true


## A band as wide as a charge, across [param direction].
func dust(at: Vector3, direction: Vector2, width: float, depth: float, color: Color, seconds: float) -> void:
	var along: Vector3 = Vector3(direction.x, 0.0, direction.y)
	_write(Kind.DUST, Vector3(at.x, GROUND_HEIGHT, at.z), Vector3(-along.z, 0.0, along.x) * width * 0.5, along * depth * 0.5, color, seconds)


## Moves a drawing over the horde that follows someone (the cut of the Borduna).
func move(index: int, at: Vector3) -> void:
	var o: int = index * FLOATS_PER_INSTANCE
	_over.buffer[o + 3] = at.x
	_over.buffer[o + 7] = at.y
	_over.buffer[o + 11] = at.z
	_over.dirty = true


## True while the drawing number [param serial] (drawn_total when it was made) has not given its
## row to another one.
func still_there(serial: int) -> bool:
	return drawn_total - serial < _count


## Takes a drawing away before its time.
func erase(index: int) -> void:
	_over.buffer[index * FLOATS_PER_INSTANCE + 5] = 0.02
	_over.dirty = true


func pool_size() -> int:
	return _count


func _any_direction() -> Vector3:
	var a: float = GameState.rng_cosmetic.randf() * TAU
	return Vector3(cos(a), 0.0, sin(a))


## Buffer row (TRANSFORM_3D): the quad is flat, so its Y column carries birth, life and kind
## (the instance custom data would arrive as half floats, too coarse for a clock).
func _write(kind: Kind, at: Vector3, x: Vector3, z: Vector3, color: Color, seconds: float) -> int:
	drawn_total += 1
	var layer: Layer = _ground if kind == Kind.FLOWER or kind == Kind.DUST or kind == Kind.SWIRL or kind == Kind.RING or kind == Kind.PULL or kind == Kind.QUAKE else _over
	var index: int = layer.next
	var o: int = index * FLOATS_PER_INSTANCE
	layer.next = (layer.next + 1) % _count
	layer.buffer[o + 0] = x.x
	layer.buffer[o + 1] = clock
	layer.buffer[o + 2] = z.x
	layer.buffer[o + 3] = at.x
	layer.buffer[o + 4] = x.y
	layer.buffer[o + 5] = maxf(seconds, 0.02)
	layer.buffer[o + 6] = z.y
	layer.buffer[o + 7] = at.y
	layer.buffer[o + 8] = x.z
	layer.buffer[o + 9] = float(kind)
	layer.buffer[o + 10] = z.z
	layer.buffer[o + 11] = at.z
	layer.buffer[o + 12] = color.r
	layer.buffer[o + 13] = color.g
	layer.buffer[o + 14] = color.b
	layer.buffer[o + 15] = color.a
	layer.dirty = true
	return index
