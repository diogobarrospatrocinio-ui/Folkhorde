extends UnitTest
## Icons and readable altars (visual stage): every item has a picture of its own, the frame
## follows the rarity and the plates of the altars never cover each other nor the controls.

const FOLDERS: Array[String] = ["attributes", "weapons", "evolutions", "boons", "relics", "totems"]


func test_every_item_has_its_own_picture() -> void:
	var seen: Dictionary[String, String] = {}
	var count: int = 0
	for folder: String in FOLDERS:
		for file: String in ResourceLoader.list_directory("res://data/%s" % folder):
			var item: Resource = load("res://data/%s/%s" % [folder, file])
			if item is EvolutionData:
				continue
			var picture: Texture2D = item.get(&"icon") as Texture2D
			assert_true(picture != null, "%s has a picture" % file)
			if picture == null:
				continue
			assert_false(seen.has(picture.resource_path), "%s repeats the picture of %s" % [file, seen.get(picture.resource_path, "")])
			seen[picture.resource_path] = file
			count += 1
	assert_eq(count, 101, "12 weapons, 5 evolutions, 16 Dons, 14 attributes, 48 relics and 6 Totens")
	var training: TrainingConfig = load("res://data/tribes/training_config.tres") as TrainingConfig
	assert_true(training.icon != null and not seen.has(training.icon.resource_path), "Treinar too")


func test_offers_and_cards_carry_the_picture() -> void:
	var relic: RelicData = load("res://data/relics/lua_cheia.tres") as RelicData
	assert_eq(RelicOffer.new(relic).icon(), relic.icon, "relic")
	var totem: TotemData = load("res://data/totems/totem_sapo.tres") as TotemData
	assert_eq(TotemOffer.new(totem).icon(), totem.icon, "Totem")
	var weapon: WeaponData = load("res://data/weapons/maraca.tres") as WeaponData
	assert_eq(WeaponOffer.new(weapon, 1).icon(), weapon.icon, "weapon")
	var boon: BoonData = load("res://data/boons/aura_ampla.tres") as BoonData
	assert_eq(LevelUpCard.for_boon(boon, 2).icon(), boon.icon, "Dom")


func test_the_frame_of_a_card_grows_with_its_level() -> void:
	var config: LevelUpConfig = load("res://data/level_up_config.tres") as LevelUpConfig
	var boon: BoonData = load("res://data/boons/aura_ampla.tres") as BoonData
	var last: int = -1
	for level: int in range(1, boon.max_level + 1):
		var look: int = config.card_look(LevelUpCard.for_boon(boon, level))
		assert_true(look >= last, "level %d never looks poorer" % level)
		last = look
	assert_eq(last, RelicData.Rarity.LEGENDARY, "the last level is golden")
	assert_eq(config.card_look(LevelUpCard.for_evolution(config.evolutions[0])), RelicData.Rarity.LEGENDARY, "and so is an evolution")


func test_locked_rewards_know_their_picture() -> void:
	var set_of: ChallengeSet = load("res://data/challenges/challenge_set.tres") as ChallengeSet
	for challenge: ChallengeData in set_of.challenges:
		var has_picture: bool = challenge.reward_kind == ChallengeData.RewardKind.RELIC or challenge.reward_kind == ChallengeData.RewardKind.WEAPON
		assert_eq(challenge.reward_icon() != null, has_picture, "%s" % challenge.id)
		if has_picture:
			assert_true(challenge.reward_ids.has(challenge.reward_item.get(&"id") as StringName), "%s shows what it unlocks" % challenge.id)


func test_altar_plates_keep_clear_of_everything() -> void:
	var view: Vector2 = Vector2(1536.0, 710.0)
	var taken: Array[Rect2] = [Rect2(20.0, 200.0, 520.0, 110.0), Rect2(100.0, 280.0, 290.0, 290.0), Rect2(1200.0, 340.0, 230.0, 230.0)]
	var size: Vector2 = AltarMarkers.plate_size(UiStyle.TEXT_FONT, tr(&"ALTAR_DESAFIO_NAME"), tr(&"ALTAR_DESAFIO_HINT"))
	assert_true(size.x <= AltarMarkers.PLATE_WIDTH + AltarMarkers.PLATE_PAD.x * 2.0 + 1.0, "a long text goes to the next line (%s)" % size)
	for x: float in [300.0, 760.0, 1300.0]:
		for y: float in [60.0, 330.0, 640.0]:
			var place: Rect2 = AltarMarkers.place_plate(Vector2(x, y), size, view, taken)
			assert_true(Rect2(Vector2.ZERO, view).encloses(place), "inside the view")
			assert_true(place.position.y >= AltarMarkers.PLATE_TOP, "under the counters")
			if x == 760.0:
				for other: Rect2 in taken:
					assert_false(place.intersects(other), "free place at %s: %s over %s" % [Vector2(x, y), place, other])


func test_altar_in_view_has_a_plate_and_far_ones_an_arrow() -> void:
	GameState.start_run(77)
	var main: Main = (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	for at: Vector3 in [main.guardian.global_position + Vector3(4.0, 0.0, -2.0), main.guardian.global_position + Vector3(-28.0, 0.0, 0.0)]:
		var plan: AltarSystem.Plan = AltarSystem.Plan.new()
		plan.data = main.altars.config.altars[0]
		plan.at = at
		main.altars._raise(plan)
	main.altar_markers._process(0.016)
	assert_eq(main.altar_markers.plate_count(), 1, "one plate")
	assert_eq(main.altar_markers.mark_count(), 1, "one arrow")
	assert_false(main.altar_markers.only_names(), "calm: the plate tells what the altar does")
	# A marked attack: a text never covers it.
	main.hazards.mark(load("res://data/hazards/bote_da_onca.tres") as HazardData, main.guardian.global_position)
	main.altar_markers._process(0.016)
	assert_true(main.altar_markers.only_names(), "only the name while there are marks on the ground")
	main.hazards.clear()
	main.altar_markers._process(AltarMarkers.CALM_SECONDS + 0.1)
	assert_false(main.altar_markers.only_names(), "the plate comes back when it is calm")
	main.queue_free()
	await tree().process_frame
