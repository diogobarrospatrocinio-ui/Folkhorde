class_name PatchworkBody
extends Node3D
## The body of one Remendado on the arena: the model, its movements and its shadow. Only looks;
## PatchworkToy says where it is.

const STRIDE: float = 1.1
const FLASH_FADE: float = 5.0

var _look: ModelLook
var _shadow: GroundShadow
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
	_shadow = GroundShadow.make(data.shadow_size)
	_shadow.top_level = true
	add_child(_shadow)
	_full_speed = data.walks_as.move_speed


## One tick of the simulation: [param at] on the ground, [param lift] metres above it.
func follow(at: Vector3, lift: float, facing: Vector2, size: float, jumped: bool) -> void:
	if facing.length_squared() > 0.0001:
		_yaw = lerp_angle(_yaw, atan2(-facing.x, -facing.y), 0.3)
	global_transform = Transform3D(Basis(Vector3.UP, _yaw).scaled(Vector3.ONE * size), Vector3(at.x, lift, at.z))
	_shadow.global_position = Vector3(at.x, GroundShadow.HEIGHT, at.z)
	if jumped:
		reset_physics_interpolation()
		_shadow.reset_physics_interpolation()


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
