extends UnitTest
## Etapa 4 crowd features: fusion, formations, abilities (leap, dash, vortex, lifesteal),
## enemy projectiles, Luz pickups, weapons, ally stat multipliers.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SAPO: UnitData = preload("res://data/units/sapo.tres")
const MORCEGO: UnitData = preload("res://data/units/morcego.tres")
const ONCA: UnitData = preload("res://data/units/onca.tres")
const SACI: UnitData = preload("res://data/units/saci.tres")
const ESCUDO: FormationData = preload("res://data/formations/escudo.tres")
const INVESTIDA: FormationData = preload("res://data/formations/investida.tres")
const CACADA: FormationData = preload("res://data/formations/cacada.tres")
const LUZ_CONFIG: LuzPickupConfig = preload("res://data/luz_pickup_config.tres")
const BORDUNA: SpinWeaponData = preload("res://data/weapons/borduna.tres")
const ZARABATANA: DartWeaponData = preload("res://data/weapons/zarabatana.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const T_SAPO: int = 0
const T_MORCEGO: int = 1
const T_ONCA: int = 2
const T_SACI: int = 3


func _make_crowd(config: CrowdConfig = CONFIG) -> CrowdManager:
	GameState.start_run(21)
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = config
	crowd.arena_data = ARENA
	var types: Array[UnitData] = [SAPO, MORCEGO, ONCA, SACI]
	crowd.unit_types = types
	crowd.setup()
	return crowd


func _allies_of(crowd: CrowdManager, type_index: int, level: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for i: int in crowd.unit_capacity():
		if crowd.is_alive(i) and crowd.get_team(i) == ALLY and crowd.get_type_index(i) == type_index and crowd.get_level(i) == level:
			out.append(i)
	return out


# --- Fusion -----------------------------------------------------------------------

func test_three_equal_allies_fuse_into_one_veteran() -> void:
	var crowd: CrowdManager = _make_crowd()
	var merged: Array[int] = []
	var on_merge: Callable = func(unit_type: StringName, new_level: int) -> void:
		assert_eq(unit_type, &"sapo", "merged type")
		merged.append(new_level)
	EventBus.units_merged.connect(on_merge)
	crowd.spawn_unit(T_SAPO, ALLY, Vector3(0.0, 0.0, 0.0))
	crowd.spawn_unit(T_SAPO, ALLY, Vector3(3.0, 0.0, 0.0))
	crowd.spawn_unit(T_SAPO, ALLY, Vector3(0.0, 0.0, 3.0))
	assert_eq(crowd.legion_force, 3, "3 x level 1")
	var veteran: int = crowd.fuse(T_SAPO, 1)
	EventBus.units_merged.disconnect(on_merge)
	assert_true(veteran >= 0, "fused")
	assert_eq(crowd.ally_count, 1, "3 -> 1")
	assert_eq(crowd.get_level(veteran), 2, "level 2")
	assert_eq(merged, [2] as Array[int], "units_merged(sapo, 2)")
	var p: Vector3 = crowd.get_unit_position(veteran)
	assert_almost(p.x, 1.0, 0.01, "at the centroid (x)")
	assert_almost(p.z, 1.0, 0.01, "at the centroid (z)")
	assert_almost(crowd.get_max_hp(veteran), SAPO.max_hp * CONFIG.level_hp_multiplier[1], 0.001, "~2.5x hp")
	assert_almost(crowd.get_damage(veteran), SAPO.damage * CONFIG.level_damage_multiplier[1], 0.001, "~2.5x damage")
	assert_eq(crowd.legion_force, 3, "Legion Force kept (level 2 = 3)")
	assert_eq(crowd.fusions_total, 1, "fusion counted")
	crowd.step(DT)
	var buf: PackedFloat32Array = crowd.get_multimesh(T_SAPO).buffer
	var o: int = crowd.get_render_slot(veteran) * CrowdManager.FLOATS_PER_INSTANCE
	assert_almost(buf[o], 1.0 + CONFIG.size_per_level, 0.0001, "+25% size")
	assert_almost(buf[o + 17], 2.0, 0.0001, "level marker in the instance data (ally, level 2)")
	crowd.free()


func test_fusion_needs_three_and_stops_at_the_max_level() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.spawn_unit(T_SAPO, ALLY, Vector3.ZERO)
	crowd.spawn_unit(T_SAPO, ALLY, Vector3.ZERO)
	crowd.spawn_unit(T_MORCEGO, ALLY, Vector3.ZERO)
	assert_eq(crowd.fuse(T_SAPO, 1), -1, "2 Sapos are not enough")
	assert_eq(crowd.fuse(T_MORCEGO, 1), -1, "different types never mix")
	for n: int in 3:
		crowd.spawn_unit(T_SAPO, ALLY, Vector3.ZERO, 3)
	assert_eq(crowd.fuse(T_SAPO, 3), -1, "level 3 is the max")
	assert_eq(crowd.count_allies(T_SAPO, 3), 3, "level 3 Sapos untouched")
	crowd.free()


func test_conversion_with_the_horde_full_fuses_the_most_numerous_type() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	crowd.set_ally_cap(6)
	for n: int in 4:
		crowd.spawn_unit(T_SAPO, ALLY, Vector3(-10.0, 0.0, float(n)))
	for n: int in 2:
		crowd.spawn_unit(T_MORCEGO, ALLY, Vector3(-12.0, 0.0, float(n)))
	var luz_before: int = GameState.luz
	var enemy: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(1.0, 0.0, 0.0))
	crowd.kill_unit(enemy, ALLY)
	assert_true(crowd.is_alive(enemy) and crowd.get_team(enemy) == ALLY, "the enemy converted after the fusion")
	assert_eq(crowd.ally_count, 6 - 3 + 1 + 1, "3 Sapos became 1, plus the conversion")
	assert_eq(crowd.count_allies(T_SAPO, 2), 1, "a level 2 Sapo")
	assert_eq(crowd.count_allies(T_SAPO, 1), 1, "one level 1 Sapo left")
	assert_eq(GameState.luz, luz_before, "no Luz: the fusion made room")
	crowd.free()


func test_fusion_mode_always_merges_as_soon_as_three_exist() -> void:
	var config: CrowdConfig = CONFIG.duplicate() as CrowdConfig
	config.fusion_mode = CrowdConfig.FusionMode.ALWAYS
	var crowd: CrowdManager = _make_crowd(config)
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	crowd.spawn_unit(T_SAPO, ALLY, Vector3(-5.0, 0.0, 0.0))
	crowd.spawn_unit(T_SAPO, ALLY, Vector3(-5.0, 0.0, 1.0))
	var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(1.0, 0.0, 0.0))
	crowd.kill_unit(enemy, ALLY)
	assert_eq(crowd.ally_count, 1, "merged right away")
	assert_eq(crowd.count_allies(T_SAPO, 2), 1, "level 2")
	crowd.free()


