class_name HitMarks
extends MultiMeshInstance3D
## The mark each weapon leaves where it hits (a cross-stitch, a zigzag cut, a splash of slime, a
## note...), up to one second. One MultiMesh of quads: when every row is taken the oldest mark goes.
## Small, in the colour of the weapon and always under the marks of the attacks (HazardSystem), so
## that nobody takes one for the other. Looks only.

enum Kind { NONE, STITCH, ZIGZAG, PRICK, BUTTON, SPLAT, NOTE, THUMP, WAX, WET, TICKS, STRING, SPARK, BUMP }

const SHADER: Shader = preload("res://assets/shaders/hit_mark.gdshader")
const FLOATS_PER_INSTANCE: int = 16
const PARAM_NOW: StringName = &"now"
## Above the zones on the ground, under Strikes (2).
const PRIORITY: int = 1
const HEIGHT: float = 0.11
## With the things that stay stuck in somebody (WeaponProps.STUCK_MOST) at most 80 at once.
const MOST: int = 56
const MOST_LOW: int = 24
const LONGEST: float = 1.0

## Marks made so far (tests).
var made_total: int = 0
var clock: float = 0.0

var _buffer: PackedFloat32Array = PackedFloat32Array()
var _next: int = 0
var _dirty: bool = false
var _paint: ShaderMaterial


func _ready() -> void:
	top_level = true
	name = "HitMarks"
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_buffer.resize(MOST * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	for k: int in MOST:
		_buffer[k * FLOATS_PER_INSTANCE + 1] = -1000.0
	_paint = ShaderMaterial.new()
	_paint.shader = SHADER
	_paint.render_priority = PRIORITY
	var quad: PlaneMesh = PlaneMesh.new()
	quad.size = Vector2(2.0, 2.0)
	quad.material = _paint
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = MOST
	multimesh.custom_aabb = AABB(Vector3(-45.0, -2.0, -45.0), Vector3(90.0, 8.0, 90.0))
	multimesh.buffer = _buffer


func capacity() -> int:
	return MOST if Settings.quality == Settings.Quality.HIGH else MOST_LOW


## Marks still seen now (tests).
func alive_count() -> int:
	var count: int = 0
	for k: int in MOST:
		var o: int = k * FLOATS_PER_INSTANCE
		count += 1 if clock - _buffer[o + 1] < _buffer[o + 5] else 0
	return count


## [param facing] turns the drawing: its top points that way.
func add(kind: Kind, at: Vector3, radius: float, color: Color, seconds: float, facing: Vector2 = Vector2.ZERO) -> void:
	if kind == Kind.NONE or _buffer.is_empty():
		return
	made_total += 1
	_next = (_next + 1) % capacity()
	var way: Vector2 = facing.normalized() if facing != Vector2.ZERO else Vector2.from_angle(GameState.rng_cosmetic.randf() * TAU)
	var o: int = _next * FLOATS_PER_INSTANCE
	# The quad is flat: its Y column is free for birth, life and kind (see Strikes).
	_buffer[o + 0] = -way.y * radius
	_buffer[o + 1] = clock
	_buffer[o + 2] = -way.x * radius
	_buffer[o + 3] = at.x
	_buffer[o + 4] = 0.0
	_buffer[o + 5] = clampf(seconds, 0.05, LONGEST)
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = HEIGHT + 0.0006 * float(_next)
	_buffer[o + 8] = way.x * radius
	_buffer[o + 9] = float(kind)
	_buffer[o + 10] = -way.y * radius
	_buffer[o + 11] = at.z
	_buffer[o + 12] = color.r
	_buffer[o + 13] = color.g
	_buffer[o + 14] = color.b
	_buffer[o + 15] = color.a
	_dirty = true


func _process(delta: float) -> void:
	clock += delta
	_paint.set_shader_parameter(PARAM_NOW, clock)
	if _dirty:
		_dirty = false
		multimesh.buffer = _buffer
