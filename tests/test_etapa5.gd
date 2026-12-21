extends UnitTest
## Etapa 5: elites, the Onda de Purificação and its chain, the time scale, the juice pools,
## the sound limits and the Lobisomem.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SAPO: UnitData = preload("res://data/units/sapo.tres")
const MORCEGO: UnitData = preload("res://data/units/morcego.tres")
const ONCA: UnitData = preload("res://data/units/onca.tres")
const SACI: UnitData = preload("res://data/units/saci.tres")
const ELITE: EliteConfig = preload("res://data/elite_config.tres")
const JUICE: JuiceConfig = preload("res://data/juice_config.tres")
const WAVES: WaveSet = preload("res://data/waves/wave_set.tres")
const LOBISOMEM: BossData = preload("res://data/bosses/lobisomem.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const T_SAPO: int = 0


func _make_crowd() -> CrowdManager:
	GameState.start_run(55)
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	crowd.elite_config = ELITE
	crowd.juice_config = JUICE
	var types: Array[UnitData] = [SAPO, MORCEGO, ONCA, SACI]
	crowd.unit_types = types
	crowd.setup()
	return crowd


func _make_conversion(crowd: CrowdManager) -> ConversionSystem:
	var conversion: ConversionSystem = ConversionSystem.new()
	runner.add_child(conversion)
	conversion.setup(crowd)
	return conversion


func _ground_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# --- Elites -------------------------------------------------------------------------

func test_elite_stat_multipliers() -> void:
	var crowd: CrowdManager = _make_crowd()
	var normal: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(5.0, 0.0, 0.0))
	var elite: int = crowd.spawn_elite(T_SAPO, Vector3(-5.0, 0.0, 0.0))
	assert_true(elite >= 0, "elite spawned")
	assert_true(crowd.is_elite(elite), "elite flag")
	assert_false(crowd.is_elite(normal), "a common enemy is not an elite")
	assert_eq(crowd.enemy_elite_count, 1, "one enemy elite")
	assert_almost(crowd.get_max_hp(elite), crowd.get_max_hp(normal) * 6.0, 0.01, "6x hp (design section 8)")
	assert_almost(crowd.get_damage(elite), crowd.get_damage(normal) * ELITE.damage_multiplier, 0.01, "elite damage")
	assert_almost(crowd.get_size_multiplier(elite), 3.0, 0.001, "3x size")
	assert_almost(crowd.get_body_radius(elite), SAPO.body_radius * 3.0, 0.001, "3x body")
	assert_true(crowd.get_unit_top(elite) > crowd.get_unit_top(normal) * 2.5, "the elite is taller")
	# Elite flag in the render code: team 1 + 8.
	crowd.step(DT)
	var mm: MultiMesh = crowd.get_multimesh(T_SAPO)
	var o: int = crowd.get_render_slot(elite) * CrowdManager.FLOATS_PER_INSTANCE
	assert_almost(floorf(mm.buffer[o + 17]), 9.0, 0.001, "shader code: enemy + elite")
	crowd.free()


func test_elite_always_converts_and_emits_elite_defeated() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_radius = 0.0
	var fell: Array[StringName] = []
	var converted: Array[StringName] = []
	var on_fall: Callable = func(unit_type: StringName, _p: Vector3) -> void: fell.append(unit_type)
	var on_convert: Callable = func(_t: StringName, _p: Vector3, source: StringName) -> void: converted.append(source)
	EventBus.elite_defeated.connect(on_fall)
	EventBus.unit_converted.connect(on_convert)
	var elite: int = crowd.spawn_elite(T_SAPO, Vector3(20.0, 0.0, 20.0))
	crowd.kill_unit(elite, ALLY)
	EventBus.elite_defeated.disconnect(on_fall)
	EventBus.unit_converted.disconnect(on_convert)
	assert_eq(fell.size(), 1, "elite_defeated emitted once")
	assert_true(converted.has(&"elite"), "converted with source elite even outside the aura")
	assert_eq(crowd.get_team(elite), ALLY, "the elite is now an ally")
	assert_almost(crowd.get_size_multiplier(elite), 3.0, 0.001, "a converted elite stays big")
	assert_eq(crowd.enemy_elite_count, 0, "no enemy elite left")
	crowd.free()


