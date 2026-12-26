extends UnitTest
## Etapa 8, part 3: Altares da Mata, Elite Dourada, Maldição da Cuca and Pedro Malasartes.
## Uses the real game scene (every system wired), driven by hand.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const CONFIG: AltarConfig = preload("res://data/altar_config.tres")
const CURSE: CurseConfig = preload("res://data/curse_config.tres")
const VENDOR: VendorConfig = preload("res://data/vendor_config.tres")
const DT: float = 1.0 / 60.0

var _main: Main


func _setup() -> void:
	GameState.set_guardian_invincible(true)
	_main = MAIN_SCENE.instantiate() as Main
	runner.add_child(_main)
	# Paused: nothing moves on its own, the tests step the systems.
	tree().paused = true


func _teardown() -> void:
	tree().paused = false
	_main.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	GameState.set_guardian_invincible(false)


func _altar(id: String, at: Vector3, roll: float = 0.5) -> Altar:
	var plan: AltarSystem.Plan = AltarSystem.Plan.new()
	plan.data = load("res://data/altars/%s.tres" % id) as AltarData
	plan.at = at
	plan.roll = roll
	_main.altars.clear()
	_main.altars._raise(plan)
	return _main.altars.altars[0]


func _stand_on(altar: Altar) -> void:
	_main.guardian.global_position = altar.position


func _wait(seconds: float) -> void:
	for k: int in roundi(seconds / DT):
		_main.altars.step(DT)


func test_one_or_two_altars_per_wave_in_free_places() -> void:
	_setup()
	var counts: Dictionary[int, int] = {1: 0, 2: 0}
	for s: int in 12:
		GameState.start_run(s)
		for wave: int in range(2, 16):
			var plans: Array[AltarSystem.Plan] = _main.altars.plan_wave(wave)
			assert_true(plans.size() >= 1 and plans.size() <= 2, "1 or 2 altars (wave %d: %d)" % [wave, plans.size()])
			counts[plans.size()] = counts.get(plans.size(), 0) + 1
			for plan: AltarSystem.Plan in plans:
				assert_true(plan.data.first_wave <= wave, "%s not before wave %d" % [plan.data.id, plan.data.first_wave])
				assert_true(maxf(absf(plan.at.x), absf(plan.at.z)) <= _main.arena.crowd.arena_half_size() - CONFIG.inset + 0.01, "inside the arena")
				for obstacle: ArenaObstacle in _main.arena.data.obstacles:
					assert_true(Vector2(plan.at.x, plan.at.z).distance_to(obstacle.center) >= obstacle.radius + CONFIG.obstacle_gap - 0.01, "clear of the rocks")
	assert_true(counts[1] > 20 and counts[2] > 20, "both numbers happen (%s)" % str(counts))
	await _teardown()


func test_same_seed_same_altars() -> void:
	_setup()
	var seen: Array[String] = []
	for round_number: int in 2:
		GameState.start_run(4242)
		var text: String = ""
		for wave: int in range(1, 16):
			for plan: AltarSystem.Plan in _main.altars.plan_wave(wave):
				text += "%s %.3f %.3f %.4f|" % [plan.data.id, plan.at.x, plan.at.z, plan.roll]
		seen.append(text)
	assert_eq(seen[0], seen[1], "same plan for the same seed")
	await _teardown()


func test_altar_of_light_doubles_the_aura_for_10_seconds() -> void:
	_setup()
	var altar: Altar = _altar("luz", Vector3(12.0, 0.0, 5.0))
	var normal: float = _main.guardian.aura_radius()
	_wait(2.0)
	assert_almost(altar.progress, 0.0, 0.001, "nothing happens from afar")
	_stand_on(altar)
	_wait(2.5)
	assert_false(altar.done, "not before 3 s")
	_wait(0.6)
	assert_true(altar.done, "3 s inside")
	assert_eq(_main.stats.altars, 1, "counted in the run stats")
	for k: int in 60:
		_main.guardian.step_aura_boost(DT)
	assert_almost(_main.guardian.aura_radius(), normal * 2.0, 0.01, "twice the radius")
	for k: int in 60 * 10:
		_main.guardian.step_aura_boost(DT)
	assert_almost(_main.guardian.aura_radius(), normal, 0.01, "back to normal")
	await _teardown()


func test_leaving_the_circle_loses_the_work() -> void:
	_setup()
	var altar: Altar = _altar("luz", Vector3(12.0, 0.0, 5.0))
	_stand_on(altar)
	_wait(2.0)
	var before: float = altar.progress
	_main.guardian.global_position = Vector3.ZERO
	_wait(1.0)
	assert_true(altar.progress < before and altar.progress > 0.0, "goes back slowly")
	await _teardown()


