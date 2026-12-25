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
	assert_almost(WeaponData.at_level(BOW.damage, 1), 16.0, 0.001, "16 of damage")
	assert_almost(WeaponData.at_level(BOW.interval, 1), 1.0, 0.001, "one per second")
	assert_almost(WeaponData.at_level(BOW.pierce, 1), 4.0, 0.001, "goes through 4")
	assert_true(JACI.freed_power != null and JACI.ally_cap_base <= 1, "no allies")
	assert_eq(JACI.passive_modifiers[0].stat, StatModifierData.Stat.WEAPON_SPEED, "her weapons are faster")
	assert_almost(JACI.passive_modifiers[0].value, 0.15, 0.001, "+15%")
	assert_true(JACI.mesh != null and JACI.mesh != IBERE.mesh, "her own model")


func test_an_arrow_goes_through_four_enemies() -> void:
	_begin()
	var bow: ArrowWeaponRuntime = _bow(1)
	# In line with the needle, which floats beside the sock.
	var hold: Vector3 = _guardian.weapons.hold_point(bow)
	var out: Vector3 = Vector3(hold.x, 0.0, hold.z).normalized()
	var line: PackedInt32Array = PackedInt32Array()
	for k: int in 6:
		line.append(_crowd.spawn_unit(1, ENEMY, out * (2.2 + 1.4 * float(k))))
	var aside: int = _crowd.spawn_unit(1, ENEMY, Vector3(-out.z, 0.0, out.x) * 6.0)
	_crowd.rebuild_grid()
	for k: int in 30:
		_guardian.weapons._physics_process(DT)
	assert_eq(bow.last_hits, 4, "4 enemies")
	for k: int in 6:
		var lost: float = _crowd.get_max_hp(line[k]) - _crowd.get_hp(line[k])
		assert_almost(lost, 16.0 if k < 4 else 0.0, 0.01, "enemy %d of the line" % (k + 1))
	assert_almost(_crowd.get_hp(aside), _crowd.get_max_hp(aside), 0.01, "the one aside is not hit")
	for k: int in 12:
		_guardian.weapons._physics_process(DT)
	assert_almost(_crowd.get_max_hp(line[0]) - _crowd.get_hp(line[0]), 16.0, 0.01, "still recharging")
	for k: int in 45:
		_guardian.weapons._physics_process(DT)
	assert_almost(_crowd.get_max_hp(line[0]) - _crowd.get_hp(line[0]), 32.0, 0.01, "one arrow per second")
	_end()


func test_the_levels_of_the_bow_are_better() -> void:
	for level: int in range(1, 4):
		for table: PackedFloat32Array in [BOW.arrows, BOW.pierce, BOW.damage]:
			assert_true(table[level] >= table[level - 1], "level %d is not worse" % (level + 1))
		assert_true(BOW.arrows[level] + BOW.pierce[level] + BOW.damage[level] > BOW.arrows[level - 1] + BOW.pierce[level - 1] + BOW.damage[level - 1], "level %d is better" % (level + 1))


func test_title_offers_both_and_both_are_free() -> void:
	SaveSystem.reset_progress()
	var title: TitleScreen = (load("res://scenes/main/title.tscn") as PackedScene).instantiate() as TitleScreen
	assert_eq(title.socks.socks.size(), 4, "four socks")
	assert_eq(title.socks.socks[0], IBERE, "the common one first")
	assert_true(title.socks.socks.has(JACI), "and the holey one")
	title.free()
	assert_true(SaveSystem.is_unlocked(&"ibere"), "Iberê is free")
	assert_true(SaveSystem.is_unlocked(&"jaci"), "and so is Jaci")
	SaveSystem.complete(SaveSystem.CHALLENGES.find(&"lobisomem"))
	assert_true(SaveSystem.is_unlocked(&"colar_de_dentes"), "challenge 3 gives the Colar de Dentes")
	SaveSystem.reset_progress()