func test_escort_sticks_to_its_elite_and_allies_target_the_elite() -> void:
	var crowd: CrowdManager = _make_crowd()
	var elite: int = crowd.spawn_elite(T_SAPO, Vector3(10.0, 0.0, 0.0))
	var escort: int = crowd.spawn_escort(T_SAPO, elite, Vector3(12.5, 0.0, 0.0))
	assert_eq(crowd.get_leader(escort), elite, "escort knows its elite")
	var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(14.0, 0.0, 0.0))
	for n: int in 30:
		crowd.step(DT)
	assert_eq(crowd.get_target(escort), CrowdManager.NO_TARGET, "an escort does not attack while its elite lives")
	assert_eq(crowd.get_target(ally), elite, "an ally that finds an escort goes for the elite")
	crowd.free()


func test_wave_3_spawns_an_elite_with_25_sapos() -> void:
	var data: WaveData = WAVES.wave(3)
	assert_eq(data.elite_count, 1, "wave 3: 1 elite")
	assert_eq(data.elite_escort_count, 25, "escorted by 25 Sapos")
	assert_eq(data.elite_escort_unit.id, &"sapo", "Sapos")
	for n: int in [7, 9]:
		assert_eq(WAVES.wave(n).elite_count, 1, "wave %d: 1 elite" % n)
	for n: int in [12, 14]:
		assert_eq(WAVES.wave(n).elite_count, 2, "wave %d: 2 elites" % n)
	var crowd: CrowdManager = _make_crowd()
	var waves: WaveManager = WaveManager.new()
	waves.wave_set = WAVES
	waves.crowd = crowd
	waves.arena_data = ARENA
	runner.add_child(waves)
	waves.start_wave(3)
	var elite: int = waves.spawn_elite_group()
	assert_true(crowd.is_elite(elite), "elite group spawned")
	var near: int = 0
	var escorts: int = 0
	for i: int in crowd.unit_capacity():
		if crowd.is_alive(i) and crowd.get_leader(i) == elite:
			escorts += 1
			if _ground_distance(crowd.get_unit_position(i), crowd.get_unit_position(elite)) <= 5.0:
				near += 1
	assert_eq(escorts, 25, "25 escorts")
	assert_eq(near, 25, "all of them glued to the elite")
	waves.queue_free()
	crowd.free()


# --- Onda de Purificação ----------------------------------------------------------------

func test_purification_converts_the_25_nearest_within_10_m() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_radius = 0.0
	var center: Vector3 = Vector3(0.0, 0.0, 0.0)
	# 40 commons inside 10 m (on rings of 2..9.5 m) and 10 just outside (11 m).
	var inside: Array[int] = []
	for k: int in 40:
		var r: float = 2.0 + 7.5 * float(k) / 39.0
		var a: float = float(k) * 2.4
		inside.append(crowd.spawn_unit(T_SAPO, ENEMY, center + Vector3(cos(a) * r, 0.0, sin(a) * r)))
	var outside: Array[int] = []
	for k: int in 10:
		var a: float = TAU * float(k) / 10.0
		outside.append(crowd.spawn_unit(T_SAPO, ENEMY, center + Vector3(cos(a) * 11.0, 0.0, sin(a) * 11.0)))
	crowd.rebuild_grid()
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(crowd.unit_capacity())
	var scratch: PackedInt32Array = PackedInt32Array()
	scratch.resize(crowd.unit_capacity())
	var found: int = crowd.purification_targets(center, ELITE.purification_radius, ELITE.purification_max, out, scratch)
	assert_eq(found, 25, "at most 25")
	var last: float = -1.0
	var farthest_picked: float = 0.0
	for k: int in found:
		var d: float = _ground_distance(crowd.get_unit_position(out[k]), center)
		assert_true(d <= 10.0, "inside 10 m")
		assert_true(d >= last - 0.0001, "nearest first")
		last = d
		farthest_picked = maxf(farthest_picked, d)
	# Every common left out is at least as far as the farthest picked one.
	for i: int in inside:
		if not out.slice(0, found).has(i):
			assert_true(_ground_distance(crowd.get_unit_position(i), center) >= farthest_picked - 0.0001, "only the nearest were picked")
	var conversion: ConversionSystem = _make_conversion(crowd)
	var count: int = conversion.purify_at(center)
	assert_eq(count, 25, "25 converted")
	for i: int in outside:
		assert_eq(crowd.get_team(i), ENEMY, "enemies beyond 10 m stay enemies")
	conversion.queue_free()
	crowd.free()


