extends UnitTest
## Etapa 3: Legion Force, difficulty scaling, two-way combat, absorption, Fury, zoom.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SAPO: UnitData = preload("res://data/units/sapo.tres")
const MORCEGO: UnitData = preload("res://data/units/morcego.tres")
const DIFFICULTY: DifficultyConfig = preload("res://data/difficulty_config.tres")
const FURY: FuryConfig = preload("res://data/fury_config.tres")
const CAMERA: CameraConfig = preload("res://data/camera_config.tres")
const STUB: SpawnerStubData = preload("res://data/waves/spawner_stub.tres")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY

var _ally_deaths: int = 0


func _make_crowd() -> CrowdManager:
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	crowd.difficulty = DIFFICULTY
	var types: Array[UnitData] = [SAPO, MORCEGO]
	crowd.unit_types = types
	crowd.setup()
	GameState.start_run(11)
	return crowd


func _on_ally_died(_unit_type: StringName, _at: Vector3) -> void:
	_ally_deaths += 1


# --- Legion Force -----------------------------------------------------------

func test_legion_force_per_level() -> void:
	var crowd: CrowdManager = _make_crowd()
	assert_eq(crowd.force_for_level(1), 1, "level 1")
	assert_eq(crowd.force_for_level(2), 3, "level 2")
	assert_eq(crowd.force_for_level(3), 9, "level 3")
	assert_eq(crowd.force_for_level(4), 27, "past the table: x3")
	crowd.free()


func test_legion_force_follows_spawns_conversions_and_deaths() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 5.0
	var a: int = crowd.spawn_unit(0, ALLY, Vector3(1.0, 0.0, 0.0))
	crowd.spawn_unit(0, ALLY, Vector3(-1.0, 0.0, 0.0), 2)
	crowd.spawn_unit(1, ALLY, Vector3(0.0, 0.0, 1.0), 3)
	crowd.spawn_unit(0, ENEMY, Vector3(10.0, 0.0, 10.0), 3)
	assert_eq(crowd.legion_force, 1 + 3 + 9, "1 + 3 + 9, enemies do not count")
	assert_eq(crowd.legion_force_of_type(0), 4, "sapo force")
	assert_eq(crowd.legion_force_of_type(1), 9, "morcego force")
	var e: int = crowd.spawn_unit(1, ENEMY, Vector3(2.0, 0.0, 2.0), 2)
	crowd.kill_unit(e, ALLY)
	assert_eq(crowd.legion_force, 14, "converted enemy counts as level 1")
	crowd.kill_unit(a, ENEMY)
	assert_eq(crowd.legion_force, 13, "dead ally removed")
	assert_eq(crowd.recompute_legion_force(), crowd.legion_force, "running total matches the level array")
	crowd.free()


# --- Difficulty -------------------------------------------------------------

func test_difficulty_multiplier_per_wave() -> void:
	assert_almost(DIFFICULTY.hp_multiplier(1), 1.0, 0.00001, "wave 1")
	assert_almost(DIFFICULTY.hp_multiplier(2), 1.08, 0.00001, "wave 2")
	assert_almost(DIFFICULTY.hp_multiplier(5), pow(1.08, 4.0), 0.00001, "wave 5")
	assert_almost(DIFFICULTY.damage_multiplier(15), pow(1.08, 14.0), 0.0001, "wave 15")
	assert_almost(DIFFICULTY.hp_multiplier(0), 1.0, 0.00001, "wave 0 clamps to 1")


