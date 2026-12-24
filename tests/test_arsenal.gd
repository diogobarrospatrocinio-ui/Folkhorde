extends UnitTest
## The arsenal: 12 weapons in 4 families of 3, the growing bonus, and the new kinds of blow.

const SHOP: ShopConfig = preload("res://data/shop_config.tres")

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")

var _crowd: CrowdManager
var _guardian: Guardian
var _ground: GroundEffects


func _begin() -> void:
	GameState.start_run(66)
	_crowd = CrowdManager.new()
	_crowd.config = CONFIG
	_crowd.arena_data = ARENA
	_crowd.unit_types = [preload("res://data/units/sapo.tres"), preload("res://data/units/mula.tres")] as Array[UnitData]
	_crowd.setup()
	_guardian = GUARDIAN_SCENE.instantiate() as Guardian
	runner.add_child(_guardian)
	_guardian.set_physics_process(false)
	_guardian.weapons.set_physics_process(false)
	_ground = GroundEffects.new()
	runner.add_child(_ground)
	_ground.set_physics_process(false)
	_ground.setup(_crowd, _guardian)
	_guardian.weapons.crowd = _crowd
	_guardian.weapons.ground_effects = _ground


func _end() -> void:
	_ground.free()
	_guardian.free()
	_crowd.free()
	GameState.stats.clear()


func _weapon(id: String) -> WeaponData:
	return load("res://data/weapons/%s.tres" % id) as WeaponData


func _run(id: String, seconds: float, level: int = 1) -> WeaponRuntime:
	_crowd.rebuild_grid()
	_guardian.weapons.clear_weapons()
	_guardian.weapons.set_weapon_level(_weapon(id), level)
	for k: int in roundi(seconds * 60.0):
		_guardian.weapons._physics_process(1.0 / 60.0)
	return _guardian.weapons.find_runtime(StringName(id))


func _enemy(at: Vector3, hp: float = 100000.0) -> int:
	var j: int = _crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, at)
	_crowd._hp[j] = hp
	_crowd._max_hp[j] = hp
	return j


func test_twelve_weapons_three_per_family() -> void:
	assert_eq(SHOP.weapons.size(), 12, "12 weapons")
	for family: WeaponFamilyData in WeaponFamilies.SET.families:
		var mine: int = 0
		for weapon: WeaponData in SHOP.weapons:
			mine += 1 if weapon.family == family.id else 0
		assert_eq(mine, 3, "3 of %s" % family.id)


func test_the_bonus_grows_with_different_weapons_only() -> void:
	var build: RunBuild = RunBuild.new()
	build.weapon_slots = 6
	var families: WeaponFamilies = WeaponFamilies.new()
	families.follow(build)
	var crit: StatModifierData.Stat = StatModifierData.Stat.WEAPON_CRIT
	build.add_weapon(_weapon("tesoura"))
	build.add_weapon(_weapon("tesoura"))
	assert_eq(GameState.stats.value(crit), 0.0, "two equal ones give nothing")
	var second: OwnedWeapon = build.add_weapon(_weapon("alfineteiro"))
	var with_two: float = GameState.stats.value(crit)
	assert_true(with_two > 0.0, "two different ones do")
	build.add_weapon(_weapon("arco_da_lua"))
	assert_true(GameState.stats.value(crit) > with_two, "three give more")
	build.remove_weapon(second)
	assert_almost(GameState.stats.value(crit), with_two, 0.0001, "one gone: back to two")
	GameState.stats.clear()


func test_the_shop_says_what_the_family_gives() -> void:
	var build: RunBuild = RunBuild.new()
	build.add_weapon(_weapon("maraca"))
	var offer: WeaponOffer = WeaponOffer.new(_weapon("corneta"), 1)
	assert_true(offer.kind_line().contains(TranslationServer.translate(&"FAMILY_BARULHO")), "names the family")
	assert_eq(offer.stat_modifiers(build).size(), WeaponFamilies.SET.find(&"barulho").with_two.size(), "before and after")


func test_scissors_cut_only_in_front() -> void:
	_begin()
	var near: int = _enemy(Vector3(1.5, 0.0, 0.0))
	var behind: int = _enemy(Vector3(-2.4, 0.0, 0.0))
	_run("tesoura", 0.1)
	assert_true(_crowd.get_hp(near) < 100000.0, "the nearest is cut")
	assert_eq(_crowd.get_hp(behind), 100000.0, "nobody behind")
	_end()


func test_horn_stuns_and_cheers() -> void:
	_begin()
	var foe: int = _enemy(Vector3(3.0, 0.0, 0.0))
	var friend: int = _crowd.spawn_unit(0, CrowdManager.TEAM_ALLY, Vector3(-1.0, 0.0, 0.0))
	_run("corneta", 0.1)
	assert_true(_crowd.status_left(foe, CrowdManager.Status.STUN) > 0.0, "stunned")
	assert_true(_crowd.damage_buff(friend) > 0.0, "the ally hits harder")
	_end()


func test_hanger_hits_going_and_coming_back() -> void:
	_begin()
	_enemy(Vector3(4.0, 0.0, 0.0))
	var runtime: BoomerangWeaponRuntime = _run("cabide", 2.0) as BoomerangWeaponRuntime
	assert_eq(runtime.hits, 2, "once each way")
	assert_false(runtime.is_flying(), "back in hand")
	_end()


func test_slime_falls_where_most_stand() -> void:
	_begin()
	_enemy(Vector3(-5.0, 0.0, 0.0))
	var group: PackedInt32Array = PackedInt32Array()
	for k: int in 6:
		group.append(_enemy(Vector3(5.0 + 0.2 * float(k), 0.0, 0.0)))
	var runtime: LobWeaponRuntime = _run("geleca", 0.1) as LobWeaponRuntime
	assert_eq(runtime.puddles, 1, "one puddle")
	for k: int in 40:
		_ground.step(1.0 / 60.0)
	assert_true(_crowd.get_hp(group[2]) < 100000.0, "on the group")
	_end()


func test_tailoring_has_its_own_criticals() -> void:
	_begin()
	_enemy(Vector3(1.5, 0.0, 0.0))
	_guardian.weapons.crits = 0
	_run("tesoura", 20.0)
	assert_true(_guardian.weapons.crits > 0, "criticals without any other bonus")
	_end()
