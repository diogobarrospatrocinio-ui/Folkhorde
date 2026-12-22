extends UnitTest
## Etapa 9, blocks 1-2: the voice of the Cuca, her cauldrons, the sunrise that sweeps the
## arena, the Saci's prank and the full juice pass.

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const ARENA: ArenaData = preload("res://data/arenas/arena_default.tres")
const VOICE: CucaVoiceConfig = preload("res://data/cuca_voice.tres")
const JUICE: JuiceConfig = preload("res://data/juice_config.tres")
const SFX: SfxLibrary = preload("res://data/audio/sfx_library.tres")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const ALLY: int = CrowdManager.TEAM_ALLY
const ENEMY: int = CrowdManager.TEAM_ENEMY
const DT: float = 1.0 / 60.0


func _new_crowd() -> CrowdManager:
	GameState.start_run(9)
	var crowd: CrowdManager = CrowdManager.new()
	crowd.config = CONFIG
	crowd.arena_data = ARENA
	crowd.unit_types = [preload("res://data/units/sapo.tres"), preload("res://data/units/saci.tres")] as Array[UnitData]
	crowd.setup()
	return crowd


func _new_voice() -> CucaVoice:
	var voice: CucaVoice = CucaVoice.new()
	voice.config = VOICE
	runner.add_child(voice)
	return voice


# --- The voice of the Cuca ------------------------------------------------------------------

func test_the_cuca_complains_as_the_horde_grows() -> void:
	GameState.start_run(1)
	var voice: CucaVoice = _new_voice()
	var grows: VoiceLineData.Moment = VoiceLineData.Moment.HORDE_GROWS
	assert_eq(voice.speak(grows, 10), &"", "a small horde: silence")
	assert_eq(voice.speak(grows, 45), &"CUCA_LINE_HORDE_1", "the first line")
	assert_eq(voice.speak(grows, 120), &"", "she does not speak again so soon")
	voice._cooldown = 0.0
	assert_eq(voice.speak(grows, 45), &"", "and never repeats it")
	assert_eq(voice.speak(grows, 400), &"CUCA_LINE_HORDE_4", "the horde jumped: only the highest line")
	voice._cooldown = 0.0
	assert_eq(voice.speak(grows, 400), &"", "the ones it jumped over are gone")
	voice.queue_free()


func test_big_moments_do_not_wait_for_the_cooldown() -> void:
	GameState.start_run(1)
	var voice: CucaVoice = _new_voice()
	voice.speak(VoiceLineData.Moment.HORDE_GROWS, 45)
	EventBus.boss_recruited.emit(&"lobisomem")
	assert_eq(voice._last, &"CUCA_LINE_LOBISOMEM", "Até o meu Lobisomem?!")
	EventBus.boss_recruited.emit(&"boitata")
	assert_eq(voice._last, &"CUCA_LINE_BOITATA", "each boss has its line")
	EventBus.boss_phase_changed.emit(&"cuca", 2, 100)
	assert_eq(voice._last, &"CUCA_LINE_MIRROR", "the mirror army")
	EventBus.ally_corrupted.emit(&"sapo", Vector3.ZERO)
	assert_eq(voice._last, &"CUCA_LINE_MIRROR", "stealing allies is not urgent")
	EventBus.boss_defeated.emit(&"cuca")
	assert_eq(voice._last, &"CUCA_LINE_DEFEAT", "her fall")
	assert_eq(voice.said_total, 5, "five lines")
	voice.queue_free()


func test_every_line_is_translated_and_every_moment_has_one() -> void:
	var moments: Dictionary[int, bool] = {}
	for line: VoiceLineData in VOICE.lines:
		moments[line.moment] = true
		for locale: String in ["pt_BR", "en"]:
			var text: String = TranslationServer.get_translation_object(locale).get_message(line.text_key)
			assert_true(text != "" and text != String(line.text_key), "%s in %s" % [line.text_key, locale])
	assert_eq(moments.size(), VoiceLineData.Moment.size(), "a line for each moment")


func test_the_balloon_stays_clear_of_the_interface_in_the_fight() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	main.cuca_balloon.in_fight = true
	for line: VoiceLineData in VOICE.lines:
		main.cuca_balloon.say(tr(line.text_key))
		var box: Rect2 = main.cuca_balloon.balloon_rect().merge(Rect2(main.cuca_balloon.HOME, Vector2(128.0, 128.0)))
		assert_false(box.intersects(main.boss_bar.bar_rect()), "%s over the boss bar" % line.text_key)
		for node_name: String in ["Life", "Skills", "Formation", "Wave", "LegionForce"]:
			assert_false(box.intersects((main.hud.find_child(node_name, true, false) as Control).get_global_rect()), "%s over %s" % [line.text_key, node_name])
		assert_true(box.end.x < 700.0, "far from the Guardian")
	main.cuca_balloon.advance(VOICE.seconds + 0.1)
	assert_eq(main.cuca_balloon.text_shown(), "", "and it goes away")
	main.queue_free()
	await tree().process_frame


