extends UnitTest
## Etapa 6, blocks 6-8: the four new weapons, the new Dons and the Grito da Mata.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const TORCH: TrailWeaponData = preload("res://data/weapons/fogo_de_tocha.tres")
const MARACA: PulseWeaponData = preload("res://data/weapons/maraca.tres")
const BOLAS: SnareWeaponData = preload("res://data/weapons/boleadeira.tres")
const DRUM: PulseWeaponData = preload("res://data/weapons/tambor_de_guerra.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const DT: float = 1.0 / 60.0
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY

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


func _weapon(weapon: WeaponData, level: int = 1) -> WeaponRuntime:
	_guardian.weapons.clear_weapons()
	_guardian.weapons.set_weapon_level(weapon, level)
	return _guardian.weapons.find_runtime(weapon.id)


func test_pools_have_12_weapons_16_dons_and_13_attributes() -> void:
	var shop: ShopConfig = load("res://data/shop_config.tres") as ShopConfig
	assert_eq(shop.weapons.size(), 12, "12 weapons")
	assert_eq(LEVEL_UP.boons.size(), 16, "16 Dons")
	assert_eq(LEVEL_UP.attributes.size(), 13, "13 attributes")
	for weapon: WeaponData in shop.weapons:
		assert_true(weapon.create_runtime() != null, "%s has a runtime" % weapon.id)
		assert_eq(weapon.max_level, 4, "%s goes to level 4" % weapon.id)


func test_torch_leaves_fire_where_the_guardian_walks() -> void:
	_begin()
	var runtime: TrailWeaponRuntime = _weapon(TORCH) as TrailWeaponRuntime
	for k: int in 60:
		_guardian.global_position = Vector3(float(k) * 0.1, 0.0, 0.0)
		runtime.tick(DT, _guardian.weapons)
	assert_true(runtime.zones >= 6 and runtime.zones <= 8, "one zone every %.1f m (%d in 6 m)" % [TORCH.spacing, runtime.zones])
	for k: int in 60:
		runtime.tick(DT, _guardian.weapons)
	assert_true(runtime.zones <= 8, "standing still leaves no more")
	# The damage per second of level 1, from one or two zones.
	var enemy: int = _crowd.spawn_unit(1, ENEMY, Vector3(0.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	for k: int in 60:
		_ground.step(DT)
	var lost: float = _crowd.get_max_hp(enemy) - _crowd.get_hp(enemy)
	var dps: float = WeaponData.at_level(TORCH.damage_per_second, 1)
	assert_true(lost >= dps * 0.8 and lost <= dps * 2.4, "burns about %.0f per second and zone (%.1f)" % [dps, lost])
	_end()


func test_maraca_stuns_near_enemies_and_speeds_allies_up() -> void:
	_begin()
	var near: int = _crowd.spawn_unit(0, ENEMY, Vector3(3.0, 0.0, 0.0))
	var far: int = _crowd.spawn_unit(0, ENEMY, Vector3(9.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	var runtime: WeaponRuntime = _weapon(MARACA)
	runtime.tick(DT, _guardian.weapons)
	assert_almost(_crowd.status_left(near, CrowdManager.Status.STUN), 0.5, 0.001, "stunned 0.5 s")
	assert_almost(_crowd.status_left(far, CrowdManager.Status.STUN), 0.0, 0.001, "out of the 4 m wave")
	assert_almost(GameState.stats.value(StatModifierData.Stat.ALLY_ATTACK_SPEED), MARACA.ally_attack_speed[0], 0.001, "allies attack faster")
	for k: int in 3 * 60 + 2:
		runtime.tick(DT, _guardian.weapons)
	assert_almost(GameState.stats.value(StatModifierData.Stat.ALLY_ATTACK_SPEED), 0.0, 0.001, "gone after 3 s")
	assert_eq((runtime as PulseWeaponRuntime).pulses, 1, "next one only at 5 s")
	_end()


func test_boleadeira_prefers_enemies_inside_the_aura() -> void:
	_begin()
	var inside: Array[int] = []
	for k: int in 2:
		inside.append(_crowd.spawn_unit(0, ENEMY, Vector3(3.0, 0.0, float(k) * 2.0)))
	var outside: Array[int] = []
	for k: int in 4:
		outside.append(_crowd.spawn_unit(0, ENEMY, Vector3(7.0, 0.0, float(k) - 2.0)))
	_crowd.rebuild_grid()
	var runtime: SnareWeaponRuntime = _weapon(BOLAS) as SnareWeaponRuntime
	runtime.tick(DT, _guardian.weapons)
	assert_eq(runtime.tied, int(BOLAS.targets[0]), "all the targets of level 1")
	for i: int in inside:
		assert_almost(_crowd.status_left(i, CrowdManager.Status.ROOT), BOLAS.root_seconds[0], 0.001, "inside the aura: tied")
	var tied_outside: int = 0
	for i: int in outside:
		if _crowd.status_left(i, CrowdManager.Status.ROOT) > 0.0:
			tied_outside += 1
	assert_eq(tied_outside, int(BOLAS.targets[0]) - 2, "only what is left goes outside")
	_end()


func test_war_drum_buffs_only_allies_close_to_the_guardian() -> void:
	_begin()
	var near: int = _crowd.spawn_unit(0, ALLY, Vector3(3.0, 0.0, 0.0))
	var far: int = _crowd.spawn_unit(0, ALLY, Vector3(12.0, 0.0, 0.0))
	_crowd.rebuild_grid()
	var runtime: WeaponRuntime = _weapon(DRUM)
	runtime.tick(DT, _guardian.weapons)
	assert_almost(_crowd.damage_buff(near), DRUM.ally_damage[0], 0.001, "more damage near the drum")
	assert_almost(_crowd.damage_buff(far), 0.0, 0.001, "far away: nothing")
	for k: int in 3 * 60 + 2:
		_crowd.step(DT)
	assert_almost(_crowd.damage_buff(near), 0.0, 0.001, "over after 3 s")
	_end()


func test_weapon_levels_grow() -> void:
	for table: PackedFloat32Array in [TORCH.damage_per_second, TORCH.radius, TORCH.seconds, MARACA.radius, MARACA.stun_seconds, MARACA.ally_attack_speed, BOLAS.targets, BOLAS.root_seconds, DRUM.radius, DRUM.ally_damage, DRUM.buff_seconds]:
		assert_eq(table.size(), 4, "4 levels")
		for k: int in 3:
			assert_true(table[k + 1] > table[k], "level %d is better" % (k + 2))


func test_grito_da_mata() -> void:
	_begin()
	var ability: GuardianAbility = GuardianAbility.new()
	runner.add_child(ability)
	ability.set_physics_process(false)
	ability.setup(_guardian, _crowd, _ground)
	assert_almost(ability.data().cooldown, 15.0, 0.001, "15 s")
	assert_true(ability.use(), "used")
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_SPEED), 1.5, 0.001, "+50% speed")
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_DAMAGE), 1.5, 0.001, "+50% damage")
	assert_false(ability.use(), "recharging")
	for k: int in 5 * 60 + 2:
		ability.step(DT)
	assert_almost(GameState.stats.multiplier(StatModifierData.Stat.ALLY_SPEED), 1.0, 0.001, "over after 5 s")
	assert_false(ability.is_ready(), "still recharging")
	for k: int in 10 * 60:
		ability.step(DT)
	assert_true(ability.is_ready(), "ready after 15 s")
	# Vigor do Guardião at level 5: more life and a shorter wait, as written in its data.
	var vigor: BoonData = load("res://data/boons/vigor_do_guardiao.tres") as BoonData
	var hp: float = vigor.modifiers_per_level[0].value
	var wait: float = vigor.modifiers_per_level[1].value
	assert_true(hp > 0.0 and wait < 0.0, "life and a shorter wait")
	GameState.stats.set_source(&"boon:vigor", vigor.modifiers_per_level, 5.0)
	assert_almost(ability.cooldown_total(), 15.0 * (1.0 + 5.0 * wait), 0.001, "Vigor shortens it")
	assert_almost(GameState.stats.value(StatModifierData.Stat.GUARDIAN_MAX_HP), 5.0 * hp, 0.001, "life per level")
	ability.free()
	_end()


func test_tribal_boons_are_likelier_in_the_late_waves() -> void:
	var tribal: BoonData = BoonData.new()
	tribal.id = &"test_tribal"
	tribal.tribal = true
	var card: LevelUpCard = LevelUpCard.for_boon(tribal, 1)
	assert_almost(LEVEL_UP.card_weight(card, 1), LEVEL_UP.tribal_weight_early, 0.001, "rare early")
	assert_almost(LEVEL_UP.card_weight(card, 15), LEVEL_UP.tribal_weight_late, 0.001, "common late")
	assert_true(LEVEL_UP.card_weight(card, 9) > LEVEL_UP.card_weight(card, 6), "grows in between")
	assert_almost(LEVEL_UP.card_weight(LevelUpCard.for_boon(LEVEL_UP.boons[0], 1), 15), 1.0, 0.001, "the others stay the same")
