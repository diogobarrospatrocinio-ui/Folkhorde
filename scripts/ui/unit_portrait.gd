class_name UnitPortrait
extends SubViewport
## A picture of one golden unit of the legion with a transparent background, drawn once
## (Card da Partida: the MVP).

const FLOATS_PER_INSTANCE: int = 20
const FACING: Vector2 = Vector2(0.42, 0.91)
const MARGIN: float = 1.12


static func create(crowd: CrowdManager, type_index: int, pixels: int) -> UnitPortrait:
	var out: UnitPortrait = UnitPortrait.new()
	out.name = "UnitPortrait"
	out.size = Vector2i(pixels, pixels)
	out.transparent_bg = true
	out.world_3d = World3D.new()
	out.msaa_3d = Viewport.MSAA_4X
	out.render_target_update_mode = SubViewport.UPDATE_ONCE
	out._build(crowd, type_index)
	return out


func _build(crowd: CrowdManager, type_index: int) -> void:
	var unit: UnitData = crowd.unit_types[type_index]
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = unit.mesh
	mm.instance_count = 1
	var ally: Color = crowd.config.ally_color
	var row: PackedFloat32Array = PackedFloat32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, ally.r, ally.g, ally.b, 0, 0, 0, FACING.x, FACING.y])
	mm.buffer = row
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = mm
	var paint: ShaderMaterial = crowd.copy_unit_material(type_index)
	RoomLight.studio(paint)
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	light.light_energy = 1.0
	add_child(light)
	var environment: Environment = Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.85, 0.8, 1.0)
	environment.ambient_light_energy = 0.7
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var box: AABB = unit.mesh.get_aabb()
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(box.size.y, box.size.x * FACING.y + box.size.z * FACING.x) * MARGIN
	add_child(camera)
	var middle: Vector3 = Vector3(0.0, box.get_center().y, 0.0)
	camera.look_at_from_position(middle + Vector3(0.0, 1.6, 6.0), middle)