func test_enemies_scale_allies_do_not() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 5.0
	crowd.set_wave(3)
	var m: float = pow(1.08, 2.0)
	var enemy: int = crowd.spawn_unit(0, ENEMY, Vector3(1.0, 0.0, 0.0))
	assert_almost(crowd.get_max_hp(enemy), 20.0 * m, 0.001, "enemy hp at wave 3")
	assert_almost(crowd.get_damage(enemy), 4.0 * m, 0.001, "enemy damage at wave 3")
	var ally: int = crowd.spawn_unit(0, ALLY, Vector3(-1.0, 0.0, 0.0))
	assert_almost(crowd.get_max_hp(ally), 20.0, 0.001, "ally keeps base hp")
	assert_almost(crowd.get_damage(ally), 4.0, 0.001, "ally keeps base damage")
	crowd.kill_unit(enemy, ALLY)
	assert_eq(crowd.get_team(enemy), ALLY, "converted")
	assert_almost(crowd.get_max_hp(enemy), 20.0, 0.001, "converted unit back to base hp")
	assert_almost(crowd.get_damage(enemy), 4.0, 0.001, "converted unit back to base damage")
	crowd.free()


func test_stub_waves_follow_the_design_table() -> void:
	assert_almost(STUB.seconds_for_wave(1), 20.0, 0.001, "wave 1 lasts 20 s")
	assert_almost(STUB.seconds_for_wave(2), 25.0, 0.001, "+5 s per wave")
	assert_almost(STUB.seconds_for_wave(20), 60.0, 0.001, "max 60 s")
	assert_eq(STUB.max_alive_for_wave(1), 20, "wave 1: 20 enemies alive")
	assert_eq(STUB.max_alive_for_wave(3), 45, "wave 3: 45 enemies alive")
	assert_eq(STUB.max_alive_for_wave(99), 170, "past the table: last value")


func test_stub_advances_the_wave() -> void:
	var crowd: CrowdManager = _make_crowd()
	var spawner: SpawnerStub = SpawnerStub.new()
	spawner.data = STUB
	spawner.crowd = crowd
	spawner.arena_data = ARENA
	spawner.advance_wave()
	assert_eq(GameState.wave, 2, "GameState wave")
	assert_eq(crowd.wave, 2, "crowd wave")
	spawner.advance_wave()
	var enemy: int = crowd.spawn_unit(0, ENEMY, Vector3(5.0, 0.0, 5.0))
	assert_almost(crowd.get_max_hp(enemy), 20.0 * pow(1.08, 2.0), 0.001, "new enemies use the new wave")
	spawner.free()
	crowd.free()
	GameState.start_run(0)


# --- Two-way combat and absorption --------------------------------------------

func test_enemies_damage_and_kill_allies() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	# Guardian close enough that the ally stays and fights instead of running back to it.
	crowd.guardian_position = Vector3(10.0, 0.0, -3.0)
	var ally: int = crowd.spawn_unit(0, ALLY, Vector3(10.0, 0.0, 0.0))
	for n: int in 4:
		crowd.spawn_unit(0, ENEMY, Vector3(10.6 + 0.2 * float(n), 0.0, 0.4 * float(n)))
	_ally_deaths = 0
	EventBus.ally_died.connect(_on_ally_died)
	var hurt: bool = false
	for t: int in 600:
		crowd.step(DT)
		if crowd.is_alive(ally) and crowd.get_hp(ally) < SAPO.max_hp:
			hurt = true
		if not crowd.is_alive(ally):
			break
	EventBus.ally_died.disconnect(_on_ally_died)
	assert_true(hurt or not crowd.is_alive(ally), "enemies hurt the ally")
	assert_false(crowd.is_alive(ally), "four enemies kill one ally")
	assert_eq(_ally_deaths, 1, "ally_died emitted once")
	assert_eq(crowd.ally_count, 0, "ally count")
	assert_eq(crowd.legion_force, 0, "force after the death")
	crowd.free()


func test_absorption_picks_the_closest_ally_within_3m() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	var far: int = crowd.spawn_unit(0, ALLY, Vector3(2.6, 0.0, 0.0))
	var near: int = crowd.spawn_unit(0, ALLY, Vector3(0.0, 0.0, 1.8))
	crowd.spawn_unit(0, ALLY, Vector3(5.0, 0.0, 0.0))
	crowd.rebuild_grid()
	var taker: int = crowd.hit_guardian(4.0)
	assert_eq(taker, near, "the closest ally takes the hit")
	assert_almost(crowd.get_hp(near), SAPO.max_hp - 4.0, 0.001, "ally lost the damage")
	assert_true(crowd.get_flash(near) > 0.0, "the ally flashes")
	assert_eq(crowd.guardian_hits_total, 0, "the Guardian was not hit")
	assert_eq(crowd.absorbed_hits_total, 1, "absorbed hits")
	crowd.despawn_unit(near)
	crowd.rebuild_grid()
	assert_eq(crowd.hit_guardian(4.0), far, "next closest within 3 m")
	crowd.free()


