extends UnitTest
## Etapa 8, part 3: relics 7-12 and weapon evolutions.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY

var _crowd: CrowdManager
var _guardian: Guardian
var _ground: GroundEffects
var _actions: ActionSystem
var _triggers: TriggerSystem
var _relics: RelicSystem
var _conversion: ConversionSystem
var _build: RunBuild


func _begin() -> void:
	GameState.start_run(808)
	_crowd = CrowdManager.new()
	_crowd.config = CONFIG
	_crowd.arena_data = ARENA
	_crowd.elite_config = preload("res://data/elite_config.tres")
	_crowd.unit_types = [preload("res://data/units/sapo.tres"), preload("res://data/units/onca.tres")] as Array[UnitData]
	_crowd.setup()
	_guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(_guardian)
	_guardian.set_physics_process(false)
	_guardian.weapons.set_physics_process(false)
	_ground = GroundEffects.new()
	_actions = ActionSystem.new()
	_triggers = TriggerSystem.new()
	_relics = RelicSystem.new()
	_conversion = ConversionSystem.new()
	for node: Node in [_ground, _actions, _triggers, _relics, _conversion]:
		runner.add_child(node)
		node.set_physics_process(false)
	_conversion.setup(_crowd)
	_ground.setup(_crowd, _guardian)
	_actions.setup(_crowd, _guardian, _ground, null)
	_actions.conversion = _conversion
	_triggers.setup(_actions)
	_build = RunBuild.new()
	_relics.setup(_crowd, _triggers, _build)
	_guardian.weapons.crowd = _crowd
	_guardian.weapons.ground_effects = _ground


func _end() -> void:
	for node: Node in [_conversion, _relics, _triggers, _actions, _ground, _guardian, _crowd]:
		node.free()
	GameState.start_run(0)


func _relic(id: String) -> RelicData:
	return load("res://data/relics/%s.tres" % id) as RelicData


func _evolution(id: String) -> EvolutionData:
	return load("res://data/evolutions/%s.tres" % id) as EvolutionData


func test_shop_has_64_relics_and_every_rare_one_costs_something() -> void:
	assert_eq(SHOP.relics.size(), 64, "56 for everybody and 2 for each sock")
	for relic: RelicData in SHOP.relics:
		var costs: bool = relic.cost_in_rule or relic.modifiers.any(func(m: StatModifierData) -> bool: return not StatText.is_good(m.stat, m.value))
		assert_true(costs or relic.rarity == RelicData.Rarity.COMMON, "%s helps and costs" % relic.id)
		assert_eq(relic.copy_limit() > 1, relic.rarity == RelicData.Rarity.COMMON, "%s: only the common ones add up" % relic.id)
	var rarity: Dictionary[StringName, int] = {
		&"fogueira_dos_ancestrais": 1, &"cocar_do_cacique": 1, &"fogo_fatuo": 2,
		&"lua_cheia": 2, &"pacto_com_a_noite": 3, &"coracao_da_mata": 3}
	var seen: Dictionary[StringName, bool] = {}
	for relic: RelicData in SHOP.relics:
		assert_false(seen.has(relic.id), "%s only once" % relic.id)
		seen[relic.id] = true
		assert_true(relic.name_key != &"" and TranslationServer.translate(relic.name_key) != relic.name_key, "%s has a name" % relic.id)
		if rarity.has(relic.id):
			assert_eq(relic.rarity, rarity[relic.id], "rarity of %s" % relic.id)
	for id: StringName in rarity:
		assert_true(seen.has(id), "%s in the shop" % id)


func test_simple_relics_change_the_stats() -> void:
	_begin()
	_build.add_relic(_relic("cocar_do_cacique"))
	assert_almost(GameState.stats.value(StatModifierData.Stat.ALLY_CAP), _relic("cocar_do_cacique").modifiers[0].value, 0.001, "a bigger horde")
	_build.add_relic(_relic("pacto_com_a_noite"))
	assert_almost(GameState.stats.value(StatModifierData.Stat.AURA_RADIUS), 1.5, 0.001, "aura +1.5 m")
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.CREW_POWER), 1.0 + _relic("pacto_com_a_noite").modifiers[1].value, 0.001, "a weaker crew")
	_end()


