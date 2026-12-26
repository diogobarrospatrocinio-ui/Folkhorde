extends UnitTest
## Grande Atualização, Parte 3A, section 7.0: room for new drawings, the drum that beats for real
## and the numbers that make room for the blows.

const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const DRUM: WeaponData = preload("res://data/weapons/tambor_de_guerra.tres")
const SCRAPS: LuzPickupConfig = preload("res://data/luz_pickup_config.tres")
const CROWD: CrowdConfig = preload("res://data/crowd_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")


func test_the_scenery_takes_few_draw_calls() -> void:
	var obstacles: Node3D = ArenaScenery.build_obstacles(ARENA)
	assert_eq(obstacles.get_child_count(), 1, "every block and pencil in one mesh")
	var triangles: int = 0
	for m: int in ArenaScenery.obstacle_meshes().size():
		triangles += ArenaScenery.obstacle_places(ARENA, m).size() * _triangles(ArenaScenery.obstacle_meshes()[m])
	assert_eq(_triangles((obstacles.get_child(0) as MeshInstance3D).mesh), triangles, "nothing was lost")
	obstacles.free()
	assert_true(ArenaScenery.sector_meshes(ARENA, false).size() <= 4, "the little things take four at most")


func test_the_drum_is_in_time_with_its_wave() -> void:
	assert_true(DRUM.look.windup >= 0.7, "the sticks have time to be seen before the wave")
	assert_true(DRUM.look.windup < 5.0, "inside its rest: the damage is never late")


func test_a_full_arena_makes_the_numbers_smaller_and_closer() -> void:
	var numbers: DamageNumbers = DamageNumbers.new()
	numbers.config = JuiceConfig.new()
	runner.add_child(numbers)
	var normal: float = numbers.size_of(25.0, DamageNumbers.Kind.NORMAL)
	var hurt: float = numbers.size_of(5.0, DamageNumbers.Kind.HURT)
	for k: int in 40:
		numbers.show_number(Vector3(float(k) * 6.0, 0.0, 0.0), 10.0)
	for k: int in 12:
		numbers._process(1.0 / 60.0)
	assert_true(numbers.fullness() > 0.9, "full")
	assert_true(numbers.size_of(25.0, DamageNumbers.Kind.NORMAL) < normal * 0.7, "smaller")
	assert_eq(numbers.size_of(5.0, DamageNumbers.Kind.HURT), hurt, "what the sock takes keeps its size")
	numbers.queue_free()


func test_the_baby_sock_says_what_it_pays_to_sew() -> void:
	assert_eq(BABY.stitch_force_cost, 3, "three of each")
	var told: bool = false
	for line: SockLineData in BABY.card_lines:
		told = told or line.key == &"SOCK_IBERE_STITCH" and line.ready and RuleText.fill(line.key, BABY).begins_with("3")
	assert_true(told, "written on its ficha")


# --- 7.8: Retalhos ---------------------------------------------------------------------------

func _crowd() -> CrowdManager:
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CROWD
	crowd.arena_data = ARENA
	crowd.unit_types = ([load("res://data/units/sapo.tres") as UnitData]) as Array[UnitData]
	crowd.elite_config = load("res://data/elite_config.tres") as EliteConfig
	runner.add_child(crowd)
	crowd.set_physics_process(false)
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	return crowd


func _scraps(crowd: CrowdManager) -> LuzPickups:
	var pickups: LuzPickups = LuzPickups.new()
	pickups.config = SCRAPS
	pickups.crowd = crowd
	runner.add_child(pickups)
	pickups.set_physics_process(false)
	return pickups


