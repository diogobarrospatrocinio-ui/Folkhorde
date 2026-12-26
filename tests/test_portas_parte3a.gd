extends UnitTest
## Grande Atualização, Parte 3A: credit, bargains and chests (7.3), what every shop has (7.4), the
## two doors (7.5) and the count of the wave (7.7).

const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const DOORS: DoorConfig = preload("res://data/doors/door_config.tres")
const WAVES: WaveSet = preload("res://data/waves/wave_set.tres")
const SLING: WeaponData = preload("res://data/weapons/zarabatana.tres")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")

var _shop: ShopSystem
var _build: RunBuild


func _open(wave: int = 3, luz: int = 0) -> void:
	GameState.start_run(77)
	GameState.luz = luz
	_build = RunBuild.new()
	_build.weapon_slots = 6
	_build.add_weapon(SLING, 1, 10)
	_shop = ShopSystem.new()
	_shop.config = SHOP
	_shop.last_wave = 15
	runner.add_child(_shop)
	_shop.open_shop(wave, _build)


func _close() -> void:
	_shop.free()
	GameState.start_run(0)


func _offer(offer: ShopOffer) -> void:
	offer.update_price(SHOP, _shop.wave, _build)
	_shop.offers[0] = offer


# --- 7.3 --------------------------------------------------------------------------------------

func test_credit_is_paid_with_half_more_at_the_end_of_the_wave() -> void:
	_open()
	var relic: RelicData = load("res://data/relics/corda_de_tucum.tres") as RelicData
	_offer(RelicOffer.new(relic))
	var price: int = _shop.offers[0].price
	assert_true(_shop.can_credit(0), "no Retalhos: credit")
	assert_eq(_shop.credit_price(0), ceili(price * 1.5), "half more")
	assert_true(_shop.buy_on_credit(0), "taken")
	assert_eq(GameState.luz, 0, "nothing paid now")
	assert_true(_build.has_relic(relic.id), "it is there already")
	assert_false(_shop.can_sell_relic(relic), "what is owed cannot be sold")
	for k: int in range(1, _shop.offers.size()):
		assert_false(_shop.can_credit(k), "one debt at a time")
	GameState.luz = ceili(price * 1.5) + 7
	assert_eq(_shop.settle_debt(), ShopDebt.Outcome.PAID, "paid")
	assert_eq(GameState.luz, 7, "the change is of the player")
	assert_true(_build.has_relic(relic.id) and _shop.can_sell_relic(relic), "and the item too")
	assert_eq(_shop.settle_debt(), ShopDebt.Outcome.NONE, "only once")
	_close()


func test_without_enough_he_takes_that_item_and_what_there_is() -> void:
	var ids: Array[String] = ["relic", "weapon", "totem", "training"]
	for kind: String in ids:
		_open(6)
		var before: int = _build.weapons.size()
		var offer: ShopOffer
		match kind:
			"relic":
				offer = RelicOffer.new(load("res://data/relics/corda_de_tucum.tres") as RelicData)
			"weapon":
				offer = WeaponOffer.new(load("res://data/weapons/geleca.tres") as WeaponData, 1)
			"totem":
				offer = TotemOffer.new(SHOP.totems[0])
			_:
				offer = _shop._training_pool([] as Array[StringName])[0]
		_offer(offer)
		assert_true(_shop.buy_on_credit(0), "%s on credit" % kind)
		assert_true(_build.weapons.size() + _build.relics.size() + _build.totem_count(SHOP.totems[0].id) + _levels() > before, "%s arrived" % kind)
		GameState.luz = 3
		assert_eq(_shop.settle_debt(), ShopDebt.Outcome.TAKEN, "%s taken back" % kind)
		assert_eq(GameState.luz, 0, "with what there was")
		assert_eq(_build.weapons.size() + _build.relics.size() + _build.totem_count(SHOP.totems[0].id) + _levels(), before, "%s is gone, and only it" % kind)
		_close()


func _levels() -> int:
	var total: int = 0
	for unit: StringName in _build.training.keys():
		total += _build.training_level(unit)
	return total


func test_a_combined_weapon_only_loses_the_copy_that_was_owed() -> void:
	_open()
	_offer(WeaponOffer.new(SLING, 1))
	_shop.buy_on_credit(0)
	for weapon: OwnedWeapon in _build.weapons.duplicate():
		if _build.weapons.has(weapon):
			_shop.combine(weapon)
	assert_eq(_build.weapons.size(), 1, "combined")
	assert_eq(_build.weapons[0].level, 2, "level 2")
	assert_eq(_shop.settle_debt(), ShopDebt.Outcome.TAKEN, "no money")
	assert_eq(_build.weapons.size(), 1, "never without a weapon")
	assert_eq(_build.weapons[0].level, 1, "one level less")
	_close()