func test_purification_chain_triggers_on_elites_inside_the_radius() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_radius = 0.0
	var conversion: ConversionSystem = _make_conversion(crowd)
	var waves_seen: Array[int] = []
	var on_wave: Callable = func(_p: Vector3, count: int) -> void: waves_seen.append(count)
	EventBus.purification_wave.connect(on_wave)
	var first: int = crowd.spawn_elite(T_SAPO, Vector3(0.0, 0.0, 0.0))
	# A second elite 8 m away (inside the first wave) with 5 commons near it, 15 m from the first.
	var second: int = crowd.spawn_elite(T_SAPO, Vector3(8.0, 0.0, 0.0))
	var far: Array[int] = []
	for k: int in 5:
		far.append(crowd.spawn_unit(T_SAPO, ENEMY, Vector3(15.0, 0.0, -2.0 + float(k))))
	# A third elite reached only through the second (chains have no limit).
	var third: int = crowd.spawn_elite(T_SAPO, Vector3(15.0, 0.0, 6.0))
	crowd.rebuild_grid()
	crowd.kill_unit(first, ALLY)
	assert_eq(conversion.pending_waves(), 1, "the first wave is queued")
	# Spread over ticks: one wave per tick.
	var ticks: int = 0
	while conversion.pending_waves() > 0 and ticks < 10:
		crowd.step(DT)
		conversion.process_queue()
		ticks += 1
	EventBus.purification_wave.disconnect(on_wave)
	assert_eq(waves_seen.size(), 3, "three waves: first, second (chain) and third (chain of the chain)")
	assert_eq(crowd.get_team(second), ALLY, "the elite inside the radius fell and converted")
	assert_eq(crowd.get_team(third), ALLY, "the chain reached the third elite")
	for i: int in far:
		assert_eq(crowd.get_team(i), ALLY, "the second wave converted the commons near the second elite")
	assert_true(conversion.chain_total >= 2, "chain counted")
	assert_true(ticks >= 3, "chained waves are spread over ticks")
	conversion.queue_free()
	crowd.free()


func test_purification_respects_the_ally_cap_with_fusion() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_radius = 0.0
	crowd.set_ally_cap(6)
	for k: int in 6:
		crowd.spawn_unit(T_SAPO, ALLY, Vector3(-20.0, 0.0, float(k) * 1.2))
	for k: int in 6:
		crowd.spawn_unit(T_SAPO, ENEMY, Vector3(float(k) * 1.2, 0.0, 0.0))
	crowd.rebuild_grid()
	var conversion: ConversionSystem = _make_conversion(crowd)
	conversion.purify_at(Vector3.ZERO)
	assert_true(crowd.ally_count <= 6, "never above the ally cap")
	assert_true(crowd.fusions_total >= 1, "a full horde fuses to make room")
	conversion.queue_free()
	crowd.free()


# --- Time scale -------------------------------------------------------------------------

func test_time_scale_always_returns_to_one() -> void:
	var controller: TimeScaleController = TimeScaleController.new()
	runner.add_child(controller)
	var now: int = controller.clock_usec()
	controller.slow_motion(0.4, 0.25)
	controller.update(now)
	assert_almost(Engine.time_scale, 0.25, 0.001, "slow motion")
	assert_true(controller.hit_stop(0.05, 0.05, 0.35), "hit-stop starts")
	controller.update(now)
	assert_almost(Engine.time_scale, 0.05, 0.001, "the lowest request wins")
	assert_false(controller.hit_stop(0.05, 0.05, 0.35), "hit-stop cooldown")
	assert_almost(controller.update(now + 200000), 0.25, 0.001, "hit-stop over, slow motion left")
	assert_almost(controller.update(now + 1000000), 1.0, 0.0001, "everything over: 1.0")
	# While the tree is paused (menus), the requests still end on real time.
	controller.slow_motion(0.1, 0.25)
	tree().paused = true
	assert_almost(controller.update(controller.clock_usec() + 500000), 1.0, 0.0001, "ends while paused")
	tree().paused = false
	# Leaving the tree (restart) restores 1.0 at once.
	controller.freeze(5.0)
	controller.update(controller.clock_usec())
	assert_true(Engine.time_scale < 0.1, "freeze frame")
	runner.remove_child(controller)
	assert_almost(Engine.time_scale, 1.0, 0.0001, "restored when the controller leaves the tree")
	controller.free()
	# A new run always starts at 1.0.
	Engine.time_scale = 0.3
	GameState.start_run(1)
	assert_almost(Engine.time_scale, 1.0, 0.0001, "start_run restores 1.0")