func test_a_friend_leaves_one_part_and_a_broken_toy_twice_as_much() -> void:
	GameState.start_run(5)
	var crowd: CrowdManager = _crowd()
	var pickups: LuzPickups = _scraps(crowd)
	crowd.kill_unit(crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(1.0, 0.0, 0.0)), CrowdManager.TEAM_ALLY)
	assert_eq(crowd.ally_count, 1, "inside the light it becomes a friend")
	assert_eq(pickups.value_on_ground(), 1, "and leaves one part")
	crowd.kill_unit(crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(12.0, 0.0, 0.0)), CrowdManager.TEAM_ALLY)
	assert_eq(crowd.ally_count, 1, "outside it does not")
	assert_eq(pickups.value_on_ground(), 3, "and leaves two")
	crowd.kill_unit(crowd.spawn_elite(0, Vector3(12.0, 0.0, 3.0)), CrowdManager.TEAM_ALLY)
	assert_eq(pickups.value_on_ground(), 13, "an elite leaves only its roll")
	assert_eq(pickups.shape_for(SCRAPS.elite_roll), LuzPickups.Shape.ROLL, "a roll of cloth")
	pickups.free()
	crowd.free()
	GameState.start_run(0)


func test_the_ground_holds_sixty_and_the_nearest_one_grows() -> void:
	GameState.start_run(5)
	var pickups: LuzPickups = _scraps(null)
	for k: int in 60:
		pickups.drop(Vector3(float(k % 10) * 3.0, 0.0, floorf(float(k) / 10.0) * 3.0), 1, 0.0)
	assert_eq(pickups.active_count(), 60, "sixty")
	pickups.drop(Vector3(27.5, 0.0, 15.2), 5, 0.0)
	assert_eq(pickups.active_count(), 60, "never more")
	assert_eq(pickups.value_on_ground(), 65, "and nothing is lost")
	assert_eq(pickups._value[59], 6, "the nearest one received it")
	assert_true(pickups.size_for(6) > pickups.size_for(3), "and it is bigger")
	pickups.free()
	GameState.start_run(0)


func test_the_piggy_bank_keeps_half_but_not_what_was_coming() -> void:
	GameState.start_run(5)
	var pickups: LuzPickups = _scraps(null)
	pickups.drop(Vector3(15.0, 0.0, 0.0), 9)
	pickups.rain(Vector3(-10.0, 0.0, 0.0))
	var rain: int = SCRAPS.boss_pieces * SCRAPS.boss_piece_value
	assert_eq(pickups.sweep(), rain + 4, "the rain of the boss arrives whole, the rest by half")
	assert_eq(pickups.swept_found, 9, "it says what it found")
	assert_eq(pickups.swept_given, 4, "and what it gave")
	assert_eq(GameState.luz, rain + 4, "paid")
	pickups.free()
	GameState.start_run(0)


func test_the_catchers_stop_fighting_and_bring_the_scraps() -> void:
	GameState.start_run(5)
	var crowd: CrowdManager = _crowd()
	var pickups: LuzPickups = _scraps(crowd)
	var sock: Guardian = (load("res://scenes/main/guardian.tscn") as PackedScene).instantiate() as Guardian
	runner.add_child(sock)
	sock.set_physics_process(false)
	crowd.guardian = sock
	pickups.guardian = sock
	for k: int in 6:
		crowd.spawn_unit(0, CrowdManager.TEAM_ALLY, Vector3(float(k) - 3.0, 0.0, 2.0))
	pickups.drop(Vector3(9.0, 0.0, 0.0), 2)
	pickups.drop(Vector3(-9.0, 0.0, 0.0), 2)
	for k: int in 120:
		crowd.step(1.0 / 60.0)
		pickups.step(1.0 / 60.0)
	assert_eq(GameState.luz, 0, "nobody fetches without the find")
	GameState.stats.set_source(&"test", [StatModifierData.make(StatModifierData.Stat.GATHERERS, 3.0)] as Array[StatModifierData])
	var enemy: int = crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(0.0, 0.0, 6.0))
	for k: int in 12:
		pickups.step(1.0 / 60.0)
		crowd.step(1.0 / 60.0)
	assert_eq(pickups.gatherers.units.size(), 3, "three of them")
	for i: int in pickups.gatherers.units:
		assert_eq(crowd.get_target(i), CrowdManager.NO_TARGET, "they do not fight")
	crowd.despawn_unit(enemy)
	for k: int in 60 * 8:
		crowd.step(1.0 / 60.0)
		pickups.step(1.0 / 60.0)
	assert_eq(GameState.luz, 4, "everything was brought")
	pickups.free()
	sock.free()
	crowd.free()
	GameState.start_run(0)
	await tree().process_frame