func test_challenge_gives_a_free_relic() -> void:
	_setup()
	GameState.wave = 3
	var altar: Altar = _altar("desafio", Vector3(12.0, 0.0, 5.0))
	_stand_on(altar)
	var elites: int = _main.arena.crowd.enemy_elite_count
	_wait(1.6)
	assert_eq(_main.arena.crowd.enemy_elite_count, elites + 1, "one more elite")
	var elite: int = _main.altars.challenge_elite
	assert_true(elite >= 0, "followed by the altar system")
	_main.arena.crowd.purify_unit(elite)
	assert_eq(_main.shop.gifts, 1, "a relic waits in the shop")
	GameState.luz = 0
	_main.shop.open_shop(4, _main.level_up.build)
	var gift: ShopOffer = _main.shop.offers[0]
	assert_true(gift is RelicOffer and gift.gift and gift.price == 0, "free relic on the counter")
	_main.shop.reroll()
	assert_true(_main.shop.offers[0] == gift, "a reroll keeps it")
	assert_true(_main.shop.buy(0), "taken without Luz")
	assert_eq(_main.level_up.build.relics.size(), 1, "owned")
	_main.shop.close_shop()
	await _teardown()


func test_another_elite_does_not_win_the_challenge() -> void:
	_setup()
	GameState.wave = 3
	var altar: Altar = _altar("desafio", Vector3(12.0, 0.0, 5.0))
	_stand_on(altar)
	_wait(1.6)
	var other: int = _main.arena.crowd.spawn_elite(0, Vector3(-10.0, 0.0, 0.0))
	_main.arena.crowd.purify_unit(other)
	assert_eq(_main.shop.gifts, 0, "only the elite of the altar counts")
	await _teardown()


func test_chest_costs_more_each_time() -> void:
	_setup()
	var data: AltarData = load("res://data/altars/bau.tres") as AltarData
	var altar: Altar = _altar("bau", Vector3(12.0, 0.0, 5.0), 0.99)
	_stand_on(altar)
	GameState.luz = data.cost - 1
	_wait(3.0)
	assert_false(altar.done, "not enough Luz")
	GameState.luz = data.cost
	_wait(1.5)
	assert_true(altar.done, "opened")
	assert_eq(GameState.luz, 0, "paid; the last prize is only a stone")
	assert_true(data.price(1) > data.price(0), "dearer next time")
	var next: Altar = _altar("bau", Vector3(-12.0, 0.0, 5.0))
	assert_eq(next.price, data.cost + data.cost_step, "the second chest of the run")
	await _teardown()


func test_chest_prizes_follow_the_weights() -> void:
	var chest: ChestEffect = (load("res://data/altars/bau.tres") as AltarData).effect as ChestEffect
	var seen: Dictionary[StringName, int] = {}
	for k: int in 1000:
		var prize: ChestPrizeData = chest.prize_for((float(k) + 0.5) / 1000.0)
		seen[prize.id] = seen.get(prize.id, 0) + 1
	assert_eq(seen.size(), chest.prizes.size(), "every prize can come")
	assert_true(seen[&"stone"] > 100, "the joke happens (%d of 1000)" % seen[&"stone"])
	for prize: ChestPrizeData in chest.prizes:
		assert_true(TranslationServer.translate(prize.message_key) != prize.message_key, "%s has a message" % prize.id)


func test_corrupted_altar_falls_faster_with_the_horde() -> void:
	_setup()
	GameState.wave = 8
	var altar: Altar = _altar("corrompido", Vector3(12.0, 0.0, 5.0))
	_stand_on(altar)
	_wait(1.0)
	var alone: float = altar.progress
	for k: int in 20:
		_main.arena.crowd.spawn_unit(0, CrowdManager.TEAM_ALLY, altar.position + Vector3(cos(float(k)), 0.0, sin(float(k))) * 2.0)
	_main.arena.crowd.rebuild_grid()
	_wait(1.0)
	assert_true(altar.progress - alone > alone * 2.0, "the horde helps to tear it down")
	var luz: int = GameState.luz
	_wait(4.0)
	assert_true(altar.done, "destroyed")
	assert_eq(GameState.luz, luz + 20, "+20 Luz")
	# The extra enemies come for 10 s, over the limit of the wave.
	var before: int = _main.arena.crowd.enemy_count
	for k: int in 60 * 10:
		_main.waves._tick_burst(DT)
	assert_true(_main.arena.crowd.enemy_count >= before + 35, "about 40 more enemies (%d)" % (_main.arena.crowd.enemy_count - before))
	await _teardown()


func test_golden_chance_uses_the_events_stream() -> void:
	_setup()
	var waves: WaveManager = _main.waves
	var rolls: Array[float] = []
	GameState.start_run(77)
	var copy: RandomNumberGenerator = RandomNumberGenerator.new()
	copy.seed = GameState.rng_events.seed
	copy.state = GameState.rng_events.state
	waves.current = waves.wave_set.wave(12)
	waves.wave_number = 12
	waves.running = true
	waves._elites_spawned = 0
	waves.time_in_wave = waves.next_elite_time() + 0.01
	waves._spawn_timer = 1000.0
	waves._physics_process(DT)
	rolls.append(copy.randf())
	assert_eq(GameState.rng_events.state, copy.state, "one draw of the events stream per elite")
	assert_almost(_main.arena.crowd.elite_config.golden_chance, 0.01, 0.0001, "1% per elite")
	await _teardown()