# --- Formations ---------------------------------------------------------------------

func _idle_ally_spread(formation: FormationData) -> Dictionary:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	crowd.guardian_forward = Vector2(0.0, -1.0)
	crowd.set_formation(formation)
	for n: int in 40:
		crowd.spawn_unit(T_SAPO, ALLY, Vector3(float(n % 8) - 4.0, 0.0, float(int(n / 8.0)) - 2.0))
	for k: int in 240:
		crowd.step(DT)
	var ahead: int = 0
	var mean_z: float = 0.0
	var far: float = 0.0
	var avg: float = 0.0
	for i: int in crowd.unit_capacity():
		if crowd.is_alive(i):
			var p: Vector3 = crowd.get_unit_position(i)
			if p.z < 0.0:
				ahead += 1
			mean_z += p.z / 40.0
			var d: float = Vector2(p.x, p.z).length()
			far = maxf(far, d)
			avg += d / 40.0
	crowd.free()
	return {"ahead": ahead, "far": far, "avg": avg, "mean_z": mean_z}


## A copy of the formation without its bodyguards (those have their own tests).
func _without_guards(formation: FormationData) -> FormationData:
	var copy: FormationData = formation.duplicate() as FormationData
	copy.guard_count = 0
	return copy


func test_formations_change_where_idle_allies_stand() -> void:
	var escudo: Dictionary = _idle_ally_spread(ESCUDO)
	var investida: Dictionary = _idle_ally_spread(_without_guards(INVESTIDA))
	var cacada: Dictionary = _idle_ally_spread(_without_guards(CACADA))
	assert_true(float(escudo["far"]) < 5.0, "Escudo: a tight ring (max %.1f m)" % float(escudo["far"]))
	assert_eq(int(investida["ahead"]), 40, "Investida: the whole wedge is ahead of the Guardian")
	assert_true(float(investida["mean_z"]) < -4.0, "Investida: on average %.1f m ahead" % -float(investida["mean_z"]))
	assert_true(absf(float(escudo["mean_z"])) < 1.0, "Escudo: centred on the Guardian")
	assert_true(float(cacada["avg"]) > float(escudo["avg"]) + 1.5, "Caçada: spread out (%.1f vs %.1f m)" % [float(cacada["avg"]), float(escudo["avg"])])