func test_time_scale_returns_to_one_after_a_real_purification() -> void:
	var controller: TimeScaleController = TimeScaleController.new()
	runner.add_child(controller)
	controller.slow_motion(JUICE.purification_slow_seconds, JUICE.purification_time_scale)
	var start: int = Time.get_ticks_msec()
	while controller.is_active() and Time.get_ticks_msec() - start < 3000:
		await tree().process_frame
	await tree().process_frame
	await tree().process_frame
	assert_almost(Engine.time_scale, 1.0, 0.0001, "back to 1.0 after the slow motion")
	assert_true(Time.get_ticks_msec() - start < 2000, "slow motion lasts about 0.4 s of real time")
	controller.queue_free()


# --- Juice pools ---------------------------------------------------------------------------

func test_particle_pool_caps_bursts_per_tick_and_never_grows() -> void:
	var pool: ParticlePool = ParticlePool.new()
	pool.config = JUICE
	runner.add_child(pool)
	var started: int = 0
	for k: int in 100:
		if pool.burst(Vector3(float(k), 0.5, 0.0), Color.WHITE, JUICE.particles_per_death):
			started += 1
	assert_eq(started, JUICE.max_bursts_per_tick, "burst cap per tick")
	assert_eq(pool.bursts_skipped, 100 - JUICE.max_bursts_per_tick, "the rest skipped")
	assert_eq(pool.pool_size(), JUICE.particle_pool, "fixed pool size")
	assert_eq(pool.live_count(), JUICE.max_bursts_per_tick * JUICE.particles_per_death, "live particles")
	pool.clock += JUICE.particle_life + 0.1
	assert_eq(pool.live_count(), 0, "they die after their life")
	pool.queue_free()


func test_damage_numbers_are_pooled_and_can_be_turned_off() -> void:
	var numbers: DamageNumbers = DamageNumbers.new()
	numbers.config = JUICE
	runner.add_child(numbers)
	var before: bool = Settings.show_damage_numbers
	Settings.show_damage_numbers = true
	for k: int in 100:
		numbers.show_number(Vector3.ZERO, 5.0)
	assert_eq(numbers.get_child_count(), JUICE.damage_number_pool, "fixed pool of labels")
	assert_true(numbers.active_count() <= JUICE.damage_number_pool, "never more than the pool")
	Settings.show_damage_numbers = false
	assert_false(numbers.show_number(Vector3.ZERO, 5.0), "off with Settings.show_damage_numbers")
	Settings.show_damage_numbers = before
	numbers.queue_free()


func test_sound_limits_per_sfx() -> void:
	assert_true(AudioManager.has_sfx(&"purification"), "purification sound in the library")
	for sfx_id: StringName in [&"conversion", &"hit", &"death", &"luz_pickup", &"fusion", &"elite_fall", &"boss_joins", &"shop", &"boss_growl", &"boss_howl"]:
		assert_true(AudioManager.has_sfx(sfx_id), "sound %s exists" % sfx_id)
	AudioManager.stop_all()
	var played: int = 0
	for k: int in 50:
		if AudioManager.play_sfx(&"conversion"):
			played += 1
	assert_eq(played, 1, "50 conversions in one frame play the bell once (min interval)")
	assert_true(AudioManager.playing_count(&"conversion") <= 3, "never more than the instance limit")
	AudioManager.stop_all()


