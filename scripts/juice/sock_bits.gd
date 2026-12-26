class_name SockBits
extends Node3D
## What the power of a sock sends through the air: the golden thread of a toy that was set free,
## the heart that flies to her, the patch she sews on or loses, the bubblegum balloon and its
## burst, the flag of the crew. One MultiMesh of quads that face the camera, moved here (there are
## never many) and drawn by sock_bits.gdshader. Looks only, always under the marks of the attacks.

enum Kind { THREAD, HEART, PATCH, BALLOON, BURST, FLAG, GLOW }

const SHADER: Shader = preload("res://assets/shaders/sock_bits.gdshader")
const FLOATS_PER_INSTANCE: int = 20
const POOL: int = 48
## Over the drawings of light (2), under the telegraphs of the bosses (4) and the marks (5).
const PRIORITY: int = 3
## Where on her body things arrive.
const CHEST: float = 0.95
const THREAD_SECONDS: float = 0.5
const THREAD_WIDTH: float = 0.16
const HEART_SECONDS: float = 0.6
const PATCH_SECONDS: float = 0.55
const PEEL_SECONDS: float = 0.8
const BURST_SECONDS: float = 0.32
const GOLD: Color = Color(1.0, 0.8, 0.2)
const HEART_RED: Color = Color(1.0, 0.3, 0.32)
## Things in the world are drawn bigger when the camera is far.
const NEAR_CAMERA: float = 17.0
const MOST_ZOOM: float = 1.6

## Somebody arrived at the sock (its kind).
signal arrived(kind: Kind)

var guardian: Guardian
## Things sent so far (tests).
var sent_total: int = 0

var _kind: PackedInt32Array
var _from: PackedVector3Array
var _to: PackedVector3Array
var _homing: PackedByteArray
var _born: PackedFloat32Array
var _life: PackedFloat32Array
var _size: PackedFloat32Array
var _color: PackedColorArray
var _next: int = 0
var _clock: float = 0.0
var _live: int = 0
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh
var _scale: float = 1.0
# --- The flag of the crew ---
var _flag_post: int = 0
var _flag_up: float = 0.0
var _flag_wanted: float = 0.0
var _flag_color: Color = Color.WHITE
## 0..1: the golden light around her (the holey sock, all sewn up).
var glow: float = 0.0


func _ready() -> void:
	_kind.resize(POOL)
	_from.resize(POOL)
	_to.resize(POOL)
	_homing.resize(POOL)
	_born.resize(POOL)
	_life.resize(POOL)
	_life.fill(-1.0)
	_size.resize(POOL)
	_color.resize(POOL)
	# Two more places: the flag and the glow.
	_buffer.resize((POOL + 2) * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHADER
	material.render_priority = PRIORITY
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = Vector2(2.0, 2.0)
	mesh.material = material
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.use_custom_data = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = POOL + 2
	_multimesh.visible_instance_count = 0
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 20.0, 80.0))
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Bits"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)


## The golden thread of a toy that was set free: it runs to her and pulls a hole together.
func thread(from: Vector3) -> void:
	_send(Kind.THREAD, from + Vector3(0.0, 0.6, 0.0), Vector3.ZERO, true, THREAD_SECONDS, THREAD_WIDTH, GOLD)


func heart(from: Vector3) -> void:
	_send(Kind.HEART, from + Vector3(0.0, 0.8, 0.0), Vector3.ZERO, true, HEART_SECONDS, 0.5, HEART_RED)


## A piece of cloth flies to her to be sewn on.
func patch(from: Vector3, color: Color) -> void:
	_send(Kind.PATCH, from + Vector3(0.0, 0.8, 0.0), Vector3.ZERO, true, PATCH_SECONDS, 0.55, color)


## The patch that held a blow comes off and flies away.
func peel(toward: Vector3, color: Color) -> void:
	var from: Vector3 = _her()
	_send(Kind.PATCH, from, from + toward.normalized() * 3.4 + Vector3(0.0, 1.6, 0.0), false, PEEL_SECONDS, 0.85, color)


## The bubblegum balloon: swells for [param swell] seconds, then bursts over [param radius] metres.
func balloon(at: Vector3, swell: float, radius: float, color: Color) -> void:
	_send(Kind.BALLOON, at + Vector3(0.0, 1.0, 0.0), at + Vector3(0.0, 1.35, 0.0), false, maxf(swell, 0.02), 1.5, color)
	_send(Kind.BURST, at + Vector3(0.0, 0.9, 0.0), at + Vector3(0.0, 0.9, 0.0), false, BURST_SECONDS, radius, color, swell)


## The flag of a post (1, 2, 3) goes up behind her; 0 = it comes down.
func fly_flag(post: int, color: Color) -> void:
	_flag_wanted = 1.0 if post > 0 else 0.0
	if post > 0:
		if post != _flag_post:
			_flag_up = 0.0
		_flag_post = post
		_flag_color = color


func flag_shown() -> int:
	return _flag_post if _flag_up > 0.01 or _flag_wanted > 0.0 else 0


func live_count() -> int:
	return _live


func clear() -> void:
	_life.fill(-1.0)
	_flag_up = 0.0
	_flag_wanted = 0.0
	glow = 0.0