func test_absorption_falls_back_to_the_guardian() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	crowd.spawn_unit(0, ALLY, Vector3(3.3, 0.0, 0.0))
	crowd.rebuild_grid()
	assert_eq(crowd.hit_guardian(3.0), -1, "no ally within 3 m")
	assert_eq(crowd.guardian_hits_total, 1, "the Guardian takes it")
	assert_almost(crowd.last_guardian_damage, 3.0, 0.001, "damage passed to the Guardian")
	crowd.free()


func test_enemy_reaching_the_guardian_hits_it() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	crowd.spawn_unit(0, ENEMY, Vector3(2.0, 0.0, 0.0))
	for t: int in 120:
		crowd.step(DT)
	assert_true(crowd.guardian_hits_total > 0, "an enemy next to a lone Guardian hits it")
	crowd.free()


func test_guardian_hp_invulnerability_and_death() -> void:
	var guardian: Guardian = (load("res://scenes/main/guardian.tscn") as PackedScene).instantiate() as Guardian
	runner.add_child(guardian)
	GameState.set_guardian_invincible(false)
	var hp: float = guardian.data.max_hp
	assert_almost(guardian.hp, 30.0, 0.001, "30 hp (design section 5)")
	guardian.take_damage(5.0)
	assert_almost(guardian.hp, hp - 5.0, 0.001, "hit applied")
	assert_true(guardian.is_invulnerable(), "briefly invulnerable")
	guardian.take_damage(5.0)
	assert_almost(guardian.hp, hp - 5.0, 0.001, "hit ignored while invulnerable")
	await wait_physics_frames(int(guardian.data.hit_invulnerability * 60.0) + 3)
	assert_false(guardian.is_invulnerable(), "invulnerability ends")
	var died: Array[int] = [0]
	guardian.died.connect(func() -> void: died[0] += 1)
	GameState.set_guardian_invincible(true)
	guardian.take_damage(1000.0)
	assert_almost(guardian.hp, 1.0, 0.001, "F5 keeps 1 hp")
	assert_eq(died[0], 0, "F5 blocks death")
	await wait_physics_frames(int(guardian.data.hit_invulnerability * 60.0) + 3)
	GameState.set_guardian_invincible(false)
	guardian.take_damage(1000.0)
	assert_true(guardian.is_dead(), "dead at 0 hp")
	assert_eq(died[0], 1, "died emitted once")
	guardian.queue_free()
	await tree().process_frame


# --- Fury ---------------------------------------------------------------------

func test_fury_locked_until_the_horde_reaches_the_unlock_count() -> void:
	assert_eq(FURY.unlock_at_allies, 15, "unlock count lives in fury_config.tres")
	var fury: FuryState = FuryState.new(FURY)
	assert_false(fury.unlocked, "locked at the start of a run")
	for count: int in [5, 3, 0, 9, 14, 1]:
		fury.update(count, DT)
		assert_false(fury.active, "%d allies before reaching 15: no Fury" % count)
		assert_false(fury.unlocked, "%d allies: still locked" % count)
	assert_almost(fury.blend, 0.0, 0.0001, "aura stays gold while locked")
	assert_almost(fury.aura_bonus(), 0.0, 0.0001, "no aura bonus while locked")
	assert_almost(fury.heal_per_conversion(), 0.0, 0.0001, "no heal while locked")
	fury.update(15, DT)
	assert_true(fury.unlocked, "15 allies once: unlocked")
	assert_false(fury.active, "unlocking does not turn Fury on")
	fury.update(9, DT)
	assert_true(fury.active, "after unlocking, < 10 allies: Fury")
	fury.update(12, DT)
	fury.update(30, DT)
	fury.update(4, DT)
	assert_true(fury.unlocked and fury.active, "stays unlocked for the rest of the run")
	var fresh: FuryState = FuryState.new(FURY)
	fresh.update(14, DT)
	fresh.update(9, DT)
	assert_false(fresh.active, "a new run (new state) starts locked again")


