extends UnitTest
## Etapa Personagens: each sock has a rule of its own. The General's huge horde and single
## weapon, the holey sock without allies, the last-instant dodge of the baby sock.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const COMMON: GuardianData = preload("res://data/guardians/ibere.tres")
const GENERAL: GuardianData = preload("res://data/guardians/general.tres")
const HOLEY: GuardianData = preload("res://data/guardians/jaci.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const JUMP: HazardData = preload("res://data/hazards/salto_da_elite.tres")
const ENEMY: int = CrowdManager.TEAM_ENEMY
const ALLY: int = CrowdManager.TEAM_ALLY
const DT: float = 1.0 / 60.0

var _main: Main


func _play(sock: GuardianData) -> void:
	GameState.choose_run(GameState.RunKind.FREE)
	GameState.chosen_guardian = sock
	GameState.chosen_weapon = null
	GameState.chosen_mode = null
	_main = MAIN_SCENE.instantiate() as Main
	runner.add_child(_main)
	await runner.get_tree().process_frame
	_main.set_physics_process(false)
	_main.waves.set_physics_process(false)
	_main.arena.crowd.set_physics_process(false)
	_main.guardian.set_physics_process(false)
	_main.guardian.weapons.set_physics_process(false)
	_main.threats.set_physics_process(false)
	_main.hazards.set_physics_process(false)


func _leave() -> void:
	_main.free()
	runner.get_tree().paused = false
	GameState.chosen_guardian = null
	GameState.stats.clear()


func _enemy(at: Vector3) -> int:
	return _main.arena.crowd.spawn_unit(0, ENEMY, at)


func test_every_sock_is_complete_and_different() -> void:
	var socks: Array[GuardianData] = [COMMON, GENERAL, HOLEY, BABY]
	var seen: Array[StringName] = []
	for sock: GuardianData in socks:
		assert_true(sock.mesh != null and sock.rig != null and sock.material != null, "%s has a body" % sock.id)
		assert_eq(sock.starting_weapons.size(), 3, "%s chooses between 3 weapons" % sock.id)
		for key: StringName in [sock.display_name_key, sock.description_key, sock.style_key] as Array[StringName]:
			assert_true(key != &"" and TranslationServer.translate(key) != key, "%s: text %s" % [sock.id, key])
		assert_eq(sock.tricks.size(), 2, "%s has two Truques" % sock.id)
		for trick: TrickData in sock.tricks:
			assert_false(seen.has(trick.id), "%s has its own Truques" % sock.id)
			seen.append(trick.id)
		assert_eq(sock.main_stats.size(), 4, "%s: the four attributes that matter" % sock.id)
		assert_true(ChallengeCode.encode(12, sock) != "", "%s has a challenge code" % sock.id)


func test_the_general_has_one_weapon_and_the_biggest_horde() -> void:
	assert_eq(GENERAL.weapon_slots, 1, "one hand")
	for other: GuardianData in [COMMON, HOLEY, BABY] as Array[GuardianData]:
		assert_true(GENERAL.ally_cap_base >= other.ally_cap_base + 40, "a much bigger horde than %s" % other.id)
	await _play(GENERAL)
	var crowd: CrowdManager = _main.arena.crowd
	crowd.set_ally_cap(400)
	assert_eq(crowd.ally_cap, GENERAL.ally_cap_hard, "his own limit")
	for k: int in 200:
		crowd.spawn_unit(k % 6, ALLY, Vector3(float(k % 20) - 10.0, 0.0, float(k) * 0.1))
	assert_eq(crowd.ally_count, GENERAL.ally_cap_hard, "and they all fit")
	_leave()
	await _play(COMMON)
	_main.arena.crowd.set_ally_cap(400)
	assert_eq(_main.arena.crowd.ally_cap, COMMON.ally_cap_hard, "the common one stops much earlier")
	_leave()


func test_the_holey_sock_never_has_allies() -> void:
	await _play(HOLEY)
	var crowd: CrowdManager = _main.arena.crowd
	assert_eq(crowd.ally_count, 0, "starts alone")
	assert_eq(crowd.spawn_unit(0, ALLY, Vector3.ZERO), -1, "nobody can be made an ally")
	var enemy: int = _enemy(Vector3(1.0, 0.0, 0.0))
	var before: int = crowd.enemy_count
	assert_true(crowd.convert_unit(enemy), "its thread is cut")
	assert_eq([crowd.ally_count, crowd.enemy_count, crowd.is_alive(enemy)], [0, before - 1, false], "and it goes home")
	assert_eq(_main.freed.count, 1, "counted")
	_leave()


func test_freed_toys_strengthen_her_weapons_until_the_wave_ends() -> void:
	await _play(HOLEY)
	var weapons: WeaponSystem = _main.guardian.weapons
	var start: float = weapons.damage_multiplier()
	var from_ficha: float = 1.0
	for modifier: StatModifierData in HOLEY.passive_modifiers:
		from_ficha += modifier.value if modifier.stat == StatModifierData.Stat.WEAPON_DAMAGE else 0.0
	assert_almost(start, from_ficha, 0.001, "the damage of her ficha reaches the weapons, and nothing else does")
	var last: float = start
	for step: int in 2:
		for k: int in 10:
			_main.arena.crowd.convert_unit(_enemy(Vector3(2.0, 0.0, 0.0)))
		_main.freed.refresh()
		assert_true(weapons.damage_multiplier() > last, "stronger after %d toys" % ((step + 1) * 10))
		last = weapons.damage_multiplier()
	assert_almost(_main.freed.bonus(), _main.freed.data.most, 0.001, "never above the limit of her ficha")
	_main.freed._on_wave_ended(1)
	_main.freed.refresh()
	assert_almost(_main.freed.bonus(), _main.freed.data.most * _main.freed.data.keep, 0.001, "a part of it stays for the next wave")
	assert_eq(_main.freed.count, 0, "and the toys are counted from zero")
	for wave: int in 12:
		_main.freed._on_wave_ended(wave)
	assert_true(_main.freed.bonus() < 0.01, "without new toys it fades away")
	_main.freed.refresh()
	assert_almost(weapons.damage_multiplier(), start, 0.01, "back to the start")
	GameState.stats.set_source(&"test:keep", [StatModifierData.make(StatModifierData.Stat.FREED_KEEP, 0.5)] as Array[StatModifierData])
	for k: int in 10:
		_main.arena.crowd.convert_unit(_enemy(Vector3(2.0, 0.0, 0.0)))
	_main.freed._on_wave_ended(2)
	assert_almost(_main.freed.bonus(), minf(10.0 * _main.freed.each(), _main.freed.most()), 0.01, "a find can keep the rest")
	_leave()


func test_freed_toys_mend_her_and_her_armour_works() -> void:
	await _play(HOLEY)
	var guardian: Guardian = _main.guardian
	var per_heal: int = _main.freed.data.toys_per_heal
	guardian.hp = 10.0
	for k: int in per_heal - 1:
		_main.arena.crowd.convert_unit(_enemy(Vector3(2.0, 0.0, 0.0)))
	assert_almost(guardian.hp, 10.0, 0.001, "not yet")
	for k: int in per_heal + 1:
		_main.arena.crowd.convert_unit(_enemy(Vector3(2.0, 0.0, 0.0)))
	assert_almost(guardian.hp, 10.0 + 2.0 * _main.freed.data.heal, 0.001, "twice after %d toys" % (per_heal * 2))
	guardian.hp = guardian.max_hp()
	for k: int in per_heal:
		_main.arena.crowd.convert_unit(_enemy(Vector3(2.0, 0.0, 0.0)))
	assert_almost(guardian.hp, guardian.max_hp(), 0.001, "never above her life")
	var armour: float = 0.0
	for modifier: StatModifierData in HOLEY.passive_modifiers:
		armour -= modifier.value if modifier.stat == StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN else 0.0
	assert_true(armour > 0.0, "her ficha has armour")
	assert_almost(guardian.damage_taken_multiplier, 1.0 - armour, 0.001, "and it is the one of the run")
	_leave()


## The life the shop shows is the one of the run, also after a purchase with the game paused.
func test_the_life_of_the_shop_is_the_life_of_the_run() -> void:
	for sock: GuardianData in [COMMON, GENERAL, HOLEY, BABY] as Array[GuardianData]:
		await _play(sock)
		var panel: StatsPanel = _main.shop_screen.stats_panel
		for change: float in [0.0, -4.0, 9.0]:
			_main.get_tree().paused = true
			GameState.stats.set_source(&"test:life", [StatModifierData.make(StatModifierData.Stat.GUARDIAN_MAX_HP, change)] as Array[StatModifierData])
			panel.show_stats(null, _main.level_up.build)
			var most: String = str(roundi(_main.guardian.max_hp()))
			assert_eq(panel.line_text(StatModifierData.Stat.GUARDIAN_MAX_HP), most, "%s with %+d: the shop" % [sock.id, roundi(change)])
			assert_true(_main.hud.life_text().ends_with("/ " + most), "%s with %+d: the bar says %s" % [sock.id, roundi(change), _main.hud.life_text()])
			_main.get_tree().paused = false
		_leave()


func test_nothing_about_a_horde_is_offered_to_her() -> void:
	var build: RunBuild = RunBuild.new()
	build.guardian_id = HOLEY.id
	build.no_allies = true
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	shop.guardian_weapons = HOLEY.starting_weapons
	var kinds: Array[StringName] = []
	for wave: int in range(2, 16):
		for run_seed: int in 12:
			GameState.start_run(run_seed * 100 + wave)
			shop.open_shop(wave, build)
			for offer: ShopOffer in shop.offers:
				if offer == null:
					continue
				assert_false(offer is TotemOffer or offer is TrainingOffer, "no posters nor training")
				if not kinds.has(offer.offer_id()):
					kinds.append(offer.offer_id())
				if offer is RelicOffer:
					assert_false(StatModifierData.about_horde((offer as RelicOffer).relic.modifiers), "find %s" % offer.offer_id())
				if offer is WeaponOffer:
					assert_false((offer as WeaponOffer).weapon.needs_allies, "weapon %s" % offer.offer_id())
	assert_true(kinds.size() >= 25, "still many things to choose from (%d)" % kinds.size())
	shop.free()
	var cards: Array[LevelUpCard] = CardDraw.candidates(LEVEL_UP, build)
	for card: LevelUpCard in cards:
		assert_false(StatModifierData.about_horde(card.boon.modifiers_per_level), "card %s" % card.boon.id)
	assert_true(cards.size() >= 12, "%d cards" % cards.size())


func test_only_a_last_instant_dodge_explodes() -> void:
	await _play(BABY)
	var hazards: HazardSystem = _main.hazards
	var sock: Guardian = _main.guardian
	# [when it leaves, in seconds before the blow; blasts expected]
	for plan: Array in [[0.7, 0], [0.2, 1], [-1.0, 0]]:
		var leaves: float = plan[0] as float
		_main.dodge_blast.blasts = 0
		_main.dodge_blast._physics_process(5.0)
		sock.hp = sock.max_hp()
		sock.global_position = Vector3.ZERO
		hazards.mark(JUMP, Vector3.ZERO)
		var near: int = _enemy(Vector3(4.2, 0.0, 0.0))
		_main.arena.crowd.rebuild_grid()
		var hp: float = _main.arena.crowd.get_hp(near)
		var time: float = 0.0
		while time < JUMP.warning() + 0.4:
			if leaves > 0.0 and time >= JUMP.warning() - leaves:
				sock.global_position = Vector3(8.0, 0.0, 0.0)
			_main.dodge_blast._physics_process(DT)
			hazards.step(DT)
			time += DT
		assert_eq(_main.dodge_blast.blasts, plan[1] as int, "leaving %.1f s before the blow" % leaves)
		var hurt: bool = not _main.arena.crowd.is_alive(near) or _main.arena.crowd.get_hp(near) < hp
		assert_eq(hurt, (plan[1] as int) == 1, "only the balloon, where she was, hurts the enemy near it")
		_main.arena.crowd.kill_unit(near, ALLY)
	_leave()


func _own(sock: GuardianData, stat: StatModifierData.Stat) -> float:
	for modifier: StatModifierData in sock.passive_modifiers:
		if modifier.stat == stat:
			return modifier.value
	return 0.0


func test_the_baby_sock_is_fragile_and_fast() -> void:
	assert_true(BABY.max_hp * 2.0 < COMMON.max_hp, "very little life")
	assert_true(BABY.move_speed * (1.0 + _own(BABY, StatModifierData.Stat.GUARDIAN_SPEED)) >= COMMON.move_speed * 1.29, "very fast")
	assert_true(BABY.body_scale < 0.8 and BABY.body_radius < COMMON.body_radius, "small")
	await _play(BABY)
	var from: Vector3 = _main.guardian.global_position
	assert_true(_main.ability.use(), "tumble")
	for k: int in ceili(BABY.tricks[0].duration / DT) + 1:
		_main.guardian._physics_process(DT)
	assert_true(from.distance_to(_main.guardian.global_position) > 3.0, "metres away at once")
	_leave()


func test_the_other_socks_do_not_explode() -> void:
	await _play(COMMON)
	_main.hazards.mark(JUMP, _main.guardian.global_position)
	for k: int in 120:
		if k == ceili((JUMP.warning() - 0.2) / DT):
			_main.guardian.global_position += Vector3(8.0, 0.0, 0.0)
		_main.hazards.step(DT)
	assert_eq(_main.dodge_blast.blasts, 0, "nothing")
	_leave()


func test_each_sock_has_two_finds_of_its_own() -> void:
	for sock: GuardianData in [COMMON, GENERAL, HOLEY, BABY] as Array[GuardianData]:
		var build: RunBuild = RunBuild.new()
		build.guardian_id = sock.id
		build.no_allies = sock.freed_power != null
		var own: int = 0
		for relic: RelicData in SHOP.relics:
			if relic.guardians.is_empty():
				continue
			assert_eq(relic.fits(build), relic.guardians.has(sock.id), "%s and %s" % [relic.id, sock.id])
			own += 1 if relic.fits(build) else 0
			assert_true(relic.fits(build) == false or relic.modifiers.size() + relic.triggers.size() > 0, "%s does something" % relic.id)
		assert_eq(own, 2, "two for %s" % sock.id)


func test_the_tug_of_war_needs_crew_and_weapons() -> void:
	await _play(COMMON)
	var crowd: CrowdManager = _main.arena.crowd
	crowd.teamwork = 0.1
	crowd.weapons_in_hand = 3
	for k: int in 60:
		crowd.spawn_unit(0, ALLY, Vector3(float(k % 10), 0.0, float(k) * 0.2))
	assert_almost(crowd.crowd_factor(), 1.2, 0.001, "3 weapons and the 50 allies he can have: two pairs")
	crowd.weapons_in_hand = 1
	assert_almost(crowd.crowd_factor(), 1.1, 0.001, "one weapon alone: one pair")
	_leave()


func test_the_bottle_heals_on_a_perfect_dodge() -> void:
	await _play(BABY)
	GameState.stats.set_source(&"test:bottle", (load("res://data/relics/mamadeira.tres") as RelicData).modifiers)
	_main.guardian.hp = 3.0
	_main.dodge_blast.blast(Vector3.ZERO)
	assert_almost(_main.guardian.hp, 4.5, 0.001, "a sip")
	_leave()