func test_no_credit_in_the_last_shop() -> void:
	_open(15)
	_offer(WeaponOffer.new(SLING, 1))
	assert_false(_shop.can_credit(0), "there is no next wave to pay in")
	_close()


func test_one_bargain_per_shop_that_shows_what_is_wrong() -> void:
	_open()
	for round_: int in 12:
		_shop.close_shop()
		_shop.offers.clear()
		_shop.open_shop(3 + round_ % 9, _build)
		var found: int = 0
		for offer: ShopOffer in _shop.offers:
			if offer != null and offer.defect != null:
				found += 1
				var kind: ShopOffer = null
				if offer is WeaponOffer:
					kind = WeaponOffer.new((offer as WeaponOffer).weapon, (offer as WeaponOffer).level)
				else:
					kind = RelicOffer.new((offer as RelicOffer).relic)
				kind.update_price(SHOP, _shop.wave, _build)
				assert_true(absi(offer.price - roundi(kind.price * 0.4)) <= 1, "60%% off (%d of %d)" % [offer.price, kind.price])
				var lines: Array[EffectLine] = offer.card_lines(_build)
				assert_true(lines[-1].mood == EffectLine.Mood.LOSS, "the loss is on the card")
		assert_true(found <= 1, "one at most")
		if round_ == 0:
			assert_eq(found, 1, "and there is one")
	_close()


func test_the_defect_comes_with_the_item_and_goes_with_it() -> void:
	_open(3, 500)
	var offer: WeaponOffer = WeaponOffer.new(load("res://data/weapons/geleca.tres") as WeaponData, 1)
	offer.defect = SHOP.defects[0]
	_offer(offer)
	var wrong: StatModifierData = offer.defect.modifiers[0]
	var stat: StatModifierData.Stat = wrong.stat
	var before: float = _total(stat)
	assert_true(_shop.buy(0), "bought")
	assert_true(is_equal_approx(_total(stat) - before, 0.0) == false, "the defect counts")
	assert_true(_shop.sell_weapon(_build.weapons[1]), "sold")
	assert_almost(_total(stat), before, 0.0001, "and it is gone")
	_close()


func _total(stat: StatModifierData.Stat) -> float:
	return GameState.stats.multiplier(stat)


# --- 7.4 --------------------------------------------------------------------------------------

func test_every_shop_has_something_good_and_a_temptation() -> void:
	_open()
	_build.add_weapon(load("res://data/weapons/geleca.tres") as WeaponData, 2, 10)
	for round_: int in 25:
		_shop.close_shop()
		_shop.offers.clear()
		_shop.open_shop(2 + round_ % 13, _build)
		var good: int = 0
		var other: int = 0
		for offer: ShopOffer in _shop.offers:
			good += 1 if _shop.suits(offer) else 0
			other += 1 if _shop.tempts(offer) else 0
		assert_true(good >= 1, "something good in shop %d" % round_)
		assert_true(other >= 1, "something from another way in shop %d" % round_)
	_close()


# --- 7.5 --------------------------------------------------------------------------------------

func test_the_doors_are_different_and_the_same_for_a_seed() -> void:
	var kinds: Dictionary[StringName, int] = {}
	for run_seed: int in 40:
		var plans: Array[PackedStringArray] = []
		var elites: int = 0
		for again: int in 2:
			GameState.start_run(run_seed)
			var plan: DoorPlan = DoorPlan.make(DOORS, WAVES, GameState.rng_doors)
			var told: PackedStringArray = PackedStringArray()
			for wave: int in DOORS.waves:
				var pair: Array[WaveDoor] = plan.doors_before(wave)
				assert_eq(pair.size(), 2, "two doors before wave %d" % wave)
				assert_true(pair[0].data != pair[1].data, "different kinds")
				assert_false(pair[0].toys.has(pair[1].toys[0]) and pair[0].toys.has(pair[1].toys[1]), "different toys")
				for door: WaveDoor in pair:
					told.append(door.summary())
					assert_eq(door.toys.size(), 2, "two toys")
					for toy: UnitData in door.toys:
						assert_true(WAVES.wave(wave).units.has(toy), "%s is already known in wave %d" % [toy.id, wave])
					if again == 0:
						kinds[door.data.id] = kinds.get(door.data.id, 0) + 1
						elites += 1 if door.data.extra_elites > 0 else 0
			plans.append(told)
		assert_eq(plans[0], plans[1], "the same doors for seed %d" % run_seed)
		assert_true(elites >= 3 and elites <= 4, "3 or 4 with an elite (%d)" % elites)
	assert_eq(kinds.size(), 4, "every kind")
	GameState.start_run(0)


