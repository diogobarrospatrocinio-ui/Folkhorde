class_name ToyThreads
extends MultiMeshInstance3D
## The purple threads of the Marionetista: one MultiMesh for all of them (one draw call, 24
## triangles each). CrowdManager owns one, with a place for each unit; each boss that hangs from
## threads owns another. Only looks: nothing here is read by the game.
## With few enemies every thread climbs out of the picture; in a full horde they end just over
## the toy and one in eight stays long and faint, so that the hand is still up there and the
## battle can be read.

const SHADER: Shader = preload("res://assets/brinquedos/shaders/thread.gdshader")
const FLOATS: int = 20
const FEW: float = 20.0
const MANY: float = 140.0
const LONG: float = 8.5
const SHORT: float = 2.1
const LONG_ONE_IN: int = 8
## Drawn before the marks of the attacks.
const PRIORITY: int = 1

static var _mesh: ArrayMesh

var buffer: PackedFloat32Array = PackedFloat32Array()
var _shown: PackedByteArray = PackedByteArray()
var _new: PackedInt32Array = PackedInt32Array()


func setup(count: int) -> void:
	name = "Threads"
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = thread_mesh()
	multimesh.instance_count = count
	multimesh.custom_aabb = AABB(Vector3(-60.0, -2.0, -60.0), Vector3(120.0, 40.0, 120.0))
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHADER
	material.render_priority = PRIORITY
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	buffer.resize(count * FLOATS)
	buffer.fill(0.0)
	_shown.resize(count)
	_shown.fill(0)


## How full the screen is of enemies: 0 = every thread is long, 1 = the full horde.
static func crowding(enemies: int) -> float:
	return smoothstep(FEW, MANY, float(enemies))


## One thread. [param at]: the toy on the ground, [param knot]: height of the knot over it,
## [param cut]: 0 = whole .. 1 = gone, [param marked]: golden (the mark of a poster).
func put(k: int, at: Vector3, thick: float, light: float, phase: float, cut: float, knot: float, length: float, marked: bool = false) -> void:
	var o: int = k * FLOATS
	buffer[o] = thick
	buffer[o + 3] = at.x
	buffer[o + 5] = thick
	buffer[o + 7] = at.y
	buffer[o + 10] = thick
	buffer[o + 11] = at.z
	buffer[o + 12] = 1.0 if marked else 0.0
	buffer[o + 15] = light
	buffer[o + 16] = phase
	buffer[o + 17] = cut
	buffer[o + 18] = knot
	buffer[o + 19] = length
	if _shown[k] == 0:
		_shown[k] = 1
		_new.append(k)


func hide_thread(k: int) -> void:
	if _shown[k] != 0:
		_shown[k] = 0
		buffer[k * FLOATS] = 0.0
		buffer[k * FLOATS + 5] = 0.0
		buffer[k * FLOATS + 10] = 0.0
		buffer[k * FLOATS + 15] = 0.0


## Sends everything to the MultiMesh, in one go. [param used] = places in use (from the first).
func send(used: int) -> void:
	multimesh.visible_instance_count = used
	multimesh.buffer = buffer
	for k: int in _new:
		if k < used:
			multimesh.reset_instance_physics_interpolation(k)
	_new.clear()


func shown_count() -> int:
	return _shown.count(1)


## Two strips: what stays on the toy when the thread is cut, and what goes up. 24 triangles.
static func thread_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var points: PackedVector3Array = PackedVector3Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var uv2: PackedVector2Array = PackedVector2Array()
	var index: PackedInt32Array = PackedInt32Array()
	for piece: Vector4 in [Vector4(0.0, 0.2, 3.0, 0.0), Vector4(0.2, 1.0, 9.0, 1.0)] as Array[Vector4]:
		for n: int in int(piece.z) + 1:
			var v: float = lerpf(piece.x, piece.y, float(n) / piece.z)
			for side: float in [-1.0, 1.0]:
				points.append(Vector3(side * 0.1, v, 0.0))
				uv.append(Vector2(side, v))
				uv2.append(Vector2(piece.w, 0.0))
			if n > 0:
				var k: int = points.size() - 4
				index.append_array(PackedInt32Array([k, k + 1, k + 2, k + 1, k + 3, k + 2]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = index
	_mesh = ArrayMesh.new()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return _mesh
