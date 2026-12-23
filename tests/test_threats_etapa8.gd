extends UnitTest
## Etapa 8, part 1: marked attacks, hunters, the horde's limit of absorption, the cap of a
## single hit, and the threats of each wave.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const WAVES: WaveSet = preload("res://data/waves/wave_set.tres")
const HUNTERS: HunterConfig = preload("res://data/hunter_config.tres")
const ELITES: EliteConfig = preload("res://data/elite_config.tres")
const LINE: HazardData = preload("res://data/hazards/bote_da_onca.tres")
const CIRCLE: HazardData = preload("res://data/hazards/salto_da_elite.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const T_SAPO: int = 0
const T_ONCA: int = 1
const T_MULA: int = 2

var _crowd: CrowdManager
var _guardian: Guardian
var _hazards: HazardSystem
var _director: ThreatDirector


func _begin() -> void:
	GameState.start_run(77)
	GameState.set_guardian_invincible(false)
	_crowd = CrowdManager.new()
	_crowd.config = CONFIG
	_crowd.arena_data = ARENA
	_crowd.elite_config = ELITES
	_crowd.hunter_config = HUNTERS
	_crowd.unit_types = [preload("res://data/units/sapo.tres"), preload("res://data/units/onca.tres"), preload("res://data/units/mula.tres"), preload("res://data/units/saci.tres")] as Array[UnitData]
	_crowd.setup()
	_guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(_guardian)
	_guardian.set_physics_process(false)
	_guardian.weapons.set_physics_process(false)
	_guardian.crowd = _crowd
	_crowd.guardian = _guardian
	_crowd.guardian_active = true
	_hazards = HazardSystem.new()
	runner.add_child(_hazards)
	_hazards.set_physics_process(false)
	_hazards.setup(_crowd, _guardian)
	_director = ThreatDirector.new()
	runner.add_child(_director)
	_director.set_physics_process(false)
	_director.setup(_crowd, _guardian, null, _hazards)


func _end() -> void:
	_director.free()
	_hazards.free()
	_guardian.free()
	_crowd.free()


func _run(seconds: float) -> void:
	for n: int in roundi(seconds / DT):
		_crowd.step(DT)
		_hazards.step(DT)


func _all_hazards() -> Array[HazardData]:
	var out: Array[HazardData] = []
	for file: String in DirAccess.get_files_at("res://data/hazards"):
		out.append(load("res://data/hazards/" + file.trim_suffix(".remap")) as HazardData)
	return out


# --- Marks --------------------------------------------------------------------

func test_every_mark_is_shown_long_enough_and_can_be_walked_out_of() -> void:
	var data: GuardianData = preload("res://data/guardians/ibere.tres")
	var all: Array[HazardData] = _all_hazards()
	assert_true(all.size() >= 9, "hazards found")
	for hazard: HazardData in all:
		assert_true(hazard.warning() >= 0.8, "%s is marked for 0.8 s or more" % hazard.id)
		# From the middle, with half of the warning lost before reacting.
		var way: float = hazard.radius + data.body_radius * HazardSystem.BODY_INSIDE
		assert_true(way / data.move_speed < hazard.warning() * 0.62, "%s: %.2f m to walk in %.2f s" % [hazard.id, way, hazard.warning()])


func test_the_horde_does_not_block_a_marked_attack() -> void:
	_begin()
	for k: int in 30:
		_crowd.spawn_unit(T_SAPO, ALLY, Vector3(cos(float(k)) * 1.6, 0.0, sin(float(k)) * 1.6))
	var onca: int = _crowd.spawn_unit(T_ONCA, ENEMY, Vector3(9.0, 0.0, 0.0))
	_crowd.step(DT)
	_hazards.mark(LINE, _crowd.get_unit_position(onca), Vector2(-1.0, 0.0), onca)
	assert_true(_crowd.is_aiming(onca), "the unit stops to aim")
	var from: Vector3 = _crowd.get_unit_position(onca)
	_run(LINE.warning() - 0.1)
	assert_almost(_guardian.hp, _guardian.data.max_hp, 0.001, "nothing before the warning ends")
	assert_almost(_crowd.get_unit_position(onca).x, from.x, 0.05, "it stands still while it aims")
	# The horde kills it: the blow comes anyway.
	_crowd.kill_unit(onca, ALLY)
	_run(1.0)
	assert_true(_guardian.hp < _guardian.data.max_hp, "the Guardian is hit through 30 allies")
	assert_eq(_guardian.last_hit_source, LINE.id, "by the mark")
	assert_eq(_hazards.guardian_hits_total, 1, "once")
	assert_eq(_hazards.active_count(), 0, "the mark is gone")
	_end()


func test_walking_out_avoids_it() -> void:
	_begin()
	_hazards.mark(LINE, Vector3(-8.0, 0.0, 0.0), Vector2(1.0, 0.0))
	_hazards.mark(CIRCLE, Vector3.ZERO)
	assert_true(_hazards.danger_at(Vector3.ZERO) < 1.2, "the place is dangerous")
	assert_true(is_inf(_hazards.danger_at(Vector3(0.0, 0.0, 5.0))), "5 m away it is not")
	_run(0.3)
	for n: int in roundi(0.62 / DT):
		_guardian.global_position.z += 6.0 * DT
		_crowd.step(DT)
		_hazards.step(DT)
	_run(1.5)
	assert_almost(_guardian.hp, _guardian.data.max_hp, 0.001, "no damage")
	assert_eq(_hazards.dodged_total, 2, "two dodges counted")
	_end()


func test_a_sweep_hits_where_its_front_passes() -> void:
	_begin()
	_guardian.global_position = Vector3(8.0, 0.0, 0.0)
	_hazards.mark(LINE, Vector3(-4.0, 0.0, 0.0), Vector2(1.0, 0.0))
	_run(LINE.warning() + 0.2)
	assert_almost(_guardian.hp, _guardian.data.max_hp, 0.001, "the front has not reached 12 m yet")
	_run(0.4)
	assert_true(_guardian.hp < _guardian.data.max_hp, "then it does")
	_end()


func test_elites_jump_and_land_with_their_circle() -> void:
	_begin()
	var elite: int = _crowd.spawn_elite(T_SAPO, Vector3(10.0, 0.0, 0.0))
	_crowd.step(DT)
	_hazards.mark(CIRCLE, Vector3.ZERO, Vector2.ZERO, elite)
	_guardian.global_position = Vector3(0.0, 0.0, 9.0)
	_run(CIRCLE.warning() + 0.1)
	var p: Vector3 = _crowd.get_unit_position(elite)
	assert_true(Vector2(p.x, p.z).length() < 1.5, "the elite landed in the circle (%.1f m)" % Vector2(p.x, p.z).length())
	assert_almost(_guardian.hp, _guardian.data.max_hp, 0.001, "the Guardian had left")
	_end()


func test_enemy_dashes_at_the_guardian_only_with_a_mark() -> void:
	_begin()
	_crowd.spawn_unit(T_ONCA, ENEMY, Vector3(5.5, 0.0, 0.0))
	var lunged: bool = false
	for n: int in 40:
		_crowd.step(DT)
		lunged = lunged or _crowd.is_lunging(0)
	assert_false(lunged, "no surprise dash")
	_end()


func test_clip_line_to_the_arena() -> void:
	var part: Vector2 = HazardSystem.clip_line(Vector2(-40.0, 0.0), Vector2(1.0, 0.0), 80.0, 30.0)
	assert_almost(part.x, 10.0, 0.001, "starts at the border")
	assert_almost(part.y, 70.0, 0.001, "ends at the other one")
	var missed: Vector2 = HazardSystem.clip_line(Vector2(-40.0, 35.0), Vector2(1.0, 0.0), 80.0, 30.0)
	assert_true(missed.x > missed.y, "a lane outside the arena is dropped")


# --- Hits on the Guardian -----------------------------------------------------

func test_the_horde_takes_two_hits_per_second_at_most() -> void:
	assert_eq(CONFIG.absorb_max_per_second, 2, "the coordinator's number")
	_begin()
	for k: int in 10:
		_crowd.spawn_unit(T_SAPO, ALLY, Vector3(cos(float(k)), 0.0, sin(float(k))) * 1.5)
	_crowd.rebuild_grid()
	assert_true(_crowd.hit_guardian(1.0) >= 0, "first one absorbed")
	assert_true(_crowd.hit_guardian(1.0) >= 0, "second one absorbed")
	assert_eq(_crowd.hit_guardian(1.0), -1, "the third reaches the Guardian")
	for n: int in 30:
		_crowd.step(DT)
	assert_eq(_crowd.hit_guardian(1.0), -1, "half a second later too")
	for n: int in 34:
		_crowd.step(DT)
	assert_true(_crowd.hit_guardian(1.0) >= 0, "after one second the horde is ready again")
	_end()


func test_no_hit_takes_more_than_30_percent() -> void:
	_begin()
	assert_almost(_guardian.data.max_hit_fraction, 0.3, 0.0001, "30%")
	_guardian.take_damage(500.0)
	assert_almost(_guardian.hp, _guardian.data.max_hp * 0.7, 0.001, "30% of the max hp")
	_guardian.take_damage(500.0)
	assert_almost(_guardian.hp, _guardian.data.max_hp * 0.7, 0.001, "invulnerable for a moment")
	assert_true(_guardian.data.hit_invulnerability >= 0.4, "long enough to get away")
	_guardian.bonus_max_hp = 20.0
	_guardian.hp = 50.0
	_guardian._invulnerable_time = 0.0
	_guardian.take_damage(500.0)
	assert_almost(_guardian.hp, 50.0 - (_guardian.data.max_hp + 20.0) * 0.3, 0.001, "30% of the max hp, with its bonus")
	_end()


# --- Hunters ------------------------------------------------------------------

func test_hunters_ignore_the_horde() -> void:
	_begin()
	for k: int in 40:
		var a: float = float(k) * CrowdManager.GOLDEN_ANGLE
		_crowd.spawn_unit(T_SAPO, ALLY, Vector3(cos(a), 0.0, sin(a)) * (1.0 + 0.5 * sqrt(float(k))))
	var hunter: int = _crowd.spawn_hunter(T_ONCA, Vector3(12.0, 0.0, 0.0))
	_crowd._max_hp[hunter] = 100000.0
	_crowd._hp[hunter] = 100000.0
	assert_true(_crowd.is_hunter(hunter), "flag")
	assert_eq(_crowd.hunter_count, 1, "count")
	var reached: int = -1
	for n: int in 300:
		_crowd.step(DT)
		assert_eq(_crowd.get_target(hunter), CrowdManager.TARGET_GUARDIAN, "always after the Guardian")
		if _guardian.hp < _guardian.data.max_hp:
			reached = n
			break
	assert_true(reached >= 0, "it gets to the Guardian through 40 allies")
	assert_eq(_guardian.last_hit_source, &"hunter", "and its hit is not absorbed")
	assert_eq(_crowd.absorbed_hits_total, 0, "not even once")
	_end()


func test_a_purified_hunter_is_an_ordinary_ally() -> void:
	_begin()
	var hunter: int = _crowd.spawn_hunter(T_SAPO, Vector3(2.0, 0.0, 0.0))
	assert_true(_crowd.get_max_hp(hunter) > 60.0, "tougher than a Sapo")
	assert_true(_crowd.convert_unit(hunter), "converts")
	assert_false(_crowd.is_hunter(hunter), "no longer a hunter")
	assert_eq(_crowd.hunter_count, 0, "count")
	assert_almost(_crowd.get_max_hp(hunter), 20.0, 0.001, "hp of a Sapo")
	assert_almost(_crowd.get_size_multiplier(hunter), 1.0, 0.001, "size of a Sapo")
	_crowd.kill_unit(hunter, ENEMY)
	assert_eq(_crowd.hunter_count, 0, "count after its death")
	_end()


func test_hunters_are_slower_than_the_guardian_and_look_different() -> void:
	_begin()
	GameState.wave = 14
	assert_true(_crowd._hunter_speed() < _guardian.data.move_speed, "walking away works even in wave 14")
	GameState.wave = 1
	for unit: UnitData in _crowd.unit_types:
		assert_true(absf(unit.base_color.r - HUNTERS.color.r) + absf(unit.base_color.b - HUNTERS.color.b) > 0.4, "not the colour of %s" % unit.id)
	_end()


# --- Waves --------------------------------------------------------------------

func test_threats_start_in_wave_3_and_grow() -> void:
	for n: int in [1, 2]:
		var early: WaveData = WAVES.wave(n)
		assert_almost(early.line_interval + early.elite_slam_interval + early.hunter_interval, 0.0, 0.0001, "wave %d is calm" % n)
		assert_true(early.events.is_empty(), "no events in wave %d" % n)
	assert_true(WAVES.wave(3).elite_slam_interval > 0.0, "wave 3: the first elite jumps")
	assert_almost(WAVES.wave(3).hunter_interval, 0.0, 0.0001, "no hunters yet")
	for n: int in range(4, 16):
		assert_true(WAVES.wave(n).line_interval > 0.0, "wave %d has line attacks" % n)
		assert_true(WAVES.wave(n).hunter_interval > 0.0 and WAVES.wave(n).hunter_unit != null, "wave %d has hunters" % n)
	# Attacks per minute never go down between normal waves.
	var before: float = 0.0
	for n: int in [4, 6, 8, 9, 11, 12, 13, 14]:
		var wave: WaveData = WAVES.wave(n)
		var rate: float = 60.0 / wave.line_interval * float(wave.line_volley)
		assert_true(rate >= before - 0.001, "wave %d: %.0f line attacks per minute" % [n, rate])
		before = rate


func test_waves_6_to_14_have_their_own_events() -> void:
	var kinds: Dictionary[String, bool] = {}
	for n: int in range(6, 15):
		if n == 10:
			continue
		var wave: WaveData = WAVES.wave(n)
		assert_false(wave.events.is_empty(), "wave %d has an event" % n)
		for event: WaveEventData in wave.events:
			assert_true(event.at_seconds < wave.duration_seconds, "it fits in wave %d" % n)
			assert_ne(tr(event.announce_key), String(event.announce_key), "announced in wave %d" % n)
			kinds[(event.get_script() as Script).get_global_name()] = true
	assert_true(kinds.size() >= 4, "at least 4 kinds of event (%d)" % kinds.size())


func test_every_boss_has_two_marked_patterns() -> void:
	for id: String in ["lobisomem", "boitata", "cuca"]:
		var data: BossData = load("res://data/bosses/%s.tres" % id) as BossData
		var patterns: int = 0
		for attack: BossAttackData in data.attacks:
			if attack is BossMarkAttack or attack is BossLeapAttack or attack is BossDiveAttack or attack is BossAreaSpellAttack:
				patterns += 1
		assert_true(patterns >= 2, "%s: %d patterns" % [id, patterns])


func test_director_attacks_with_the_units_of_the_wave() -> void:
	_begin()
	for k: int in 6:
		_crowd.spawn_unit(T_ONCA, ENEMY, Vector3(8.0, 0.0, float(k) - 3.0))
	_crowd.step(DT)
	_director.begin(WAVES.wave(6))
	for n: int in roundi(WAVES.wave(6).line_interval / DT) + 2:
		_director.step(DT)
	assert_eq(_director.line_attacks, 1, "one line at the pace of the wave")
	assert_eq(_hazards.active_count(), 1, "marked on the ground")
	for n: int in roundi(WAVES.wave(6).hunter_first_seconds / DT):
		_director.step(DT)
	assert_true(_director.hunters_total >= 1, "hunters arrive")
	_end()


func test_stampede_leaves_a_free_lane_and_the_same_seed_repeats_it() -> void:
	var first: Array[Vector3] = []
	for attempt: int in 2:
		_begin()
		var event: StampedeEvent = null
		for candidate: WaveEventData in WAVES.wave(11).events:
			if candidate is StampedeEvent:
				event = candidate as StampedeEvent
		event.start(_director)
		assert_eq(_hazards.marked_total, event.lanes - 1, "one lane is free")
		var safe: bool = false
		for k: int in 40:
			var a: float = TAU * float(k) / 40.0
			for r: float in [0.0, 1.5, 3.0]:
				safe = safe or is_inf(_hazards.danger_at(Vector3(cos(a), 0.0, sin(a)) * r, 0.3))
		assert_true(safe, "a safe place within 3 m")
		var places: Array[Vector3] = []
		for n: int in _crowd.alive_count():
			places.append(_crowd.get_unit_position(n))
		if attempt == 0:
			first = places
		else:
			assert_eq(places, first, "same seed, same stampede")
		_end()


func test_ambush_leaves_an_opening() -> void:
	_begin()
	var event: AmbushEvent = AmbushEvent.new()
	event.unit = preload("res://data/units/sapo.tres")
	event.count = 20
	event.radius = 10.0
	event.opening = 0.25
	event.start(_director)
	assert_eq(_crowd.enemy_count, 20, "20 enemies")
	var widest: float = 0.0
	for k: int in 20:
		var nearest: float = INF
		var a: float = Vector2(_crowd.get_unit_position(k).x, _crowd.get_unit_position(k).z).angle()
		for j: int in 20:
			var b: float = Vector2(_crowd.get_unit_position(j).x, _crowd.get_unit_position(j).z).angle()
			var gap: float = fposmod(b - a, TAU)
			if j != k and gap > 0.001:
				nearest = minf(nearest, gap)
		widest = maxf(widest, nearest)
	assert_true(widest > TAU * 0.2, "one wide opening (%.2f rad)" % widest)
	_end()


func test_the_marks_of_a_defeated_boss_go_away() -> void:
	_begin()
	var claws: HazardData = null
	for attack: BossAttackData in (preload("res://data/bosses/lobisomem.tres") as BossData).attacks:
		if attack.ground_marks() != null:
			claws = attack.ground_marks()
	assert_true(claws != null, "the Lobisomem marks the ground")
	var rain: HazardData = preload("res://data/hazards/chuva_de_feitico.tres")
	for k: int in 5:
		_hazards.mark(claws, Vector3(float(k), 0.0, 0.0), Vector2.RIGHT)
		_hazards.mark(rain, Vector3(0.0, 0.0, float(k)))
	_hazards.clear_of(claws)
	assert_eq(_hazards.active_count(), 5, "only the marks of the wave stay")
	_hazards.clear_of(rain)
	assert_eq(_hazards.active_count(), 0, "none left")
	_end()
