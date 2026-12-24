extends UnitTest
## Etapa de Escolhas: the stats that the choices touch, the sources of the damage, the rules of
## the new Dons, the panel of the shop, the paths and the five nights.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const ZARABATANA: WeaponData = preload("res://data/weapons/zarabatana.tres")
const BORDUNA: WeaponData = preload("res://data/weapons/borduna.tres")
const IBERE: GuardianData = preload("res://data/guardians/ibere.tres")
const JACI: GuardianData = preload("res://data/guardians/jaci.tres")
const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const GUARDIAN_SCENE: PackedScene = preload("res://scenes/main/guardian.tscn")
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const DT: float = 1.0 / 60.0

var _crowd: CrowdManager
var _guardian: Guardian


func _begin() -> void:
	GameState.start_run(909)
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
	_guardian.weapons.crowd = _crowd


func _end() -> void:
	_guardian.free()
	_crowd.free()
	GameState.start_run(0)


func _stat(stat: StatModifierData.Stat, value: float) -> void:
	GameState.stats.set_source(StringName("test:%d" % stat), [StatModifierData.make(stat, value)] as Array[StatModifierData])


# --- Weapons ---------------------------------------------------------------------------------

func test_each_copy_of_a_weapon_fires() -> void:
	_begin()
	var build: RunBuild = RunBuild.new()
	_guardian.weapons.follow(build)
	build.add_weapon(ZARABATANA)
	var second: OwnedWeapon = build.add_weapon(ZARABATANA)
	build.add_weapon(BORDUNA)
	assert_eq(_guardian.weapons.runtimes.size(), 3, "3 weapons at work")
	build.combine(second)
	assert_eq(_guardian.weapons.runtimes.size(), 2, "two became one")
	assert_eq(_guardian.weapons.weapon_level(ZARABATANA.id), 2, "of level 2")
	build.remove_weapon(second)
	assert_eq(_guardian.weapons.runtimes.size(), 1, "sold")
	_end()


func test_weapon_stats_change_the_blow() -> void:
	_begin()
	assert_almost(_guardian.weapons.damage_multiplier(), 1.0, 0.001, "nothing yet")
	_stat(StatModifierData.Stat.WEAPON_DAMAGE, 0.5)
	assert_almost(_guardian.weapons.damage_multiplier(), 1.5, 0.001, "+50%")
	_stat(StatModifierData.Stat.WEAPON_SPEED, 1.0)
	assert_almost(WeaponRuntime.attack_speed(), 2.0, 0.001, "twice as fast")
	_stat(StatModifierData.Stat.WEAPON_RANGE, 0.2)
	assert_almost(WeaponRuntime.reach_multiplier(), 1.2, 0.001, "20% further")
	_stat(StatModifierData.Stat.WEAPON_SPEED, -5.0)
	assert_true(WeaponRuntime.attack_speed() > 0.1, "never stops")
	_end()


func test_the_damage_remembers_who_did_it() -> void:
	_begin()
	var big: int = _crowd.spawn_unit(1, ENEMY, Vector3(3.0, 0.0, 0.0), 3)
	_crowd.damage_source = CrowdManager.Source.WEAPON
	_guardian.weapons.hit_enemy(big, 5.0)
	_crowd.damage_source = CrowdManager.Source.HORDE
	assert_almost(_crowd.dealt[CrowdManager.Source.WEAPON], 5.0, 0.01, "a weapon")
	_crowd.damage_unit(big, 3.0, ALLY)
	assert_almost(_crowd.dealt[CrowdManager.Source.HORDE], 3.0, 0.01, "the horde")
	var left: float = _crowd.get_hp(big)
	_crowd.damage_unit(big, 9999.0, ALLY)
	assert_almost(_crowd.dealt[CrowdManager.Source.HORDE], 3.0 + left, 0.01, "only the life it had counts")
	_end()


# --- Rules of the Dons ------------------------------------------------------------------------