func test_overlay_and_camera_effects() -> void:
	var overlay: JuiceOverlay = JuiceOverlay.new()
	runner.add_child(overlay)
	overlay.flash(0.8, 0.45)
	overlay.big_text(tr(&"PURIFICATION_COUNT") % 25, 1.6, Color.GOLD, 150)
	assert_true(overlay.is_flashing(), "flash")
	assert_true(overlay.big_text_shown().contains("25"), "+25!")
	overlay.advance(2.0)
	assert_false(overlay.is_flashing(), "the flash fades")
	assert_eq(overlay.big_text_shown(), "", "the big text fades")
	overlay.queue_free()
	var camera: FollowCamera = FollowCamera.new()
	camera.juice = JUICE
	runner.add_child(camera)
	camera.add_trauma(0.7)
	camera.pull_back(7.0, 2.0)
	camera.follow(0.4)
	assert_true(camera.shake_offset().length() > 0.0 or camera.trauma > 0.0, "shake")
	assert_true(camera.pull_back_amount() > 3.0, "pulled back")
	for n: int in 60:
		camera.follow(0.1)
	assert_almost(camera.trauma, 0.0, 0.0001, "the shake decays")
	assert_almost(camera.pull_back_amount(), 0.0, 0.0001, "the pull-back ends")
	camera.queue_free()


# --- Lobisomem --------------------------------------------------------------------------------

func test_lobisomem_data_matches_the_design() -> void:
	assert_eq(LOBISOMEM.id, &"lobisomem", "id")
	assert_almost(LOBISOMEM.fury_threshold, 0.3, 0.0001, "Fury below 30%")
	assert_almost(LOBISOMEM.ally_howl_interval, 15.0, 0.0001, "howls every 15 s as an ally")
	assert_almost(LOBISOMEM.ally_howl_seconds, 4.0, 0.0001, "for 4 s")
	assert_eq(LOBISOMEM.ally_howl_modifiers.size(), 1, "one howl modifier")
	assert_eq(LOBISOMEM.ally_howl_modifiers[0].stat, StatModifierData.Stat.ALLY_DAMAGE, "ally damage")
	assert_almost(LOBISOMEM.ally_howl_modifiers[0].value, 0.3, 0.0001, "+30%")
	var summon: BossSummonAttack = null
	var leap: BossLeapAttack = null
	for attack: BossAttackData in LOBISOMEM.attacks:
		if attack is BossSummonAttack:
			summon = attack as BossSummonAttack
		elif attack is BossLeapAttack:
			leap = attack as BossLeapAttack
	assert_true(summon != null and summon.unit.id == &"morcego" and summon.count == 10, "Howl summons 10 Morcegos")
	assert_true(leap != null and leap.telegraph_seconds > 0.0, "area leap with a telegraph")
	assert_almost(WAVES.wave(5).duration_seconds, 90.0, 0.001, "wave 5 lasts at most 90 s")


func test_lobisomem_fight_fury_recruitment_and_howl() -> void:
	var crowd: CrowdManager = _make_crowd()
	runner.add_child(crowd)
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	guardian.crowd = crowd
	crowd.guardian = guardian
	var boss: Boss = LOBISOMEM.scene.instantiate() as Boss
	boss.data = LOBISOMEM
	runner.add_child(boss)
	boss.setup(crowd, guardian, 30.0, null)
	# Inside the allies' leash (4.5 m around the Guardian, plus the boss's body).
	boss.global_position = Vector3(0.0, 0.0, -5.0)
	crowd.boss = boss
	assert_false(boss.is_hostile(), "not hostile during the entrance")
	boss.start_fight()
	assert_true(boss.is_hostile(), "fighting")
	# Allies near the boss target it.
	var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(0.0, 0.0, -3.5))
	for n: int in 30:
		crowd.step(DT)
	assert_eq(crowd.get_target(ally), CrowdManager.TARGET_BOSS, "an ally attacks the boss")
	boss.take_damage(boss.max_hp * 0.75)
	assert_true(boss.fury, "Fury below 30%")
	var defeated: Array[StringName] = []
	var on_defeat: Callable = func(boss_id: StringName) -> void: defeated.append(boss_id)
	EventBus.boss_defeated.connect(on_defeat)
	boss.take_damage(boss.max_hp)
	EventBus.boss_defeated.disconnect(on_defeat)
	assert_eq(defeated, [&"lobisomem"] as Array[StringName], "boss_defeated emitted")
	assert_eq(boss.state, Boss.State.DEFEATED, "defeated")
	boss.become_ally()
	assert_true(boss.is_ally(), "joined the legion")
	assert_true(boss.is_howl_buff_active(), "howls when it joins")
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_DAMAGE), 1.3, 0.0001, "+30% ally damage")
	for n: int in roundi(LOBISOMEM.ally_howl_seconds / DT) + 2:
		boss._physics_process(DT)
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_DAMAGE), 1.0, 0.0001, "the buff ends after 4 s")
	boss.queue_free()
	guardian.queue_free()
	runner.remove_child(crowd)
	crowd.free()


