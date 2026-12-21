class_name ParticlePool
extends Node3D
## Pooled particles for deaths and conversions (design section 12.5). One MultiMesh with a
## fixed number of particles reused in a ring; the shader moves them (particle.gdshader), so
## the CPU only writes the particles of a new burst and uploads the buffer once per frame
## when something was born. At most JuiceConfig.max_bursts_per_tick bursts start per physics
## tick (mass deaths are capped). Cosmetic RNG only.

const FLOATS_PER_INSTANCE: int = 16
const SHADER: Shader = preload("res://assets/shaders/particle.gdshader")
const PARAM_NOW: StringName = &"now"

@export var config: JuiceConfig

## Bursts started and skipped by the per-tick cap (tests, debugging).
var bursts_total: int = 0
var bursts_skipped: int = 0
## Particle clock: advances with the scaled frame time (slow motion slows the particles).
var clock: float = 0.0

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
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3.ONE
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
	clock += delta
	_material.set_shader_parameter(PARAM_NOW, clock)
	if _dirty:
		_dirty = false
		_multimesh.buffer = _buffer
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)


## A burst of [param count] particles at [param at]. [param upward] biases them up (gold
## conversion sparkles). Returns false if this tick's burst cap was reached.
func burst(at: Vector3, color: Color, count: int, upward: float = 0.0, size_scale: float = 1.0) -> bool:
	if _bursts_this_tick >= config.max_bursts_per_tick:
		bursts_skipped += 1
		return false
	_bursts_this_tick += 1
	bursts_total += 1
	var rng: RandomNumberGenerator = GameState.rng_cosmetic
	var speed: float = config.particle_speed
	for n: int in mini(count, _count):
		var o: int = _next * FLOATS_PER_INSTANCE
		_next = (_next + 1) % _count
		var a: float = rng.randf() * TAU
		var s: float = speed * rng.randf_range(0.4, 1.0)
		# Buffer row layout (TRANSFORM_3D): basis rows with the origin in column 3.
		_buffer[o + 0] = cos(a) * s
		_buffer[o + 1] = clock
		_buffer[o + 2] = 0.0
		_buffer[o + 3] = at.x
		_buffer[o + 4] = speed * rng.randf_range(0.6, 1.3) + upward
		_buffer[o + 5] = size_scale * rng.randf_range(0.7, 1.3)
		_buffer[o + 6] = 0.0
		_buffer[o + 7] = at.y
		_buffer[o + 8] = sin(a) * s
		_buffer[o + 9] = 0.0
		_buffer[o + 10] = 1.0
		_buffer[o + 11] = at.z
		_buffer[o + 12] = color.r
		_buffer[o + 13] = color.g
		_buffer[o + 14] = color.b
		_buffer[o + 15] = 1.0
	_dirty = true
	return true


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
