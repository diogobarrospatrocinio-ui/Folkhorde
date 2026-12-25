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

func test_cards_have_at_least_one_attribute_and_one_dom() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	for s: int in 200:
		rng.seed = s
		var build: RunBuild = RunBuild.new()
		build.add_weapon(ZARABATANA)
		var cards: Array[LevelUpCard] = CardDraw.draw(LEVEL_UP, build, rng)
		assert_eq(cards.size(), 3, "3 cards")
		var attributes: int = 0
		var boons: int = 0
		var ids: Dictionary = {}
		for card: LevelUpCard in cards:
			if card.kind == LevelUpCard.Kind.ATTRIBUTE:
				attributes += 1
			else:
				boons += 1
			assert_false(ids.has(card.item_id()), "no duplicate card")
			ids[card.item_id()] = true
		assert_true(attributes >= 1 and boons >= 1, "seed %d: %d attributes, %d Dons" % [s, attributes, boons])


func test_cards_respect_slots_and_max_level() -> void:
	var build: RunBuild = RunBuild.new()
	for k: int in LEVEL_UP.boon_slots:
		assert_eq(build.level_boon(LEVEL_UP.boons[k], LEVEL_UP.boon_slots), 1, "Dom %d" % k)
	assert_eq(build.level_boon(LEVEL_UP.boons[LEVEL_UP.boon_slots], LEVEL_UP.boon_slots), 0, "no free slot")
	assert_eq(build.level_boon(LEVEL_UP.attributes[0], LEVEL_UP.boon_slots), 1, "an attribute takes no slot")
	for card: LevelUpCard in CardDraw.candidates(LEVEL_UP, build):
		if card.kind == LevelUpCard.Kind.BOON:
			assert_eq(card.new_level, 2, "only the Dons already taken")
	for n: int in LEVEL_UP.boons[0].max_level:
		build.level_boon(LEVEL_UP.boons[0], LEVEL_UP.boon_slots)
	for card: LevelUpCard in CardDraw.candidates(LEVEL_UP, build):
		assert_false(card.item_id() == LEVEL_UP.boons[0].id, "a maxed Dom is never offered")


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
	var growth: float = 1.0 + SHOP.price_growth_per_wave
	assert_eq(SHOP.price_at_wave(20, 2), roundi(20.0 * growth), "dearer every wave")
	assert_eq(SHOP.price_at_wave(100, 6), roundi(100.0 * pow(growth, 5.0)), "compounded")
	assert_eq(SHOP.reroll_cost(0), 3, "first reroll 3 Luz")
	assert_eq(SHOP.reroll_cost(1), 5, "then +2")
	assert_eq(SHOP.reroll_cost(3), 9, "3 + 2 x 3")
	assert_eq(SHOP.offer_count, 5, "5 offers")
	assert_eq(SHOP.rarity_colors.size(), 4, "white, blue, purple, gold")


func test_shop_buy_reroll_and_lock() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	var build: RunBuild = RunBuild.new()
	shop.open_shop(2, build)
	assert_eq(shop.offers.size(), 5, "5 slots")
	assert_true(shop.offers[0] is WeaponOffer, "the first one is a weapon")
	for k: int in shop.offers.size():
		assert_true(shop.offers[k] != null and shop.offers[k].price > 0, "slot %d is for sale" % k)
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
	var slot: int = -1
	for k: int in shop.offers.size():
		if shop.offers[k] is RelicOffer:
			slot = k
	var price: int = shop.offers[slot].price
	var bought: RelicData = (shop.offers[slot] as RelicOffer).relic
	assert_true(shop.buy(slot), "buy")
	assert_eq(GameState.luz, 97 - price, "paid")
	assert_true(shop.offers[slot] == null, "slot emptied")
	assert_eq(build.relic_count(bought.id), 1, "relic owned")
	assert_eq(build.relic_paid[bought.id], price, "and what it cost is remembered")
	shop.open_shop(3, build)
	assert_eq(shop.reroll_cost(), 3, "reroll cost resets in a new shop")
	shop.free()
	GameState.start_run(0)


func test_common_relics_add_up_and_the_others_are_unique() -> void:
	var build: RunBuild = RunBuild.new()
	var common: RelicData = load("res://data/relics/presa_de_onca.tres") as RelicData
	var rare: RelicData = load("res://data/relics/curare.tres") as RelicData
	for k: int in 3:
		assert_true(build.add_relic(common, 10), "copy %d" % (k + 1))
	assert_eq(build.relic_count(common.id), 3, "3 copies")
	assert_true(build.add_relic(rare, 30), "a rare one")
	assert_false(build.add_relic(rare, 30), "only once")
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	shop.build = build
	var ids: Array[StringName] = []
	for offer: ShopOffer in shop._relic_pool([]):
		ids.append(offer.offer_id())
	assert_true(ids.has(common.id), "the common one is still on sale")
	assert_false(ids.has(rare.id), "the rare one is not")
	shop.free()


