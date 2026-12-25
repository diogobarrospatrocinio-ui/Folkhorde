extends UnitTest
## Etapa 7: the art follows the rules (one mesh and one material per type, triangle budget,
## no skeletons), the obstacles match the collisions and the light goes from night to dawn.

const UNIT_FILES: Array[String] = ["sapo", "morcego", "onca", "saci", "curupira", "mula"]
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const LIGHTING: LightingConfig = preload("res://data/lighting_config.tres")
const ARENA_SCENE: PackedScene = preload("res://scenes/arena/arena.tscn")
## 370 units drawn twice (body + outline) must leave room for the arena in 500 k triangles.
const MAX_UNIT_TRIANGLES: int = 500
## Triangles of all the scenery together.
const MAX_SCENERY_TRIANGLES: int = 72000
const MAX_HEIGHT_INSIDE: float = 0.4


func _triangles(mesh: Mesh) -> int:
	var total: int = 0
	for s: int in mesh.get_surface_count():
		var indices: PackedInt32Array = mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array
		total += floori(float(indices.size()) / 3.0)
	return total


func test_every_unit_has_a_mesh_and_a_material() -> void:
	for id: String in UNIT_FILES:
		var unit: UnitData = load("res://data/units/%s.tres" % id) as UnitData
		assert_true(unit.mesh != null, "%s has no mesh" % id)
		assert_true(unit.material != null and unit.material.shader != null, "%s has no material" % id)
		if unit.mesh == null or unit.material == null:
			continue
		assert_true(ResourceLoader.exists(unit.mesh.resource_path), "%s mesh file" % id)
		assert_eq(unit.mesh.get_surface_count(), 1, "%s: one surface = one draw call" % id)
		assert_true(unit.material.next_pass is ShaderMaterial, "%s has no outline" % id)
		assert_true(_triangles(unit.mesh) <= MAX_UNIT_TRIANGLES, "%s has %d triangles" % [id, _triangles(unit.mesh)])


func test_unit_meshes_stand_on_the_ground_and_fit_the_body() -> void:
	for id: String in UNIT_FILES:
		var unit: UnitData = load("res://data/units/%s.tres" % id) as UnitData
		var box: AABB = unit.mesh.get_aabb()
		# The mesh is centred on the middle of the body: its feet are half a body below.
		assert_almost(box.position.y, -unit.body_height * 0.5, 0.15, "%s feet" % id)
		assert_true(box.size.y > unit.body_height * 0.6, "%s is too flat for its body height" % id)


func test_unit_meshes_carry_the_paint_and_level_parts() -> void:
	for id: String in UNIT_FILES:
		var unit: UnitData = load("res://data/units/%s.tres" % id) as UnitData
		var arrays: Array = unit.mesh.surface_get_arrays(0)
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var kinds: Dictionary[int, bool] = {}
		for uv: Vector2 in uvs:
			kinds[roundi(uv.x)] = true
		for wanted: int in [MeshKit.Kind.EYE, MeshKit.Kind.CROWN, MeshKit.Kind.BLOOM, MeshKit.Kind.SHADOW]:
			assert_true(kinds.has(wanted), "%s has no part of kind %d" % [id, wanted])
		assert_true((arrays[Mesh.ARRAY_CUSTOM0] as PackedByteArray).size() == uvs.size() * 4, "%s paint" % id)


func test_no_skeletons_or_animation_players_in_the_project_scenes() -> void:
	for dir: String in ["res://scenes/main", "res://scenes/arena", "res://scenes/bosses", "res://scenes/benchmark"]:
		for file: String in DirAccess.get_files_at(dir):
			if not file.ends_with(".tscn"):
				continue
			var text: String = FileAccess.get_file_as_string("%s/%s" % [dir, file])
			for banned: String in ["Skeleton3D", "AnimationPlayer", "AnimationTree"]:
				assert_true(not text.contains('type="%s"' % banned), "%s uses %s" % [file, banned])


func test_obstacle_models_match_the_collision_circles() -> void:
	# Positions are checked before they go into the MultiMesh (headless keeps none of them).
	var seen: int = 0
	for m: int in ArenaScenery.obstacle_meshes().size():
		for at: Transform3D in ArenaScenery.obstacle_places(ARENA, m):
			var best: ArenaObstacle = null
			for obstacle: ArenaObstacle in ARENA.obstacles:
				if Vector2(at.origin.x, at.origin.z).distance_to(obstacle.center) < 0.01:
					best = obstacle
			assert_true(best != null, "model at %s has no obstacle" % at.origin)
			if best != null:
				seen += 1
				assert_almost(at.basis.x.length(), best.radius, 0.01, "size of the model along X")
	assert_eq(seen, ARENA.obstacles.size(), "one model per obstacle")


