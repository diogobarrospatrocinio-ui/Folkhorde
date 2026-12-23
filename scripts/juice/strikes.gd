class_name Strikes
extends Node3D
## Pooled flat drawings of light on the ground or at the height of a blow: the streak of a
## dart, the cut of the Borduna, the star of an impact, the flower that opens under a purified
## creature, the great waves of the Onda de Purificação and of the Oferendas, the dust of a
## charge. One MultiMesh of quads reused in a ring; the shader draws and fades them, so the
## CPU only writes a row when one is born. Always drawn under the marks of the attacks
## (HazardSystem), so it never hides one. Looks only.

enum Kind { STREAK, SPIN, STAR, FLOWER, WAVE, CLAWS, DUST, SWIRL }

const FLOATS_PER_INSTANCE: int = 16
const SHADER: Shader = preload("res://assets/shaders/strike.gdshader")
const PARAM_NOW: StringName = &"now"
## Below the telegraphs of the bosses (4) and the marks of the attacks (5).
const PRIORITY: int = 2
const GROUND_HEIGHT: float = 0.09

@export var config: JuiceConfig

## Drawings started and skipped by the per-tick cap of the flowers (tests).
var drawn_total: int = 0
var skipped_total: int = 0
var clock: float = 0.0

var _count: int = 0
var _next: int = 0
var _flowers_this_tick: int = 0
var _dirty: bool = false
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh
var _material: ShaderMaterial


func _ready() -> void:
	if config == null:
		config = JuiceConfig.new()
	_count = config.strike_pool
	_buffer = PackedFloat32Array()
	_buffer.resize(_count * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	for k: int in _count:
		_buffer[k * FLOATS_PER_INSTANCE + 1] = -1000.0
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = PRIORITY
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = Vector2(2.0, 2.0)
	mesh.material = _material
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = _count
	_multimesh.custom_aabb = AABB(Vector3(-45.0, -2.0, -45.0), Vector3(90.0, 12.0, 90.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Strikes"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)


func _physics_process(_delta: float) -> void:
	_flowers_this_tick = 0


func _process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	clock += delta
	_material.set_shader_parameter(PARAM_NOW, clock)
	if _dirty:
		_dirty = false
		_multimesh.buffer = _buffer
	PerfProbe.finish(PerfProbe.Slot.EFFECTS, tp)


## The trail of a shot between two places, thinner at its tail.
func streak(from: Vector3, to: Vector3, color: Color, width: float, seconds: float) -> void:
	var along: Vector3 = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var length: float = along.length()
	if length < 0.05:
		return
	along /= length
	var across: Vector3 = Vector3(-along.z, 0.0, along.x)
	_write(Kind.STREAK, (from + to) * 0.5, across * width * 0.5, along * length * 0.5, color, seconds)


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


## Moves a drawing that follows someone (the cut of the Borduna).
func move(index: int, at: Vector3) -> void:
	var o: int = index * FLOATS_PER_INSTANCE
	_buffer[o + 3] = at.x
	_buffer[o + 7] = at.y
	_buffer[o + 11] = at.z
	_dirty = true


func pool_size() -> int:
	return _count


func _any_direction() -> Vector3:
	var a: float = GameState.rng_cosmetic.randf() * TAU
	return Vector3(cos(a), 0.0, sin(a))


## Buffer row (TRANSFORM_3D): the quad is flat, so its Y column carries birth, life and kind
## (the instance custom data would arrive as half floats, too coarse for a clock).
func _write(kind: Kind, at: Vector3, x: Vector3, z: Vector3, color: Color, seconds: float) -> int:
	drawn_total += 1
	var index: int = _next
	var o: int = index * FLOATS_PER_INSTANCE
	_next = (_next + 1) % _count
	_buffer[o + 0] = x.x
	_buffer[o + 1] = clock
	_buffer[o + 2] = z.x
	_buffer[o + 3] = at.x
	_buffer[o + 4] = x.y
	_buffer[o + 5] = maxf(seconds, 0.02)
	_buffer[o + 6] = z.y
	_buffer[o + 7] = at.y
	_buffer[o + 8] = x.z
	_buffer[o + 9] = float(kind)
	_buffer[o + 10] = z.z
	_buffer[o + 11] = at.z
	_buffer[o + 12] = color.r
	_buffer[o + 13] = color.g
	_buffer[o + 14] = color.b
	_buffer[o + 15] = color.a
	_dirty = true
	return index