func test_there_are_doors_only_before_the_waves_of_the_plan() -> void:
	GameState.start_run(3)
	var plan: DoorPlan = DoorPlan.make(DOORS, WAVES, GameState.rng_doors)
	for wave: int in range(1, 16):
		assert_eq(plan.doors_before(wave).size(), 2 if [4, 6, 7, 8, 9, 11, 12, 13, 14].has(wave) else 0, "wave %d" % wave)
	GameState.start_run(0)


func test_the_two_toys_of_a_door_are_the_most_common() -> void:
	GameState.start_run(8)
	var plan: DoorPlan = DoorPlan.make(DOORS, WAVES, GameState.rng_doors)
	for wave: int in DOORS.waves:
		for door: WaveDoor in plan.doors_before(wave):
			var weights: PackedFloat32Array = door.weights_for(WAVES.wave(wave))
			var units: Array[UnitData] = WAVES.wave(wave).units
			for k: int in units.size():
				if door.toys.has(units[k]):
					continue
				for toy: UnitData in door.toys:
					assert_true(weights[units.find(toy)] > weights[k], "wave %d: %s before %s" % [wave, toy.id, units[k].id])
	GameState.start_run(0)


func test_the_texts_of_the_doors_have_the_numbers_of_the_data() -> void:
	var before: String = TranslationServer.get_locale()
	for locale: String in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for door: DoorData in DOORS.doors:
			for told: String in [door.rule(), door.prize()] as Array[String]:
				assert_true(told != "" and not told.contains("{") and not told.begins_with("DOOR_"), "%s: %s" % [door.id, told])
	TranslationServer.set_locale("pt_BR")
	assert_true(DOORS.doors[0].prize().contains("15%"), "Calma says its 15%%: %s" % DOORS.doors[0].prize())
	TranslationServer.set_locale(before)


# --- between two waves ------------------------------------------------------------------------

func _main() -> Main:
	GameState.start_run(4242)
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().physics_frame
	return main


func _bye(main: Main) -> void:
	main.queue_free()
	await tree().process_frame
	tree().paused = false
	GameState.start_run(0)


func test_the_order_between_two_waves() -> void:
	var main: Main = await _main()
	main.waves.start_wave(3)
	main.interlude.on_wave_started()
	main.stats.elites_defeated += 1
	main.interlude.begin()
	assert_true(main.tally_screen.visible, "first the count")
	main.tally_screen.press()
	assert_true(main.tally_screen.visible and not main.tally_screen.counting, "one touch shows the result")
	main.tally_screen.press()
	assert_true(main.chest_screen.visible, "then the chest of the elite")
	assert_eq(main.chest_screen.chests.size(), 1, "one elite, one chest")
	var luz: int = GameState.luz
	var worth: int = main.shop.trade_value(main.chest_screen.chest().finds[0])
	main.chest_screen.trade()
	assert_eq(GameState.luz, luz + worth, "traded for Retalhos")
	assert_true(main.trick_screen.visible, "then the Truque, before wave 4")
	main.trick_screen.choose(0)
	assert_true(main.shop_screen.visible, "then the shop")
	main.shop_screen.close_screen()
	assert_true(main.door_screen.visible, "then the doors")
	assert_true(tree().paused, "everything while the game is paused")
	main.door_screen.choose(1)
	assert_false(main.interlude.is_open(), "and the wave")
	assert_eq(main.waves.wave_number, 4, "wave 4")
	assert_true(main.waves.door == main.interlude.plan.doors_before(4)[1], "through the second door")
	assert_false(tree().paused, "the game goes on")
	await _bye(main)