# --- Cauldrons and sunrise ------------------------------------------------------------------

func test_a_cauldron_swells_before_the_spell_and_jumps_when_it_goes_off() -> void:
	var cauldron: Cauldron = Cauldron.new()
	cauldron.build(1.1)
	runner.add_child(cauldron)
	cauldron.set_lit(true)
	cauldron._process(DT)
	var quiet: float = cauldron._pot.scale.y
	cauldron.set_charge(1.0)
	cauldron._process(DT)
	assert_true(cauldron._pot.scale.y > quiet * 1.05, "it swells")
	cauldron.pulse()
	cauldron._process(DT)
	assert_true(cauldron.is_pulsing() and cauldron._pot.scale.y > quiet * 1.3, "it jumps")
	for k: int in 40:
		cauldron._process(DT)
	assert_almost(cauldron._pot.scale.y, quiet, 0.02, "and rests again")
	cauldron.queue_free()


func test_the_light_turns_only_the_enemies_it_has_reached() -> void:
	var crowd: CrowdManager = _new_crowd()
	for k: int in 10:
		crowd.spawn_unit(0, ENEMY, Vector3(2.0, 0.0, -20.0 + 4.0 * float(k)))
	var down: Vector2 = Vector2(0.0, 1.0)
	assert_eq(crowd.purify_lit(down, -30.0), 0, "the light has not arrived")
	assert_eq(crowd.purify_lit(down, -1.0), 5, "half of the arena")
	assert_eq(crowd.enemy_count, 5, "the others are still purple")
	assert_eq(crowd.purify_lit(down, 40.0), 5, "then the rest")
	assert_eq(crowd.ally_count, 10, "all golden")
	crowd.free()


func test_the_sweep_crosses_the_whole_arena() -> void:
	var crowd: CrowdManager = _new_crowd()
	var half: float = ARENA.half_size()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		crowd.spawn_unit(0, ENEMY, Vector3(corner.x, 0.0, corner.y) * (half - 1.0))
	var sweep: SunSweep = SunSweep.new()
	runner.add_child(sweep)
	sweep.set_physics_process(false)
	var light: LightingConfig = preload("res://data/lighting_config.tres")
	var done: Array[int] = []
	sweep.finished.connect(func(turned: int) -> void: done.append(turned))
	sweep.start(crowd, light, half)
	sweep._physics_process(DT)
	assert_eq(crowd.enemy_count, 4, "it starts outside")
	for k: int in ceili(light.sweep_seconds / DT) + 1:
		sweep._physics_process(DT)
	assert_eq(done, [4] as Array[int], "finished once, with everyone")
	assert_true(light.sweep_seconds + 1.5 < light.victory_scene_seconds, "it ends well before the victory screen")
	sweep.queue_free()
	crowd.free()


# --- The Saci's prank ------------------------------------------------------------------------

func test_the_prank_is_only_a_picture() -> void:
	var crowd: CrowdManager = _new_crowd()
	runner.add_child(crowd)
	crowd.set_physics_process(false)
	var saci: int = crowd.spawn_unit(1, ALLY, Vector3(1.0, 0.0, 0.0))
	var victim: int = crowd.spawn_unit(0, ENEMY, Vector3(3.0, 0.0, 0.0))
	crowd.rebuild_grid()
	var prank: SaciPrank = SaciPrank.new()
	runner.add_child(prank)
	prank.set_process(false)
	prank.setup(crowd, JUICE, null)
	var combat: int = GameState.rng_combat.state
	var spawns: int = GameState.rng_spawn.state
	assert_true(prank.try_prank(), "a Saci with an enemy within reach")
	var hidden: bool = false
	var steps: int = ceili((JUICE.prank_theft_seconds + JUICE.prank_vortex_seconds) / DT) + 2
	for k: int in steps:
		prank.advance(DT)
		hidden = hidden or crowd.hidden_unit() == saci
	assert_true(hidden, "he vanished in the vortex")
	assert_eq(crowd.hidden_unit(), -1, "and came back")
	assert_false(prank.is_playing(), "the prank is over")
	assert_true(crowd.is_alive(saci) and crowd.is_alive(victim), "nobody was hurt")
	assert_almost(crowd.get_hp(victim), crowd.unit_types[0].max_hp, 0.001, "not even a scratch")
	assert_eq(GameState.rng_combat.state, combat, "no combat roll")
	assert_eq(GameState.rng_spawn.state, spawns, "no spawn roll")
	assert_true(prank.try_prank(), "again")
	crowd.damage_unit(saci, 9999.0, ENEMY)
	crowd.step(DT)
	prank.advance(DT)
	assert_false(prank.is_playing(), "a dead Saci plays no pranks")
	prank.queue_free()
	crowd.queue_free()
	await tree().process_frame


# --- Juice ------------------------------------------------------------------------------------