func _send(kind: Kind, from: Vector3, to: Vector3, homing: bool, seconds: float, size: float, color: Color, delay: float = 0.0) -> void:
	var k: int = _next
	_next = (_next + 1) % POOL
	_kind[k] = kind
	_from[k] = from
	_to[k] = to
	_homing[k] = 1 if homing else 0
	_born[k] = _clock + delay
	_life[k] = seconds
	_size[k] = size
	_color[k] = color
	sent_total += 1


func _her() -> Vector3:
	if guardian == null:
		return Vector3.ZERO
	return guardian.get_global_transform_interpolated().origin + Vector3(0.0, CHEST * guardian.data.body_scale, 0.0)


func _process(delta: float) -> void:
	_clock += delta
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	var right: Vector3 = camera.global_basis.x
	var up: Vector3 = camera.global_basis.y
	var back: Vector3 = camera.global_basis.z
	var her: Vector3 = _her()
	_scale = clampf(camera.global_position.distance_to(her) / NEAR_CAMERA, 1.0, MOST_ZOOM)
	var drawn: int = 0
	_live = 0
	if glow > 0.01:
		_write(drawn, her, right, up, 1.9 * _scale, Color(GOLD, glow), Kind.GLOW, 0.5, 0.0)
		drawn += 1
	drawn = _step_flag(delta, drawn, right, up)
	for k: int in POOL:
		if _life[k] < 0.0:
			continue
		var u: float = (_clock - _born[k]) / _life[k]
		if u < 0.0:
			_live += 1
			continue
		if u >= 1.0:
			_life[k] = -1.0
			if _homing[k] != 0:
				arrived.emit(_kind[k] as Kind)
			continue
		_live += 1
		var goal: Vector3 = her if _homing[k] != 0 else _to[k]
		match _kind[k] as Kind:
			Kind.THREAD:
				var head: Vector3 = _on_arc(_from[k], goal, 1.0 - pow(1.0 - minf(u * 1.35, 1.0), 2.0), 0.8)
				var tail: Vector3 = _on_arc(_from[k], goal, smoothstep(0.3, 1.0, u), 0.8)
				var along: Vector3 = head - tail
				along -= back * along.dot(back)
				var length: float = along.length()
				var way: Vector3 = along / length if length > 0.001 else right
				_write(drawn, (head + tail) * 0.5, way * (length * 0.5 + 0.12), back.cross(way) * _size[k] * _scale, 1.0, _color[k], Kind.THREAD, u, length)
			Kind.BALLOON, Kind.BURST:
				_write(drawn, _from[k].lerp(goal, u), right, up, _size[k], _color[k], _kind[k], u, 0.0)
			_:
				var tilt: float = _spin(k, u)
				var turned: Vector3 = right * cos(tilt) + up * sin(tilt)
				var at: Vector3 = _on_arc(_from[k], goal, u * u * (3.0 - 2.0 * u), 1.3 if _homing[k] != 0 else 0.4)
				_write(drawn, at, turned, back.cross(turned), _size[k] * _scale * (1.0 - 0.45 * u if _homing[k] != 0 else 1.0), _color[k], _kind[k], u if _homing[k] == 0 else 0.3, 0.0)
		drawn += 1
	_multimesh.visible_instance_count = drawn
	if drawn > 0:
		_multimesh.buffer = _buffer


func _spin(k: int, u: float) -> float:
	return u * 9.0 if _kind[k] == Kind.PATCH else 0.18 * sin(u * 12.0)


static func _on_arc(from: Vector3, to: Vector3, u: float, high: float) -> Vector3:
	return from.lerp(to, u) + Vector3(0.0, high * 4.0 * u * (1.0 - u), 0.0)


## The pole stands behind her, on the side away from the camera, and leans over nothing.
func _step_flag(delta: float, drawn: int, right: Vector3, up: Vector3) -> int:
	_flag_up = move_toward(_flag_up, _flag_wanted, delta * (3.2 if _flag_wanted > 0.0 else 2.0))
	if _flag_up <= 0.0 or guardian == null:
		return drawn
	var side: float = 1.7 * _scale
	var rise: float = 1.0 - pow(1.0 - _flag_up, 3.0)
	var foot: Vector3 = guardian.get_global_transform_interpolated().origin + Vector3(-0.95, 0.0, -0.75) * _scale
	_write(drawn, foot + up * side * (rise * 1.9 - 0.9), right, up, side, _flag_color, Kind.FLAG, _flag_up, float(_flag_post))
	return drawn + 1


func _write(row: int, at: Vector3, x: Vector3, y: Vector3, size: float, color: Color, kind: Kind, u: float, extra: float) -> void:
	var o: int = row * FLOATS_PER_INSTANCE
	var z: Vector3 = x.cross(y).normalized()
	for axis: int in 3:
		_buffer[o + axis * 4] = x[axis] * size
		_buffer[o + axis * 4 + 1] = y[axis] * size
		_buffer[o + axis * 4 + 2] = z[axis]
		_buffer[o + axis * 4 + 3] = at[axis]
	_buffer[o + 12] = color.r
	_buffer[o + 13] = color.g
	_buffer[o + 14] = color.b
	_buffer[o + 15] = color.a
	_buffer[o + 16] = float(kind)
	_buffer[o + 17] = u
	_buffer[o + 18] = extra
	_buffer[o + 19] = float(row)