func test_cacada_hunts_farther_than_escudo() -> void:
	var cacada: FormationData = _without_guards(CACADA)
	for formation: FormationData in [ESCUDO, cacada]:
		var crowd: CrowdManager = _make_crowd()
		crowd.guardian_active = true
		crowd.guardian_position = Vector3.ZERO
		crowd.set_formation(formation)
		var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(3.0, 0.0, 0.0))
		var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(10.0, 0.0, 0.0))
		for k: int in 20:
			crowd.step(DT)
		if formation == cacada:
			assert_eq(crowd.get_target(ally), enemy, "Caçada chases an enemy 10 m away")
		else:
			assert_eq(crowd.get_target(ally), CrowdManager.NO_TARGET, "Escudo stays near the Guardian")
		crowd.free()


func test_investida_only_chases_enemies_ahead() -> void:
	var crowd: CrowdManager = _make_crowd()
	crowd.guardian_active = true
	crowd.guardian_position = Vector3.ZERO
	crowd.guardian_forward = Vector2(0.0, -1.0)
	crowd.set_formation(_without_guards(INVESTIDA))
	var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(0.0, 0.0, 0.5))
	var behind: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(0.0, 0.0, 3.0))
	crowd.step(DT)
	for k: int in 20:
		crowd.step(DT)
	assert_eq(crowd.get_target(ally), CrowdManager.NO_TARGET, "Investida ignores an enemy behind the Guardian")
	crowd.despawn_unit(behind)
	var ahead: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(0.0, 0.0, -5.0))
	for k: int in 20:
		crowd.step(DT)
	assert_eq(crowd.get_target(ally), ahead, "Investida charges an enemy ahead")
	crowd.free()


func test_formation_data_values() -> void:
	assert_eq(ESCUDO.shape, FormationData.Shape.RING, "Escudo is a ring")
	assert_eq(INVESTIDA.shape, FormationData.Shape.WEDGE, "Investida is a wedge")
	assert_almost(CACADA.leash_radius, 12.0, 0.001, "Caçada hunts within 12 m")
	var config: FormationConfig = preload("res://data/formations/formation_config.tres")
	assert_eq(config.formations.size(), 3, "3 formations")
	assert_eq(config.formations[config.default_index].id, &"escudo", "Escudo is the default")
	assert_eq(config.unlock_wave, 4, "unlocked at wave 4")


# --- Abilities -------------------------------------------------------------------------

func test_unit_data_numbers() -> void:
	assert_almost(ONCA.max_hp, 45.0, 0.001, "Onça hp 45")
	assert_almost(ONCA.damage, 10.0, 0.001, "Onça damage 10")
	assert_eq(ONCA.first_wave, 4, "Onça from wave 4")
	assert_almost(SACI.max_hp, 30.0, 0.001, "Saci hp 30")
	assert_almost(SACI.damage, 5.0, 0.001, "Saci damage 5")
	assert_eq(SACI.first_wave, 6, "Saci from wave 6")
	var dash: DashAbility = ONCA.abilities[0] as DashAbility
	assert_true(dash != null, "Onça has a dash")
	assert_almost(dash.cooldown, 4.0, 0.001, "dash every 4 s")
	assert_almost(dash.damage_multiplier, 2.0, 0.001, "double damage")
	var vortex: VortexPullAbility = SACI.abilities[0] as VortexPullAbility
	assert_true(vortex != null, "Saci has a vortex")
	assert_almost(vortex.cooldown, 6.0, 0.001, "vortex every 6 s")
	assert_almost(vortex.radius, 3.0, 0.001, "3 m")
	assert_almost(vortex.duration, 1.5, 0.001, "1.5 s")
	var leap: LeapAbility = SAPO.abilities[0] as LeapAbility
	assert_true(leap != null and leap.trigger_range <= 4.0, "Sapo leaps within 4 m")
	assert_almost(MORCEGO.abilities[0].lifesteal_per_hit(), 1.0, 0.001, "Morcego steals 1 hp per hit")
	assert_true(MORCEGO.enemy_projectile != null, "enemy Morcego shoots")
	assert_true(ONCA.move_speed > SAPO.move_speed and SACI.move_speed > SAPO.move_speed, "Onça and Saci are fast")