func test_bonfire_heals_only_the_allies_near_the_guardian() -> void:
	_begin()
	_build.add_relic(_relic("fogueira_dos_ancestrais"))
	var near: int = _crowd.spawn_unit(0, ALLY, Vector3(2.0, 0.0, 0.0))
	var far: int = _crowd.spawn_unit(0, ALLY, Vector3(20.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	_crowd.damage_unit(near, 5.0, ENEMY)
	_crowd.damage_unit(far, 5.0, ENEMY)
	var hurt: float = _crowd.get_hp(near)
	for k: int in 125:
		_triggers.step(DT)
	assert_almost(_crowd.get_hp(near), hurt + 2.0, 0.01, "+1 per second near the fire")
	assert_almost(_crowd.get_hp(far), _crowd.get_max_hp(far) - 5.0, 0.01, "nothing far away")
	_end()


func test_will_o_the_wisp_burns_who_killed_the_ally() -> void:
	_begin()
	_build.add_relic(_relic("fogo_fatuo"))
	var ally: int = _crowd.spawn_unit(0, ALLY, Vector3(5.0, 0.0, 0.0))
	var enemy: int = _crowd.spawn_unit(0, ENEMY, Vector3(6.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	var before: float = _crowd.get_hp(enemy)
	_crowd.kill_unit(ally, ENEMY)
	_crowd._flush_kills()
	assert_true(not _crowd.is_alive(enemy) or _crowd.get_hp(enemy) < before, "the enemy next to it burns")
	_end()


func test_full_moon_grows_the_horde_for_5_seconds() -> void:
	_begin()
	_build.add_relic(_relic("lua_cheia"))
	var ally: int = _crowd.spawn_unit(0, ALLY, Vector3(3.0, 0.0, 0.0))
	var small: float = _crowd._level_scale(ally)
	for k: int in 60 * 29:
		_triggers.step(DT)
	assert_false(_actions.is_timed_active(&"lua_cheia"), "not before 30 s")
	for k: int in 90:
		_triggers.step(DT)
		_actions.step(DT)
		_crowd.step(DT)
	assert_true(_actions.is_timed_active(&"lua_cheia"), "the moon is up")
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_DAMAGE), 1.5, 0.001, "+50% damage")
	assert_almost(_crowd._level_scale(ally) / small, 1.5, 0.01, "50% bigger")
	for k: int in 60 * 6:
		_actions.step(DT)
		_crowd.step(DT)
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_DAMAGE), 1.0, 0.001, "over after 5 s")
	assert_almost(_crowd._level_scale(ally) / small, 1.0, 0.01, "back to its size")
	_end()


func test_heart_of_the_woods_needs_100_force_and_enemies() -> void:
	_begin()
	_build.add_relic(_relic("coracao_da_mata"))
	for k: int in 12:
		_crowd.spawn_unit(0, ENEMY, Vector3(4.0 + float(k) * 0.3, 0.0, 2.0))
	_crowd.rebuild_grid()
	_triggers.step(21.0)
	assert_eq(_conversion.pending_waves(), 0, "nothing below 100 of Force")
	_crowd.legion_force = 100
	_triggers.step(DT)
	assert_eq(_conversion.pending_waves(), 1, "a free wave at 100 of Force")
	_conversion.process_queue()
	assert_true(_crowd.ally_count >= 10, "the enemies around the Guardian join")
	_triggers.step(19.0)
	assert_eq(_conversion.pending_waves(), 0, "then once every 20 s")
	_end()