func test_fury_thresholds_with_hysteresis() -> void:
	var fury: FuryState = FuryState.new(FURY)
	assert_false(fury.active, "starts calm")
	fury.update(FURY.unlock_at_allies, DT)
	fury.update(10, DT)
	assert_false(fury.active, "10 allies: calm")
	fury.update(9, DT)
	assert_true(fury.active, "9 allies (< 10): Fury")
	fury.update(10, DT)
	assert_true(fury.active, "back to 10: still Fury (hysteresis)")
	fury.update(11, DT)
	assert_true(fury.active, "11: still Fury")
	fury.update(12, DT)
	assert_false(fury.active, "12: calm again")
	fury.update(11, DT)
	assert_false(fury.active, "11 after calming: calm")
	fury.update(9, DT)
	assert_true(fury.active, "9 again: Fury")


func test_fury_bonuses_and_smooth_blend() -> void:
	var fury: FuryState = FuryState.new(FURY)
	fury.update(FURY.unlock_at_allies, DT)
	fury.update(3, 0.25)
	assert_almost(fury.damage_multiplier(), 1.4, 0.0001, "+40% damage")
	assert_almost(fury.speed_multiplier(), 1.25, 0.0001, "+25% speed")
	assert_almost(fury.heal_per_conversion(), 1.0, 0.0001, "heals 1 per conversion")
	assert_almost(fury.blend, 0.25 / FURY.blend_seconds, 0.0001, "blends in, no snap")
	assert_almost(fury.aura_bonus(), FURY.aura_bonus * fury.blend, 0.0001, "aura grows with the blend")
	fury.update(3, 10.0)
	assert_almost(fury.aura_bonus(), 1.0, 0.0001, "aura +1 m at full Fury")
	fury.update(50, 0.1)
	assert_almost(fury.damage_multiplier(), 1.0, 0.0001, "no bonus when calm")
	assert_true(fury.blend > 0.0 and fury.blend < 1.0, "blends out")


# --- Dynamic zoom ---------------------------------------------------------------

func test_zoom_distance_grows_with_force() -> void:
	assert_almost(CAMERA.distance_for_force(0), CAMERA.near_distance, 0.01, "near with no force")
	assert_almost(CAMERA.distance_for_force(CAMERA.force_for_far), CAMERA.far_distance, 0.01, "far at force_for_far")
	assert_almost(CAMERA.distance_for_force(CAMERA.force_for_far * 4), CAMERA.far_distance, 0.01, "never past far")
	var previous: float = CAMERA.distance_for_force(0)
	for force: int in range(1, CAMERA.force_for_far + 1):
		var d: float = CAMERA.distance_for_force(force)
		assert_true(d >= previous - 0.0001, "distance never shrinks as force grows (force %d)" % force)
		previous = d


func test_camera_eases_toward_the_zoom() -> void:
	var camera: FollowCamera = FollowCamera.new()
	camera.config = CAMERA
	runner.add_child(camera)
	camera.snap_to_target()
	var start: float = camera.zoom_distance
	camera.set_legion_force(CAMERA.force_for_far)
	var biggest_step: float = 0.0
	var last: float = start
	for n: int in 600:
		camera.follow(DT)
		biggest_step = maxf(biggest_step, absf(camera.zoom_distance - last))
		last = camera.zoom_distance
	assert_true(camera.zoom_distance > start + 10.0, "the camera pulled back")
	assert_almost(camera.zoom_distance, CAMERA.far_distance, 0.2, "reaches the far distance")
	assert_true(biggest_step < 0.5, "smooth: at most %.2f m per frame" % biggest_step)
	camera.queue_free()
	await tree().process_frame
