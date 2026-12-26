class_name ModelPortrait
extends SubViewport
## A picture of a Guardian with a transparent background (choice of the guardian). It turns
## slowly while its card is the chosen one; otherwise it is drawn once.

const LIGHT: Color = Color(0.92, 0.9, 1.0)
const AMBIENT: Color = Color(0.72, 0.66, 0.95)
const TURN_SPEED: float = 0.9
const REST_ANGLE: float = 0.35
const OUTLINE_WIDTH: float = 0.016

var turning: bool = false:
	set(value):
		turning = value
		render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if value else SubViewport.UPDATE_ONCE

var _body: MeshInstance3D
var _camera: Camera3D
var _box: AABB
var _look: ModelLook
var _angle: float = REST_ANGLE


static func create(mesh: Mesh, base: ShaderMaterial, pixels: Vector2i, rig: RigData = null, room: float = 1.12) -> ModelPortrait:
	var out: ModelPortrait = ModelPortrait.new()
	out.name = "ModelPortrait"
	out.size = pixels
	out.transparent_bg = true
	out.world_3d = World3D.new()
	out.msaa_3d = Viewport.MSAA_4X
	out._build(mesh, base, rig, room)
	out.turning = false
	return out


func _build(mesh: Mesh, base: ShaderMaterial, rig: RigData, room: float) -> void:
	_body = MeshInstance3D.new()
	_body.mesh = mesh
	add_child(_body)
	var nodes: Array[GeometryInstance3D] = [_body]
	_look = ModelLook.new(base, rig)
	_look.wear(nodes)
	RoomLight.studio(_look.material)
	# Seen from so close, the outline of the game would be too thick.
	if _look.outline != null:
		_look.outline.set_shader_parameter(&"outline_width", OUTLINE_WIDTH)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-38.0, 30.0, 0.0)
	light.light_color = LIGHT
	light.light_energy = 1.1
	add_child(light)
	var environment: Environment = Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = AMBIENT
	environment.ambient_light_energy = 0.75
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var box: AABB = mesh.get_aabb()
	var camera: Camera3D = Camera3D.new()
	_camera = camera
	_box = box
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = box.size.y * room
	add_child(camera)
	var middle: Vector3 = Vector3(0.0, box.get_center().y, 0.0)
	camera.look_at_from_position(middle + Vector3(0.0, 1.0, -6.0), middle)
	_body.rotation.y = _angle


## Shows only a part of the model: the height of the picture and its middle, in shares of the
## height of the model ([param middle] = to the right and up from its foot).
func look_closer(tall: float, middle: Vector2) -> void:
	_camera.size = _box.size.y * tall
	var at: Vector3 = Vector3(-middle.x * _box.size.y, _box.position.y + middle.y * _box.size.y, 0.0)
	_camera.look_at_from_position(at + Vector3(0.0, 1.0, -6.0), at)


## Another mesh of the same model (what the sock wears), from the same distance.
func change_mesh(mesh: Mesh) -> void:
	_body.mesh = mesh
	rest()


## Drawn once, standing still.
func rest() -> void:
	_look.step(0.001)
	turning = false


## Only turns from side to side, so that the face is always seen.
var sways: bool = false


## The sock says hello when it is chosen.
func wake() -> void:
	_look.play(&"call")


func look() -> ModelLook:
	return _look


## Moves a joint of the model by hand, or plays one of its movements (ModelLook).
func hold(clip: StringName, share: float) -> void:
	_look.hold(clip, share)
	_look.step(0.001)


func play(clip: StringName) -> void:
	_look.play(clip)


## Hangs limp from the clothesline, drawn once.
func sleep() -> void:
	_look.play(&"hang")
	_look.step(1.0)
	_angle = REST_ANGLE
	_body.rotation.y = _angle
	turning = false


func _process(delta: float) -> void:
	if turning:
		_look.step(delta)
		_angle += delta * TURN_SPEED
		_body.rotation.y = _angle if not sways else REST_ANGLE + sin((_angle - REST_ANGLE) * 1.6) * 0.5
