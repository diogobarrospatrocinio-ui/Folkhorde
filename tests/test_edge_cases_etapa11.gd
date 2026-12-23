extends UnitTest
## Moments where two things happen at once (Etapa 11): the game never gets stuck, never shows
## two screens over each other and never stays in slow motion.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")


func _game() -> Main:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	return main


func _leave(main: Main) -> void:
	Settings.set_away(false)
	main.queue_free()
	await tree().process_frame
	tree().paused = false


func _frames(count: int) -> void:
	for k: int in count:
		await tree().process_frame


func _level_up(main: Main) -> void:
	main.level_up.add_xp(main.level_up.xp_to_next())


func test_level_up_during_slow_motion() -> void:
	var main: Main = await _game()
	main.effects.time_scale.slow_motion(0.4, 0.25)
	await _frames(3)
	assert_true(Engine.time_scale < 0.5, "slow motion on")
	_level_up(main)
	assert_true(tree().paused and main.level_up_screen.visible, "the cards stop the game")
	await _frames(40)
	assert_almost(Engine.time_scale, 1.0, 0.001, "the slow motion ends behind the cards")
	main.level_up_screen.choose(0)
	assert_false(tree().paused, "the game goes on")
	await _leave(main)


func test_a_level_up_in_the_instant_of_the_defeat() -> void:
	var main: Main = await _game()
	_level_up(main)
	_level_up(main)
	assert_true(main.level_up_screen.visible, "cards on the table")
	main.guardian.take_damage(9999.0)
	for k: int in 9:
		if not main.is_run_over():
			main.guardian._invulnerable_time = 0.0
			main.guardian.take_damage(9999.0)
	assert_true(main.is_run_over(), "the Guardian fell")
	assert_false(main.level_up_screen.visible, "no cards over the end screen")
	assert_true(main.defeat_screen.visible, "the end screen")
	_level_up(main)
	assert_false(main.level_up.choosing, "XP that still arrives opens nothing")
	assert_true(tree().paused, "stopped")
	await _leave(main)


func test_losing_in_the_instant_of_the_victory() -> void:
	var main: Main = await _game()
	var cuca: Boss = main.start_boss(load("res://data/bosses/cuca.tres") as BossData)
	main._end_run(false)
	main._on_boss_defeated(cuca)
	await _frames(5)
	assert_false(main._victory_scene, "no sunrise behind the defeat")
	assert_false(main.stats.victory, "it stays a defeat")
	assert_true(main.defeat_screen.visible, "one end screen")
	await _leave(main)


func test_winning_with_cards_on_the_table() -> void:
	var main: Main = await _game()
	var cuca: Boss = main.start_boss(load("res://data/bosses/cuca.tres") as BossData)
	main._cinematic = false
	_level_up(main)
	assert_true(main.level_up_screen.visible, "cards")
	main._on_boss_defeated(cuca)
	assert_false(main.level_up_screen.visible, "the sunrise takes the cards away")
	assert_false(tree().paused, "and it can play")
	assert_true(main.guardian.safe, "nobody can lose any more")
	main.guardian.take_damage(9999.0)
	assert_false(main.is_run_over(), "not even now")
	await _leave(main)


func test_pause_during_the_entrance_of_a_boss() -> void:
	var main: Main = await _game()
	var data: BossData = (load("res://data/bosses/lobisomem.tres") as BossData).duplicate() as BossData
	data.entrance_seconds = 0.3
	main.start_boss(data)
	main.open_pause()
	assert_false(main.pause_screen.visible, "the entrance cannot be paused")
	Settings.set_away(true)
	assert_false(main.pause_screen.visible, "not even by another window")
	await _frames(40)
	assert_false(main.is_cinematic(), "the entrance ended")
	assert_true(main.pause_screen.visible and tree().paused, "but then the game waits for the player")
	main.pause_screen.close_screen()
	assert_false(tree().paused, "and goes on")
	await _leave(main)


func test_the_game_waits_when_the_window_loses_the_focus() -> void:
	var main: Main = await _game()
	Settings.set_away(true)
	assert_true(main.pause_screen.visible and tree().paused, "paused")
	Settings.set_away(false)
	assert_true(main.pause_screen.visible, "the player decides when to go on")
	main.pause_screen.close_screen()
	assert_false(tree().paused, "goes on")
	_level_up(main)
	Settings.set_away(true)
	assert_false(main.pause_screen.visible, "the cards already wait")
	main.level_up_screen.choose(0)
	assert_false(tree().paused, "goes on after the cards")
	await _leave(main)


func test_the_sound_stops_in_a_hidden_tab() -> void:
	var master: int = AudioServer.get_bus_index(AudioManager.BUS_MASTER)
	var before: bool = AudioServer.is_bus_mute(master)
	AudioManager.set_away(true)
	assert_true(AudioServer.is_bus_mute(master), "silence")
	AudioManager.set_bus_volume(AudioManager.BUS_MASTER, 0.8)
	assert_true(AudioServer.is_bus_mute(master), "still, whatever the volume")
	AudioManager.set_away(false)
	assert_false(AudioServer.is_bus_mute(master), "back")
	AudioServer.set_bus_mute(master, before)