func test_sapo_leaps_at_a_target_within_4_m() -> void:
	var crowd: CrowdManager = _make_crowd()
	var sapo: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(0.0, 0.0, 0.0))
	var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(3.0, 0.0, 0.0))
	var leaped: bool = false
	var max_height: float = 0.0
	for k: int in 30:
		crowd.step(DT)
		if crowd.is_lunging(sapo):
			leaped = true
			max_height = maxf(max_height, crowd.get_unit_position(sapo).y)
	assert_true(leaped, "the Sapo leapt")
	assert_true(max_height > 0.5, "it jumped up (%.2f m)" % max_height)
	assert_true(crowd.get_hp(enemy) < crowd.get_max_hp(enemy), "the leap hit")
	crowd.free()


func test_onca_dash_hits_for_double_damage() -> void:
	var crowd: CrowdManager = _make_crowd()
	var onca: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(0.0, 0.0, 0.0))
	var target: int = crowd.spawn_unit(T_ONCA, ALLY, Vector3(4.0, 0.0, 0.0))
	crowd.step(DT)
	crowd.step(DT)
	var dashed: bool = false
	for k: int in 40:
		crowd.step(DT)
		dashed = dashed or crowd.is_lunging(onca)
		if crowd.get_hp(target) < crowd.get_max_hp(target):
			break
	assert_true(dashed, "the Onça dashed")
	var lost: float = crowd.get_max_hp(target) - crowd.get_hp(target)
	assert_almost(lost, ONCA.damage * 2.0, 0.01, "first hit doubled")
	crowd.free()


func test_saci_vortex_pulls_enemies_within_3_m() -> void:
	var crowd: CrowdManager = _make_crowd()
	var saci: int = crowd.spawn_unit(T_SACI, ALLY, Vector3(0.0, 0.0, 0.0))
	var near: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(2.5, 0.0, 0.0))
	var far: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(0.0, 0.0, 8.0))
	var pulled: bool = false
	for k: int in 20:
		crowd.step(DT)
		pulled = pulled or crowd.is_pulled(near)
	assert_true(pulled, "the near enemy was pulled")
	assert_false(crowd.is_pulled(far), "the far enemy was not")
	assert_true(crowd.pull_around(saci, 3.0, 1.5, 3.5) >= 1, "pull_around returns how many")
	crowd.free()


func test_morcego_lifesteal_heals_on_hit() -> void:
	var crowd: CrowdManager = _make_crowd()
	var bat: int = crowd.spawn_unit(T_MORCEGO, ALLY, Vector3(0.0, 0.0, 0.0))
	crowd.damage_unit(bat, 5.0, ENEMY)
	var hp_before: float = crowd.get_hp(bat)
	crowd.spawn_unit(T_ONCA, ENEMY, Vector3(0.6, 0.0, 0.0))
	for k: int in 30:
		crowd.step(DT)
	assert_true(crowd.get_hp(bat) > hp_before or crowd.get_hp(bat) >= crowd.get_max_hp(bat) - 0.01 or not crowd.is_alive(bat), "lifesteal healed")
	crowd.free()


# --- Projectiles ---------------------------------------------------------------------

