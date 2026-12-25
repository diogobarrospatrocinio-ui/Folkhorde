extends Node
## Central audio playback (autoload). Sound effects: data/audio/sfx_library.tres, played by a
## fixed pool of AudioStreamPlayers created once; each SfxData has its bus, limits its
## simultaneous instances and its rate and varies its pitch a little (cosmetic RNG stream).
## Music: the MusicPlayer child, with data/audio/audio_config.tres. Buses: Master > Music,
## SFX, UI (default_bus_layout.tres); the volumes come from Settings.

const LIBRARY_PATH: String = "res://data/audio/sfx_library.tres"
const CONFIG_PATH: String = "res://data/audio/audio_config.tres"
const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const BUS_UI: StringName = &"UI"
## Real-time wait between stopping every sound and quitting (quit_after_silence()).
const QUIT_SILENCE_SECONDS: float = 0.3
const EXIT_SILENCE_MSEC: int = 80

var library: SfxLibrary
var config: AudioConfig = AudioConfig.new()
var music: MusicPlayer
## Plays started and skipped by the limits (tests, debugging).
var played_total: int = 0
var skipped_total: int = 0

var _by_id: Dictionary[StringName, SfxData] = {}
var _players: Array[AudioStreamPlayer] = []
var _player_sound: Array[StringName] = []
var _last_play_usec: Dictionary[StringName, int] = {}
var _next_player: int = 0
## Set by quit_after_silence(): no new sound starts while the game is closing.
var _closing: bool = false
## Sounds of weapons already heard in the window of now.
var _weapons_heard: int = 0
var _weapon_window_usec: int = 0
## Another tab or app is in front (browser and phone): silence.
var _away: bool = false
## Volume of the Master bus chosen in the options, before the headroom of AudioConfig.
var _master_level: float = 1.0
var _headroom: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists(LIBRARY_PATH):
		library = load(LIBRARY_PATH) as SfxLibrary
	if library == null:
		library = SfxLibrary.new()
	for sound: SfxData in library.sounds:
		if sound != null and sound.id != &"":
			_by_id[sound.id] = sound
	for k: int in library.pool_size:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.name = "Sfx%d" % k
		add_child(player)
		_players.append(player)
		_player_sound.append(&"")
	music = MusicPlayer.new()
	music.name = "Music"
	add_child(music)
	var audio_config: AudioConfig = load(CONFIG_PATH) as AudioConfig if ResourceLoader.exists(CONFIG_PATH) else AudioConfig.new()
	music.setup(audio_config)
	config = audio_config
	_headroom = db_to_linear(audio_config.headroom_db)
	set_bus_volume(BUS_MASTER, _master_level)
	Settings.away_changed.connect(_on_away_changed)


## Volume of a bus, 0 (mute) to 1.
func set_bus_volume(bus: StringName, level: float) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	if index < 0:
		return
	if bus == BUS_MASTER:
		_master_level = clampf(level, 0.0, 1.0)
	AudioServer.set_bus_volume_linear(index, clampf(level, 0.0, 1.0) * (_headroom if bus == BUS_MASTER else 1.0))
	AudioServer.set_bus_mute(index, level <= 0.001 or (_away and bus == BUS_MASTER))


## The browser goes on playing the music of a tab that nobody sees, so it is muted there. On a
## computer the window only pauses (Main) and the music gets low, like in the pause menu.
func _on_away_changed(away: bool) -> void:
	set_away(away and (OS.has_feature("web") or OS.has_feature("mobile")))


func set_away(away: bool) -> void:
	if away == _away:
		return
	_away = away
	set_bus_volume(BUS_MASTER, _master_level)


## At quit: stop every player and drop the streams, so no playback outlives the engine.
func _exit_tree() -> void:
	for player: AudioStreamPlayer in _players:
		player.stop()
		player.stream = null
	music.shut_down()
	_by_id.clear()
	library = null
	# The audio thread lets go of the stopped music in its next mixes.
	OS.delay_msec(EXIT_SILENCE_MSEC)