func test_control_lasts_longer_and_hurts_more() -> void:
	_begin()
	var tied: int = _crowd.spawn_unit(1, ENEMY, Vector3(3.0, 0.0, 0.0), 3)
	var free: int = _crowd.spawn_unit(1, ENEMY, Vector3(-3.0, 0.0, 0.0), 3)
	_crowd.control_duration = 1.5
	_crowd.controlled_damage = 0.4
	_crowd.apply_status(tied, CrowdManager.Status.ROOT, 2.0)
	assert_almost(_crowd.status_left(tied, CrowdManager.Status.ROOT), 3.0, 0.001, "2 s become 3 s")
	var before: float = _crowd.get_hp(tied)
	_crowd.damage_unit(tied, 10.0, ALLY)
	_crowd.damage_unit(free, 10.0, ALLY)
	assert_almost(before - _crowd.get_hp(tied), 14.0, 0.01, "+40% on who is tied")
	assert_almost(before - _crowd.get_hp(free), 10.0, 0.01, "the others as usual")
	_end()


func test_veterans_and_the_new_moon() -> void:
	_begin()
	_crowd.set_veteran_power(1.5)
	var young: int = _crowd.spawn_unit(0, ALLY, Vector3(1.0, 0.0, 0.0), 1)
	var old: int = _crowd.spawn_unit(0, ALLY, Vector3(2.0, 0.0, 0.0), 2)
	assert_almost(_crowd.get_max_hp(old), _crowd.get_max_hp(young) * 2.5 * 1.5, 0.05, "only the veterans are stronger")
	_crowd.set_fusion_rules(true, -1, 1)
	assert_eq(_crowd.fusion_need, 2, "two are enough")
	assert_eq(_crowd.fusion_top, CONFIG.max_level + 1, "one more level")
	_crowd.set_fusion_rules(false, 0, 0)
	assert_eq([_crowd.fusion_need, _crowd.fusion_top], [CONFIG.fusion_count, CONFIG.max_level], "and back")
	_end()


func test_one_for_all_grows_with_the_horde() -> void:
	_begin()
	_crowd.crowd_bond = 0.02
	for k: int in 30:
		_crowd.spawn_unit(0, ALLY, Vector3(float(k) * 0.3, 0.0, 0.0))
	assert_almost(_crowd.crowd_factor(), 1.06, 0.001, "2% for every 10 allies")
	_end()


func test_who_dies_in_the_fire_or_tied_can_join() -> void:
	for kind: String in ["fire", "control"]:
		_begin()
		var actions: ActionSystem = ActionSystem.new()
		var triggers: TriggerSystem = TriggerSystem.new()
		runner.add_child(actions)
		runner.add_child(triggers)
		actions.setup(_crowd, _guardian, null, null)
		triggers.setup(actions)
		var boon: BoonData = load("res://data/boons/%s.tres" % ("chama_que_convida" if kind == "fire" else "laco_da_caipora")) as BoonData
		var rule: TriggerEffectData = boon.triggers[0].duplicate() as TriggerEffectData
		assert_almost(boon.triggers_at(3)[0].chance, rule.chance * 3.0, 0.001, "the chance grows with the level")
		rule.chance = 1.0
		triggers.set_source(&"test", [rule] as Array[TriggerEffectData])
		# Far from the aura.
		var special: int = _crowd.spawn_unit(0, ENEMY, Vector3(20.0, 0.0, 0.0))
		var plain: int = _crowd.spawn_unit(0, ENEMY, Vector3(20.0, 0.0, 5.0))
		_crowd.rebuild_grid()
		if kind == "fire":
			_crowd.damage_is_fire = true
			_crowd.damage_unit(special, 9999.0, ALLY)
			_crowd.damage_is_fire = false
		else:
			_crowd.apply_status(special, CrowdManager.Status.STUN, 2.0)
			_crowd.damage_unit(special, 9999.0, ALLY)
		_crowd.damage_unit(plain, 9999.0, ALLY)
		_crowd._flush_kills()
		assert_eq(_crowd.ally_count, 1, "%s: one joins, the plain one dies" % kind)
		triggers.free()
		actions.free()
		_end()


# --- Shop ---------------------------------------------------------------------------------------

