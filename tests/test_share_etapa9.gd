extends UnitTest
## Etapa 9: Código de Desafio, Desafio Diário and "same seed, same run".

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const TITLE: PackedScene = preload("res://scenes/main/title.tscn")
const IBERE: GuardianData = preload("res://data/guardians/ibere.tres")
const JACI: GuardianData = preload("res://data/guardians/jaci.tres")
const NIGHT: RunModeData = preload("res://data/modes/noite_eterna.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")


# --- Código de Desafio ---------------------------------------------------------------------

func test_every_kind_of_run_survives_the_round_trip() -> void:
	var codes: Dictionary[String, bool] = {}
	var wrong: int = 0
	var made: int = 0
	for seed_value: int in range(0, ChallengeCode.seed_count(), 37):
		for guardian: GuardianData in [IBERE, JACI]:
			for mode: RunModeData in [null, NIGHT]:
				var code: String = ChallengeCode.encode(seed_value, guardian, mode)
				var run: ChallengeCode.Run = ChallengeCode.decode(code)
				made += 1
				codes[code] = true
				if run == null or run.seed_value != seed_value or run.guardian != guardian or run.mode != mode:
					wrong += 1
	assert_eq(wrong, 0, "seed, guardian and mode come back exactly")
	assert_eq(codes.size(), made, "and no two runs share a code")
	for seed_value: int in [0, ChallengeCode.seed_count() - 1]:
		assert_eq(ChallengeCode.decode(ChallengeCode.encode(seed_value, JACI, NIGHT)).seed_value, seed_value, "the ends of the range")


## These codes are out there: they must always open the same runs.
func test_the_table_of_the_codes_did_not_change() -> void:
	var known: Dictionary[int, String] = {0: "BONECA-8117", 1: "CARRINHO-3421", 4821: "SONECA-8701", 79999: "AGULHA-2813"}
	for seed_value: int in known:
		assert_eq(ChallengeCode.encode(seed_value, IBERE), known[seed_value], "seed %d" % seed_value)
	assert_eq(ChallengeCode.encode(4821, JACI, NIGHT), "GUDE-9440", "with Jaci, in the Noite Eterna")
	# Shared before the new theme changed the words.
	var older: Dictionary[int, String] = {0: "JACI-8117", 1: "MAPINGUARI-3421", 4821: "JACARE-8701", 79999: "BOTO-2813"}
	for seed_value: int in older:
		var run: ChallengeCode.Run = ChallengeCode.decode(older[seed_value])
		assert_true(run != null and run.seed_value == seed_value and run.guardian == IBERE, "%s still opens seed %d" % [older[seed_value], seed_value])


func test_a_code_reads_like_meia_4821() -> void:
	var shape: RegEx = RegEx.create_from_string("^[A-Z]{3,10}-[0-9]{4}$")
	for seed_value: int in range(0, 4000, 91):
		var code: String = ChallengeCode.encode(seed_value, IBERE)
		assert_true(shape.search(code) != null, code)
	assert_eq(ChallengeCode.CONFIG.words.size(), 64, "64 words")


func test_codes_are_forgiving_with_the_typing() -> void:
	var code: String = ChallengeCode.encode(4821, IBERE)
	for text: String in [code.to_lower(), code.replace("-", ""), " %s " % code.replace("-", " - ")]:
		var run: ChallengeCode.Run = ChallengeCode.decode(text)
		assert_true(run != null and run.seed_value == 4821, "'%s' is the same code" % text)
	assert_eq(ChallengeCode.normalize("Onça-12"), "ONCA12", "accents do not matter")


func test_invalid_codes_are_refused() -> void:
	for text: String in ["", "-", "MEIA", "4821", "MEIA-", "MEIA-482", "MEIA-48219", "MEIA-482133", "DRAGAO-4821", "MEIA-48A1", "MEIA--821", "MEIA-4821-1", "💥", "MEIAMEIA-1234"]:
		assert_true(ChallengeCode.decode(text) == null, "'%s' is no code" % text)
	var refused: int = 0
	for number: int in 400:
		if ChallengeCode.decode("MEIA-%04d11" % (number * 25)) == null:
			refused += 1
	assert_eq(refused, 400, "codes of socks that do not exist yet are refused")
	assert_eq(ChallengeCode.encode(ChallengeCode.seed_count(), IBERE), "", "a seed out of range has no code")
	assert_eq(ChallengeCode.encode(-1, IBERE), "", "nor a negative one")


func test_the_codes_have_room_for_more_socks() -> void:
	var config: ChallengeCodeConfig = ChallengeCode.CONFIG
	var known: Array[GuardianData] = config.guardians.duplicate()
	var old_code: String = ChallengeCode.encode(4821, JACI, NIGHT)
	for k: int in 18:
		var sock: GuardianData = IBERE.duplicate() as GuardianData
		sock.id = StringName("future_%d" % k)
		config.guardians.append(sock)
	assert_eq(ChallengeCode.encode(4821, JACI, NIGHT), old_code, "the old codes stay the same")
	for index: int in config.guardians.size():
		for mode: RunModeData in [null, NIGHT, config.nights[1]] as Array[RunModeData]:
			var code: String = ChallengeCode.encode(777, config.guardians[index], mode)
			var run: ChallengeCode.Run = ChallengeCode.decode(code)
			assert_true(run != null and run.guardian == config.guardians[index] and run.mode == mode and run.seed_value == 777, "%s opens sock %d" % [code, index])
	config.guardians = known