func test_evolution_needs_the_last_level_and_the_relic() -> void:
	_begin()
	var evolution: EvolutionData = _evolution("canto_do_uirapuru")
	var weapon: OwnedWeapon = _build.add_weapon(evolution.weapon, 3)
	_build.add_relic(evolution.relic)
	assert_true(CardDraw.evolutions(LEVEL_UP, _build).is_empty(), "level 3 is not enough")
	weapon.level = 4
	assert_eq(CardDraw.evolutions(LEVEL_UP, _build).size(), 1, "level 4 with the relic")
	var other: RunBuild = RunBuild.new()
	other.add_weapon(evolution.weapon, 4)
	assert_true(CardDraw.evolutions(LEVEL_UP, other).is_empty(), "level 4 without the relic")
	for s: int in 20:
		GameState.start_run(s)
		var cards: Array[LevelUpCard] = CardDraw.draw(LEVEL_UP, _build, GameState.rng_cards)
		var golden: int = 0
		for card: LevelUpCard in cards:
			golden += 1 if card.kind == LevelUpCard.Kind.EVOLUTION else 0
		assert_eq(golden, 1, "always one golden card")
		assert_eq(cards.size(), 3, "still three cards")
	assert_true(_build.evolve(evolution), "evolves")
	assert_false(_build.evolve(evolution), "only once")
	assert_eq(_build.weapons.size(), 1, "same slot")
	for card: LevelUpCard in CardDraw.candidates(LEVEL_UP, _build):
		assert_true(card.item_id() != evolution.weapon.id, "the old weapon is never offered again")
	_end()


func test_level_up_system_swaps_the_weapon() -> void:
	_begin()
	var system: LevelUpSystem = LevelUpSystem.new()
	system.config = LEVEL_UP
	system.xp_config = preload("res://data/xp_config.tres")
	runner.add_child(system)
	var evolution: EvolutionData = _evolution("dardo_da_coruja")
	system.setup(_guardian.weapons, _crowd, evolution.weapon)
	system.build.weapons[0].level = evolution.weapon.max_level
	system.build.add_relic(evolution.relic)
	var seen: Array[StringName] = []
	var on_evolved: Callable = func(weapon_id: StringName, evolution_id: StringName) -> void:
		seen.append(weapon_id)
		seen.append(evolution_id)
	EventBus.weapon_evolved.connect(on_evolved)
	system.add_xp(system.xp_to_next())
	var at: int = -1
	for k: int in system.cards.size():
		if system.cards[k].kind == LevelUpCard.Kind.EVOLUTION:
			at = k
	assert_true(at >= 0, "golden card on the next level-up")
	system.choose(at)
	EventBus.weapon_evolved.disconnect(on_evolved)
	assert_eq(seen, [&"zarabatana", &"dardo_da_coruja"] as Array[StringName], "weapon_evolved signal")
	assert_eq(_guardian.weapons.weapon_level(&"zarabatana"), 0, "the old weapon is gone")
	assert_eq(_guardian.weapons.weapon_level(&"dardo_da_coruja"), 1, "the new one fires")
	system.free()
	_end()


func _evolved(id: String) -> WeaponRuntime:
	_guardian.weapons.clear_weapons()
	var evolution: EvolutionData = _evolution(id)
	_guardian.weapons.set_weapon_level(evolution.evolved, 1)
	return _guardian.weapons.find_runtime(evolution.evolved.id)