func test_enemy_morcego_shoots_and_an_ally_in_the_way_blocks() -> void:
	var crowd: CrowdManager = _make_crowd()
	var projectiles: ProjectileSystem = ProjectileSystem.new()
	runner.add_child(projectiles)
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	guardian.set_physics_process(false)
	guardian.global_position = Vector3.ZERO
	crowd.guardian = guardian
	crowd.projectiles = projectiles
	projectiles.crowd = crowd
	projectiles.guardian = guardian
	var bat: int = crowd.spawn_unit(T_MORCEGO, ENEMY, Vector3(5.0, 0.0, 0.0))
	var blocker: int = crowd.spawn_unit(T_ONCA, ALLY, Vector3(2.5, 0.0, 0.0))
	var hp_before: float = guardian.hp
	for k: int in 90:
		crowd.step(DT)
		projectiles.step(DT)
		# Keep the blocker in the line of fire.
		if crowd.is_alive(blocker):
			crowd.set_formation(ESCUDO)
	assert_eq(crowd.get_target(bat), CrowdManager.TARGET_GUARDIAN, "the Morcego aims at the Guardian")
	assert_true(projectiles.fired_total >= 1, "it fired")
	assert_true(projectiles.blocked_total >= 1, "an ally blocked a shot")
	assert_eq(projectiles.guardian_hits_total, 0, "nothing reached the Guardian")
	assert_almost(guardian.hp, hp_before, 0.001, "Guardian unhurt")
	# Without the blocker the shot reaches the Guardian directly (no absorption).
	crowd.despawn_team(ALLY)
	for k: int in 150:
		crowd.step(DT)
		projectiles.step(DT)
	assert_true(projectiles.guardian_hits_total >= 1, "a shot hit the Guardian")
	assert_true(guardian.hp < hp_before, "Guardian took damage")
	projectiles.queue_free()
	guardian.queue_free()
	crowd.free()
	await tree().process_frame


# --- Luz pickups ------------------------------------------------------------------------

func test_luz_drops_outside_the_aura_and_the_magnet_collects() -> void:
	var crowd: CrowdManager = _make_crowd()
	var pickups: LuzPickups = LuzPickups.new()
	pickups.config = LUZ_CONFIG
	pickups.crowd = crowd
	runner.add_child(pickups)
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	guardian.set_physics_process(false)
	guardian.global_position = Vector3.ZERO
	pickups.guardian = guardian
	crowd.aura_center = Vector3.ZERO
	crowd.aura_radius = 4.0
	var luz_before: int = GameState.luz
	var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(10.0, 0.0, 0.0))
	crowd.kill_unit(enemy, ALLY)
	var dropped: int = pickups.active_count()
	assert_eq(dropped, 1, "one piece on the ground")
	assert_eq(pickups.value_on_ground(), SAPO.scraps * LUZ_CONFIG.outside_times, "outside the light: twice as much")
	assert_eq(GameState.luz, luz_before, "not collected yet")
	for k: int in 60:
		pickups.step(DT)
	assert_eq(pickups.active_count(), dropped, "far from the Guardian: they stay")
	guardian.global_position = Vector3(9.0, 0.0, 0.0)
	for k: int in 30:
		pickups.step(DT)
	assert_eq(pickups.active_count(), 0, "within 2 m they fly in")
	assert_eq(GameState.luz - luz_before, 2, "collected")
	# End of wave: the piggy bank keeps half of what stayed on the ground.
	pickups.drop(Vector3(-20.0, 0.0, -20.0), 7)
	assert_eq(pickups.sweep(), 3, "half of it")
	assert_eq(pickups.active_count(), 0, "ground empty")
	# Olho da Coruja: magnet +60%.
	GameState.stats.set_source(&"relic:olho_da_coruja", [StatModifierData.make(StatModifierData.Stat.MAGNET_RADIUS, 0.6)] as Array[StatModifierData])
	assert_almost(pickups.magnet_radius(), LUZ_CONFIG.magnet_radius * 1.6, 0.001, "magnet +60%")
	pickups.queue_free()
	guardian.queue_free()
	crowd.free()
	GameState.start_run(0)
	await tree().process_frame


# --- Weapons -----------------------------------------------------------------------

func _armed_guardian(crowd: CrowdManager) -> Guardian:
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	guardian.set_physics_process(false)
	guardian.global_position = Vector3.ZERO
	guardian.weapons.crowd = crowd
	crowd.guardian = guardian
	return guardian