func test_decor_stays_out_of_the_way() -> void:
	var half: float = ARENA.half_size()
	var triangles: int = 0
	var hidden: int = 0
	for k: int in ARENA.decor.size():
		var layer: DecorLayer = ARENA.decor[k]
		var tints: Array[Color] = []
		var places: Array[Transform3D] = ArenaScenery.decor_places(ARENA, k, tints)
		assert_true(places.size() > 0, "%s is empty" % layer.id)
		assert_eq(tints.size(), places.size(), "one tint per copy")
		var again: Array[Color] = []
		assert_true(places == ArenaScenery.decor_places(ARENA, k, again), "%s: the scenery is always the same" % layer.id)
		triangles += _triangles(layer.mesh) * places.size()
		var wrong: int = 0
		for place: Transform3D in places:
			hidden += _faces_hidden(layer.mesh, place)
			var p: Vector3 = place.origin
			var outside: float = maxf(absf(p.x), absf(p.z)) - half
			if layer.zone == DecorLayer.Zone.INSIDE or layer.zone == DecorLayer.Zone.BANK:
				wrong += int(layer.zone == DecorLayer.Zone.INSIDE and outside > 0.0)
				for obstacle: ArenaObstacle in ARENA.obstacles:
					wrong += int(Vector2(p.x, p.z).distance_to(obstacle.center) < obstacle.radius)
			elif layer.zone == DecorLayer.Zone.RING:
				wrong += int(outside < 0.0)
				# Nothing tall between the camera (south) and the clearing.
				wrong += int(absf(p.x) < half and p.z > 0.0 and p.z - half < layer.south_near - 0.01)
			# Whatever looks like an obstacle is one: loose on the rug there are only flat things.
			if outside < 0.5 and place.basis.y.length() * layer.mesh.get_aabb().end.y > MAX_HEIGHT_INSIDE:
				wrong += 1
		assert_eq(wrong, 0, "%s: copies in the wrong place" % layer.id)
	assert_true(triangles <= MAX_SCENERY_TRIANGLES, "scenery has %d triangles" % triangles)
	var root: Node3D = ArenaScenery.build_decor(ARENA)
	assert_true(root.get_child_count() <= 20, "%d draw calls at most, one per sector" % root.get_child_count())
	var joined: int = 0
	for child: Node in root.get_children():
		assert_eq((child as GeometryInstance3D).cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "no shadows")
		if child is MeshInstance3D and (child as MeshInstance3D).mesh != null:
			joined += _triangles((child as MeshInstance3D).mesh)
	assert_eq(joined, triangles - hidden, "the sectors have every copy, without the faces that nobody sees")
	root.free()


func _faces_hidden(mesh: Mesh, place: Transform3D) -> int:
	var faces: PackedVector3Array = mesh.get_faces()
	var down: int = 0
	for k: int in range(0, faces.size(), 3):
		var a: Vector3 = place * faces[k]
		down += int(ArenaScenery.is_hidden(a, place * faces[k + 1], place * faces[k + 2]))
	return down


func test_the_furniture_stays_off_the_rug() -> void:
	var root: Node3D = ArenaScenery.build_floor(ARENA)
	assert_true(root.find_children("*", "CollisionObject3D", true, false).is_empty(), "no collision")
	assert_eq(ARENA.furniture.size(), 4, "one mesh per side of the room")
	var triangles: int = 0
	for mesh: Mesh in ARENA.furniture:
		triangles += _triangles(mesh)
		var inside: int = 0
		var tall: int = 0
		for p: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
			inside += int(maxf(absf(p.x), absf(p.z)) < ARENA.half_size())
			# The camera looks from the south: only low things there.
			tall += int(p.z > ARENA.half_size() + 1.0 and absf(p.x) < ARENA.half_size() and p.y > 4.0)
		assert_eq(inside, 0, "%s stands on the rug, but nobody bumps into it" % mesh.resource_path)
		assert_eq(tall, 0, "%s hides the south of the arena" % mesh.resource_path)
	assert_true(triangles <= 20000, "furniture: %d triangles" % triangles)
	root.free()


func test_no_purple_in_the_room() -> void:
	# Purple and magenta belong to the enemies and to the threads of the Marionetista.
	var meshes: Array[Mesh] = ArenaScenery.obstacle_meshes()
	for layer: DecorLayer in ARENA.decor:
		meshes.append(layer.mesh)
	for mesh: Mesh in meshes:
		var paints: PackedByteArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
		var purple: int = 0
		for k: int in range(0, paints.size(), 4):
			purple += int(paints[k] > paints[k + 1] + 12 and paints[k + 2] > paints[k + 1] + 12)
		assert_eq(purple, 0, "%s has purple parts" % mesh.resource_path)


func test_light_goes_from_the_night_to_the_orange_dawn() -> void:
	assert_eq(LIGHTING.progress(1), 0.0, "wave 1")
	assert_eq(LIGHTING.progress(15), 1.0, "wave 15")
	assert_eq(LIGHTING.progress(40), 1.0, "after the last wave")
	var night: Color = LIGHTING.sky_color.sample(0.0)
	var dawn: Color = LIGHTING.sky_color.sample(1.0)
	assert_true(night.b > night.r and night.b > night.g, "the night is blue / purple")
	assert_true(dawn.r > dawn.g and dawn.g > dawn.b, "the dawn is orange")
	assert_true(LIGHTING.light_color.sample(1.0).b < LIGHTING.light_color.sample(0.0).b, "the light gets warmer")