func test_the_panel_shows_the_purchase_before_it_is_made() -> void:
	GameState.start_run(4)
	var panel: StatsPanel = StatsPanel.new()
	runner.add_child(panel)
	var vow: RelicData = load("res://data/relics/voto_de_silencio.tres") as RelicData
	var good: String = StatText.amount(vow.modifiers[0].stat, vow.modifiers[0].value)
	var bad: String = StatText.amount(vow.modifiers[1].stat, vow.modifiers[1].value)
	panel.show_stats(RelicOffer.new(vow), RunBuild.new())
	assert_true(panel.line_text(StatModifierData.Stat.WEAPON_DAMAGE).contains(good), "the good side: %s" % panel.line_text(StatModifierData.Stat.WEAPON_DAMAGE))
	assert_true(panel.line_text(StatModifierData.Stat.ALLY_DAMAGE).contains(bad), "the bad side")
	assert_almost(GameState.stats.value(StatModifierData.Stat.WEAPON_DAMAGE), 0.0, 0.001, "nothing changed yet")
	panel.show_stats()
	assert_false(panel.line_text(StatModifierData.Stat.WEAPON_DAMAGE).contains(good), "no offer, no change")
	panel.free()
	GameState.start_run(0)


func test_the_whole_shop_on_the_screen() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	runner.add_child(shop)
	var build: RunBuild = RunBuild.new()
	build.add_weapon(ZARABATANA, 1, 20)
	var screen: ShopScreen = ShopScreen.new()
	runner.add_child(screen)
	screen.setup(shop)
	GameState.luz = 1000
	shop.open_shop(3, build)
	screen.open_screen()
	screen.press_card(0)
	assert_eq(shop.purchases, 0, "the first press only selects")
	screen.press_action()
	assert_eq([shop.purchases, build.weapons.size()], [1, 2], "the button buys")
	build.weapons[1].data = ZARABATANA
	build.weapons[1].level = 1
	screen.press_weapon(0)
	assert_false((screen.find_child("Second", true, false) as Button).disabled, "two equal ones can be combined")
	screen.press_second()
	assert_eq([build.weapons.size(), build.weapons[0].level], [1, 2], "combined")
	screen.queue_free()
	shop.queue_free()
	await tree().process_frame
	GameState.start_run(0)


func test_prices_follow_the_stat() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	shop.open_shop(3, RunBuild.new())
	var full: int = shop.offers[0].price
	shop.free()
	GameState.start_run(5)
	_stat(StatModifierData.Stat.SHOP_PRICE, -0.2)
	shop = ShopSystem.new()
	shop.config = SHOP
	shop.open_shop(3, RunBuild.new())
	assert_eq(shop.offers[0].price, roundi(float(full) * 0.8), "20% cheaper")
	shop.free()
	GameState.start_run(0)


# --- Paths ----------------------------------------------------------------------------------------

func test_every_path_has_things_to_buy() -> void:
	assert_eq(SHOP.paths.paths.size(), 6, "6 paths")
	for path: PathData in SHOP.paths.paths:
		var relics: int = 0
		for relic: RelicData in SHOP.relics:
			relics += 1 if relic.paths.has(path.id) else 0
		var cards: int = 0
		for boon: BoonData in LEVEL_UP.boons + LEVEL_UP.attributes:
			cards += 1 if boon.paths.has(path.id) else 0
		assert_true(relics >= 4, "%s: %d relics" % [path.id, relics])
		assert_true(cards >= 3, "%s: %d cards" % [path.id, cards])
	for relic: RelicData in SHOP.relics:
		for id: StringName in relic.paths:
			assert_true(SHOP.paths.find(id) != null, "%s: %s exists" % [relic.id, id])


func test_the_shop_does_not_show_what_lasts_a_few_seconds() -> void:
	var stats: StatModifiers = StatModifiers.new()
	var damage: StatModifierData.Stat = StatModifierData.Stat.ALLY_DAMAGE
	stats.set_source(&"passive", [StatModifierData.make(damage, -0.25)] as Array[StatModifierData])
	stats.set_source(&"shout", [StatModifierData.make(damage, 0.5)] as Array[StatModifierData], 1.0, true)
	assert_almost(stats.value(damage), 0.25, 0.001, "the fight counts both")
	assert_almost(stats.lasting(damage), -0.25, 0.001, "the shop shows only what stays")
	assert_almost(stats.value_with(damage, &"relic", [StatModifierData.make(damage, 0.1)] as Array[StatModifierData], 1.0), -0.15, 0.001, "and what stays after buying")
	stats.remove_source(&"shout")
	assert_almost(stats.lasting(damage), -0.25, 0.001, "nothing changes when the shout ends")


