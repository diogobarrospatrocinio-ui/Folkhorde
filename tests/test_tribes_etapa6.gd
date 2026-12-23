extends UnitTest
## Etapa 6, blocks 2-5: tribe thresholds (with Treinar and Elo da Tribo), triggers, the
## Oferenda, trigger relics and Treinar in the shop.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const ELITE: EliteConfig = preload("res://data/elite_config.tres")
const TRIBES: TribeConfig = preload("res://data/tribes/tribe_config.tres")
const OFFERINGS: OfferingConfig = preload("res://data/offerings/offering_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const GORRO: RelicData = preload("res://data/relics/gorro_do_saci.tres")
const PENA: RelicData = preload("res://data/relics/pena_do_uirapuru.tres")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const FAR: Vector3 = Vector3(20.0, 0.0, 0.0)

## Order of the types in the crowd.
const T_SAPO: int = 0
const T_MORCEGO: int = 1
const T_ONCA: int = 2
const T_SACI: int = 3
const T_CURUPIRA: int = 4
const T_MULA: int = 5


class Kit:
	extends RefCounted
	var crowd: CrowdManager
	var ground: GroundEffects
	var actions: ActionSystem
	var triggers: TriggerSystem
	var tribes: TribeSystem
	var relics: RelicSystem
	var build: RunBuild

	func done() -> void:
		for node: Node in [relics, tribes, triggers, actions, ground, crowd]:
			node.free()

	func tick(seconds: float) -> void:
		for k: int in roundi(seconds * 60.0):
			crowd.step(DT)
			ground.step(DT)
			actions.step(DT)
			triggers.step(DT)


func _kit() -> Kit:
	GameState.start_run(606)
	var kit: Kit = Kit.new()
	kit.build = RunBuild.new()
	kit.crowd = CrowdManager.new()
	kit.crowd.config = CONFIG
	kit.crowd.arena_data = ARENA
	kit.crowd.elite_config = ELITE
	var types: Array[UnitData] = []
	for id: String in ["sapo", "morcego", "onca", "saci", "curupira", "mula"]:
		types.append(load("res://data/units/%s.tres" % id) as UnitData)
	kit.crowd.unit_types = types
	kit.crowd.setup()
	kit.crowd.set_ally_cap(120)
	kit.ground = GroundEffects.new()
	kit.actions = ActionSystem.new()
	kit.triggers = TriggerSystem.new()
	kit.tribes = TribeSystem.new()
	kit.tribes.config = TRIBES
	kit.relics = RelicSystem.new()
	for node: Node in [kit.ground, kit.actions, kit.triggers, kit.tribes, kit.relics]:
		runner.add_child(node)
		node.set_physics_process(false)
		node.set_process(false)
	kit.ground.setup(kit.crowd, null)
	kit.actions.setup(kit.crowd, null, kit.ground, null)
	kit.triggers.setup(kit.actions)
	kit.tribes.setup(kit.crowd, kit.triggers, kit.build)
	kit.relics.setup(kit.crowd, kit.triggers, kit.build)
	return kit


func _allies(kit: Kit, type_index: int, count: int, level: int = 1) -> void:
	for k: int in count:
		kit.crowd.spawn_unit(type_index, ALLY, Vector3(-20.0 + float(k % 10), 0.0, 10.0 + float(int(float(k) / 10.0))), level)


func test_every_tribe_has_three_tiers_at_3_9_27() -> void:
	assert_eq(TRIBES.bonuses.size(), 6, "six tribes")
	for bonus: TribeBonusData in TRIBES.bonuses:
		assert_eq(bonus.tiers.size(), 3, "%s tiers" % bonus.unit.id)
		assert_eq([bonus.tiers[0].threshold, bonus.tiers[1].threshold, bonus.tiers[2].threshold], [3, 9, 27], "%s thresholds" % bonus.unit.id)
		for tier: TribeTierData in bonus.tiers:
			assert_true(not tier.modifiers.is_empty() or not tier.triggers.is_empty(), "%s %d does something" % [bonus.unit.id, tier.threshold])
	assert_eq(TRIBES.training.force_per_level, 3, "Treinar = +3 of Force")
	assert_eq(TRIBES.training.first_shop, 3, "Treinar from the third shop")


func test_thresholds_with_levels_training_and_elo() -> void:
	var kit: Kit = _kit()
	_allies(kit, T_SAPO, 2)
	kit.tribes.update()
	assert_eq(kit.tribes.tier_of(&"sapo"), 0, "2 of Force: nothing")
	_allies(kit, T_SAPO, 1)
	kit.tribes.update()
	assert_eq(kit.tribes.tier_of(&"sapo"), 1, "3 of Force")
	_allies(kit, T_SAPO, 1, 2)
	kit.tribes.update()
	assert_eq(kit.tribes.effective_force(&"sapo"), 6, "a level 2 counts 3")
	kit.build.add_training(&"sapo")
	kit.tribes.update()
	assert_eq(kit.tribes.tier_of(&"sapo"), 2, "6 + 3 (Treinar) = 9")
	assert_eq(kit.tribes.tier_of(&"onca"), 0, "Treinar only counts for its own tribe")
	# Elo da Tribo: +1 for every tribe on the field, nothing for the absent ones.
	_allies(kit, T_ONCA, 2)
	GameState.stats.set_source(&"boon:elo_da_tribo", (load("res://data/boons/elo_da_tribo.tres") as BoonData).modifiers_per_level, 1.0)
	kit.build.add_training(&"mula")
	kit.tribes.update()
	assert_eq(kit.tribes.tier_of(&"onca"), 1, "2 + 1 (Elo) = 3")
	assert_eq(kit.tribes.effective_force(&"mula"), 0, "no Mula on the field: training alone gives nothing")
	kit.done()


func test_tribe_stats_reach_the_crowd() -> void:
	var kit: Kit = _kit()
	_allies(kit, T_SAPO, 3)
	kit.tribes.update()
	assert_almost(kit.crowd.get_max_hp(0), kit.crowd.unit_types[T_SAPO].max_hp * 1.2, 0.01, "+20% hp on the living Sapos")
	_allies(kit, T_ONCA, 9)
	kit.tribes.update()
	assert_almost(kit.crowd.type_stat(T_ONCA, UnitStatModifierData.Stat.DAMAGE), 0.15, 0.001, "Onças +15% damage")
	var pounce: AbilityData = kit.crowd.unit_types[T_ONCA].abilities[0]
	assert_almost(pounce.cooldown * (1.0 + kit.crowd.type_stat(T_ONCA, UnitStatModifierData.Stat.ABILITY_COOLDOWN)), 2.5, 0.001, "pounce every 2.5 s")
	# Losing the units removes the bonus.
	for i: int in 3:
		kit.crowd.despawn_unit(i)
	kit.tribes.update()
	assert_eq(kit.tribes.tier_of(&"sapo"), 0, "bonus gone with the tribe")
	kit.done()


func test_hud_only_speaks_close_to_a_threshold() -> void:
	var kit: Kit = _kit()
	GameState.wave = 2
	_allies(kit, T_SAPO, 5)
	kit.tribes.update()
	kit.tribes._reached_left = 0.0
	assert_eq(kit.tribes.hud_lines().size(), 0, "5 of 9 is still far")
	_allies(kit, T_SAPO, 1)
	assert_eq(kit.tribes.hud_lines().size(), 1, "6 of 9 is close")
	assert_true(kit.tribes.hud_lines()[0].contains("6/9"), kit.tribes.hud_lines()[0])
	kit.done()


func test_sapos_explode_and_half_come_back_as_tadpoles() -> void:
	var kit: Kit = _kit()
	_allies(kit, T_SAPO, 27)
	kit.tribes.update()
	assert_eq(kit.tribes.tier_of(&"sapo"), 3, "27 of Force")
	var enemy: int = kit.crowd.spawn_unit(T_MULA, ENEMY, kit.crowd.get_unit_position(0) + Vector3(1.5, 0.0, 0.0))
	kit.crowd.rebuild_grid()
	kit.crowd.kill_unit(0, ENEMY)
	assert_true(kit.crowd.get_hp(enemy) < kit.crowd.get_max_hp(enemy), "the acid burst hurt the enemy")
	assert_eq(kit.crowd.ally_count, 26, "the first one does not come back (1 in 2)")
	kit.crowd.kill_unit(1, ENEMY)
	assert_eq(kit.crowd.ally_count, 26, "the second one comes back as a tadpole")
	var tadpole: int = -1
	for i: int in kit.crowd.unit_capacity():
		if kit.crowd.is_minion(i):
			tadpole = i
	assert_true(tadpole >= 0, "a tadpole exists")
	assert_true(kit.crowd.get_size_multiplier(tadpole) < 1.0, "smaller")
	var before: int = kit.crowd.ally_count
	kit.crowd.kill_unit(tadpole, ENEMY)
	kit.crowd.kill_unit(2, ENEMY)
	assert_eq(kit.crowd.ally_count, before - 2, "a dead tadpole does not count for the next one")
	kit.done()


func test_bat_flock_and_mule_gallop_are_timed() -> void:
	var kit: Kit = _kit()
	_allies(kit, T_MORCEGO, 27)
	_allies(kit, T_MULA, 27)
	var enemy: int = kit.crowd.spawn_unit(T_MULA, ENEMY, Vector3(6.0, 0.0, 0.0))
	kit.crowd.apply_status(enemy, CrowdManager.Status.STUN, 60.0)
	kit.crowd.step(DT)
	kit.tribes.update()
	for k: int in roundi(9.8 * 60.0):
		kit.triggers.step(DT)
	assert_eq(kit.actions.sweeps_total, 0, "not before 10 s")
	for k: int in 20:
		kit.triggers.step(DT)
	assert_eq(kit.actions.sweeps_total, 1, "one flock at 10 s")
	assert_true(kit.crowd.charge_all(T_MULA, Vector2.RIGHT) > 0, "the Mulas can gallop together")
	kit.done()


func test_vortices_close_together_become_a_tornado() -> void:
	var kit: Kit = _kit()
	_allies(kit, T_SACI, 27)
	kit.tribes.update()
	kit.crowd.pull_around(0, 3.0, 1.0, 5.0)
	kit.crowd.pull_around(1, 3.0, 1.0, 5.0)
	kit.crowd.step(DT)
	assert_eq(kit.actions.tornados_total, 1, "two vortices merged")
	kit.done()


func test_offering_picks_the_most_numerous_and_costs_10() -> void:
	var kit: Kit = _kit()
	_allies(kit, T_SAPO, 12)
	_allies(kit, T_ONCA, 5, 2)
	assert_eq(kit.crowd.most_numerous_type(), T_ONCA, "counted in Force: 5 x 3 > 12 x 1")
	var places: PackedVector3Array = PackedVector3Array()
	var before: int = kit.crowd.legion_force
	assert_eq(kit.crowd.sacrifice_force(T_ONCA, 10, places), 10, "10 of Force")
	assert_eq(kit.crowd.legion_force, before - 10, "exactly 10, with change")
	assert_eq(kit.crowd.legion_force_of_type(T_ONCA), 5, "15 - 10")
	# The level with more bodies goes first.
	_allies(kit, T_SACI, 9)
	_allies(kit, T_SACI, 2, 3)
	kit.crowd.sacrifice_force(T_SACI, 5, places)
	assert_eq(kit.crowd.count_allies(T_SACI, 1), 4, "five level 1 went")
	assert_eq(kit.crowd.count_allies(T_SACI, 3), 2, "veterans kept")
	# Not enough: nothing happens.
	assert_eq(kit.crowd.sacrifice_force(T_MULA, 10, places), 0, "no Mulas")
	kit.done()


func test_offering_system_cooldown_and_every_effect_runs() -> void:
	var kit: Kit = _kit()
	assert_eq(OFFERINGS.offerings.size(), 6, "one per tribe")
	assert_eq(OFFERINGS.force_cost, 10, "10 of Force")
	assert_almost(OFFERINGS.cooldown, 25.0, 0.001, "25 s")
	assert_eq(OFFERINGS.unlock_wave, 6, "wave 6")
	for offering: OfferingData in OFFERINGS.offerings:
		var enemies: Array[int] = []
		for k: int in 12:
			enemies.append(kit.crowd.spawn_unit(T_MULA, ENEMY, Vector3(3.0 + float(k % 4), 0.0, float(k) - 6.0)))
		kit.crowd.step(DT)
		assert_true(offering.action.run(kit.actions, Vector3.ZERO, offering.unit.id), "%s runs" % offering.unit.id)
		kit.tick(4.5)
		var hurt: int = 0
		for j: int in enemies:
			if not kit.crowd.is_alive(j) or kit.crowd.get_team(j) != ENEMY or kit.crowd.get_hp(j) < kit.crowd.get_max_hp(j):
				hurt += 1
		assert_true(hurt >= 3, "%s hits hard (%d of 12)" % [offering.unit.id, hurt])
		kit.crowd.despawn_team(ENEMY)
		kit.actions.clear()
		kit.ground.clear()
	kit.done()


func test_gorro_do_saci_converts_1_in_5_outside_the_aura() -> void:
	var kit: Kit = _kit()
	kit.build.add_relic(GORRO)
	watch_signals_converted.clear()
	EventBus.unit_converted.connect(_note_conversion)
	for k: int in 10:
		var i: int = kit.crowd.spawn_unit(T_SAPO, ENEMY, FAR + Vector3(0.0, 0.0, float(k)))
		kit.crowd.kill_unit(i, ALLY)
	EventBus.unit_converted.disconnect(_note_conversion)
	assert_eq(watch_signals_converted.size(), 2, "2 of 10 kills outside")
	for source: StringName in watch_signals_converted:
		assert_eq(source, &"relic", "source relic")
	assert_eq(kit.crowd.ally_count, 2, "they joined the horde")
	kit.done()


var watch_signals_converted: Array[StringName] = []


func _note_conversion(_unit_type: StringName, _position: Vector3, source: StringName) -> void:
	watch_signals_converted.append(source)


func test_relic_modifiers_and_condition() -> void:
	var kit: Kit = _kit()
	kit.build.add_relic(PENA)
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ABILITY_COOLDOWN), 0.8, 0.001, "abilities recharge 20% faster")
	var conditional: RelicData = RelicData.new()
	conditional.id = &"test_big_horde"
	conditional.while_force_at_least = 5
	conditional.modifiers = [StatModifierData.make(StatModifierData.Stat.ALLY_DAMAGE, 0.5)] as Array[StatModifierData]
	kit.build.add_relic(conditional)
	kit.relics.update_conditions()
	assert_almost(GameState.stats.value(StatModifierData.Stat.ALLY_DAMAGE), 0.0, 0.001, "small horde: off")
	_allies(kit, T_SAPO, 5)
	kit.relics.update_conditions()
	assert_almost(GameState.stats.value(StatModifierData.Stat.ALLY_DAMAGE), 0.5, 0.001, "5 of Force: on")
	kit.crowd.despawn_unit(0)
	kit.relics.update_conditions()
	assert_almost(GameState.stats.value(StatModifierData.Stat.ALLY_DAMAGE), 0.0, 0.001, "off again")
	kit.done()


