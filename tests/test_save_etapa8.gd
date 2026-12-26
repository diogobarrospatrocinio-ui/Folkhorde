extends UnitTest
## Etapa 8, part 3: SaveSystem, Caderno de Lendas (12 challenges), records, title menu.

const SAVE_SCRIPT: GDScript = preload("res://scripts/systems/save_system.gd")
const TITLE_SCENE: PackedScene = preload("res://scenes/main/title.tscn")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const NOITE: RunModeData = preload("res://data/modes/noite_eterna.tres")
const FILE: String = "user://test_save_etapa8.json"

## id -> stats of a run that completes it, and the same run just short of it.
const RUNS: Dictionary[StringName, Array] = {
	&"onda_5": [{"wave": 5}, {"wave": 4}],
	&"forca_50": [{"max_force": 50}, {"max_force": 49}],
	&"lobisomem": [{"defeated_lobisomem": true}, {"bosses_fled": 1}],
	&"purificar_25": [{"biggest_purification": 25}, {"biggest_purification": 24}],
	&"veterano": [{"max_unit_level": 3}, {"max_unit_level": 2}],
	&"oferendas_5": [{"offerings": 5}, {"offerings": 4}],
	&"boitata": [{"defeated_boitata": true}, {"defeated_lobisomem": true}],
	&"altares_3": [{"altars": 3}, {"altars": 2}],
	&"vitoria": [{"victory": true}, {"victory": false, "wave": 15}],
	&"tribo_27": [{"victory": true, "tribe_force_at_end": 27}, {"victory": false, "tribe_force_at_end": 60}],
	&"sem_escudo": [{"victory": true, "used_escudo": false}, {"victory": true, "used_escudo": true}],
	&"elite_dourada": [{"saw_golden_elite": true}, {"saw_golden_elite": false}],
}


func _forget() -> void:
	SaveSystem.use_memory()
	GameState.chosen_mode = null
	GameState.chosen_guardian = null


func _erase_files() -> void:
	for suffix: String in ["", ".tmp", ".bak", ".corrompido"]:
		if FileAccess.file_exists(FILE + suffix):
			DirAccess.remove_absolute(FILE + suffix)


