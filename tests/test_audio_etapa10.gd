extends UnitTest
## Etapa 10: buses, final sounds and the layered music (AudioConfig, MusicPlayer).

const RUN: StringName = &"run"
const SHOP: StringName = &"shop"
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
## The audio thread moves on in blocks, so two positions never agree to the last millisecond.
const IN_STEP: float = 0.05


func _player() -> MusicPlayer:
	var music: MusicPlayer = MusicPlayer.new()
	runner.add_child(music)
	music.setup(load(AudioManager.CONFIG_PATH) as AudioConfig)
	music.set_process(false)
	return music


func _close(music: MusicPlayer) -> void:
	music.shut_down()
	music.queue_free()


func _settle(music: MusicPlayer, seconds: float) -> void:
	for k: int in int(seconds * 10.0):
		music.advance(0.1)


func test_buses_exist_and_send_to_master() -> void:
	for bus: StringName in [AudioManager.BUS_MUSIC, AudioManager.BUS_SFX, AudioManager.BUS_UI] as Array[StringName]:
		var index: int = AudioServer.get_bus_index(bus)
		assert_true(index > 0, "bus %s missing" % bus)
		assert_eq(AudioServer.get_bus_send(index), &"Master", "%s goes to the Master" % bus)


func test_every_sound_has_a_stream_and_a_bus() -> void:
	for sound: SfxData in AudioManager.library.sounds:
		assert_true(sound.stream != null, "%s has no stream" % sound.id)
		assert_true(AudioServer.get_bus_index(sound.bus) > 0, "%s: unknown bus" % sound.id)


func test_every_sound_asked_for_by_the_data_exists() -> void:
	var powers: Array[PowerData] = []
	for sock: GuardianData in (load("res://data/guardians/sock_set.tres") as SockSet).socks:
		powers.append_array(sock.tricks)
	powers.append_array((load("res://data/chime_config.tres") as ChimeConfig).chimes)
	var used: Array[StringName] = []
	for power: PowerData in powers:
		assert_true(AudioManager.has_sfx(power.sfx), "%s: no sound %s" % [power.name_key, power.sfx])
		assert_false(used.has(power.sfx), "%s has a sound of its own" % power.name_key)
		used.append(power.sfx)
	assert_true(AudioManager.music.has_track((load("res://data/chime_config.tres") as ChimeConfig).music), "the music of midnight")
	for boss: String in ["lobisomem", "boitata", "cuca"] as Array[String]:
		var data: BossData = load("res://data/bosses/%s.tres" % boss) as BossData
		assert_true(AudioManager.has_sfx(data.entrance_sfx) and AudioManager.has_sfx(data.recruit_sfx), "%s: sounds" % boss)
		assert_true(AudioManager.music.has_track(data.fight_music) and AudioManager.music.has_track(data.entrance_music), "%s: music" % boss)


## Every id written in a script is in the library.
func test_every_sound_asked_for_by_the_code_exists() -> void:
	var pattern: RegEx = RegEx.create_from_string("play_sfx\\(&\"(\\w+)\"")
	var found: int = 0
	for path: String in SourceScan.files("res://scripts", [".gd"]):
		for hit: RegExMatch in pattern.search_all(FileAccess.get_file_as_string(path)):
			found += 1
			assert_true(AudioManager.has_sfx(hit.get_string(1)), "%s: unknown sound %s" % [path, hit.get_string(1)])
	assert_true(found > 15, "the scan found the calls (%d)" % found)


func test_layers_have_the_same_length() -> void:
	var data: MusicTrackData = (load(AudioManager.CONFIG_PATH) as AudioConfig).track(RUN)
	assert_eq(data.layers.size(), 4, "four layers")
	for layer: MusicLayerData in data.layers:
		assert_almost(layer.stream.get_length(), data.layers[0].stream.get_length(), 0.0005, "same length, or they drift apart")
	for k: int in range(1, data.layers.size()):
		assert_true(data.layers[k].force_start >= data.layers[k - 1].force_start, "layers come in one after the other")


func test_music_gains_layers_as_the_horde_grows() -> void:
	var music: MusicPlayer = _player()
	music.set_force(5.0)
	music.play(RUN)
	_settle(music, 4.0)
	assert_eq(music.layer_level(RUN, 0), 1.0, "the base always plays")
	for k: int in range(1, 4):
		assert_eq(music.layer_level(RUN, k), 0.0, "layer %d is silent with 5 Sapos" % k)
	var before: int = 1
	for force: float in [40.0, 100.0, 400.0] as Array[float]:
		music.set_force(force)
		_settle(music, 4.0)
		var on: int = 0
		for k: int in 4:
			on += 1 if music.layer_level(RUN, k) > 0.95 else 0
		assert_eq(on, before + 1, "one more layer at %d of Force" % int(force))
		before = on
	music.set_force(5.0)
	music.advance(0.5)
	assert_true(music.layer_level(RUN, 3) > 0.5, "a layer leaves slowly")
	_settle(music, 8.0)
	assert_eq(music.layer_level(RUN, 3), 0.0, "and is gone when the horde is small again")
	_close(music)