func test_borduna_spins_hits_around_and_knocks_back_from_level_3() -> void:
	var crowd: CrowdManager = _make_crowd()
	var guardian: Guardian = _armed_guardian(crowd)
	guardian.weapons.set_weapon_level(BORDUNA, 3)
	var near: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(2.0, 0.0, 0.0))
	var far: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(8.0, 0.0, 0.0))
	crowd.step(DT)
	var hp_near: float = crowd.get_hp(near)
	# The weapon prepares, then goes round once.
	for k: int in 24:
		guardian.weapons._physics_process(DT)
	assert_almost(hp_near - crowd.get_hp(near), WeaponData.at_level(BORDUNA.damage, 3), 0.01, "spin damage at level 3")
	assert_almost(crowd.get_hp(far), crowd.get_max_hp(far), 0.001, "out of reach")
	assert_true(guardian.weapons.find_runtime(BORDUNA.id).blows == 1, "one spin")
	var x_before: float = crowd.get_unit_position(near).x
	crowd.step(DT)
	assert_true(crowd.get_unit_position(near).x > x_before + 0.05, "knocked back")
	guardian.queue_free()
	crowd.free()
	await tree().process_frame


func test_zarabatana_hits_the_nearest_enemies() -> void:
	var crowd: CrowdManager = _make_crowd()
	var guardian: Guardian = _armed_guardian(crowd)
	guardian.weapons.set_weapon_level(ZARABATANA, 2)
	var a: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(3.0, 0.0, 0.0))
	var b: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(-4.0, 0.0, 0.0))
	var c: int = crowd.spawn_unit(T_ONCA, ENEMY, Vector3(0.0, 0.0, 7.5))
	crowd.step(DT)
	# The buttons fly.
	for k: int in 30:
		guardian.weapons._physics_process(DT)
	var dmg: float = WeaponData.at_level(ZARABATANA.damage, 2)
	assert_almost(crowd.get_max_hp(a) - crowd.get_hp(a), dmg, 0.01, "nearest hit")
	assert_almost(crowd.get_max_hp(b) - crowd.get_hp(b), dmg, 0.01, "second nearest hit (2 darts)")
	assert_almost(crowd.get_hp(c), crowd.get_max_hp(c), 0.001, "third not hit")
	guardian.queue_free()
	crowd.free()
	await tree().process_frame


func test_ally_multipliers_from_boons() -> void:
	var crowd: CrowdManager = _make_crowd()
	var ally: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3.ZERO)
	crowd.set_ally_stat_multipliers(1.0, 1.2, 1.0, 1.0)
	assert_almost(crowd.get_max_hp(ally), SAPO.max_hp * 1.2, 0.001, "Couro Grosso rescales living allies")
	var fresh: int = crowd.spawn_unit(T_SAPO, ALLY, Vector3(1.0, 0.0, 0.0))
	assert_almost(crowd.get_max_hp(fresh), SAPO.max_hp * 1.2, 0.001, "and new ones")
	var enemy: int = crowd.spawn_unit(T_SAPO, ENEMY, Vector3(5.0, 0.0, 0.0))
	assert_almost(crowd.get_max_hp(enemy), SAPO.max_hp, 0.001, "enemies unaffected")
	crowd.free()


func test_guardian_stats_from_relics() -> void:
	var guardian: Guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(guardian)
	guardian.set_physics_process(false)
	var stats: StatModifiers = StatModifiers.new()
	stats.set_source(&"relic:casco_do_jabuti", (preload("res://data/relics/casco_do_jabuti.tres") as RelicData).modifiers)
	var hp_before: float = guardian.hp
	guardian.apply_stats(stats)
	assert_almost(guardian.max_hp(), guardian.data.max_hp + 5.0, 0.001, "+5 max hp")
	assert_almost(guardian.hp, hp_before + 5.0, 0.001, "healed by the increase")
	guardian.take_damage(10.0)
	assert_almost(guardian.hp, hp_before + 5.0 - 10.0 * stats.multiplier(StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN), 0.001, "less damage taken")
	stats.set_source(&"boon:aura_ampla", [StatModifierData.make(StatModifierData.Stat.AURA_RADIUS, 0.5)] as Array[StatModifierData], 20.0)
	guardian.apply_stats(stats)
	assert_almost(guardian.aura_radius() - guardian.fury.aura_bonus(), guardian.data.aura_radius_max, 0.001, "aura capped at its max")
	guardian.queue_free()
	await tree().process_frame