## Stops every sound, waits a few real-time frames so the audio server lets go of the
## playbacks, then quits (debug tools quitting mid-fight would leak them otherwise).
func quit_after_silence(exit_code: int) -> void:
	if _closing:
		return
	_closing = true
	for player: AudioStreamPlayer in _players:
		player.stop()
		player.stream = null
	music.shut_down()
	# The audio thread drops stopped playbacks on its next mix: give it a moment of wall
	# clock time (a timer would count fixed frames with --fixed-fps, far too fast).
	var until: int = Time.get_ticks_msec() + int(QUIT_SILENCE_SECONDS * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
	get_tree().quit(exit_code)


func has_sfx(sfx_id: StringName) -> bool:
	return _by_id.has(sfx_id)


## Plays a sound effect by id. Returns false if it is unknown or a limit skipped it.
func play_sfx(sfx_id: StringName, pitch_scale: float = 1.0, louder_db: float = 0.0) -> bool:
	var sound: SfxData = _by_id.get(sfx_id, null) as SfxData
	if _closing or sound == null or sound.stream == null or _players.is_empty():
		return false
	var now: int = Time.get_ticks_usec()
	var last: int = _last_play_usec.get(sfx_id, -10000000) as int
	if float(now - last) < sound.min_interval * 1000000.0 or playing_count(sfx_id) >= sound.max_instances:
		skipped_total += 1
		return false
	var player: AudioStreamPlayer = _free_player()
	if player == null:
		skipped_total += 1
		return false
	_last_play_usec[sfx_id] = now
	var index: int = _players.find(player)
	_player_sound[index] = sfx_id
	player.stream = sound.stream
	player.bus = sound.bus
	player.volume_db = sound.volume_db + louder_db
	var spread: float = sound.pitch_variation
	player.pitch_scale = maxf(pitch_scale * (1.0 + GameState.rng_cosmetic.randf_range(-spread, spread)), 0.05)
	player.process_mode = Node.PROCESS_MODE_ALWAYS if sound.plays_when_paused else Node.PROCESS_MODE_PAUSABLE
	player.play()
	played_total += 1
	return true


## The sound of a weapon. [param hands] = weapons in hand: the more there are, the quieter each one,
## and of those that go off together only the first few are heard.
func play_weapon(sfx_id: StringName, hands: int) -> bool:
	var now: int = Time.get_ticks_usec()
	if float(now - _weapon_window_usec) > config.weapon_window * 1000000.0:
		_weapon_window_usec = now
		_weapons_heard = 0
	if _weapons_heard >= config.weapon_sounds:
		skipped_total += 1
		return false
	var quieter: float = config.weapon_step_db * float(_weapons_heard) + config.weapon_in_hand_db * float(maxi(hands - 2, 0))
	if not play_sfx(sfx_id, 1.0, -quieter):
		return false
	_weapons_heard += 1
	return true


## Until the next beat of the music that plays now ([param beat] seconds long); 0 without music.
func seconds_to_the_beat(beat: float) -> float:
	var at: float = music.position() if music != null else -1.0
	return beat - fposmod(at, beat) if at >= 0.0 else 0.0


## Instances of [param sfx_id] playing right now.
func playing_count(sfx_id: StringName) -> int:
	var count: int = 0
	for k: int in _players.size():
		if _player_sound[k] == sfx_id and _players[k].playing:
			count += 1
	return count


func stop_all() -> void:
	for player: AudioStreamPlayer in _players:
		player.stop()


## A player that is not playing, or else the oldest one (round robin).
func _free_player() -> AudioStreamPlayer:
	for k: int in _players.size():
		var index: int = (_next_player + k) % _players.size()
		if not _players[index].playing:
			_next_player = (index + 1) % _players.size()
			return _players[index]
	var oldest: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	oldest.stop()
	return oldest