func test_lobisomem_leap_telegraphs_then_hits_the_area() -> void:
	var crowd: CrowdManager = _make_crowd()
	runner.add_child(crowd)
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	guardian.crowd = crowd
	crowd.guardian = guardian
	var boss: Boss = LOBISOMEM.scene.instantiate() as Boss
	boss.data = LOBISOMEM
	runner.add_child(boss)
	boss.setup(crowd, guardian, 30.0, null)
	boss.global_position = Vector3(0.0, 0.0, -8.0)
	boss.start_fight()
	var leap: BossLeapAttack = null
	for attack: BossAttackData in LOBISOMEM.attacks:
		if attack is BossLeapAttack:
			leap = attack as BossLeapAttack
	var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(1.0, 0.0, 0.0))
	crowd.rebuild_grid()
	boss._start_attack(leap)
	assert_true(boss.is_telegraph_visible(), "the circle is shown first")
	var hp_before: float = crowd.get_hp(ally)
	var ticks: int = roundi((leap.telegraph_seconds + leap.leap_seconds) / DT) + 3
	for n: int in ticks:
		boss._physics_process(DT)
	assert_false(boss.is_telegraph_visible(), "the circle is gone after landing")
	assert_true(crowd.get_hp(ally) < hp_before or not crowd.is_alive(ally), "an ally inside the circle was hit")
	assert_true(_ground_distance(boss.global_position, Vector3.ZERO) < leap.radius, "the boss landed on the circle")
	boss.queue_free()
	guardian.queue_free()
	runner.remove_child(crowd)
	crowd.free()


func test_boss_wave_timeout_makes_the_boss_flee() -> void:
	var crowd: CrowdManager = _make_crowd()
	runner.add_child(crowd)
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	var waves: WaveManager = WaveManager.new()
	waves.wave_set = WAVES
	waves.crowd = crowd
	waves.arena_data = ARENA
	runner.add_child(waves)
	var boss: Boss = LOBISOMEM.scene.instantiate() as Boss
	boss.data = LOBISOMEM
	runner.add_child(boss)
	boss.setup(crowd, guardian, 30.0, null)
	boss.start_fight()
	waves.start_wave(5)
	waves.boss = boss
	var timed_out: Array[Boss] = []
	waves.boss_timed_out.connect(func(b: Boss) -> void:
		timed_out.append(b)
		b.flee())
	waves.time_in_wave = waves.current.duration_seconds - DT * 0.5
	waves._physics_process(DT)
	assert_eq(timed_out.size(), 1, "boss_timed_out at 90 s")
	assert_false(waves.running, "the wave ended")
	assert_eq(boss.state, Boss.State.FLEEING, "the boss flees (no recruitment)")
	boss.queue_free()
	waves.queue_free()
	guardian.queue_free()
	runner.remove_child(crowd)
	crowd.free()


func test_main_scene_has_the_effects_and_boss_bar() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	assert_true(main.effects != null and main.effects.conversion != null, "Effects with ConversionSystem")
	assert_true(main.boss_bar != null, "boss bar")
	assert_true(main.arena.crowd.elite_config != null and main.arena.crowd.juice_config != null, "crowd configs")
	assert_true(main.guardian.weapons.damage_numbers != null, "weapons show damage numbers")
	# The damage numbers switch lives in the shop until the options menu (Etapa 10).
	var switch: Button = main.shop_screen.find_child("DamageNumbers", true, false) as Button
	assert_true(switch != null, "damage numbers switch in the shop")
	var before: bool = Settings.show_damage_numbers
	main.shop_screen.press_damage_numbers()
	assert_eq(Settings.show_damage_numbers, not before, "the switch turns the numbers off / on")
	main.shop_screen.press_damage_numbers()
	assert_eq(Settings.show_damage_numbers, before, "and back")
	main.queue_free()
	await tree().process_frame
	tree().paused = false
	Engine.time_scale = 1.0