func _write(text: String, suffix: String = "") -> void:
	var file: FileAccess = FileAccess.open(FILE + suffix, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## A second SaveSystem reading the disk, like closing and opening the game.
func _reopened() -> Node:
	var fresh: Node = SAVE_SCRIPT.new() as Node
	fresh.call("open", FILE)
	return fresh


func test_twelve_challenges_as_in_the_design() -> void:
	var challenges: Array[ChallengeData] = SaveSystem.CHALLENGES.challenges
	assert_eq(challenges.size(), 12, "12 challenges")
	var rewards: Array[StringName] = []
	for k: int in challenges.size():
		assert_eq(challenges[k].number, k + 1, "in order")
		assert_true(tr(challenges[k].goal_key) != String(challenges[k].goal_key), "%s has a text" % challenges[k].id)
		assert_true(tr(challenges[k].reward_name_key) != String(challenges[k].reward_name_key), "%s has a reward name" % challenges[k].id)
		rewards.append_array(challenges[k].reward_ids)
	assert_eq(rewards, [&"olho_da_coruja", &"tambor_de_guerra", &"colar_de_dentes", &"coracao_da_mata", &"fogo_de_tocha", &"fogo_fatuo", &"lua_cheia",
		&"pena_do_uirapuru", &"desafio_diario", &"horda_encantada", &"pacto_com_a_noite", &"guardiao_dourado"] as Array[StringName], "rewards of the table")


func test_each_challenge_completes_from_its_stats() -> void:
	for id: StringName in RUNS:
		_forget()
		var tracker: ChallengeTracker = ChallengeTracker.new()
		var challenge: ChallengeData = SaveSystem.CHALLENGES.find(id)
		tracker.check(RUNS[id][1] as Dictionary)
		assert_false(SaveSystem.is_done(id), "%s: not just short of it" % id)
		assert_false(SaveSystem.is_unlocked(challenge.reward_ids[0]), "%s: still locked" % id)
		tracker.check(RUNS[id][0] as Dictionary)
		assert_true(SaveSystem.is_done(id), "%s: done" % id)
		for content: StringName in challenge.reward_ids:
			assert_true(SaveSystem.is_unlocked(content), "%s: %s unlocked" % [id, content])
		assert_true(tracker.completed_now.has(challenge), "%s: announced" % id)
		tracker.free()
	_forget()


func test_run_stats_follow_the_events() -> void:
	var stats: RunStats = RunStats.new()
	runner.add_child(stats)
	for k: int in 3:
		EventBus.altar_activated.emit(&"luz", Vector3.ZERO)
	for k: int in 5:
		EventBus.chime_rang.emit(&"birra")
	EventBus.units_merged.emit(&"sapo", 3)
	EventBus.boss_defeated.emit(&"lobisomem")
	EventBus.boss_defeated.emit(&"boitata")
	EventBus.purification_wave.emit(Vector3.ZERO, 31)
	stats.count_purifications = false
	EventBus.purification_wave.emit(Vector3.ZERO, 200)
	var snapshot: Dictionary = stats.snapshot()
	for id: StringName in [&"altares_3", &"oferendas_5", &"veterano", &"lobisomem", &"boitata", &"purificar_25"]:
		var challenge: ChallengeData = SaveSystem.CHALLENGES.find(id)
		assert_eq(challenge.progress(snapshot), challenge.target, "%s from the events" % id)
	assert_eq(int(snapshot["biggest_purification"]), 31, "the sunrise is not a record")
	stats.queue_free()


func test_progress_keeps_the_best_run() -> void:
	_forget()
	var tracker: ChallengeTracker = ChallengeTracker.new()
	var challenge: ChallengeData = SaveSystem.CHALLENGES.find(&"forca_50")
	tracker.check({"max_force": 32})
	tracker.check({"max_force": 11})
	assert_eq(SaveSystem.progress_of(challenge), 32, "32 of 50")
	tracker.free()
	_forget()


func test_save_round_trip() -> void:
	_erase_files()
	SaveSystem.open(FILE)
	assert_eq(SaveSystem.load_result, "missing", "new player")
	SaveSystem.complete(SaveSystem.CHALLENGES.find(&"onda_5"))
	SaveSystem.complete(SaveSystem.CHALLENGES.find(&"elite_dourada"))
	SaveSystem.set_progress(SaveSystem.CHALLENGES.find(&"forca_50"), 41)
	SaveSystem.record_run({"max_force": 41, "biggest_purification": 12, "wave": 7, "victory": false})
	SaveSystem.set_daily_record("2026-12-22", 99)
	SaveSystem.find_evolution(&"rede_da_iara")
	SaveSystem.set_setting("quality", 0)
	assert_true(SaveSystem.flush(), "written")
	assert_false(FileAccess.file_exists(FILE + ".tmp"), "the temporary file was renamed")
	var fresh: Node = _reopened()
	assert_eq(str(fresh.get("load_result")), "ok", "read back")
	assert_eq(JSON.stringify(fresh.call("to_dictionary")), JSON.stringify(SaveSystem.to_dictionary()), "the same content")
	assert_true(bool(fresh.call("is_unlocked", &"olho_da_coruja")), "the unlock survives")
	assert_true(bool(fresh.call("is_look_on", &"guardiao_dourado")), "the look is on")
	assert_eq(int(fresh.call("record", "best_wave")), 7, "records")
	assert_eq(int(fresh.call("daily_record", "2026-12-22")), 99, "daily record")
	assert_eq(int(fresh.call("setting", "quality", 1)), 0, "options")
	fresh.free()
	_forget()
	_erase_files()


func test_broken_file_never_crashes() -> void:
	for text: String in ["", "{", "not json", "[1, 2]", "{\"version\": 1, \"records\": 7, \"challenges\": [], \"unlocked\": {}, \"looks\": 3, \"settings\": null}",
			"{\"challenges\": {\"onda_5\": \"yes\", \"forca_50\": {\"progress\": \"many\", \"done\": 4}}, \"records\": {\"wins\": -3, \"daily\": [1]}}"]:
		_erase_files()
		_write(text)
		SaveSystem.open(FILE)
		assert_eq(SaveSystem.done_count(), 0, "defaults after: %s" % text)
		assert_eq(SaveSystem.record("wins"), 0, "no records")
		SaveSystem.complete(SaveSystem.CHALLENGES.find(&"onda_5"))
		var fresh: Node = _reopened()
		assert_true(bool(fresh.call("is_done", &"onda_5")), "saves again over the broken file")
		fresh.free()
	_forget()
	_erase_files()


func test_backup_saves_the_day() -> void:
	_erase_files()
	SaveSystem.open(FILE)
	SaveSystem.complete(SaveSystem.CHALLENGES.find(&"onda_5"))
	SaveSystem.complete(SaveSystem.CHALLENGES.find(&"veterano"))
	# The power went out in the middle of a write by another program.
	_write("{\"version\": 1, \"chall")
	SaveSystem.open(FILE)
	assert_eq(SaveSystem.load_result, "backup", "the previous file is used")
	assert_true(SaveSystem.is_done(&"onda_5"), "almost nothing lost")
	assert_true(FileAccess.file_exists(FILE + ".corrompido"), "the broken file is kept aside")
	_forget()
	_erase_files()


func test_locked_content_stays_out_of_the_pools() -> void:
	_forget()
	var build: RunBuild = RunBuild.new()
	build.locked = SaveSystem.locked_content()
	var weapons: Array[StringName] = []
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	shop.build = build
	for offer: ShopOffer in shop._weapon_pool([]):
		weapons.append((offer as WeaponOffer).weapon.id)
	assert_false(weapons.has(&"tambor_de_guerra") or weapons.has(&"fogo_de_tocha"), "locked weapons are not offered")
	assert_eq(weapons.size(), SHOP.weapons.size() - 2, "the others are")
	assert_eq(shop._relic_pool([]).size(), 34 + 16 - 1, "a new player already sees most relics")
	SaveSystem.unlock_everything()
	build.locked = SaveSystem.locked_content()
	assert_eq(shop._relic_pool([]).size(), 56, "56 with everything unlocked")
	assert_eq(shop._weapon_pool([]).size(), SHOP.weapons.size(), "every weapon")
	assert_eq(CardDraw.candidates(LEVEL_UP, build).size(), LEVEL_UP.boons.size() + LEVEL_UP.attributes.size(), "every card")
	shop.free()
	_forget()


func test_records_and_new_record() -> void:
	_forget()
	assert_eq(SaveSystem.record_run({"max_force": 20, "biggest_purification": 5, "wave": 3}).size(), 0, "the first run breaks nothing")
	assert_eq(SaveSystem.record_run({"max_force": 30, "biggest_purification": 5, "wave": 2, "victory": true}), ["max_force"] as Array[String], "one record")
	assert_eq([SaveSystem.record("max_force"), SaveSystem.record("best_wave"), SaveSystem.record("wins"), SaveSystem.record("runs")], [30, 3, 1, 2], "kept")
	_forget()


func test_reset_and_unlock_everything() -> void:
	_forget()
	SaveSystem.unlock_everything()
	assert_eq(SaveSystem.done_count(), 12, "all done")
	assert_true(SaveSystem.locked_content().is_empty(), "nothing locked")
	SaveSystem.reset_progress()
	assert_eq(SaveSystem.done_count(), 0, "all locked again")
	assert_eq(SaveSystem.locked_content().size(), 12, "12 contents")
	_forget()


func test_legends_screen_shows_silhouettes_and_progress() -> void:
	_forget()
	var screen: LegendsScreen = LegendsScreen.new()
	runner.add_child(screen)
	screen.open_screen()
	assert_eq(screen.row_count(), 12, "12 rows")
	var challenge: ChallengeData = SaveSystem.CHALLENGES.find(&"elite_dourada")
	assert_true(LegendsScreen.reward_text(challenge, false).contains("???"), "a secret while locked")
	SaveSystem.complete(challenge)
	screen.refresh()
	assert_true(LegendsScreen.reward_text(challenge, true).contains(tr(&"LOOK_GUARDIAO_DOURADO")), "named when unlocked")
	assert_true(SaveSystem.is_look_on(&"guardiao_dourado"), "worn at once")
	screen.press_look(&"guardiao_dourado")
	assert_false(SaveSystem.is_look_on(&"guardiao_dourado"), "and can be taken off")
	screen.close_screen()
	screen.queue_free()
	await tree().process_frame
	_forget()


func test_the_next_night_opens_when_one_is_won() -> void:
	_forget()
	var title: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	runner.add_child(title)
	assert_eq(SaveSystem.open_night(), 1, "a new player has Night 1")
	title.press_play()
	title.select.press_mode()
	assert_false(title.select.options.options[1].open, "Night 2 is in the list, still closed")
	title.select.options.press(1)
	assert_true(GameState.chosen_mode == null, "and nothing else to choose")
	title.select.options.close()
	assert_eq(SaveSystem.win_night(1), 2, "winning it opens Night 2")
	assert_eq(SaveSystem.win_night(1), 0, "only once")
	title.select.press_mode()
	title.select.options.press(1)
	assert_true(GameState.chosen_mode != null and GameState.chosen_mode.number == 2, "Night 2")
	title.select.options.press(0)
	assert_true(GameState.chosen_mode == null, "back to Night 1")
	SaveSystem.unlock_everything()
	title.select.press_mode()
	title.select.options.press(4)
	assert_eq(GameState.chosen_mode, NOITE, "the Noite Eterna is the last one")
	title.queue_free()
	await tree().process_frame
	_forget()


func test_eternal_night_brings_30_percent_more_enemies() -> void:
	_forget()
	GameState.set_guardian_invincible(true)
	GameState.chosen_mode = NOITE
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	tree().paused = true
	main.waves.time_in_wave = 1.0
	assert_eq(main.waves.max_alive(), main.waves.current.max_alive_at(1.0), "wave 1 is the normal one")
	main.waves.start_wave(NOITE.full_power_wave)
	main.waves.time_in_wave = 1.0
	assert_eq(main.waves.max_alive(), mini(roundi(float(main.waves.current.max_alive_at(1.0)) * 1.3), main.arena.crowd.enemy_cap), "30% more")
	assert_true(main.level_up.build.is_locked(&"fogo_de_tocha"), "the run starts with the locks of the save")
	tree().paused = false
	main.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	GameState.set_guardian_invincible(false)
	_forget()


func test_end_screen_tells_records_and_unlocks() -> void:
	_forget()
	GameState.set_guardian_invincible(true)
	SaveSystem.record_run({"max_force": 1, "biggest_purification": 1, "wave": 1})
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	tree().paused = true
	main.stats.max_force = 55
	main._on_guardian_died()
	assert_true(main.challenges.broken_records.has("max_force"), "record broken")
	assert_eq(main.challenges.completed_now.size(), 1, "one challenge")
	assert_true(main.defeat_screen._unlocked.visible and main.defeat_screen._unlocked.text.contains(tr(&"WEAPON_TAMBOR_DE_GUERRA_NAME")), "says what was unlocked")
	assert_true(main.defeat_screen._records_label.text.contains(tr(&"END_RECORD")), "says the record")
	tree().paused = false
	main.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	GameState.set_guardian_invincible(false)
	_forget()