func test_trigger_kinds() -> void:
	var kit: Kit = _kit()
	var ring: AreaDamageAction = AreaDamageAction.new()
	for when: TriggerEffectData.When in [TriggerEffectData.When.ENEMY_KILLED, TriggerEffectData.When.ALLY_DIED, TriggerEffectData.When.UNIT_CONVERTED]:
		var trigger: TriggerEffectData = TriggerEffectData.new()
		trigger.when = when
		trigger.action = ring
		kit.triggers.set_source(StringName("test%d" % when), [trigger] as Array[TriggerEffectData])
	EventBus.enemy_killed.emit(&"sapo", FAR, true)
	assert_eq(kit.triggers.fired.get(&"test0", 0), 1, "on kill")
	EventBus.ally_died.emit(&"sapo", FAR)
	assert_eq(kit.triggers.fired.get(&"test2", 0), 1, "on ally death")
	EventBus.unit_converted.emit(&"sapo", FAR, &"aura")
	assert_eq(kit.triggers.fired.get(&"test3", 0), 1, "on conversion")
	kit.done()


func test_training_only_from_the_third_shop() -> void:
	GameState.start_run(9)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	for next_wave: int in range(2, 12):
		var trains: int = 0
		for k: int in 25:
			shop.offers.clear()
			shop.open_shop(next_wave, RunBuild.new())
			for offer: ShopOffer in shop.offers:
				if offer is TrainingOffer:
					trains += 1
		if next_wave - 1 < 3:
			assert_eq(trains, 0, "shop %d has no Treinar" % (next_wave - 1))
		else:
			assert_true(trains > 0, "shop %d can have Treinar" % (next_wave - 1))
	shop.free()


func test_blessing_of_fusion_chance() -> void:
	var kit: Kit = _kit()
	kit.crowd.convert_level2_chance = 1.0
	var i: int = kit.crowd.spawn_unit(T_SAPO, ENEMY, Vector3.ZERO)
	kit.crowd.convert_unit(i)
	assert_eq(kit.crowd.get_level(i), 2, "joins at level 2")
	assert_almost(kit.crowd.get_max_hp(i), kit.crowd.unit_types[T_SAPO].max_hp * 2.5, 0.01, "with level 2 hp")
	assert_eq(kit.crowd.legion_force, 3, "worth 3")
	kit.done()
