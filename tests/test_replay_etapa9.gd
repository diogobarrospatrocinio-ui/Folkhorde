extends UnitTest
## Etapa 9: the replay of the best moment, the MVP and the Card da Partida.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const CONFIG: ReplayConfig = preload("res://data/replay_config.tres")
const DT: float = 1.0 / 60.0

var main: Main


func _open_main() -> void:
	SaveSystem.use_memory()
	SaveSystem.reset_progress()
	GameState.choose_run(GameState.RunKind.CODE, 4821)
	main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	main.level_up.hold()
	GameState.set_guardian_invincible(true)
	await tree().process_frame


func _close_main() -> void:
	tree().paused = false
	main.queue_free()
	GameState.set_guardian_invincible(false)
	GameState.choose_run(GameState.RunKind.FREE)
	await tree().process_frame


## Runs the recorder alone for [param seconds]; the crowd stays still.
func _record(recorder: ReplayRecorder, seconds: float) -> void:
	for k: int in roundi(seconds / DT):
		recorder.advance(DT)


func _convert(crowd: CrowdManager, count: int, at: Vector3) -> void:
	for k: int in count:
		crowd.convert_unit(crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, at + Vector3(0.3 * float(k % 10), 0.0, 0.3 * float(int(float(k) / 10.0)))), &"aura")


func test_the_recorder_keeps_the_biggest_peak() -> void:
	await _open_main()
	main.waves.set_physics_process(false)
	main.arena.crowd.set_physics_process(false)
	main.replay.set_physics_process(false)
	var recorder: ReplayRecorder = main.replay
	var crowd: CrowdManager = main.arena.crowd
	crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	_record(recorder, 8.0)
	_convert(crowd, 6, Vector3(5.0, 0.0, 5.0))
	_record(recorder, 6.0)
	assert_eq(recorder.best.conversions, 6, "the first peak")
	_convert(crowd, 22, Vector3(-8.0, 0.0, 3.0))
	EventBus.purification_wave.emit(Vector3(-8.0, 0.0, 3.0), 20)
	_record(recorder, 6.0)
	assert_eq(recorder.best.conversions, 22, "a bigger one takes its place")
	assert_eq(recorder.best.shown_count(), 20, "the number is the one of the Onda de Purificação")
	_convert(crowd, 9, Vector3(5.0, 0.0, 5.0))
	_record(recorder, 6.0)
	var clip: ReplayClip = recorder.stop()
	assert_eq(clip.conversions, 22, "a smaller one does not")
	assert_true(clip.center.distance_to(Vector3(-6.7, 0.0, 3.4)) < 1.5, "the middle of the conversions (%s)" % clip.center)
	assert_eq(clip.conversions_in(clip.peak_frame), 22, "the peak frame has them")
	assert_almost(clip.peak_time(), CONFIG.seconds_before, 0.15, "seconds before the peak")
	assert_almost(clip.seconds() - clip.peak_time(), CONFIG.seconds_after, 0.15, "seconds after it")
	# The allies of the peak are enemies in the frame before it and golden after it.
	assert_eq(clip.units_in(clip.peak_frame - 1) + 22, clip.units_in(clip.peak_frame), "the new units are in the frames")
	await _close_main()


func test_a_peak_at_the_end_of_the_run_is_kept() -> void:
	await _open_main()
	var crowd: CrowdManager = main.arena.crowd
	main.waves.set_physics_process(false)
	crowd.set_physics_process(false)
	main.replay.set_physics_process(false)
	crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	_record(main.replay, 3.0)
	_convert(crowd, 5, Vector3(3.0, 0.0, 0.0))
	_record(main.replay, 0.5)
	var clip: ReplayClip = main.replay.stop()
	assert_true(clip != null and clip.conversions == 5, "the run ended 0.5 s after it")
	assert_eq(main.replay.stop(), clip, "stopping twice changes nothing")
	await _close_main()


func test_a_run_without_conversions_still_has_a_clip() -> void:
	await _open_main()
	main.waves.set_physics_process(false)
	main.arena.crowd.set_physics_process(false)
	main.replay.set_physics_process(false)
	_record(main.replay, 2.0)
	var clip: ReplayClip = main.replay.stop()
	assert_true(clip != null and clip.frames > 10, "its last seconds")
	assert_eq(clip.shown_count(), 0, "with no number")
	await _close_main()


## 15 minutes with the arena full: the memory does not grow and stays far below the budget.
func test_the_recorder_stays_within_its_budget() -> void:
	await _open_main()
	var crowd: CrowdManager = main.arena.crowd
	var recorder: ReplayRecorder = main.replay
	main.waves.set_physics_process(false)
	crowd.set_physics_process(false)
	recorder.set_physics_process(false)
	while crowd.enemy_count < crowd.enemy_cap:
		if crowd.spawn_unit(0, CrowdManager.TEAM_ENEMY, Vector3(12.0, 0.0, 12.0)) < 0:
			break
	recorder.capture()
	var ring: int = recorder._ring.size()
	for k: int in 900:
		if k % 90 == 0:
			_convert(crowd, 1 + int(float(k) / 90.0), Vector3(3.0, 0.0, 0.0))
		recorder.capture()
	recorder.stop()
	assert_eq(recorder._ring.size(), ring, "the ring never grows")
	var megabytes: float = float(recorder.memory_bytes()) / 1048576.0
	assert_true(megabytes < CONFIG.budget_mb, "%.2f MB of %.1f" % [megabytes, CONFIG.budget_mb])
	await _close_main()