func test_new_runs_always_have_a_code() -> void:
	GameState.choose_run(GameState.RunKind.FREE)
	var seeds: Dictionary[int, bool] = {}
	for k: int in 200:
		var seed_value: int = GameState.new_run_seed()
		seeds[seed_value] = true
		assert_true(ChallengeCode.encode(seed_value, IBERE) != "", "seed %d" % seed_value)
	assert_true(seeds.size() > 190, "and they are different")


func test_the_keys_lead_to_a_code() -> void:
	var screen: CodeScreen = CodeScreen.new()
	runner.add_child(screen)
	screen.open_screen()
	var opened: Array[ChallengeCode.Run] = []
	screen.chosen.connect(func(run: ChallengeCode.Run) -> void: opened.append(run))
	var code: String = ChallengeCode.encode(4821, JACI, NIGHT)
	assert_true(screen._start.disabled, "nothing to start yet")
	for letter: String in ChallengeCode.normalize(code):
		if screen.typed().length() < ChallengeCode.normalize(code).length() and ChallengeCode.normalize(code)[screen.typed().length()] == letter:
			assert_false(screen._keys[letter].disabled, "key %s is on" % letter)
			screen.press_key(letter)
	assert_eq(ChallengeCode.pretty(screen.typed()), code, "the whole code")
	assert_false(screen._start.disabled, "ready")
	assert_true(screen.message().contains(tr(&"NOITE_ETERNA")), "it says what the code is")
	screen.press_start()
	assert_true(opened.size() == 1 and opened[0].seed_value == 4821 and opened[0].guardian == JACI, "and starts that run")
	screen.open_screen()
	screen.press_key("X")
	assert_eq(screen.typed(), "", "no word begins with X")
	screen.set_typed("CAP")
	assert_eq(screen.typed(), "CAP", "a word that is not finished")
	screen.press_key("I")
	assert_eq(screen.typed(), "CAPIVARA", "completed by itself")
	screen.press_erase()
	assert_true(screen.typed().length() < 4, "erasing takes the whole completed part")
	screen.queue_free()
	await tree().process_frame


# --- Desafio Diário ---------------------------------------------------------------------------

func test_the_daily_seed_belongs_to_the_date() -> void:
	assert_eq(DailyChallenge.seed_for("2026-12-22"), DailyChallenge.seed_for("2026-12-22"), "all day long")
	var seeds: Dictionary[int, bool] = {}
	for day: int in range(1, 31):
		var seed_value: int = DailyChallenge.seed_for("2026-12-%02d" % day)
		seeds[seed_value] = true
		assert_true(ChallengeCode.encode(seed_value, IBERE) != "", "it has a code too")
	assert_eq(seeds.size(), 30, "another one each day")
	assert_eq(DailyChallenge.short_date("2026-12-22"), "22/12", "date in the menu")
	assert_eq(DailyChallenge.today().length(), 10, "local date")


func test_the_daily_appears_after_a_victory_and_keeps_its_record() -> void:
	SaveSystem.use_memory()
	SaveSystem.reset_progress()
	var title: TitleScreen = TITLE.instantiate() as TitleScreen
	runner.add_child(title)
	assert_true(title._daily.disabled, "locked before the first victory")
	SaveSystem.complete(SaveSystem.CHALLENGES.challenge_for(DailyChallenge.CONTENT_ID))
	title.refresh()
	assert_false(title._daily.disabled, "open after it")
	var date: String = DailyChallenge.today()
	assert_true(SaveSystem.set_daily_record(date, 512), "first record")
	assert_false(SaveSystem.set_daily_record(date, 400), "a worse run is no record")
	title.refresh()
	assert_true(title._daily.text.contains("512"), "the menu shows the record of the day")
	title.queue_free()
	SaveSystem.reset_progress()
	await tree().process_frame


func test_a_daily_run_uses_the_seed_of_the_day_and_saves_the_force() -> void:
	SaveSystem.use_memory()
	SaveSystem.reset_progress()
	var date: String = "2026-12-22"
	GameState.choose_run(GameState.RunKind.DAILY, DailyChallenge.seed_for(date), date)
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	assert_eq(GameState.run_seed, DailyChallenge.seed_for(date), "the seed of the day")
	main.stats.max_force = 321
	main._on_victory()
	assert_eq(SaveSystem.daily_record(date), 321, "saved for that date")
	assert_eq(SaveSystem.daily_record("2026-12-23"), 0, "and only for it")
	main.queue_free()
	await tree().process_frame
	tree().paused = false
	GameState.choose_run(GameState.RunKind.FREE)
	SaveSystem.reset_progress()


# --- Same seed, same run ------------------------------------------------------------------------

