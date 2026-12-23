class_name TitleStage
extends Node3D
## What moves behind the title menu: the Cuca at the edge of the woods, stirring a cauldron
## and laughing, with her creatures waiting around her. Only looks: made from the models, the
## scenery and the light of the arena.

const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const LIGHTING: LightingConfig = preload("res://data/lighting_config.tres")
const CUCA_MESH: Mesh = preload("res://assets/models/bosses/cuca.res")
const CUCA_MATERIAL: ShaderMaterial = preload("res://assets/models/bosses/cuca_material.tres")
const CUCA_RIG: RigData = preload("res://assets/models/bosses/cuca_rig.tres")
const FLOATS_PER_INSTANCE: int = 20
## Creatures waiting around her: place on the ground (x, z), size.
const GROUPS: Array[Vector3] = [
	Vector3(-3.9, 0.4, 1.0), Vector3(-3.0, 1.9, 1.15), Vector3(-5.0, 1.6, 0.9), Vector3(3.6, 0.9, 1.0), Vector3(4.6, 2.2, 1.1),
	Vector3(-2.2, -1.6, 0.95), Vector3(2.6, -1.4, 1.0), Vector3(5.6, 0.2, 0.95), Vector3(-6.3, 0.2, 1.05), Vector3(-1.3, 2.9, 0.9)]
const WAVE_OF_THE_LIGHT: int = 4

## Creatures of the picture (their light meshes).
@export var units: Array[UnitData] = []
@export var cuca_at: Vector3 = Vector3(1.35, 0.0, -21.5)
@export_range(0.2, 6.0, 0.05) var cuca_size: float = 0.72
@export var cuca_turn: float = 3.3
@export var camera_at: Vector3 = Vector3(-1.9, 1.75, -11.2)
@export var camera_target: Vector3 = Vector3(-1.9, 2.2, -21.0)
@export_range(20.0, 90.0, 0.5) var camera_fov: float = 38.0
## She laughs for this long, then stirs the cauldron for the rest of the period.
@export_range(0.5, 10.0, 0.1) var laugh_seconds: float = 2.6
@export_range(2.0, 60.0, 0.5) var laugh_period: float = 9.0

var laughing: bool = false

var _cuca: Node3D
var _cuca_look: ModelLook
var _cauldron: Cauldron
var _camera: Camera3D
var _time: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_woods()
	_build_cuca()
	_build_creatures()
	_camera = Camera3D.new()
	_camera.fov = camera_fov
	_camera.far = 90.0
	add_child(_camera)
	_camera.look_at_from_position(camera_at, camera_target)
	_camera.current = true


func _process(delta: float) -> void:
	_time += minf(delta, 0.1)
	var at: float = fmod(_time, laugh_period)
	var laugh: float = clampf(minf(at / 0.25, (laugh_seconds - at) / 0.4), 0.0, 1.0)
	if (laugh > 0.0) != laughing:
		laughing = laugh > 0.0
		if laughing:
			AudioManager.play_sfx(&"cuca_voice")
			_cuca_look.play(&"laugh")
	_cuca_look.step(minf(delta, 0.1))
	# Laughing: she leans back and her shoulders shake (with the poses of her rig). Otherwise
	# she sways over the pot.
	var shake: float = absf(sin(_time * 11.0))
	_cuca.rotation.y = cuca_turn + 0.12 * sin(_time * 0.6)
	_cuca.rotation.x = -lerpf(0.05 + 0.03 * sin(_time * 1.7), -0.1 + 0.03 * shake, laugh)
	_cuca.rotation.z = 0.05 * sin(_time * 1.25) * (1.0 - laugh)
	_cuca.scale = Vector3(1.0 + 0.03 * shake * laugh, 1.0 + 0.055 * shake * laugh, 1.0 + 0.03 * shake * laugh) * cuca_size
	_cauldron.set_charge(0.3 * laugh)
	# A very slow drift, so that the woods have depth.
	_camera.look_at_from_position(camera_at + Vector3(0.35 * sin(_time * 0.21), 0.08 * sin(_time * 0.33), 0.0), camera_target)


