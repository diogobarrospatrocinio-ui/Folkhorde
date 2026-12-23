class_name ParticlePool
extends Node3D
## Pooled particles for deaths and conversions (design section 12.5). One MultiMesh with a
## fixed number of particles reused in a ring; the shader moves them (particle.gdshader), so
## the CPU only writes the particles of a new burst and uploads the buffer once per frame
## when something was born. At most JuiceConfig.max_bursts_per_tick bursts start per physics
## tick (mass deaths are capped). Cosmetic RNG only.

## SHARD: a piece of the darkness that breaks; SPARKLE: light; LEAF: the forest; DROP: a
## spark of water, fire or magic.
enum Shape { SHARD, SPARKLE, LEAF, DROP }

const FLOATS_PER_INSTANCE: int = 16
const SHADER: Shader = preload("res://assets/shaders/particle.gdshader")
const PARAM_NOW: StringName = &"now"

@export var config: JuiceConfig

## Bursts started and skipped by the per-tick cap (tests, debugging).
var bursts_total: int = 0
var bursts_skipped: int = 0
## Particle clock: advances with the scaled frame time (slow motion slows the particles).
var clock: float = 0.0
## Speed of that clock (the replay runs slower than the game).
var rate: float = 1.0

var _count: int = 0
var _next: int = 0
var _bursts_this_tick: int = 0
var _dirty: bool = false
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh
var _material: ShaderMaterial


func _ready() -> void:
	if config == null:
		config = JuiceConfig.new()
	_count = config.particle_pool
	_buffer = PackedFloat32Array()
	_buffer.resize(_count * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	# Every particle starts long dead (birth time far in the past).
	for k: int in _count:
		_buffer[k * FLOATS_PER_INSTANCE + 1] = -1000.0
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter(&"life", config.particle_life)
	_material.set_shader_parameter(&"gravity", config.particle_gravity)
	_material.set_shader_parameter(&"size", config.particle_size)
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = Vector2.ONE
	mesh.material = _material
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = _count
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 20.0, 80.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Particles"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)


func _physics_process(_delta: float) -> void:
	_bursts_this_tick = 0


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	clock += delta * rate
	_material.set_shader_parameter(PARAM_NOW, clock)
	if _dirty:
		_dirty = false
		_multimesh.buffer = _buffer
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)


## A burst of [param count] particles at [param at]. [param upward] biases them up (gold
## conversion sparkles). Returns false if this tick's burst cap was reached.
func burst(at: Vector3, color: Color, count: int, upward: float = 0.0, size_scale: float = 1.0, shape: Shape = Shape.SHARD) -> bool:
	if _bursts_this_tick >= config.max_bursts_per_tick:
		bursts_skipped += 1
		return false
	_bursts_this_tick += 1
	bursts_total += 1
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	var speed: float = config.particle_speed
	for n: int in mini(count, _count):
		var a: float = rng.randf() * TAU
		var s: float = speed * rng.randf_range(0.4, 1.0)
		var lift: float = speed * rng.randf_range(0.6, 1.3) + upward
		_write(at, Vector3(cos(a) * s, lift, sin(a) * s), color, size_scale * rng.randf_range(0.7, 1.3), shape)
	_dirty = true
	return true


## A ring of particles that opens on the ground from [param at]: fusions, blessings, a broken
## cauldron. It counts as one burst.
func ring(at: Vector3, color: Color, count: int, speed: float, upward: float = 1.5, size_scale: float = 1.0, shape: Shape = Shape.SPARKLE) -> bool:
	if _bursts_this_tick >= config.max_bursts_per_tick:
		bursts_skipped += 1
		return false
	_bursts_this_tick += 1
	bursts_total += 1
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	var turn: float = rng.randf() * TAU
	for n: int in mini(count, _count):
		var a: float = turn + TAU * float(n) / float(maxi(count, 1))
		var out: Vector3 = Vector3(cos(a) * speed, upward * rng.randf_range(0.7, 1.3), sin(a) * speed)
		_write(at + Vector3(cos(a), 0.0, sin(a)) * 0.3, out, color, size_scale * rng.randf_range(0.8, 1.2), shape)
	_dirty = true
	return true


## Buffer row layout (TRANSFORM_3D): basis rows with the origin in column 3.
func _write(at: Vector3, velocity: Vector3, color: Color, size: float, shape: Shape) -> void:
	var o: int = _next * FLOATS_PER_INSTANCE
	_next = (_next + 1) % _count
	_buffer[o + 0] = velocity.x
	_buffer[o + 1] = clock
	_buffer[o + 2] = 0.0
	_buffer[o + 3] = at.x
	_buffer[o + 4] = velocity.y
	_buffer[o + 5] = size
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = at.y
	_buffer[o + 8] = velocity.z
	_buffer[o + 9] = float(shape)
	_buffer[o + 10] = 1.0
	_buffer[o + 11] = at.z
	_buffer[o + 12] = color.r
	_buffer[o + 13] = color.g
	_buffer[o + 14] = color.b
	_buffer[o + 15] = 1.0


## Particles that are still alive (tests, the F1 overlay). Scans the pool: debug use only.
func live_count() -> int:
	var live: int = 0
	for k: int in _count:
		var age: float = clock - _buffer[k * FLOATS_PER_INSTANCE + 1]
		if age >= 0.0 and age <= config.particle_life:
			live += 1
	return live


func pool_size() -> int:
	return _count