## Everything together (full horde, music of the Cuca, purification) reached +5 dB over the
## ceiling: the mix keeps that much headroom, and only once.
func test_the_mix_has_headroom() -> void:
	var config: AudioConfig = load("res://data/audio/audio_config.tres") as AudioConfig
	var master: int = AudioServer.get_bus_index(AudioManager.BUS_MASTER)
	assert_true(config.headroom_db <= -5.0, "5 dB at least")
	AudioManager.set_bus_volume(AudioManager.BUS_MASTER, 1.0)
	assert_almost(AudioServer.get_bus_volume_db(master), config.headroom_db, 0.05, "full volume")
	AudioManager.set_away(true)
	AudioManager.set_away(false)
	assert_almost(AudioServer.get_bus_volume_db(master), config.headroom_db, 0.05, "same after coming back to the tab")


## The crowd stands still in the entrance of a boss, so a flash of the ability would stay on.
func test_the_horde_is_not_white_in_the_entrance_of_a_boss() -> void:
	var main: Main = await _game()
	var crowd: CrowdManager = main.arena.crowd
	crowd.flash_allies(0.3)
	main.start_boss(preload("res://data/bosses/lobisomem.tres"))
	assert_true(main.is_cinematic(), "the entrance plays")
	for i: int in crowd.config.capacity():
		if crowd.is_alive(i):
			assert_almost(crowd.get_flash(i), 0.0, 0.0001, "no flash left")
	await _leave(main)


## F9 may not name the Benchmark class (a release build does not have it), so it goes by path.
func test_f9_finds_the_benchmark_by_path() -> void:
	var before: bool = Benchmark.interactive
	Benchmark.interactive = false
	(load(DebugTools.BENCHMARK_SCRIPT) as GDScript).set(&"interactive", true)
	assert_true(Benchmark.interactive, "the benchmark knows it was opened from the game")
	assert_true(ResourceLoader.exists(DebugTools.BENCHMARK_SCENE), "the scene is there")
	Benchmark.interactive = before


func test_offering_with_too_few_units_spends_nothing() -> void:
	var main: Main = await _game()
	main.offering.unlocked = true
	var before: int = main.arena.crowd.ally_count
	assert_false(main.offering.use(), "5 Sapos are not enough")
	assert_eq(main.arena.crowd.ally_count, before, "nobody leaves")
	assert_almost(main.offering.cooldown_left, 0.0, 0.001, "no cooldown")
	await _leave(main)


func test_curse_on_a_small_horde() -> void:
	var main: Main = await _game()
	var crowd: CrowdManager = main.arena.crowd
	for left: int in [5, 1, 0]:
		var units: PackedInt32Array = PackedInt32Array()
		units.resize(crowd.unit_capacity())
		var count: int = crowd.living_units(CrowdManager.TEAM_ALLY, units)
		for k: int in range(left, count):
			crowd.corrupt_unit(units[k])
		assert_eq(crowd.ally_count, left, "horde")
		main.curse.start()
		for k: int in 300:
			main.curse.step(1.0 / 60.0)
		assert_true(crowd.ally_count >= left - maxi(1, ceili(left * 0.5)), "takes only its share of %d" % left)
		assert_false(main.curse.is_active(), "and leaves")
	await _leave(main)


func test_purification_with_a_full_horde() -> void:
	var main: Main = await _game()
	var crowd: CrowdManager = main.arena.crowd
	var sapo: int = crowd.type_index_of(&"sapo")
	while crowd.ally_count < crowd.ally_cap:
		crowd.spawn_unit(sapo, CrowdManager.TEAM_ALLY, Vector3(-12.0 + 0.5 * float(crowd.ally_count % 12), 0.0, 0.5 * floorf(crowd.ally_count / 12.0)))
	for k: int in 25:
		crowd.spawn_unit(sapo, CrowdManager.TEAM_ENEMY, Vector3(6.0 + 0.1 * float(k), 0.0, 0.0))
	crowd.rebuild_grid()
	var force: int = crowd.legion_force
	assert_true(main.effects.conversion.purify_at(Vector3(6.0, 0.0, 0.0)) > 0, "they turn")
	for k: int in 60:
		await tree().physics_frame
	assert_true(crowd.ally_count <= crowd.ally_cap, "never over the limit")
	assert_true(crowd.legion_force > force, "but the Force grows: the horde merges to make room")
	await _leave(main)


func test_the_first_wave_teaches_only_movement_and_the_aura() -> void:
	var main: Main = await _game()
	assert_true(main.tribes.config.first_wave >= 2, "tribes")
	assert_eq(main.tribes.hud_lines().size(), 0, "no line about tribes in wave 1")
	for altar: AltarData in main.altars.config.altars:
		assert_true(altar.first_wave >= 2, "no altar in wave 1: %s" % altar.id)
	assert_eq(main.altars.plan_wave(1).size(), 0, "nothing planned")
	assert_true(main.altars.plan_wave(2).size() > 0, "from the second one on")
	assert_false(main.offering.unlocked or main.formations_unlocked, "no Oferenda, no formations")
	await _leave(main)