func _build_woods() -> void:
	var ground: Node3D = ArenaScenery.build_floor(ARENA)
	ArenaScenery.set_floor_quality(ground, Settings.is_low_quality())
	add_child(ground)
	var decor: Node3D = ArenaScenery.build_decor(ARENA)
	ArenaScenery.apply_quality(decor, ARENA, Settings.is_low_quality())
	add_child(decor)
	var u: float = LIGHTING.progress(WAVE_OF_THE_LIGHT)
	ArenaScenery.set_mist_color(ground, LIGHTING.mist_color.sample(u))
	var moon: DirectionalLight3D = DirectionalLight3D.new()
	moon.shadow_enabled = false
	moon.light_color = LIGHTING.light_color.sample(u)
	moon.light_energy = LIGHTING.light_energy.sample(u)
	moon.rotation_degrees = Vector3(-38.0, 28.0, 0.0)
	add_child(moon)
	# The brew lights her from below.
	var glow: OmniLight3D = OmniLight3D.new()
	glow.light_color = Color(0.8, 0.35, 1.0)
	glow.light_energy = 2.2
	glow.omni_range = 6.0
	glow.position = cuca_at + Vector3(-0.9, 1.6, 2.2)
	add_child(glow)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = LIGHTING.sky_color.sample(u)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = LIGHTING.ambient_color.sample(u)
	environment.ambient_light_energy = LIGHTING.ambient_energy.sample(u)
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)


func _build_cuca() -> void:
	_cuca = Node3D.new()
	_cuca.name = "Cuca"
	_cuca.position = cuca_at
	add_child(_cuca)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = CUCA_MESH
	_cuca.add_child(body)
	_cuca_look = ModelLook.new(CUCA_MATERIAL, CUCA_RIG)
	var nodes: Array[GeometryInstance3D] = [body]
	_cuca_look.wear(nodes)
	_cauldron = Cauldron.new()
	_cauldron.name = "Cauldron"
	add_child(_cauldron)
	_cauldron.build(0.62)
	_cauldron.position = cuca_at + Vector3(-1.75, 0.0, 1.5)


## One MultiMesh per kind of creature, like in the crowd: purple, looking at the player.
func _build_creatures() -> void:
	for k: int in units.size():
		var unit: UnitData = units[k]
		var places: Array[Vector3] = []
		for n: int in GROUPS.size():
			if n % units.size() == k:
				places.append(GROUPS[n])
		if places.is_empty():
			continue
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = unit.mesh_simple if unit.mesh_simple != null and Settings.is_low_quality() else unit.mesh
		mm.instance_count = places.size()
		var buffer: PackedFloat32Array = PackedFloat32Array()
		var color: Color = unit.base_color
		for place: Vector3 in places:
			var at: Vector3 = cuca_at + Vector3(place.x, 0.0, place.y)
			var look: Vector2 = Vector2(camera_at.x - at.x, camera_at.z - at.z).normalized()
			at.y = unit.body_height * 0.5 * place.z + unit.fly_height
			buffer.append_array([place.z, 0, 0, at.x, 0, place.z, 0, at.y, 0, 0, place.z, at.z, color.r, color.g, color.b, 0.0,
				fposmod(place.x * 0.37 + place.y, 1.0), 1.0, look.x, look.y])
		mm.buffer = buffer
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = _creature_material(unit)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(cuca_at - Vector3(12.0, 2.0, 12.0), Vector3(24.0, 8.0, 24.0))
		add_child(node)


func _creature_material(unit: UnitData) -> ShaderMaterial:
	var material: ShaderMaterial = unit.material.duplicate() as ShaderMaterial
	var outline: ShaderMaterial = null
	if material.next_pass != null and not Settings.is_low_quality():
		outline = material.next_pass.duplicate() as ShaderMaterial
	material.next_pass = outline
	material.set_shader_parameter(&"enemy_color", unit.base_color)
	material.set_shader_parameter(&"no_outline", 0.0 if outline != null else 1.0)
	for part: ShaderMaterial in [material, outline]:
		if part != null:
			part.set_shader_parameter(&"body_half_height", unit.body_height * 0.5)
	return material