func test_packed_units_come_back() -> void:
	for value: float in [-29.7, 0.0, 12.34, 30.0]:
		assert_almost(ReplayFormat.place(ReplayFormat.pack_place(value)), value, 0.002, "place %s" % value)
	for k: int in 16:
		var direction: Vector2 = Vector2.from_angle(TAU * float(k) / 16.0)
		assert_true(direction.dot(ReplayFormat.facing(ReplayFormat.pack_facing(direction))) > 0.999, "direction %d" % k)


func test_the_stage_plays_the_clip_in_slow_motion() -> void:
	await _open_main()
	for k: int in 240:
		await tree().physics_frame
	_convert(main.arena.crowd, 12, Vector3(3.0, 0.0, 0.0))
	for k: int in 30:
		await tree().physics_frame
	var clip: ReplayClip = main.replay.stop()
	var preview: ReplayPreview = ReplayPreview.new()
	runner.add_child(preview)
	preview.open(clip, CONFIG, main.arena, main.guardian, main.effects.juice.config)
	var stage: ReplayStage = preview.stage
	stage.playing = false
	assert_eq(stage.shown_units(), clip.units_in(0), "every unit of the first frame")
	var peaks: Array[int] = [0]
	stage.peaked.connect(func() -> void: peaks[0] += 1)
	var real: float = 0.0
	while stage.loops == 0 and real < 60.0:
		stage.advance(DT)
		real += DT
	assert_eq(peaks[0], 1, "the +N! once per loop")
	assert_true(real > clip.seconds() * 2.0, "slow motion: %.1f s for %.1f s of the game" % [real, clip.seconds()])
	assert_almost(stage.time, 0.0, 0.05, "and it starts again")
	preview.hold_peak(true)
	assert_true(absf(stage.time - clip.peak_time()) < CONFIG.still_after_peak + 0.01, "the still of the card is the peak")
	preview.queue_free()
	await _close_main()


func test_the_mvp_did_the_most_damage() -> void:
	await _open_main()
	var crowd: CrowdManager = main.arena.crowd
	crowd.damage_by_type[1] = 900.0
	crowd.kills_by_type[1] = 31
	crowd.damage_by_type[0] = 500.0
	crowd.kills_by_type[0] = 77
	main.stats.find_mvp(crowd)
	assert_eq(main.stats.mvp, crowd.unit_types[1].id, "damage decides")
	assert_eq(main.stats.mvp_kills, 31, "with its own kills")
	await _close_main()


func test_the_result_screen_has_the_replay_the_code_and_the_card() -> void:
	await _open_main()
	for k: int in 60:
		await tree().physics_frame
	main.stats.max_force = 321
	main.stats.biggest_purification = 73
	main.arena.crowd.damage_by_type[3] = 5000.0
	main.arena.crowd.kills_by_type[3] = 312
	main._on_victory()
	var screen: DefeatScreen = main.defeat_screen
	var code: String = ChallengeCode.encode(4821, main.guardian.data)
	assert_true(screen.preview != null and screen.preview.stage.clip == main.replay.best, "the replay is there")
	assert_true(screen._code.text.contains(code), "the code")
	assert_true(screen.stats_text().contains(tr(&"UNIT_SACI_NAME")), "the MVP")
	assert_false(main.hud.visible, "without the interface of the game")
	screen.press_card()
	await tree().process_frame
	var panel: CardPanel = screen.card_panel
	assert_eq(panel.cards.size(), 2, "two formats")
	assert_eq(panel.cards[0].size, Vector2i(1920, 1080), "16:9")
	assert_eq(panel.cards[1].size, Vector2i(1080, 1920), "9:16")
	assert_false(screen.preview.stage.playing, "the replay waits on the peak")
	for card: RunCard in panel.cards:
		var texts: PackedStringArray = card.texts()
		for text: String in [tr(&"GAME_TITLE"), "+73!", "321", code, tr(&"UNIT_SACI_NAME"), tr(main.guardian.data.display_name_key)]:
			assert_true(texts.has(text), "'%s' on the card %s" % [text, card.suffix()])
	assert_eq(panel._save_buttons[0].find_valid_focus_neighbor(SIDE_RIGHT), panel._save_buttons[1], "controller: from one format to the other")
	assert_eq(CardPanel.file_name(panel.cards[0].info, panel.cards[0]), "meia-noite-%s-16x9.png" % code, "name of the file")
	panel.close()
	assert_true(screen.preview.stage.playing, "back: the replay goes on")
	assert_true(screen._root.visible, "and the result is there")
	await _close_main()
	assert_false(tree().root.disable_3d, "the 3D of the game comes back")