func test_the_prizes_of_the_doors() -> void:
	var main: Main = await _main()
	for kind: DoorData in DOORS.doors:
		main.waves.start_wave(6)
		main.interlude.on_wave_started()
		main.waves.door = WaveDoor.new(kind, WAVES.wave(6).units.slice(0, 2), DOORS)
		var threads: int = main.patchworks.threads
		main.luz_pickups.collected_wave = 100
		main.interlude.begin()
		assert_eq(main.interlude.tally.door_scraps, 15 if kind.id == &"calma" else 0, "%s: Retalhos" % kind.id)
		main.tally_screen.press()
		main.tally_screen.press()
		assert_eq(main.patchworks.threads - threads, 1 if kind.id == &"elite" else 0, "%s: Linha" % kind.id)
		if kind.id == &"baguncada":
			assert_true(main.chest_screen.visible and main.chest_screen.chest().finds.size() == 2, "one of two finds")
			main.chest_screen.choose(1)
			assert_eq(main.level_up.build.relics.size(), 1, "one of them")
		assert_true(main.shop_screen.visible, "%s: the shop" % kind.id)
		assert_eq(main.shop.offers.size(), 6 if kind.id == &"enxame" else 5, "%s: offers" % kind.id)
		assert_eq(main.shop.reroll_cost() == 0, kind.id == &"enxame", "%s: reroll" % kind.id)
		main.interlude.finish()
	await _bye(main)


func test_the_count_never_takes_more_than_three_seconds() -> void:
	assert_true(TallyScreen.SECONDS <= 3.0, "three seconds")
	var main: Main = await _main()
	var before: bool = Settings.reduced_shake
	Settings.reduced_shake = true
	main.interlude.begin()
	assert_false(main.tally_screen.counting, "fewer effects: the result at once")
	Settings.reduced_shake = before
	main.interlude.finish()
	await _bye(main)


func test_the_star_of_the_wave_is_who_did_the_most() -> void:
	var main: Main = await _main()
	main.interlude.on_wave_started()
	var crowd: CrowdManager = main.arena.crowd
	crowd.damage_by_type[0] += 50.0
	crowd.damage_by_type[1] += 80.0
	main.interlude.begin()
	assert_eq(main.interlude.tally.star.name, tr(&"TRIBE_MORCEGO"), "the planes")
	assert_almost(main.interlude.tally.star.damage, 80.0, 0.5, "with their number")
	main.interlude.finish()
	await _bye(main)


func test_the_count_of_the_freed_toys_is_true_for_every_sock() -> void:
	var main: Main = await _main()
	main.interlude.on_wave_started()
	var crowd: CrowdManager = main.arena.crowd
	for k: int in 3:
		assert_true(crowd.convert_unit(crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(6.0 + float(k), 0.0, 0.0))), "joins")
	main.interlude.tally.close(main)
	assert_eq(main.interlude.tally.freed, 3, "three")
	await _bye(main)


# --- 7.6 --------------------------------------------------------------------------------------

func test_the_finds_in_sight() -> void:
	var main: Main = await _main()
	var body: MeshInstance3D = main.guardian.get_node("Visual/Body") as MeshInstance3D
	var build: RunBuild = main.level_up.build
	assert_true(body.mesh == main.guardian.data.mesh, "nothing at first")
	var hat: RelicData = load("res://data/relics/cartola.tres") as RelicData
	var crown: RelicData = load("res://data/relics/coroa_de_papel.tres") as RelicData
	build.add_relic(crown)
	build.add_relic(load("res://data/relics/capa_de_heroi.tres") as RelicData)
	build.add_relic(hat)
	var seen: Array[RelicData] = SockFinds.in_sight(build.relics)
	assert_eq(seen.size(), 2, "one per place")
	assert_true(seen[0] == hat, "the newest of the head")
	assert_eq(body.mesh.get_surface_count(), 1, "still one drawing")
	build.remove_relic(hat)
	assert_true(SockFinds.in_sight(build.relics)[0] == crown, "the one before comes back")
	await _bye(main)


func test_the_pieces_are_light_and_every_new_legendary_has_its_own() -> void:
	var owners: Dictionary[StringName, int] = {}
	for relic: RelicData in SHOP.relics:
		if relic.piece != null:
			owners[relic.piece.id] = owners.get(relic.piece.id, 0) + 1
	for id: String in ["cartola", "coroa_de_papel", "fone_de_ouvido", "oculos_raio_x", "medalha_do_cofrinho", "meia_trocada", "buzina_de_bicicleta",
			"relogio_adiantado", "ima_de_geladeira", "capa_de_heroi", "travesseiro_de_penas", "linha_infinita"]:
		var relic: RelicData = load("res://data/relics/%s.tres" % id) as RelicData
		assert_true(relic.piece != null and owners[relic.piece.id] == 1, "%s has its own" % id)
	for file: String in DirAccess.get_files_at("res://data/find_pieces"):
		var piece: FindPieceData = load("res://data/find_pieces/" + file.trim_suffix(".remap")) as FindPieceData
		assert_true((piece.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() <= 900, "%s: at most 300 triangles" % piece.id)