func test_two_equal_weapons_combine() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	var build: RunBuild = RunBuild.new()
	build.weapon_slots = 2
	shop.open_shop(2, build)
	var a: OwnedWeapon = build.add_weapon(ZARABATANA, 1, 20)
	assert_false(shop.combine(a), "nothing to combine with")
	var b: OwnedWeapon = build.add_weapon(ZARABATANA, 1, 24)
	assert_false(build.can_take_weapon(BORDUNA, 1), "hands full")
	assert_true(shop.combine(b), "two equal ones")
	assert_eq([build.weapons.size(), b.level, b.paid], [1, 2, 44], "one of level 2, worth both")
	build.add_weapon(BORDUNA, 1, 20)
	assert_true(build.add_weapon(ZARABATANA, 1, 20) == null, "hands full and no equal")
	assert_true(build.add_weapon(BORDUNA, 1, 20) != null, "hands full, but the equal one takes it")
	assert_eq([build.weapons.size(), build.weapon_level(BORDUNA.id)], [2, 2], "combined at once")
	var top: OwnedWeapon = build.weapons[0]
	top.level = ZARABATANA.max_level
	build.weapons[1].data = ZARABATANA
	build.weapons[1].level = ZARABATANA.max_level
	assert_false(build.can_combine(top), "the top level has nowhere to go")
	shop.free()
	GameState.start_run(0)


func test_sell_gives_half_back() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	var build: RunBuild = RunBuild.new()
	var first: OwnedWeapon = build.add_weapon(ZARABATANA, 1, 20)
	assert_false(shop.sell_weapon(first), "the shop is closed")
	shop.open_shop(2, build)
	assert_false(shop.sell_weapon(first), "never without a weapon")
	build.add_weapon(BORDUNA, 1, 30)
	GameState.luz = 0
	assert_true(shop.sell_weapon(first), "sold")
	assert_eq(GameState.luz, 10, "half of 20")
	var relic: RelicData = load("res://data/relics/presa_de_onca.tres") as RelicData
	build.add_relic(relic, 20)
	build.add_relic(relic, 40)
	assert_true(shop.sell_relic(relic), "one copy sold")
	assert_eq([GameState.luz, build.relic_count(relic.id)], [25, 1], "half of the average price")
	shop.free()
	GameState.start_run(0)


func test_shop_leans_a_little_towards_the_path() -> void:
	var paths: PathSet = SHOP.paths
	var build: RunBuild = RunBuild.new()
	var fire: Array[StringName] = [&"fogo"]
	var crowd: Array[StringName] = [&"multidao"]
	assert_almost(paths.lean_for(fire, build), 1.0, 0.001, "no path yet")
	build.add_weapon(load("res://data/weapons/fogo_de_tocha.tres") as WeaponData, 4)
	for k: int in 6:
		build.add_relic(load("res://data/relics/brasa_de_angico.tres") as RelicData)
	assert_almost(paths.lean_for(fire, build), 1.0 + paths.lean, 0.001, "the whole lean")
	assert_almost(paths.lean_for(crowd, build), 1.0, 0.001, "the others stay the same")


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


## The numbers are tuned in the .tres; what each item does stays.
func test_relics_and_boons_do_what_their_name_says() -> void:
	var expect: Dictionary = {
		"res://data/relics/dente_do_lobisomem.tres": [[StatModifierData.Stat.ALLY_ATTACK_SPEED, true]],
		"res://data/relics/escama_da_iara.tres": [[StatModifierData.Stat.AURA_RADIUS, true]],
		"res://data/relics/voto_de_silencio.tres": [[StatModifierData.Stat.WEAPON_DAMAGE, true], [StatModifierData.Stat.CREW_POWER, false]],
		"res://data/relics/lua_nova.tres": [[StatModifierData.Stat.FUSION_COUNT, true], [StatModifierData.Stat.FUSION_MAX_LEVEL, true], [StatModifierData.Stat.ALLY_CAP, false]],
		"res://data/boons/aura_ampla.tres": [[StatModifierData.Stat.AURA_RADIUS, true]],
		"res://data/boons/fileiras_maiores.tres": [[StatModifierData.Stat.ALLY_CAP, true]],
		"res://data/boons/sangue_valente.tres": [[StatModifierData.Stat.CREW_POWER, true], [StatModifierData.Stat.ALLY_ATTACK_SPEED, true]],
		"res://data/boons/couro_grosso.tres": [[StatModifierData.Stat.CREW_POWER, true]],
	}
	for path: String in expect:
		var res: Resource = load(path)
		var mods: Array[StatModifierData] = (res as RelicData).modifiers if res is RelicData else (res as BoonData).modifiers_per_level
		var wanted: Array = expect[path]
		assert_eq(mods.size(), wanted.size(), "%s modifier count" % path)
		for k: int in mini(mods.size(), wanted.size()):
			assert_eq(int(mods[k].stat), int(wanted[k][0]), "%s stat %d" % [path, k])
			assert_eq(StatText.is_good(mods[k].stat, mods[k].value), bool(wanted[k][1]), "%s helps or costs %d" % [path, k])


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
	assert_eq(crowd.ally_cap, 80 + 5 * roundi(FILEIRAS.modifiers_per_level[0].value), "5 levels over the base of 80")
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