## What the spawner brings in the first 3 waves (type, elite and entry point), read before anyone moves.
func _spawns_of(seed_value: int) -> Array[String]:
	GameState.choose_run(GameState.RunKind.CODE, seed_value)
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	main.set_physics_process(false)
	main.level_up.hold()
	GameState.set_guardian_invincible(true)
	for node: Node in main.find_children("*", "Node", true, false):
		node.set_physics_process(false)
		node.set_process(false)
	var crowd: CrowdManager = main.arena.crowd
	var log_lines: Array[String] = []
	for wave: int in range(1, 4):
		if wave > 1:
			main.waves.start_wave(wave)
		var seen: Dictionary[int, bool] = {}
		for k: int in 600:
			main.waves._physics_process(1.0 / 60.0)
			if crowd.enemy_count > 60:
				crowd.despawn_team(CrowdManager.TEAM_ENEMY)
				seen.clear()
			for i: int in crowd.unit_capacity():
				if not seen.has(i) and crowd.is_alive(i) and crowd.get_team(i) == CrowdManager.TEAM_ENEMY:
					seen[i] = true
					var p: Vector3 = crowd.get_unit_position(i)
					log_lines.append("%d %d %.2f %.2f %s" % [wave, crowd.get_type_index(i), p.x, p.z, crowd.is_elite(i)])
		crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	main.free()
	tree().paused = false
	GameState.set_guardian_invincible(false)
	GameState.choose_run(GameState.RunKind.FREE)
	return log_lines


func test_the_same_seed_brings_the_same_first_3_waves() -> void:
	var a: Array[String] = _spawns_of(4821)
	var b: Array[String] = _spawns_of(4821)
	var other: Array[String] = _spawns_of(4822)
	assert_true(a.size() > 40, "enough enemies to compare (%d)" % a.size())
	assert_eq(a, b, "same seed, same spawns")
	assert_true(a != other, "another seed, other spawns")


func _cards_of(seed_value: int, locked: Dictionary[StringName, bool]) -> Array[String]:
	GameState.start_run(seed_value)
	var build: RunBuild = RunBuild.new()
	build.locked = locked
	var out: Array[String] = []
	for k: int in 4:
		for card: LevelUpCard in CardDraw.draw(LEVEL_UP, build, GameState.rng_cards):
			out.append(String(card.name_key()))
	return out


func _shop_of(seed_value: int, locked: Dictionary[StringName, bool]) -> Array[String]:
	GameState.start_run(seed_value)
	var build: RunBuild = RunBuild.new()
	build.locked = locked
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	shop.open_shop(2, build)
	var out: Array[String] = []
	for offer: ShopOffer in shop.offers:
		out.append("%s %d" % [offer.offer_id(), offer.price])
	shop.free()
	return out


func test_the_same_seed_offers_the_same_cards_and_the_same_shop() -> void:
	var none: Dictionary[StringName, bool] = {}
	assert_eq(_cards_of(77, none), _cards_of(77, none), "cards")
	assert_eq(_shop_of(77, none), _shop_of(77, none), "first shop")
	assert_true(_cards_of(77, none) != _cards_of(78, none), "another seed, other cards")


## Two friends with the same code, one with everything unlocked and one with a new save: only
## the content that is locked gives its place to another one.
func test_what_is_locked_does_not_change_the_other_offers() -> void:
	SaveSystem.use_memory()
	SaveSystem.reset_progress()
	var none: Dictionary[StringName, bool] = {}
	var new_save: Dictionary[StringName, bool] = SaveSystem.locked_content()
	assert_true(new_save.size() > 3, "a new save has locked content")
	var locked_names: Array[String] = []
	for card: BoonData in LEVEL_UP.boons + LEVEL_UP.attributes:
		if new_save.has(card.id):
			locked_names.append(String(card.name_key))
	var checked: int = 0
	for seed_value: int in 40:
		var full: Array[String] = _cards_of(seed_value, none)
		var part: Array[String] = _cards_of(seed_value, new_save)
		var first: Array[String] = full.slice(0, 3)
		if not locked_names.any(func(card_name: String) -> bool: return first.has(card_name)):
			checked += 1
			assert_eq(part.slice(0, 3), first, "seed %d: the first cards are the same" % seed_value)
		var full_shop: Array[String] = _shop_of(seed_value, none)
		if not full_shop.any(func(line: String) -> bool: return new_save.has(StringName(line.get_slice(" ", 0).trim_prefix("weapon:")))):
			assert_eq(_shop_of(seed_value, new_save), full_shop, "seed %d: the same shop" % seed_value)
	assert_true(checked > 5, "enough seeds without locked cards (%d)" % checked)


func test_stable_draws_keep_the_odds() -> void:
	var ids: Array[StringName] = [&"common", &"rare", &"never"]
	var weights: PackedFloat32Array = PackedFloat32Array([3.0, 1.0, 0.0])
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	var hits: PackedInt32Array = PackedInt32Array([0, 0, 0])
	for k: int in 4000:
		hits[StableDraw.pick(ids, weights, rng.randi())] += 1
	assert_almost(float(hits[0]) / 4000.0, 0.75, 0.025, "3 in 4")
	assert_eq(hits[2], 0, "weight 0 never comes")