func test_a_stinger_comes_before_the_next_track() -> void:
	var music: MusicPlayer = _player()
	music.play(RUN)
	_settle(music, 2.0)
	music.play(&"boss", &"boss_entrance")
	music.advance(0.1)
	assert_true(music.is_track_playing(&"boss_entrance"), "the stinger starts at once")
	assert_false(music.is_track_playing(&"boss"), "the track waits for it")
	_settle(music, 3.5)
	assert_true(music.is_track_playing(&"boss"), "then the boss track")
	assert_false(music.is_track_playing(RUN), "and the run music has faded out")
	music.play(&"")
	_settle(music, 3.0)
	assert_false(music.is_track_playing(&"boss"), "play(\"\") only fades out")
	_close(music)


func test_the_layers_stay_in_step() -> void:
	var music: MusicPlayer = _player()
	music.set_force(500.0)
	music.play(RUN)
	await wait_seconds_real(0.4)
	var positions: PackedFloat32Array = music.layer_positions(RUN)
	for at: float in positions:
		assert_almost(at, positions[0], 0.03, "every layer at the same place")
	_close(music)


func test_volumes_reach_the_buses() -> void:
	var index: int = AudioServer.get_bus_index(AudioManager.BUS_MUSIC)
	var before: float = AudioServer.get_bus_volume_linear(index)
	AudioManager.set_bus_volume(AudioManager.BUS_MUSIC, 0.5)
	assert_almost(AudioServer.get_bus_volume_linear(index), 0.5, 0.01, "half volume")
	assert_false(AudioServer.is_bus_mute(index), "not muted")
	AudioManager.set_bus_volume(AudioManager.BUS_MUSIC, 0.0)
	assert_true(AudioServer.is_bus_mute(index), "zero is silence")
	AudioManager.set_bus_volume(AudioManager.BUS_MUSIC, before)


func test_the_shop_has_music_of_the_same_length() -> void:
	var config: AudioConfig = load(AudioManager.CONFIG_PATH) as AudioConfig
	var shop: MusicTrackData = config.track(SHOP)
	assert_true(shop != null, "the shop has a track")
	assert_true(AudioManager.music.has_track(SHOP), "and the player knows it")
	assert_true(shop.loops, "it goes round")
	assert_almost(shop.layers[0].stream.get_length(), config.track(RUN).layers[0].stream.get_length(), 0.0005, "as long as the run, or they drift apart")


func test_the_music_goes_on_from_the_same_point_in_the_shop() -> void:
	var music: MusicPlayer = _player()
	music.set_force(500.0)
	music.play(RUN)
	# Far from the start, so that a track that begins again is not mistaken for one that goes on.
	for player: Node in music.get_children():
		if player.name.begins_with("run_"):
			(player as AudioStreamPlayer).seek(40.0)
	await wait_seconds_real(0.3)
	assert_true(music.position() > 40.0, "the run is well under way")
	for change: Array in [[SHOP, RUN], [RUN, SHOP]]:
		var next: StringName = change[0]
		var last: StringName = change[1]
		music.play(next, &"", true)
		await wait_seconds_real(0.3)
		# The one before still plays while it fades out: both must be at the same point.
		assert_true(music.is_track_playing(last), "%s fades out" % last)
		for at: float in music.layer_positions(next):
			assert_almost(at, music.layer_positions(last)[0], IN_STEP, "%s goes on where %s is" % [next, last])
		_settle(music, 3.0)
		assert_false(music.is_track_playing(last), "%s is gone" % last)
	music.play(&"menu")
	await wait_seconds_real(0.2)
	assert_true(music.position() < 5.0, "any other change starts from the beginning")
	_close(music)


func test_opening_and_closing_the_shop_changes_the_music() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await wait_seconds_real(0.1)
	assert_eq(AudioManager.music.current_id(), RUN, "the run plays")
	main._open_shop()
	assert_eq(AudioManager.music.current_id(), SHOP, "the shop has its own music")
	main.shop_screen.visible = false
	main._on_shop_closed()
	assert_eq(AudioManager.music.current_id(), RUN, "and the run comes back")
	AudioManager.music.play(&"")
	runner.get_tree().paused = false
	main.queue_free()
	await wait_seconds_real(0.05)


func test_the_credit_of_the_instruments_is_in_the_options() -> void:
	var options: OptionsScreen = OptionsScreen.new()
	runner.add_child(options)
	options.open_screen()
	var before: String = TranslationServer.get_locale()
	for locale: String in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		await tree().process_frame
		var written: String = ""
		for line: Node in options.find_child("Credit", true, false).get_children():
			assert_true((line as Label).is_visible_in_tree(), "%s: in sight" % locale)
			written += TranslationServer.translate((line as Label).text) + " "
		for part: String in ["FluidR3 GM Soundfont", "Frank Wen", "CC BY 3.0", "creativecommons.org/licenses/by/3.0"]:
			assert_true(written.contains(part), "%s: the credit says %s" % [locale, part])
	TranslationServer.set_locale(before)
	options.queue_free()
