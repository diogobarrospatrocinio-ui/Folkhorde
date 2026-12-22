extends UnitTest
## Etapa 6, block 1: statuses, Curupira footprints, Mula charge and the pooled ground effects.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const ELITE: EliteConfig = preload("res://data/elite_config.tres")
const SAPO: UnitData = preload("res://data/units/sapo.tres")
const MORCEGO: UnitData = preload("res://data/units/morcego.tres")
const CURUPIRA: UnitData = preload("res://data/units/curupira.tres")
const MULA: UnitData = preload("res://data/units/mula.tres")
const PEGADAS: GroundEffectData = preload("res://data/ground/pegadas.tres")
const FOGO: GroundEffectData = preload("res://data/ground/fogo_da_mula.tres")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const T_SAPO: int = 0
const T_MORCEGO: int = 1
const T_CURUPIRA: int = 2
const T_MULA: int = 3


func _make_crowd() -> CrowdManager:
	GameState.start_run(61)
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	crowd.elite_config = ELITE
	var types: Array[UnitData] = [SAPO, MORCEGO, CURUPIRA, MULA]
	crowd.unit_types = types
	crowd.setup()
	return crowd


func _make_ground(crowd: CrowdManager) -> GroundEffects:
	var ground: GroundEffects = GroundEffects.new()
	runner.add_child(ground)
	ground.set_physics_process(false)
	ground.setup(crowd, null)
	return ground


func test_curupira_and_mula_numbers() -> void:
	assert_almost(CURUPIRA.max_hp, 35.0, 0.001, "Curupira hp")
	assert_almost(CURUPIRA.damage, 6.0, 0.001, "Curupira damage")
	assert_eq(CURUPIRA.first_wave, 8, "Curupira from wave 8")
	assert_almost(MULA.max_hp, 80.0, 0.001, "Mula hp")
	assert_almost(MULA.damage, 12.0, 0.001, "Mula damage")
	assert_eq(MULA.first_wave, 11, "Mula from wave 11")
	assert_almost(CURUPIRA.move_speed, SAPO.move_speed, 0.001, "medium speed")
	assert_almost(MULA.move_speed, SAPO.move_speed, 0.001, "medium speed")
	assert_almost(PEGADAS.confusion_seconds, 2.0, 0.001, "footprints confuse for 2 s")


func test_stun_and_root_stop_the_unit_and_end() -> void:
	var crowd: CrowdManager = _make_crowd()
	for status: CrowdManager.Status in [CrowdManager.Status.STUN, CrowdManager.Status.ROOT]:
		var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(10.0, 0.0, 0.0))
		var enemy: int = crowd.spawn_unit(T_MULA, ENEMY, Vector3(0.0, 0.0, 0.0))
		assert_true(crowd.apply_status(enemy, status, 1.0), "applied")
		var before: Vector3 = crowd.get_unit_position(enemy)
		for k: int in 30:
			crowd.step(DT)
		assert_true(before.distance_to(crowd.get_unit_position(enemy)) < 0.05, "held in place")
		assert_almost(crowd.status_left(enemy, status), 0.5, 0.02, "half a second left")
		for k: int in 60:
			crowd.step(DT)
		assert_almost(crowd.status_left(enemy, status), 0.0, 0.0001, "over")
		assert_true(before.distance_to(crowd.get_unit_position(enemy)) > 0.3, "moves again")
		crowd.despawn_unit(ally)
		crowd.despawn_unit(enemy)
	crowd.free()


func test_confused_enemy_walks_backwards_and_does_not_attack() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ally: int = crowd.spawn_unit(T_MULA, ALLY, Vector3(0.0, 0.0, 0.0))
	var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(3.0, 0.0, 0.0))
	crowd.apply_status(ally, CrowdManager.Status.STUN, 5.0)
	for k: int in 20:
		crowd.step(DT)
	crowd.apply_status(enemy, CrowdManager.Status.CONFUSION, 1.0)
	var hp: float = crowd.get_hp(ally)
	var x: float = crowd.get_unit_position(enemy).x
	for k: int in 50:
		crowd.step(DT)
	assert_true(crowd.get_unit_position(enemy).x > x + 0.8, "walked away from its target")
	assert_almost(crowd.get_hp(ally), hp, 0.001, "no attack while confused")
	assert_true(crowd.get_facing(enemy).x < 0.0, "still looking at the target: it walks backwards")
	crowd.free()


func test_elites_shake_statuses_off_sooner() -> void:
	var crowd: CrowdManager = _make_crowd()
	var elite: int = crowd.spawn_elite(T_SAPO, Vector3(5.0, 0.0, 0.0))
	crowd.apply_status(elite, CrowdManager.Status.STUN, 2.0)
	assert_almost(crowd.status_left(elite, CrowdManager.Status.STUN), 2.0 * ELITE.status_duration_multiplier, 0.001, "shorter on an elite")
	crowd.free()


