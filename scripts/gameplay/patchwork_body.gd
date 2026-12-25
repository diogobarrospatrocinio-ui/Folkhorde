class_name PatchworkBody
extends Node3D
## The body of one Remendado on the arena: the model, and its movements. Only looks; PatchworkToy
## says where it is and PatchworkSystem draws the shadows of all of them at once.

const STRIDE: float = 1.1
const FLASH_FADE: float = 5.0
## GLOW and LINING of toy_character.gdshaderinc.
const HIDDEN_STUFF: PackedInt32Array = [6, 9]

static var _outlines: Dictionary[ArrayMesh, ArrayMesh] = {}

var _look: ModelLook
var _shadow_size: Vector2 = Vector2.ONE
var _full_speed: float = 5.0
var _flash: float = 0.0
var _yaw: float = 0.0


func dress(data: PatchworkData) -> void:
	name = "PatchworkBody"
	var body: MeshInstance3D = MeshInstance3D.new()
	body.name = "Body"
	body.mesh = data.mesh
	add_child(body)
	_look = ModelLook.new(data.material, data.rig)
	_look.wear([body] as Array[GeometryInstance3D])
	if _look.outline != null:
		# As a next pass the outline would draw the whole model again, also what it folds away.
		_look.material.next_pass = null
		var line: MeshInstance3D = MeshInstance3D.new()
		line.name = "Outline"
		line.mesh = _outline_of(data.mesh)
		line.material_override = _look.outline
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(line)
	_shadow_size = data.shadow_size
	_full_speed = data.walks_as.move_speed


## One tick of the simulation: [param at] on the ground, [param lift] metres above it.
func follow(at: Vector3, lift: float, facing: Vector2, size: float, jumped: bool) -> void:
	if facing.length_squared() > 0.0001:
		_yaw = lerp_angle(_yaw, atan2(-facing.x, -facing.y), 0.3)
	global_transform = Transform3D(Basis(Vector3.UP, _yaw).scaled(Vector3.ONE * size), Vector3(at.x, lift, at.z))
	if jumped:
		reset_physics_interpolation()


## Where the shadow lies, for a square of 1 m.
func shadow_place() -> Transform3D:
	var at: Vector3 = get_global_transform_interpolated().origin
	return Transform3D(Basis.from_scale(Vector3(_shadow_size.x, 1.0, _shadow_size.y)), Vector3(at.x, GroundShadow.HEIGHT, at.z))


## The model without the faces that toy_character_outline.gdshader hides (UV.y > 0.5, the things
## that glow and the lining).
static func _outline_of(model: ArrayMesh) -> ArrayMesh:
	if _outlines.has(model):
		return _outlines[model]
	var out: ArrayMesh = ArrayMesh.new()
	for s: int in model.get_surface_count():
		var arrays: Array = model.surface_get_arrays(s)
		var marks: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var skin: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM1]
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var kept: PackedInt32Array = PackedInt32Array()
		for k: int in range(0, index.size(), 3):
			if marks[index[k]].y <= 0.5 and not HIDDEN_STUFF.has(roundi(skin[index[k] * 4 + 3])):
				kept.append_array(index.slice(k, k + 3))
		arrays[Mesh.ARRAY_INDEX] = kept
		var custom: int = Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, model.surface_get_format(s) & (custom | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES))
	_outlines[model] = out
	return out


func direction() -> Vector2:
	return Vector2(-sin(_yaw), -cos(_yaw))


func play(id: StringName) -> void:
	_look.play(id)


func set_power(amount: float) -> void:
	_look.hold(&"power", amount)


func flash() -> void:
	_flash = 1.0


func _process(delta: float) -> void:
	_look.walk(get_global_transform_interpolated().origin, delta, STRIDE, _full_speed)
	if _flash > 0.0:
		_flash = maxf(_flash - delta * FLASH_FADE, 0.0)
		_look.set_flash(_flash)