func test_golden_elite_converts_the_whole_screen() -> void:
	_setup()
	var crowd: CrowdManager = _main.arena.crowd
	crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	var elite: int = crowd.spawn_elite(0, Vector3(10.0, 0.0, 0.0))
	crowd.make_golden(elite)
	assert_true(crowd.is_golden(elite), "golden")
	assert_true(_main.stats.saw_golden_elite, "the run remembers it (challenge 12)")
	assert_true(_main.golden_elite.is_active() or crowd.find_golden() == elite, "followed by the beam")
	for k: int in 60:
		var a: float = float(k) * 0.9
		crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(cos(a), 0.0, sin(a)) * 18.0)
	var far: int = crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(-28.0, 0.0, -28.0))
	crowd.rebuild_grid()
	var luz: int = GameState.luz
	crowd.purify_unit(elite)
	for k: int in 10:
		_main.effects.conversion.process_golden()
	assert_eq(crowd.enemy_count, 1, "only the one off the screen is left")
	assert_true(crowd.is_alive(far) and crowd.get_team(far) == CrowdManager.TEAM_ENEMY, "too far")
	assert_true(GameState.luz >= luz + 50, "+50 Luz")
	assert_true(_main.stats.biggest_purification >= 50, "one big wave for the record")
	await _teardown()


func test_curse_takes_a_quarter_of_the_horde_back() -> void:
	_setup()
	var crowd: CrowdManager = _main.arena.crowd
	while crowd.ally_count < 60:
		if crowd.spawn_unit(0, CrowdManager.TEAM_ALLY, Vector3(float(crowd.ally_count % 10), 0.0, 3.0)) < 0:
			break
	var before: int = crowd.ally_count
	_main.curse.start()
	for k: int in roundi((CURSE.warning_seconds + CURSE.stay_seconds + 0.2) / DT):
		_main.curse.step(DT)
	assert_eq(before - crowd.ally_count, roundi(float(before) * CURSE.horde_fraction), "25% change sides")
	assert_false(_main.curse.is_active(), "she leaves")
	await _teardown()


func test_curse_only_in_the_late_waves() -> void:
	_setup()
	var hits: int = 0
	var early: int = 0
	for s: int in 400:
		GameState.start_run(s)
		_main.curse.plan_wave(11)
		early += 1 if is_finite(_main.curse.due_at) else 0
		_main.curse.plan_wave(12)
		hits += 1 if is_finite(_main.curse.due_at) else 0
		_main.curse.plan_wave(15)
		early += 1 if is_finite(_main.curse.due_at) else 0
	assert_eq(early, 0, "never before wave 12 nor against the Cuca")
	assert_true(hits > 35 and hits < 90, "about 15%% of the waves (%d of 400)" % hits)
	await _teardown()


func test_malasartes_has_a_line_for_every_moment() -> void:
	for lines: Array[StringName] in [VENDOR.greetings, VENDOR.bought, VENDOR.rerolled, VENDOR.broke, VENDOR.gift] as Array[Array]:
		assert_true(not lines.is_empty(), "has lines")
		for key: StringName in lines:
			assert_true(TranslationServer.translate(key) != key, "%s translated" % key)
	_setup()
	GameState.luz = 1000
	_main.shop.open_shop(4, _main.level_up.build)
	_main.shop_screen.open_screen()
	assert_true(VENDOR.greetings.has(_main.shop_screen.last_line()), "greets")
	_main.shop_screen.press_buy(0)
	assert_true(VENDOR.bought.has(_main.shop_screen.last_line()), "mocks the purchase")
	_main.shop_screen.press_reroll()
	assert_true(VENDOR.rerolled.has(_main.shop_screen.last_line()), "mocks the reroll")
	GameState.luz = 0
	_main.shop_screen.press_buy(1)
	assert_true(VENDOR.credit_offer.has(_main.shop_screen.last_line()), "offers it on credit (Parte 3A)")
	_main.shop_screen.press_reroll()
	assert_true(VENDOR.broke.has(_main.shop_screen.last_line()), "mocks the empty wallet")
	_main.shop.close_shop()
	await _teardown()


func test_arrow_points_from_the_edge_of_the_screen() -> void:
	var box: Rect2 = Rect2(100.0, 100.0, 1000.0, 500.0)
	assert_eq(AltarMarkers.edge_point(box, Vector2(1.0, 0.0)), Vector2(1100.0, 350.0), "right")
	assert_eq(AltarMarkers.edge_point(box, Vector2(0.0, -3.0)), Vector2(600.0, 100.0), "top")
