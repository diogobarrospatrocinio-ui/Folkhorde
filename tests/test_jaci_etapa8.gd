extends UnitTest
## Etapa 8, Jaci: the Arco da Lua, the Chamado, her passive and the choice of guardian.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const JACI: GuardianData = preload("res://data/guardians/jaci.tres")
const IBERE: GuardianData = preload("res://data/guardians/ibere.tres")
const BOW: ArrowWeaponData = preload("res://data/weapons/arco_da_lua.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY

var _crowd: CrowdManager
var _guardian: Guardian


func _begin() -> void:
	GameState.start_run(88)
	_crowd = CrowdManager.new()
	_crowd.config = CONFIG
	_crowd.arena_data = ARENA
	_crowd.unit_types = [preload("res://data/units/sapo.tres"), preload("res://data/units/mula.tres")] as Array[UnitData]
	_crowd.setup()
	_guardian = GUARDIAN_SCENE.instantiate() as Guardian
	_guardian.data = JACI
	runner.add_child(_guardian)
	_guardian.set_physics_process(false)
	_guardian.weapons.set_physics_process(false)
	_guardian.weapons.crowd = _crowd


func _end() -> void:
	_guardian.free()
	_crowd.free()


func _bow(level: int) -> ArrowWeaponRuntime:
	_guardian.weapons.clear_weapons()
	_guardian.weapons.set_weapon_level(BOW, level)
	return _guardian.weapons.find_runtime(BOW.id) as ArrowWeaponRuntime


func test_her_numbers_are_the_design_ones() -> void:
	assert_eq(JACI.starting_weapons[0], BOW, "the Arco da Lua is her first choice")
	assert_eq([JACI.starting_weapons.size(), IBERE.starting_weapons.size()], [3, 3], "3 first weapons each")
	assert_true(JACI.weapon_slots > IBERE.weapon_slots and JACI.ally_cap_base < IBERE.ally_cap_base, "more weapons, a smaller horde")
	assert_almost(WeaponData.at_level(BOW.damage, 1), 10.0, 0.001, "10 of damage")
	assert_almost(WeaponData.at_level(BOW.interval, 1), 1.0, 0.001, "one per second")
	assert_almost(WeaponData.at_level(BOW.pierce, 1), 4.0, 0.001, "goes through 4")
	assert_almost(JACI.ability.cooldown, 12.0, 0.001, "Chamado every 12 s")
	assert_eq(JACI.passive_modifiers.size(), 1, "one passive")
	assert_eq(JACI.passive_modifiers[0].stat, StatModifierData.Stat.WEAPON_SPEED, "her weapons are faster")
	assert_almost(JACI.passive_modifiers[0].value, 0.15, 0.001, "+15%")
	assert_true(JACI.mesh != null and JACI.mesh != IBERE.mesh, "her own model")


func test_an_arrow_goes_through_four_enemies() -> void:
	_begin()
	var line: PackedInt32Array = PackedInt32Array()
	for k: int in 6:
		line.append(_crowd.spawn_unit(1, ENEMY, Vector3(2.0 + 1.4 * float(k), 0.0, 0.0)))
	var aside: int = _crowd.spawn_unit(1, ENEMY, Vector3(0.0, 0.0, 6.0))
	_crowd.rebuild_grid()
	var bow: ArrowWeaponRuntime = _bow(1)
	bow.tick(DT, _guardian.weapons)
	assert_eq(bow.last_hits, 4, "4 enemies")
	for k: int in 6:
		var lost: float = _crowd.get_max_hp(line[k]) - _crowd.get_hp(line[k])
		assert_almost(lost, 10.0 if k < 4 else 0.0, 0.01, "enemy %d of the line" % (k + 1))
	assert_almost(_crowd.get_hp(aside), _crowd.get_max_hp(aside), 0.01, "the one aside is not hit")
	bow.tick(0.5, _guardian.weapons)
	assert_almost(_crowd.get_max_hp(line[0]) - _crowd.get_hp(line[0]), 10.0, 0.01, "still recharging")
	bow.tick(0.6, _guardian.weapons)
	assert_almost(_crowd.get_max_hp(line[0]) - _crowd.get_hp(line[0]), 20.0, 0.01, "one arrow per second")
	_end()


func test_the_levels_of_the_bow_are_better() -> void:
	for level: int in range(1, 4):
		for table: PackedFloat32Array in [BOW.arrows, BOW.pierce, BOW.damage]:
			assert_true(table[level] >= table[level - 1], "level %d is not worse" % (level + 1))
		assert_true(BOW.arrows[level] + BOW.pierce[level] + BOW.damage[level] > BOW.arrows[level - 1] + BOW.pierce[level - 1] + BOW.damage[level - 1], "level %d is better" % (level + 1))


func test_the_bow_is_hers_alone() -> void:
	var shop: ShopSystem = ShopSystem.new()
	shop.config = load("res://data/shop_config.tres") as ShopConfig
	assert_false(shop.config.weapons.has(BOW), "not in the general list")
	shop.build = RunBuild.new()
	shop.guardian_weapons = IBERE.starting_weapons
	assert_false(_sells_bow(shop), "never offered to Iberê")
	shop.guardian_weapons = JACI.starting_weapons
	assert_true(_sells_bow(shop), "on sale for Jaci")
	shop.free()


func _sells_bow(shop: ShopSystem) -> bool:
	return shop._weapon_pool([]).any(func(offer: ShopOffer) -> bool: return (offer as WeaponOffer).weapon == BOW)


func test_the_call_sends_the_horde_ahead_and_hits_on_arrival() -> void:
	_begin()
	var ground: GroundEffects = GroundEffects.new()
	runner.add_child(ground)
	ground.set_physics_process(false)
	ground.setup(_crowd, _guardian)
	var actions: ActionSystem = ActionSystem.new()
	runner.add_child(actions)
	actions.set_physics_process(false)
	actions.setup(_crowd, _guardian, ground, null)
	var ability: GuardianAbility = GuardianAbility.new()
	runner.add_child(ability)
	ability.set_physics_process(false)
	ability.setup(_guardian, _crowd, ground)
	ability.actions = actions
	_crowd.guardian_forward = Vector2(1.0, 0.0)
	var allies: PackedInt32Array = PackedInt32Array()
	for k: int in 20:
		allies.append(_crowd.spawn_unit(0, ALLY, Vector3(-2.0, 0.0, -3.0 + 0.3 * float(k))))
	var enemy: int = _crowd.spawn_unit(1, ENEMY, Vector3(9.5, 0.0, 0.0))
	var before: float = _crowd.get_hp(enemy)
	assert_true(ability.use(), "used")
	assert_almost(ability.target.x, JACI.ability.get("distance") as float, 0.01, "ahead of her")
	assert_true(_crowd.is_rallying(), "the horde is rushing")
	var ticks: int = ceili(JACI.ability.duration / DT) + 1
	for k: int in ticks:
		_crowd.step(DT)
		ability.step(DT)
	var ahead: float = 0.0
	for index: int in allies:
		ahead += _crowd.get_unit_position(index).x / float(allies.size())
	assert_true(ahead > 2.5, "the horde went ahead (%.1f m)" % ahead)
	assert_true(ability.last_hits >= 1, "the arrival hits")
	assert_true(_crowd.get_hp(enemy) < before, "damage around the place")
	for k: int in 5:
		_crowd.step(DT)
	assert_false(_crowd.is_rallying(), "then they fight as usual")
	assert_false(ability.is_ready(), "recharging")
	ability.free()
	actions.free()
	ground.free()
	_end()


func test_the_call_never_leaves_the_arena() -> void:
	_begin()
	var ability: GuardianAbility = GuardianAbility.new()
	ability.setup(_guardian, _crowd, null)
	_guardian.global_position = Vector3(ARENA.size * 0.5 - 1.0, 0.0, 0.0)
	_crowd.guardian_forward = Vector2(1.0, 0.0)
	assert_true(ability.place_ahead(6.5).x < ARENA.size * 0.5, "inside")
	ability.free()
	_end()


func test_title_offers_both_and_both_are_free() -> void:
	SaveSystem.reset_progress()
	var title: TitleScreen = (load("res://scenes/main/title.tscn") as PackedScene).instantiate() as TitleScreen
	assert_eq(title.guardians.size(), 2, "two guardians")
	assert_eq(title.guardians[0], IBERE, "Iberê first")
	assert_eq(title.guardians[1], JACI, "then Jaci")
	title.free()
	assert_true(SaveSystem.is_unlocked(&"ibere"), "Iberê is free")
	assert_true(SaveSystem.is_unlocked(&"jaci"), "and so is Jaci")
	SaveSystem.complete(SaveSystem.CHALLENGES.find(&"lobisomem"))
	assert_true(SaveSystem.is_unlocked(&"colar_de_dentes"), "challenge 3 gives the Colar de Dentes")
	SaveSystem.reset_progress()
