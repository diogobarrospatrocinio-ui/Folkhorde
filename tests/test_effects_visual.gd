extends UnitTest
## Etapa Visual, part 5: the drawings of light are pooled, stay under the marks of the
## attacks and never touch the randomness of the game.

const EFFECTS: PackedScene = preload("res://scenes/main/effects.tscn")
const JUICE: JuiceConfig = preload("res://data/juice_config.tres")
const LEVELS: LevelUpConfig = preload("res://data/level_up_config.tres")
const CHIMES: ChimeConfig = preload("res://data/chime_config.tres")
const SOCKS: SockSet = preload("res://data/guardians/sock_set.tres")


func _strikes() -> Strikes:
	var strikes: Strikes = Strikes.new()
	strikes.config = JUICE
	runner.add_child(strikes)
	return strikes


func _material_of(node: Node, child: String) -> Material:
	var instance: MultiMeshInstance3D = node.get_node(child) as MultiMeshInstance3D
	return instance.multimesh.mesh.surface_get_material(0)


func test_light_is_drawn_under_the_marks_of_the_attacks() -> void:
	var strikes: Strikes = _strikes()
	var hazards: HazardSystem = HazardSystem.new()
	runner.add_child(hazards)
	var light: LightBurst = LightBurst.new()
	runner.add_child(light)
	await runner.get_tree().process_frame
	var marks: int = -100
	for child: Node in hazards.get_children():
		if child is MultiMeshInstance3D:
			marks = (child as MultiMeshInstance3D).multimesh.mesh.surface_get_material(0).render_priority
	assert_true(marks > Strikes.PRIORITY, "the marks have the higher priority (%d > %d)" % [marks, Strikes.PRIORITY])
	for layer: String in ["Strikes", "GroundStrikes"]:
		assert_eq(_material_of(strikes, layer).render_priority, Strikes.PRIORITY, "priority of the drawings")
	for child: Node in light.get_children():
		if String(child.name).begins_with("Ring"):
			assert_true((child as MeshInstance3D).mesh.surface_get_material(0).render_priority < marks, "ring of light under the marks")
	strikes.queue_free()
	hazards.queue_free()
	light.queue_free()


func test_the_pool_is_reused() -> void:
	var strikes: Strikes = _strikes()
	var first: int = strikes.draw(Strikes.Kind.STAR, Vector3.ZERO, 1.0, Color.WHITE, 0.2)
	for k: int in strikes.pool_size() - 1:
		strikes.draw(Strikes.Kind.CLAWS, Vector3(float(k), 0.0, 0.0), 1.0, Color.WHITE, 0.2)
	assert_eq(strikes.draw(Strikes.Kind.STAR, Vector3.ZERO, 1.0, Color.WHITE, 0.2), first, "the oldest place is used again")
	assert_eq(strikes.get_child_count(), 2, "two MultiMeshes for every drawing")
	strikes.queue_free()


func test_flowers_have_a_cap_per_tick() -> void:
	var strikes: Strikes = _strikes()
	var shown: int = 0
	for k: int in 100:
		shown += int(strikes.flower(Vector3(float(k), 0.0, 0.0), 1.0, Color.WHITE, 0.5))
	assert_eq(shown, JUICE.flowers_per_tick, "a mass conversion draws only a few")
	assert_eq(strikes.skipped_total, 100 - JUICE.flowers_per_tick, "the rest is skipped")
	strikes.queue_free()


func test_drawings_never_use_the_dice_of_the_game() -> void:
	GameState.start_run(77)
	var combat: int = GameState.rng_combat.state
	var spawns: int = GameState.rng_spawn.state
	var effects: Effects = EFFECTS.instantiate() as Effects
	runner.add_child(effects)
	var crowd: CrowdManager = CrowdManager.new()
	runner.add_child(crowd)
	effects.setup(crowd, null)
	effects.juice.play_purification(Vector3.ZERO, 5)
	EventBus.weapon_evolved.emit(&"zarabatana", &"dardo_da_coruja")
	EventBus.strong_hit.emit(Vector3.ZERO, 1.0)
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	assert_true(effects.strikes.drawn_total >= 5, "wave, star, claws and flower drawn (%d)" % effects.strikes.drawn_total)
	assert_eq(GameState.rng_combat.state, combat, "combat stream untouched")
	assert_eq(GameState.rng_spawn.state, spawns, "spawn stream untouched")
	Engine.time_scale = 1.0
	effects.queue_free()
	crowd.queue_free()
	await runner.get_tree().process_frame


func test_only_the_enemies_and_the_cuca_are_purple() -> void:
	var ours: Array[Color] = [JUICE.flower_color, JUICE.wave_color, JUICE.evolution_color, JUICE.leaf_color, JUICE.ally_fall_color, JUICE.conversion_particle_color]
	for weapon: WeaponData in (load("res://data/shop_config.tres") as ShopConfig).weapons:
		ours.append(weapon.strike_color)
	for evolution: EvolutionData in LEVELS.evolutions:
		ours.append(evolution.evolved.strike_color)
	for chime: ChimeData in CHIMES.chimes:
		ours.append_array([chime.color, chime.room_color] as Array[Color])
	for sock: GuardianData in SOCKS.socks:
		for trick: TrickData in sock.tricks:
			ours.append(trick.color)
	for color: Color in ours:
		assert_false(color.h > 0.7 and color.h < 0.95 and color.s > 0.25, "%s is not purple" % color)


func test_the_spirits_of_the_offerings_are_not_inside_out() -> void:
	# A mirrored basis shows the inside of the model.
	for angle: float in [0.0, 0.7, 2.4, -1.9]:
		var dir: Vector2 = Vector2.from_angle(angle)
		var forward: Vector3 = Vector3(dir.x, 0.0, dir.y)
		var turn: Basis = ActionSystem.ghost_basis(dir)
		assert_almost(turn.determinant(), 1.0, 0.001, "not mirrored")
		assert_true((turn * Vector3.FORWARD).distance_to(forward) < 0.001, "looks where it runs")


## The painted colours of a creature are the ones it wears as an ally: blue and purple would
## look like an enemy in the middle of the crowd.
func test_no_ally_creature_is_blue_or_purple() -> void:
	for id: String in ["sapo", "morcego", "onca", "saci", "curupira", "mula"]:
		var unit: UnitData = load("res://data/units/%s.tres" % id) as UnitData
		for mesh: Mesh in [unit.mesh, unit.mesh_simple]:
			var arrays: Array = mesh.surface_get_arrays(0)
			var cold: Dictionary[String, bool] = {}
			var paints: PackedByteArray = arrays[Mesh.ARRAY_CUSTOM0]
			for k: int in range(0, paints.size(), 4):
				var paint: Color = Color8(paints[k], paints[k + 1], paints[k + 2])
				if paint.h > 0.42 and paint.h < 0.95 and paint.s > 0.25 and paint.v > 0.25:
					cold[paint.to_html(false)] = true
			assert_true(cold.is_empty(), "%s: no blue or purple paint %s" % [mesh.resource_path, cold.keys()])