# --- 7.2: finds that change the run -----------------------------------------------------------

func _wear(ids: Array[String]) -> void:
	GameState.stats.clear()
	for id: String in ids:
		var find: RelicData = load("res://data/relics/%s.tres" % id) as RelicData
		GameState.stats.set_source(RelicSystem.source_of(find), find.modifiers)


func test_the_swapped_sock_trades_the_two_bonuses() -> void:
	const DAMAGE: StatModifierData.Stat = StatModifierData.Stat.WEAPON_DAMAGE
	const CREW: StatModifierData.Stat = StatModifierData.Stat.CREW_POWER
	_wear(["voto_de_silencio"] as Array[String])
	assert_almost(GameState.stats.value(DAMAGE), 0.35, 0.001, "weapons")
	var swap: RelicData = load("res://data/relics/meia_trocada.tres") as RelicData
	assert_almost(GameState.stats.value_with(DAMAGE, RelicSystem.source_of(swap), swap.modifiers, 1.0), -0.2, 0.001, "the shop shows it before")
	assert_almost(GameState.stats.value_with(CREW, RelicSystem.source_of(swap), swap.modifiers, 1.0), 0.35, 0.001, "both of them")
	_wear(["voto_de_silencio", "meia_trocada"] as Array[String])
	assert_almost(GameState.stats.value(DAMAGE), -0.2, 0.001, "they traded")
	assert_almost(GameState.stats.value(CREW), 0.35, 0.001, "places")
	assert_almost(GameState.stats.lasting(CREW), 0.35, 0.001, "in the panel too")
	assert_almost(GameState.stats.value_with(CREW, &"new", [StatModifierData.make(DAMAGE, 0.1)] as Array[StatModifierData], 1.0), 0.45, 0.001, "what is bought next as well")
	GameState.stats.clear()


func test_the_fast_clock_needs_eight_marks_and_rings_half_as_long() -> void:
	GameState.start_run(5)
	var clock: ChimeSystem = ChimeSystem.new()
	clock.config = load("res://data/chime_config.tres") as ChimeConfig
	runner.add_child(clock)
	clock.set_physics_process(false)
	clock.wear(clock.config.chimes[0])
	var usual: float = clock.duration()
	_wear(["relogio_adiantado"] as Array[String])
	assert_eq(clock.needed(), 8, "eight marks")
	assert_almost(clock.duration(), usual * 0.5, 0.001, "half as long")
	assert_almost(clock.filled(), 4.0 / 12.0, 0.001, "the face starts four hours ahead")
	clock.fill(8.0)
	assert_almost(clock.marks, 8.0, 0.001, "full with eight")
	assert_almost(clock.filled(), 1.0, 0.001, "and shows it")
	clock.free()
	GameState.start_run(0)


func test_the_medal_likes_a_full_pocket() -> void:
	var crowd: CrowdManager = _crowd()
	crowd.wealth = 0.01
	GameState.luz = 95
	assert_almost(crowd.crowd_factor(), 1.09, 0.001, "1% for every 10")
	GameState.luz = 5000
	assert_almost(crowd.crowd_factor(), 1.0 + CROWD.wealth_most, 0.001, "with a limit")
	GameState.luz = 0
	crowd.free()


func test_every_new_legendary_is_one_of_a_kind() -> void:
	var legendary: int = 0
	for find: RelicData in SHOP.relics:
		if find.rarity == RelicData.Rarity.LEGENDARY:
			legendary += 1
			assert_eq(find.copy_limit(), 1, "%s: one at most" % find.id)
	assert_eq(legendary, 16, "12 new ones and the 4 there were")


func _triangles(mesh: Mesh) -> int:
	return floori(float((mesh as ArrayMesh).surface_get_array_index_len(0)) / 3.0)