func test_song_converts_weak_stunned_enemies() -> void:
	_begin()
	var song: PulseWeaponRuntime = _evolved("canto_do_uirapuru") as PulseWeaponRuntime
	var weak: int = _crowd.spawn_unit(1, ENEMY, Vector3(3.0, 0.0, 0.0))
	var strong: int = _crowd.spawn_unit(1, ENEMY, Vector3(-3.0, 0.0, 0.0), 3)
	var far: int = _crowd.spawn_unit(1, ENEMY, Vector3(15.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	_crowd.damage_unit(weak, _crowd.get_max_hp(weak) * 0.75, ALLY)
	_crowd.damage_unit(far, _crowd.get_max_hp(far) * 0.75, ALLY)
	song.tick(DT, _guardian.weapons)
	assert_eq(_crowd.get_team(weak), ALLY, "below 30%: joins")
	assert_eq(_crowd.get_team(strong), ENEMY, "healthy: only stunned")
	assert_true(_crowd.status_left(strong, CrowdManager.Status.STUN) > 0.0, "stunned")
	assert_eq(_crowd.get_team(far), ENEMY, "outside the song")
	# Beaten down while still stunned: joins too.
	_crowd.damage_unit(strong, _crowd.get_max_hp(strong) * 0.75, ALLY)
	for k: int in 20:
		song.tick(DT, _guardian.weapons)
	assert_eq(_crowd.get_team(strong), ALLY, "weakened during the stun")
	_end()


func test_werewolf_drum_reaches_the_whole_horde() -> void:
	_begin()
	var drum: WeaponRuntime = _evolved("tambor_do_lobisomem")
	var far: int = _crowd.spawn_unit(0, ALLY, Vector3(25.0, 0.0, 25.0))
	_crowd.rebuild_grid()
	drum.tick(DT, _guardian.weapons)
	assert_almost(_crowd.damage_buff(far), (_evolution("tambor_do_lobisomem").evolved as PulseWeaponData).ally_damage[0], 0.001, "more damage across the arena")
	assert_true(_crowd.horde_lifesteal() > 0.0, "and lifesteal")
	_crowd.damage_unit(far, 5.0, ENEMY)
	var hurt: float = _crowd.get_hp(far)
	_crowd.spawn_unit(0, ENEMY, Vector3(25.5, 0.0, 25.0))
	for k: int in 90:
		_crowd.step(DT)
		if _crowd.get_hp(far) > hurt:
			break
	assert_true(_crowd.get_hp(far) > hurt, "hits heal the allies")
	_end()


func test_net_drags_everybody_into_the_aura() -> void:
	_begin()
	var net: WeaponRuntime = _evolved("rede_da_iara")
	var caught: Array[int] = []
	for k: int in 12:
		var angle: float = TAU * float(k) / 12.0
		caught.append(_crowd.spawn_unit(0, ENEMY, Vector3(cos(angle) * 10.0, 0.0, sin(angle) * 10.0)))
	_crowd.rebuild_grid()
	net.tick(DT, _guardian.weapons)
	for k: int in 75:
		_crowd.step(DT)
	for j: int in caught:
		if not _crowd.is_alive(j):
			continue
		var p: Vector3 = _crowd.get_unit_position(j)
		assert_true(Vector2(p.x, p.z).length() <= _guardian.aura_radius() + 0.2, "inside the aura (%.1f m)" % Vector2(p.x, p.z).length())
	_end()


func test_fire_serpent_hunts_enemies() -> void:
	_begin()
	var serpent: SerpentWeaponRuntime = _evolved("trilha_do_boitata") as SerpentWeaponRuntime
	var prey: int = _crowd.spawn_unit(1, ENEMY, Vector3(9.0, 0.0, 4.0))
	_crowd.rebuild_grid()
	var before: float = _crowd.get_hp(prey)
	for k: int in 240:
		_crowd.rebuild_grid()
		serpent.tick(DT, _guardian.weapons)
		_ground.step(DT)
		if not _crowd.is_alive(prey) or _crowd.get_team(prey) == ALLY:
			break
	assert_true(serpent.zones > 5, "leaves fire behind")
	assert_true(not _crowd.is_alive(prey) or _crowd.get_team(prey) == ALLY or _crowd.get_hp(prey) < before, "burns an enemy far from the Guardian")
	_end()


func test_owl_dart_ricochets_between_3_enemies() -> void:
	_begin()
	var dart: DartWeaponRuntime = _evolved("dardo_da_coruja") as DartWeaponRuntime
	var hit: Array[int] = []
	for k: int in 3:
		hit.append(_crowd.spawn_unit(1, ENEMY, Vector3(5.0 + float(k) * 3.0, 0.0, 0.0)))
	_crowd.rebuild_grid()
	for k: int in 60:
		_guardian.weapons._physics_process(DT)
	assert_true(dart.jumps >= 2, "jumps twice")
	for j: int in hit:
		assert_true(not _crowd.is_alive(j) or _crowd.get_team(j) == ALLY or _crowd.get_hp(j) < _crowd.get_max_hp(j), "all three hurt")
	_end()
