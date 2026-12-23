extends UnitTest
## Etapa 4: waves from data, XP curve, level-up card rules, shop prices and rerolls,
## stat modifier stacking.

const WAVES: WaveSet = preload("res://data/waves/wave_set.tres")
const XP: XpConfig = preload("res://data/xp_config.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const ZARABATANA: WeaponData = preload("res://data/weapons/zarabatana.tres")
const BORDUNA: WeaponData = preload("res://data/weapons/borduna.tres")
const AURA_AMPLA: BoonData = preload("res://data/boons/aura_ampla.tres")
const FILEIRAS: BoonData = preload("res://data/boons/fileiras_maiores.tres")


# --- Waves --------------------------------------------------------------------

func test_wave_durations_come_from_data() -> void:
	assert_eq(WAVES.count(), 15, "15 waves")
	for n: int in range(1, 16):
		var wave: WaveData = WAVES.wave(n)
		assert_true(wave != null, "wave %d exists" % n)
		if wave == null:
			continue
		assert_eq(wave.wave_number, n, "wave %d number" % n)
		var expected: float = minf(20.0 + 5.0 * float(n - 1), 60.0)
		if n == 5 or n == 10:
			# Boss waves last until the boss falls, at most 90 s (design table).
			expected = 90.0
		assert_almost(wave.duration_seconds, expected, 0.001, "wave %d duration" % n)
	assert_true(WAVES.wave(5).boss != null and WAVES.wave(5).boss.id == &"lobisomem", "wave 5 has the Lobisomem")
	assert_true(WAVES.wave(15).until_the_end, "wave 15 lasts until the Cuca falls")
	for n: int in [5, 10, 15]:
		assert_true(WAVES.wave(n).is_boss_wave, "wave %d is marked as a boss wave in data" % n)


func test_curupira_from_wave_8_and_mula_from_wave_11() -> void:
	for n: int in range(1, 16):
		var ids: Array[StringName] = []
		for unit: UnitData in WAVES.wave(n).units:
			ids.append(unit.id)
			assert_true(unit.first_wave <= n, "wave %d: %s can appear" % [n, unit.id])
		assert_eq(ids.has(&"curupira"), n >= 8, "Curupira in wave %d" % n)
		assert_eq(ids.has(&"mula"), n >= 11, "Mula in wave %d" % n)
		assert_eq(WAVES.wave(n).weights.size(), ids.size(), "wave %d: one weight per type" % n)
	assert_eq(WAVES.wave(14).units.size(), 6, "wave 14: every type")


func test_onca_from_wave_4_and_saci_from_wave_6() -> void:
	for n: int in range(1, 16):
		var ids: Array[StringName] = []
		for unit: UnitData in WAVES.wave(n).units:
			ids.append(unit.id)
		assert_eq(ids.has(&"onca"), n >= 4, "onça in wave %d" % n)
		assert_eq(ids.has(&"saci"), n >= 6, "saci in wave %d" % n)


func test_wave_manager_ends_the_wave_when_time_is_up() -> void:
	var waves: WaveManager = WaveManager.new()
	waves.wave_set = WAVES
	var ended: Array[int] = []
	waves.wave_finished.connect(func(n: int) -> void: ended.append(n))
	assert_true(waves.start_wave(1), "wave 1 starts")
	assert_eq(GameState.wave, 1, "GameState wave")
	for k: int in 19 * 60:
		waves._physics_process(1.0 / 60.0)
	assert_true(waves.running, "still running at 19 s")
	for k: int in 2 * 60:
		waves._physics_process(1.0 / 60.0)
	assert_false(waves.running, "ended after 20 s")
	assert_eq(ended, [1] as Array[int], "wave_finished(1)")
	assert_true(waves.has_next_wave(), "there is a wave 2")
	waves.start_wave(15)
	assert_false(waves.has_next_wave(), "15 is the last wave")
	waves.free()
	GameState.start_run(0)


func test_wave_13_horde_doubles_max_alive() -> void:
	var wave: WaveData = WAVES.wave(13)
	assert_eq(wave.max_alive_at(1.0), wave.max_alive * 2, "horde at the start")
	assert_eq(wave.max_alive_at(wave.horde_seconds + 1.0), wave.max_alive, "normal after the horde")


# --- XP -----------------------------------------------------------------------

func test_xp_curve() -> void:
	assert_eq(XP.xp_to_next(1), 10, "level 1 -> 2: 10 XP")
	assert_eq(XP.xp_to_next(2), 52, "level 2 -> 3: 52 XP")
	assert_eq(XP.xp_to_next(5), 178, "10 + 42 x 4")
	assert_eq(XP.xp_common, 1, "common 1")
	assert_eq(XP.xp_elite, 10, "elite 10")
	assert_eq(XP.xp_boss, 50, "boss 50")
	# About 6,000 XP in a whole run (robots of Etapa 11): 15 to 18 levels (design section 8.5).
	var level: int = 1
	var left: int = 6000
	while left >= XP.xp_to_next(level):
		left -= XP.xp_to_next(level)
		level += 1
	assert_true(level >= 15 and level <= 18, "level at the end of a whole run: %d" % level)


func test_xp_levels_queue_choices() -> void:
	var system: LevelUpSystem = _make_system()
	var opened: Array[int] = [0]
	system.choice_needed.connect(func(_cards: Array[LevelUpCard]) -> void: opened[0] += 1)
	system.add_xp(9)
	assert_eq(system.level, 1, "9 XP: still level 1")
	assert_false(system.choosing, "no choice yet")
	system.add_xp(1 + 52)
	assert_eq(system.level, 3, "62 XP: level 3")
	assert_eq(system.pending, 2, "two choices queued")
	assert_true(system.choosing, "first choice open")
	assert_eq(opened[0], 1, "one screen at a time")
	assert_true(system.choose(0), "first choice")
	assert_eq(opened[0], 2, "second choice opens")
	assert_true(system.choose(0), "second choice")
	assert_false(system.choosing, "done")
	assert_eq(system.pending, 0, "nothing pending")
	system.free()


# --- Cards ----------------------------------------------------------------------

func test_cards_have_at_least_one_weapon_and_one_boon() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for s: int in 200:
		rng.seed = s
		var build: RunBuild = RunBuild.new()
		build.level_weapon(ZARABATANA, LEVEL_UP.weapon_slots)
		var cards: Array[LevelUpCard] = CardDraw.draw(LEVEL_UP, build, rng)
		assert_eq(cards.size(), 3, "3 cards")
		var weapons: int = 0
		var boons: int = 0
		var ids: Dictionary = {}
		for card: LevelUpCard in cards:
			if card.kind == LevelUpCard.Kind.WEAPON:
				weapons += 1
			else:
				boons += 1
			assert_false(ids.has(card.item_id()), "no duplicate card")
			ids[card.item_id()] = true
		assert_true(weapons >= 1 and boons >= 1, "seed %d: %d weapons, %d boons" % [s, weapons, boons])


func test_cards_respect_slots_and_max_level() -> void:
	var config: LevelUpConfig = LEVEL_UP.duplicate() as LevelUpConfig
	config.weapon_slots = 1
	var build: RunBuild = RunBuild.new()
	build.level_weapon(ZARABATANA, config.weapon_slots)
	assert_eq(build.level_weapon(BORDUNA, config.weapon_slots), 0, "no free weapon slot")
	for card: LevelUpCard in CardDraw.candidates(config, build):
		if card.kind == LevelUpCard.Kind.WEAPON:
			assert_eq(card.item_id(), &"zarabatana", "only the owned weapon can level up")
			assert_eq(card.new_level, 2, "next level")
	for n: int in 4:
		build.level_weapon(ZARABATANA, config.weapon_slots)
	assert_eq(build.weapon_level(&"zarabatana"), 5, "max level 5")
	assert_eq(build.level_weapon(ZARABATANA, config.weapon_slots), 0, "no level 6")
	var weapons_left: int = 0
	for card: LevelUpCard in CardDraw.candidates(config, build):
		if card.kind == LevelUpCard.Kind.WEAPON:
			weapons_left += 1
	assert_eq(weapons_left, 0, "a maxed weapon is never offered")
	# Only boons possible: the draw still gives 3 cards, all Dons.
	var cards: Array[LevelUpCard] = CardDraw.draw(config, build, RandomNumberGenerator.new())
	assert_eq(cards.size(), 3, "3 Dons when no weapon is possible")


func test_card_draw_is_deterministic() -> void:
	var a: RandomNumberGenerator = RandomNumberGenerator.new()
	var b: RandomNumberGenerator = RandomNumberGenerator.new()
	a.seed = 99
	b.seed = 99
	var build: RunBuild = RunBuild.new()
	var first: Array[StringName] = []
	var second: Array[StringName] = []
	for card: LevelUpCard in CardDraw.draw(LEVEL_UP, build, a):
		first.append(card.item_id())
	for card: LevelUpCard in CardDraw.draw(LEVEL_UP, build, b):
		second.append(card.item_id())
	assert_eq(first, second, "same seed, same cards")


func test_free_reroll_and_skip() -> void:
	var system: LevelUpSystem = _make_system()
	system.add_xp(10)
	assert_true(system.choosing, "choice open")
	assert_eq(system.rerolls_left, 1, "1 free reroll")
	assert_true(system.reroll(), "reroll works")
	assert_eq(system.cards.size(), 3, "3 new cards")
	assert_false(system.reroll(), "only one free reroll")
	var luz_before: int = GameState.luz
	assert_true(system.skip(), "skip works")
	assert_eq(GameState.luz - luz_before, 10, "Pular gives +10 Luz")
	assert_false(system.choosing, "closed after skip")
	system.add_xp(system.xp_to_next())
	assert_eq(system.rerolls_left, 1, "a new level-up has its own free reroll")
	system.free()


func test_boon_card_adds_a_stat_source() -> void:
	var system: LevelUpSystem = _make_system()
	system.build.level_boon(AURA_AMPLA, 4)
	GameState.stats.set_source(&"boon:aura_ampla", AURA_AMPLA.modifiers_per_level, 1.0)
	system.add_xp(10)
	var index: int = -1
	for k: int in system.cards.size():
		if system.cards[k].kind == LevelUpCard.Kind.BOON:
			index = k
	var card: LevelUpCard = system.cards[index]
	system.choose(index)
	var source: StringName = StringName("boon:" + String(card.boon.id))
	assert_true(GameState.stats.has_source(source), "Dom applied as a stat source")
	system.free()


# --- Shop -----------------------------------------------------------------------

func test_shop_price_and_reroll_cost() -> void:
	assert_eq(SHOP.price_at_wave(20, 1), 20, "wave 1: base price")
	assert_eq(SHOP.price_at_wave(20, 2), roundi(20.0 * 1.16), "+16% per wave")
	assert_eq(SHOP.price_at_wave(100, 6), roundi(100.0 * pow(1.16, 5.0)), "compounded")
	assert_eq(SHOP.reroll_cost(0), 3, "first reroll 3 Luz")
	assert_eq(SHOP.reroll_cost(1), 5, "then +2")
	assert_eq(SHOP.reroll_cost(3), 9, "3 + 2 x 3")
	assert_eq(SHOP.offer_count, 4, "4 offers")
	assert_eq(SHOP.rarity_colors.size(), 4, "white, blue, purple, gold")


func test_shop_buy_reroll_and_lock() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	var build: RunBuild = RunBuild.new()
	shop.open_shop(2, build)
	assert_eq(shop.offers.size(), 4, "4 slots")
	var shown: int = 0
	for offer: ShopOffer in shop.offers:
		if offer != null:
			shown += 1
			var base: int = (offer as RelicOffer).relic.base_price if offer is RelicOffer else (offer as TotemOffer).totem.base_price
			assert_eq(offer.price, SHOP.price_at_wave(base, 2), "price at wave 2")
	assert_eq(shown, 4, "4 offers")
	GameState.luz = 0
	assert_false(shop.reroll(), "no Luz, no reroll")
	assert_false(shop.buy(0), "no Luz, no purchase")
	GameState.luz = 100
	shop.toggle_lock(1)
	var locked_id: StringName = shop.offers[1].offer_id()
	assert_true(shop.reroll(), "reroll")
	assert_eq(GameState.luz, 97, "first reroll costs 3")
	assert_eq(shop.reroll_cost(), 5, "next reroll costs 5")
	assert_true(shop.offers.any(func(o: ShopOffer) -> bool: return o != null and o.offer_id() == locked_id), "locked offer kept")
	var price: int = shop.offers[0].price
	var bought_id: StringName = shop.offers[0].offer_id()
	assert_true(shop.buy(0), "buy")
	assert_eq(GameState.luz, 97 - price, "paid")
	assert_true(shop.offers[0] == null, "slot emptied")
	if String(bought_id).begins_with(TotemOffer.ID_PREFIX):
		assert_eq(build.totem_count(StringName(String(bought_id).trim_prefix(TotemOffer.ID_PREFIX))), 1, "Totem owned")
	else:
		assert_true(build.has_relic(bought_id), "relic owned")
	# Next shop: the reroll price resets and the owned relic is never offered again.
	shop.open_shop(3, build)
	assert_eq(shop.reroll_cost(), 3, "reroll cost resets in a new shop")
	for offer: ShopOffer in shop.offers:
		if offer is RelicOffer:
			assert_false(build.has_relic(offer.offer_id()), "owned relic not offered")
	shop.free()
	GameState.start_run(0)


func test_shop_offers_are_deterministic() -> void:
	var lists: Array[Array] = []
	for run: int in 2:
		GameState.start_run(77)
		var shop: ShopSystem = ShopSystem.new()
		shop.config = SHOP
		shop.open_shop(1, RunBuild.new())
		var ids: Array[StringName] = []
		for offer: ShopOffer in shop.offers:
			ids.append(offer.offer_id() if offer != null else &"")
		lists.append(ids)
		shop.free()
	assert_eq(lists[0], lists[1], "same seed, same offers")
	GameState.start_run(0)


# --- Stat modifiers ----------------------------------------------------------------

func test_stat_modifiers_stack() -> void:
	var stats: StatModifiers = StatModifiers.new()
	var seen: Array[int] = [0]
	stats.changed.connect(func() -> void: seen[0] += 1)
	var aura: Array[StatModifierData] = [StatModifierData.make(StatModifierData.Stat.AURA_RADIUS, 0.5)]
	stats.set_source(&"boon:aura_ampla", aura, 3.0)
	assert_almost(stats.value(StatModifierData.Stat.AURA_RADIUS), 1.5, 0.0001, "level 3 = 3 x 0.5 m")
	var relic: Array[StatModifierData] = [StatModifierData.make(StatModifierData.Stat.AURA_RADIUS, 1.0)]
	stats.set_source(&"relic:escama_da_iara", relic)
	assert_almost(stats.value(StatModifierData.Stat.AURA_RADIUS), 2.5, 0.0001, "Dom + relic add up")
	var damage: Array[StatModifierData] = [StatModifierData.make(StatModifierData.Stat.ALLY_DAMAGE, 0.08)]
	stats.set_source(&"boon:sangue_valente", damage, 2.0)
	assert_almost(stats.multiplier(StatModifierData.Stat.ALLY_DAMAGE), 1.16, 0.0001, "+8% x 2 = x1.16")
	stats.set_source(&"boon:aura_ampla", aura, 4.0)
	assert_almost(stats.value(StatModifierData.Stat.AURA_RADIUS), 3.0, 0.0001, "levelling a source replaces it")
	stats.remove_source(&"relic:escama_da_iara")
	assert_almost(stats.value(StatModifierData.Stat.AURA_RADIUS), 2.0, 0.0001, "source removed")
	var shell: Array[StatModifierData] = [StatModifierData.make(StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, -0.2)]
	stats.set_source(&"relic:casco", shell)
	assert_almost(stats.multiplier(StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN), 0.8, 0.0001, "-20% damage taken")
	assert_eq(seen[0], 6, "changed emitted on every change (5 sets + 1 removal)")
	stats.clear()
	assert_almost(stats.value(StatModifierData.Stat.AURA_RADIUS), 0.0, 0.0001, "cleared")


func test_relic_and_boon_data_match_the_design() -> void:
	var expect: Dictionary = {
		"res://data/relics/dente_do_lobisomem.tres": [[StatModifierData.Stat.ALLY_ATTACK_SPEED, 0.10]],
		"res://data/relics/escama_da_iara.tres": [[StatModifierData.Stat.AURA_RADIUS, 1.0]],
		"res://data/relics/casco_do_jabuti.tres": [[StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, -0.20], [StatModifierData.Stat.GUARDIAN_MAX_HP, 10.0]],
		"res://data/relics/olho_da_coruja.tres": [[StatModifierData.Stat.MAGNET_RADIUS, 0.60]],
		"res://data/boons/aura_ampla.tres": [[StatModifierData.Stat.AURA_RADIUS, 0.5]],
		"res://data/boons/fileiras_maiores.tres": [[StatModifierData.Stat.ALLY_CAP, 8.0]],
		"res://data/boons/sangue_valente.tres": [[StatModifierData.Stat.ALLY_DAMAGE, 0.08]],
		"res://data/boons/couro_grosso.tres": [[StatModifierData.Stat.ALLY_HP, 0.10]],
	}
	for path: String in expect:
		var res: Resource = load(path)
		var mods: Array[StatModifierData] = (res as RelicData).modifiers if res is RelicData else (res as BoonData).modifiers_per_level
		var wanted: Array = expect[path]
		assert_eq(mods.size(), wanted.size(), "%s modifier count" % path)
		for k: int in mini(mods.size(), wanted.size()):
			assert_eq(int(mods[k].stat), int(wanted[k][0]), "%s stat %d" % [path, k])
			assert_almost(mods[k].value, float(wanted[k][1]), 0.0001, "%s value %d" % [path, k])


func test_fileiras_maiores_never_passes_the_hard_cap() -> void:
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = preload("res://data/crowd_config.tres")
	crowd.arena_data = preload("res://data/arenas/arena_default.tres")
	var types: Array[UnitData] = [preload("res://data/units/sapo.tres")]
	crowd.unit_types = types
	crowd.setup()
	var stats: StatModifiers = StatModifiers.new()
	stats.set_source(&"boon:fileiras_maiores", FILEIRAS.modifiers_per_level, 5.0)
	crowd.set_ally_cap(crowd.config.ally_cap_base + roundi(stats.value(StatModifierData.Stat.ALLY_CAP)))
	assert_eq(crowd.ally_cap, 120, "80 + 40 = 120 (the hard cap)")
	stats.set_source(&"relic:extra", [StatModifierData.make(StatModifierData.Stat.ALLY_CAP, 30.0)] as Array[StatModifierData])
	crowd.set_ally_cap(crowd.config.ally_cap_base + roundi(stats.value(StatModifierData.Stat.ALLY_CAP)))
	assert_eq(crowd.ally_cap, 120, "never above the hard cap")
	crowd.free()


func test_level_up_screen_waits_while_held() -> void:
	# Boss recruitment: the cards wait until the big "SE JUNTA À LEGIÃO" text is gone.
	var system: LevelUpSystem = _make_system()
	system.hold()
	system.add_xp(XP.xp_boss)
	assert_true(system.pending > 0, "the level still counts while held")
	assert_false(system.choosing, "no cards while held")
	system.release()
	assert_true(system.choosing, "the cards open on release")
	assert_false(system.is_held(), "released")
	system.free()


func _make_system() -> LevelUpSystem:
	GameState.start_run(3)
	var system: LevelUpSystem = LevelUpSystem.new()
	system.xp_config = XP
	system.config = LEVEL_UP
	system.setup(null, null, ZARABATANA)
	return system
