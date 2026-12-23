class_name ModelPortrait
extends SubViewport
## A picture of a Guardian with a transparent background (choice of the guardian). It turns
## slowly while its card is the chosen one; otherwise it is drawn once.

const LIGHT: Color = Color(0.92, 0.9, 1.0)
const AMBIENT: Color = Color(0.72, 0.66, 0.95)
const TURN_SPEED: float = 0.9
const REST_ANGLE: float = 0.35

var turning: bool = false:
	set(value):
		turning = value
		render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if value else SubViewport.UPDATE_ONCE

var _body: MeshInstance3D
var _angle: float = REST_ANGLE


static func create(mesh: Mesh, base: ShaderMaterial, pixels: Vector2i) -> ModelPortrait:
	var out: ModelPortrait = ModelPortrait.new()
	out.name = "ModelPortrait"
	out.size = pixels
	out.transparent_bg = true
	out.world_3d = World3D.new()
	out.msaa_3d = Viewport.MSAA_4X
	out._build(mesh, base)
	out.turning = false
	return out


func _build(mesh: Mesh, base: ShaderMaterial) -> void:
	_body = MeshInstance3D.new()
	_body.mesh = mesh
	add_child(_body)
	var nodes: Array[GeometryInstance3D] = [_body]
	ModelLook.new(base).wear(nodes)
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
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = box.size.y * 1.12
	add_child(camera)
	var middle: Vector3 = Vector3(0.0, box.get_center().y, 0.0)
	camera.look_at_from_position(middle + Vector3(0.0, 1.0, -6.0), middle)
	_body.rotation.y = _angle


func _process(delta: float) -> void:
	if turning:
		_angle += delta * TURN_SPEED
		_body.rotation.y = _angle