func test_every_sound_that_the_game_asks_for_exists() -> void:
	var ids: Dictionary[StringName, bool] = {}
	for sound: SfxData in SFX.sounds:
		assert_true(sound.stream != null, "%s has a sound" % sound.id)
		ids[sound.id] = true
	for id: StringName in [&"hit", &"death", &"conversion", &"purification", &"fusion", &"luz_pickup", &"shop", &"level_up",
			&"guardian_hurt", &"corrupt", &"cauldron_break", &"mirror_rise", &"cuca_voice", &"saci_laugh", &"victory", &"defeat"]:
		assert_true(ids.has(id), "sound %s" % id)


func test_moments_have_light_and_particles() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	var particles: ParticlePool = main.effects.particles
	var light: LightBurst = main.effects.light
	EventBus.level_up.emit(2, [])
	assert_eq(light.bursts_total, 1, "light around the Guardian at a level-up")
	main.camera.trauma = 0.0
	EventBus.altar_activated.emit(&"luz", Vector3(3.0, 0.0, 0.0))
	assert_eq(light.bursts_total, 2, "light over an altar")
	assert_true(main.camera.trauma > 0.0, "and the camera feels it")
	for event: Callable in [EventBus.units_merged.emit.bind(&"sapo", 2), EventBus.ally_corrupted.emit.bind(&"sapo", Vector3.ZERO),
			EventBus.cauldron_broken.emit.bind(Vector3.ZERO, 1, 2), EventBus.strong_hit.emit.bind(Vector3.ZERO, 1.0),
			EventBus.guardian_damaged.emit.bind(1.0, 20.0)]:
		particles._bursts_this_tick = 0
		var before: int = particles.bursts_total
		event.call()
		assert_true(particles.bursts_total > before, "particles for each event")
	main.queue_free()
	await tree().process_frame


func test_a_fusion_happens_where_the_ring_opens() -> void:
	var crowd: CrowdManager = _new_crowd()
	for k: int in 3:
		crowd.spawn_unit(0, ALLY, Vector3(8.0 + float(k), 0.0, 5.0))
	crowd.fuse(0, 1)
	assert_eq(crowd.fusions_total, 1, "one fusion")
	assert_true(crowd.last_fusion_position.distance_to(Vector3(9.0, crowd.last_fusion_position.y, 5.0)) < 1.5, "the place of the veteran")
	crowd.free()


func test_reduced_shake_keeps_only_a_little() -> void:
	var camera: FollowCamera = FollowCamera.new()
	camera.juice = JUICE
	Settings.reduced_shake = false
	assert_almost(camera.shake_factor(), 1.0, 0.0001, "normal")
	Settings.reduced_shake = true
	assert_almost(camera.shake_factor(), JUICE.reduced_shake_factor, 0.0001, "reduced")
	assert_true(JUICE.reduced_shake_factor < 0.5, "much less")
	Settings.reduced_shake = false
	camera.free()


func test_the_end_screen_waits_for_the_last_blow() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	var juice: JuiceConfig = JUICE.duplicate() as JuiceConfig
	juice.end_screen_delay = 0.15
	main.effects.juice.config = juice
	var retried: Array[bool] = []
	main.defeat_screen.retry_requested.disconnect(main.restart_run)
	main.defeat_screen.retry_requested.connect(func() -> void: retried.append(true))
	main._on_guardian_died()
	assert_true(main.effects.overlay.is_flashing(), "a red flash")
	assert_true(main.defeat_screen._root.modulate.a < 0.01, "the screen is not there yet")
	var accept: InputEventAction = InputEventAction.new()
	accept.action = &"ui_accept"
	accept.pressed = true
	Input.parse_input_event(accept)
	await tree().create_timer(0.05, true, false, true).timeout
	assert_eq(retried.size(), 0, "a button held in the fight does not restart the run")
	await tree().create_timer(0.8, true, false, true).timeout
	assert_almost(main.defeat_screen._root.modulate.a, 1.0, 0.01, "then it opens")
	assert_true(main.defeat_screen._retry.has_focus(), "with the focus on the button")
	main.queue_free()
	await tree().process_frame
	tree().paused = false
	Engine.time_scale = 1.0


# --- MVP ---------------------------------------------------------------------------------------

func test_the_damage_and_the_kills_of_each_type_are_counted() -> void:
	var crowd: CrowdManager = _new_crowd()
	crowd.spawn_unit(0, ALLY, Vector3(1.0, 0.0, 0.0))
	var victim: int = crowd.spawn_unit(0, ENEMY, Vector3(1.8, 0.0, 0.0))
	var hp: float = crowd.get_hp(victim)
	for k: int in 1200:
		crowd.step(DT)
		if crowd.enemy_count == 0:
			break
	assert_eq(crowd.kills_by_type[0], 1, "the frog got it")
	assert_true(crowd.damage_by_type[0] >= hp, "and its damage counts")
	assert_eq(crowd.kills_by_type[1], 0, "the others did nothing")
	crowd.free()