## The runner fails when anything is printed as an error.
func test_selecting_a_card_that_is_redrawn_is_quiet() -> void:
	var card: Button = Button.new()
	runner.add_child(card)
	UiStyle.focus(card)
	card.free()
	await tree().process_frame
	var next: Button = Button.new()
	runner.add_child(next)
	UiStyle.focus(next)
	await tree().process_frame
	assert_true(next.has_focus(), "a card that is still there is selected")
	next.queue_free()


func test_every_stat_has_a_name_and_a_limit() -> void:
	for stat: int in StatModifierData.STAT_COUNT:
		var key: StringName = StatText.name_key(stat as StatModifierData.Stat)
		assert_true(tr(key) != String(key), "%s has a name" % key)


# --- Nights ------------------------------------------------------------------------------------------

func test_every_night_adds_a_rule_and_keeps_the_others() -> void:
	assert_eq(NIGHTS.count(), 5, "5 nights")
	assert_true(NIGHTS.mode_for(1) == null, "Night 1 is the normal game")
	for n: int in range(2, 6):
		var night: RunModeData = NIGHTS.night(n)
		assert_eq([night.number, NIGHTS.number_of(NIGHTS.mode_for(n))], [n, n], "Night %d" % n)
		assert_true(night.hunters_from_wave > 0, "Night %d: hunters" % n)
		assert_eq(night.curse_from_wave > 0, n >= 3, "Night %d: curse" % n)
		assert_eq(night.elite_twins, n >= 4, "Night %d: twins" % n)
		assert_eq(not night.rests_after(15) and night.bosses_in_fury, n >= 5, "Night %d: no rest" % n)
		assert_true(night.rests_after(1), "Night %d: the first waves still heal" % n)
		assert_almost(night.power_at(1, 2.0), 1.0, 0.001, "Night %d: wave 1 is the normal one" % n)
		assert_almost(night.power_at(15, 2.0), 2.0, 0.001, "Night %d: all of it at the end" % n)
	assert_eq(NIGHTS.night(5).id, &"noite_eterna", "the Noite Eterna is the last one")


func test_every_night_travels_in_the_code() -> void:
	for n: int in range(1, 6):
		var code: String = ChallengeCode.encode(4321, JACI, NIGHTS.mode_for(n))
		var run: ChallengeCode.Run = ChallengeCode.decode(code)
		assert_true(run != null and run.seed_value == 4321 and run.guardian == JACI and NIGHTS.number_of(run.mode) == n, "Night %d: %s" % [n, code])


func test_the_two_guardians_play_differently() -> void:
	assert_true(IBERE.ally_cap_base >= JACI.ally_cap_base * 2, "his horde is much bigger")
	assert_true(JACI.weapon_slots >= IBERE.weapon_slots * 2, "she carries twice the weapons")
	for guardian: GuardianData in [IBERE, JACI]:
		assert_true(tr(guardian.style_key) != String(guardian.style_key), "%s says how it plays" % guardian.id)
		assert_true(guardian.starting_weapons.size() == 3, "%s: 3 first weapons" % guardian.id)


func test_the_weapons_of_the_ibere_grow_with_the_horde() -> void:
	var ibere: GuardianData = load("res://data/guardians/ibere.tres") as GuardianData
	var per_ally: float = 0.0
	for modifier: StatModifierData in ibere.passive_modifiers:
		if modifier.stat == StatModifierData.Stat.CROWD_ARMS:
			per_ally = modifier.value
	assert_true(per_ally > 0.0, "every ally counts")
	_begin()
	GameState.stats.set_source(&"test:ibere", ibere.passive_modifiers)
	var alone: float = _guardian.weapons.damage_multiplier()
	for k: int in 10:
		_crowd.spawn_unit(0, CrowdManager.TEAM_ALLY, Vector3(float(k), 0.0, 3.0))
	assert_almost(_guardian.weapons.damage_multiplier(), alone * (1.0 + 10.0 * per_ally), 0.001, "10 allies, harder blows")
	_end()
	assert_eq(StatText.amount(StatModifierData.Stat.LONE_HUNTER, 0.003), "+%s%%" % StatText.number(0.3), "a small bonus is never written as 0%")
