class_name TitleStage
extends Node3D
## What moves behind the title menu: the bedroom at midnight, the Marionetista laughing over her
## toys, and the sock in front of them all, with her own little light. Only looks: made from
## the models and the room of the game.

const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const LIGHTING: LightingConfig = preload("res://data/lighting_config.tres")
const VILLAIN_MESH: Mesh = preload("res://assets/models/bosses/cuca.res")
const VILLAIN_MATERIAL: ShaderMaterial = preload("res://assets/models/bosses/cuca_material.tres")
const VILLAIN_RIG: RigData = preload("res://assets/models/bosses/cuca_rig.tres")
const FLOATS_PER_INSTANCE: int = 20
## Toys waiting around her: place on the ground (x, z), size.
const GROUPS: Array[Vector3] = [
	Vector3(-4.6, 6.2, 1.1), Vector3(-2.6, 7.6, 1.15), Vector3(-6.4, 4.4, 1.05), Vector3(4.2, 5.6, 1.1), Vector3(5.8, 6.6, 1.1),
	Vector3(-3.6, 3.4, 1.0), Vector3(2.4, 6.6, 1.0), Vector3(6.8, 3.6, 1.0), Vector3(-8.2, 5.6, 1.1), Vector3(-0.6, 5.4, 1.0)]
const THREAD_LENGTH: float = 9.0
const LAMP_RADIUS: float = 3.4

## Creatures of the picture (their light meshes).
@export var units: Array[UnitData] = []
## Who defies her.
@export var heroine: GuardianData
@export var villain_at: Vector3 = Vector3(6.2, 0.0, -13.0)
@export_range(0.2, 6.0, 0.05) var villain_size: float = 2.3
@export var villain_turn: float = 3.42
@export var heroine_at: Vector3 = Vector3(3.6, 0.0, -0.2)
@export_range(0.2, 6.0, 0.05) var heroine_size: float = 1.25
@export var heroine_turn: float = 3.75
@export var camera_at: Vector3 = Vector3(0.6, 2.0, 7.4)
@export var camera_target: Vector3 = Vector3(0.9, 4.9, -12.0)
@export_range(20.0, 90.0, 0.5) var camera_fov: float = 47.0
## She laughs for this long, then waits for the rest of the period.
@export_range(0.5, 10.0, 0.1) var laugh_seconds: float = 2.6
@export_range(2.0, 60.0, 0.5) var laugh_period: float = 9.0

var laughing: bool = false

var _villain: Node3D
var _villain_look: ModelLook
var _heroine_look: ModelLook
var _camera: Camera3D
var _time: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_build_room()
	_villain = _stand("Marionetista", villain_at, villain_size, villain_turn, Vector2(4.4, 4.4))
	_villain_look = _dress(_villain, VILLAIN_MESH, VILLAIN_MATERIAL, VILLAIN_RIG)
	if heroine != null:
		_heroine_look = _dress(_stand("Heroine", heroine_at, heroine_size, heroine_turn, Vector2(1.9, 1.7)), heroine.mesh, heroine.material, heroine.rig)
	_build_creatures()
	_camera = Camera3D.new()
	_camera.fov = camera_fov
	_camera.far = 120.0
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
			_villain_look.play(&"laugh")
	_villain_look.step(minf(delta, 0.1))
	if _heroine_look != null:
		_heroine_look.step(minf(delta, 0.1))
	var shake: float = absf(sin(_time * 11.0))
	_villain.rotation.y = villain_turn + 0.12 * sin(_time * 0.6)
	_villain.rotation.x = -lerpf(0.05 + 0.03 * sin(_time * 1.7), -0.06 + 0.03 * shake, laugh)
	_villain.rotation.z = 0.04 * sin(_time * 1.25) * (1.0 - laugh)
	# The candle light of the sock trembles a little.
	RoomLight.set_lamp(heroine_at, LAMP_RADIUS + 0.12 * sin(_time * 2.3))
	# A very slow drift, so that the room has depth.
	_camera.look_at_from_position(camera_at + Vector3(0.35 * sin(_time * 0.21), 0.08 * sin(_time * 0.33), 0.0), camera_target)


func _build_room() -> void:
	var ground: Node3D = ArenaScenery.build_floor(ARENA)
	ArenaScenery.set_floor_quality(ground, Settings.is_low_quality())
	add_child(ground)
	var decor: Node3D = ArenaScenery.build_decor(ARENA)
	ArenaScenery.apply_quality(decor, ARENA, Settings.is_low_quality())
	add_child(decor)
	add_child(ArenaScenery.build_obstacles(ARENA))
	RoomLight.set_hour(0.0, 0.0)
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = LIGHTING.sky_color.sample(0.0)
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)


func _stand(node_name: String, at: Vector3, size: float, turn: float, shadow: Vector2) -> Node3D:
	var node: Node3D = Node3D.new()
	node.name = node_name
	node.position = at
	node.rotation.y = turn
	node.scale = Vector3.ONE * size
	node.add_child(GroundShadow.make(shadow))
	add_child(node)
	return node


func _dress(node: Node3D, mesh: Mesh, material: ShaderMaterial, rig: RigData) -> ModelLook:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh
	node.add_child(body)
	var look: ModelLook = ModelLook.new(material, rig)
	look.wear([body] as Array[GeometryInstance3D])
	return look


## One MultiMesh per kind of toy, like in the crowd, each hanging from its thread.
func _build_creatures() -> void:
	var threads: ToyThreads = ToyThreads.new()
	threads.setup(GROUPS.size())
	add_child(threads)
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
			var at: Vector3 = villain_at + Vector3(place.x, 0.0, place.y)
			var look: Vector2 = Vector2(heroine_at.x - at.x, heroine_at.z - at.z).normalized()
			threads.put(GROUPS.find(place), at + Vector3(0.0, unit.fly_height, 0.0), 1.0, 1.0, fposmod(place.x * 0.31, 1.0), 0.0, unit.body_height * place.z, THREAD_LENGTH)
			at.y = unit.body_height * 0.5 * place.z + unit.fly_height
			buffer.append_array([place.z, 0, 0, at.x, 0, place.z, 0, at.y, 0, 0, place.z, at.z, color.r, color.g, color.b, 0.0,
				fposmod(place.x * 0.37 + place.y, 1.0), 1.0, look.x, look.y])
		mm.buffer = buffer
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = _creature_material(unit)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(villain_at - Vector3(12.0, 2.0, 12.0), Vector3(24.0, 8.0, 24.0))
		add_child(node)

	threads.send(GROUPS.size())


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