func test_arena_light_follows_the_waves_and_shines_down() -> void:
	var arena: Arena = ARENA_SCENE.instantiate() as Arena
	tree().root.add_child(arena)
	await tree().process_frame
	var light: DirectionalLight3D = arena.get_node("MoonLight") as DirectionalLight3D
	var environment: Environment = (arena.get_node("WorldEnvironment") as WorldEnvironment).environment
	assert_true(not light.shadow_enabled, "no real-time shadows")
	assert_true(environment.background_color.is_equal_approx(LIGHTING.sky_color.sample(0.0)), "night at wave 1")
	for wave: int in [1, 8, 15]:
		arena.light_wave(wave, 0.0)
		assert_true(light.basis.z.y > 0.3, "the light comes from above at wave %d" % wave)
	assert_true(environment.background_color.is_equal_approx(LIGHTING.sky_color.sample(1.0)), "dawn at wave 15")
	assert_true(light.light_color.is_equal_approx(LIGHTING.light_color.sample(1.0)), "light colour at wave 15")
	# On wave_started the change is smooth, not a jump.
	EventBus.wave_started.emit(1)
	await tree().process_frame
	assert_true(not environment.background_color.is_equal_approx(LIGHTING.sky_color.sample(0.0)), "the light does not jump")
	arena.queue_free()
	await tree().process_frame


func test_a_recruited_boss_turns_gold_alone() -> void:
	var material: ShaderMaterial = load("res://assets/models/bosses/lobisomem_material.tres") as ShaderMaterial
	var look: ModelLook = ModelLook.new(material)
	look.set_tint(Color.GOLD, 0.8)
	assert_almost(look.material.get_shader_parameter(ModelLook.PARAM_TINT_AMOUNT) as float, 0.8, 0.001, "own copy is gold")
	assert_true(material.get_shader_parameter(ModelLook.PARAM_TINT_AMOUNT) == null, "the shared material is untouched")
	assert_true(look.outline != null and look.outline != material.next_pass, "own outline")
	# Walking moves the phase; a teleport does not.
	look.walk(Vector3.ZERO, 0.1, 1.0, 5.0)
	look.walk(Vector3(0.5, 0.0, 0.0), 0.1, 1.0, 5.0)
	var phase: float = look.steps()
	assert_almost(phase, PI * 0.5, 0.01, "half a step")
	look.walk(Vector3(30.0, 0.0, 0.0), 0.1, 1.0, 5.0)
	assert_almost(look.steps(), phase, 0.001, "a teleport is not a step")


func test_boss_damage_numbers_add_up() -> void:
	var numbers: DamageNumbers = DamageNumbers.new()
	numbers.config = load("res://data/juice_config.tres") as JuiceConfig
	runner.add_child(numbers)
	Settings.show_damage_numbers = true
	for _k: int in 6:
		numbers.hit_boss(0, Vector3.ZERO, 8.0, false)
	assert_eq(numbers.active_count(), 1, "hits on a boss at the same moment share one number")
	assert_almost(numbers.amount_of(0), 48.0, 0.001, "and add up in it")
	numbers.hit_boss(1, Vector3(12.0, 0.0, 0.0), 8.0, false)
	assert_eq(numbers.active_count(), 2, "another part has its own")
	numbers.show_number(Vector3.ZERO, 8.0)
	numbers.show_number(Vector3(3.0, 0.0, 0.0), 8.0)
	assert_eq(numbers.active_count(), 4, "blows apart from each other keep separate numbers")
	numbers.queue_free()


func test_outline_switch() -> void:
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = load("res://data/crowd_config.tres") as CrowdConfig
	assert_true(crowd.config.unit_outline, "the outline is on by default")
	crowd.arena_data = ARENA
	for id: String in UNIT_FILES:
		crowd.unit_types.append(load("res://data/units/%s.tres" % id) as UnitData)
	crowd.setup()
	var bodies: Array[MultiMeshInstance3D] = []
	for child: Node in crowd.get_children():
		var body: MultiMeshInstance3D = child as MultiMeshInstance3D
		if body != null and String(body.name).begins_with("Units_"):
			bodies.append(body)
	assert_eq(bodies.size(), UNIT_FILES.size(), "one drawing per unit type")
	for step: Array in [[true, 2], [false, 1], [true, 2]]:
		crowd.set_outline_enabled(step[0] as bool)
		for body: MultiMeshInstance3D in bodies:
			assert_eq(body.multimesh.mesh.get_surface_count(), step[1] as int, "%s: outline %s" % [body.name, step[0]])
	for body: MultiMeshInstance3D in bodies:
		var mesh: Mesh = body.multimesh.mesh
		var painted: int = (mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		var lined: int = (mesh.surface_get_arrays(1)[Mesh.ARRAY_INDEX] as PackedInt32Array).size()
		# Shadow, eyes, crown and jewels (24 and 17 triangles since the Mesa de Costura).
		assert_true(painted - lined >= 3 * 87, "%s: the outline leaves out what it cannot show" % body.name)
	crowd.free()