func test_footprints_confuse_enemies_that_step_on_them() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ground: GroundEffects = _make_ground(crowd)
	var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(4.0, 0.0, 0.0))
	var flyer: int = crowd.spawn_unit(T_MORCEGO, ENEMY, Vector3(4.2, 0.0, 0.0))
	var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(3.8, 0.0, 0.0))
	assert_true(ground.spawn(PEGADAS, Vector3(4.0, 0.0, 0.0), ALLY), "footprint")
	crowd.rebuild_grid()
	for k: int in 14:
		ground.step(DT)
	assert_true(crowd.status_left(enemy, CrowdManager.Status.CONFUSION) > 1.9, "the enemy is confused for 2 s")
	assert_almost(crowd.status_left(flyer, CrowdManager.Status.CONFUSION), 0.0, 0.001, "a flying enemy does not step on it")
	assert_almost(crowd.status_left(ally, CrowdManager.Status.CONFUSION), 0.0, 0.001, "allies are safe")
	assert_eq(ground.count_of(PEGADAS, ALLY), 1, "still there for one more enemy")
	for k: int in roundi(PEGADAS.lifetime * 60.0) + 5:
		ground.step(DT)
	assert_eq(ground.active_count(), 0, "it fades away")
	ground.free()
	crowd.free()


func test_a_walking_curupira_leaves_footprints_for_both_teams() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ground: GroundEffects = _make_ground(crowd)
	crowd.spawn_unit(T_CURUPIRA, ENEMY, Vector3(10.0, 0.0, 0.0))
	crowd.spawn_unit(T_CURUPIRA, ALLY, Vector3(-10.0, 0.0, 0.0))
	crowd.guardian_active = true
	for k: int in 90:
		crowd.guardian_position = Vector3(-10.0 + float(k) * 0.08, 0.0, 0.0)
		crowd.step(DT)
		ground.step(DT)
	assert_true(ground.count_of(PEGADAS, ENEMY) >= 1, "the enemy leaves prints")
	assert_true(ground.count_of(PEGADAS, ALLY) >= 1, "the ally leaves prints")
	ground.free()
	crowd.free()


func test_mula_charges_through_enemies_and_leaves_fire() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ground: GroundEffects = _make_ground(crowd)
	var mula: int = crowd.spawn_unit(T_MULA, ALLY, Vector3(0.0, 0.0, 0.0))
	var line: Array[int] = []
	for k: int in 3:
		line.append(crowd.spawn_unit(T_MULA, ENEMY, Vector3(3.0 + 2.0 * float(k), 0.0, 0.0)))
	for j: int in line:
		crowd.apply_status(j, CrowdManager.Status.STUN, 5.0)
	crowd.step(DT)
	for k: int in 60:
		crowd.step(DT)
		ground.step(DT)
	for j: int in line:
		assert_true(crowd.get_hp(j) < crowd.get_max_hp(j) - 5.0, "every enemy on the way was hit")
	assert_true(crowd.get_unit_position(mula).x > 7.0, "it went through them (x %.1f)" % crowd.get_unit_position(mula).x)
	assert_true(ground.count_of(FOGO, ALLY) >= 4, "a trail of fire (%d zones)" % ground.count_of(FOGO, ALLY))
	ground.free()
	crowd.free()


func test_ground_effect_limits() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ground: GroundEffects = _make_ground(crowd)
	var made: int = 0
	for k: int in 200:
		if ground.spawn(PEGADAS, Vector3(float(k % 20), 0.0, 0.0), ENEMY):
			made += 1
	assert_eq(made, PEGADAS.max_active, "no more than max_active of one kind")
	assert_true(ground.spawn(PEGADAS, Vector3.ZERO, ALLY), "the other team has its own limit")
	ground.clear(ENEMY)
	assert_eq(ground.active_count(), 1, "clear one team")
	ground.clear()
	assert_eq(ground.active_count(), 0, "clear all")
	ground.free()
	crowd.free()


func test_fire_damages_over_time_and_the_guardian() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ground: GroundEffects = _make_ground(crowd)
	var enemy: int = crowd.spawn_unit(T_MULA, ENEMY, Vector3(5.0, 0.0, 0.0))
	crowd.rebuild_grid()
	ground.spawn(FOGO, Vector3(5.0, 0.0, 0.0), ALLY)
	for k: int in roundi(FOGO.lifetime * 60.0):
		ground.step(DT)
	var lost: float = crowd.get_max_hp(enemy) - crowd.get_hp(enemy)
	assert_almost(lost, FOGO.damage_per_second * FOGO.lifetime, FOGO.damage_per_second * 0.5, "dps x lifetime")
	ground.free()
	crowd.free()
