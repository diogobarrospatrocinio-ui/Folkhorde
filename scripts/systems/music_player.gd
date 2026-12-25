class_name MusicPlayer
extends Node
## Plays the tracks of data/audio/audio_config.tres (child of AudioManager). Every layer of a
## track has its own AudioStreamPlayer, made once; the layers start in the same instant (the
## audio server is locked meanwhile) and have exactly the same length, so they stay in step for
## the whole run. In play() the track before fades out and the new one fades in, after a
## stinger if there is one.

const BUS: StringName = &"Music"
const SILENCE: float = 0.0001

var config: AudioConfig
## Track playing (or about to play, after a stinger). &"" = none.
var current: StringName = &""

var _force: float = 0.0
var _voices: Dictionary[StringName, Voice] = {}
## Track that waits for the stinger to say its part, and for how long.
var _waiting: StringName = &""
var _wait_left: float = 0.0
## Where the next track starts, in seconds.
var _start_at: float = 0.0
var _pause_level: float = 1.0


## The players and volumes of one track.
class Voice:
	extends RefCounted
	var data: MusicTrackData
	var players: Array[AudioStreamPlayer] = []
	## Presence of each layer (0 to 1), eased towards the Legion Force.
	var levels: PackedFloat32Array = PackedFloat32Array()
	var gain: float = 0.0
	var playing: bool = false
	var wanted: bool = false


func setup(audio_config: AudioConfig) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	config = audio_config
	for data: MusicTrackData in config.tracks:
		if data == null or data.id == &"":
			continue
		var voice: Voice = Voice.new()
		voice.data = data
		for k: int in data.layers.size():
			var player: AudioStreamPlayer = AudioStreamPlayer.new()
			player.name = "%s_%d" % [data.id, k]
			player.bus = BUS
			player.stream = data.layers[k].stream
			var ogg: AudioStreamOggVorbis = player.stream as AudioStreamOggVorbis
			if ogg != null:
				ogg.loop = data.loops
			add_child(player)
			voice.players.append(player)
			voice.levels.append(0.0)
		_voices[data.id] = voice


func has_track(track_id: StringName) -> bool:
	return _voices.has(track_id)


## Changes the music. [param track_id] &"" = only fade out. With [param stinger_id], the
## stinger plays at once and the track comes after it. Asking for the track that is already on
## changes nothing.
## [param in_step]: the new track goes on from the same point of the theme, so the beat never
## breaks (every track is at 140 BPM; the run and the shop have the same length and chords).
func play(track_id: StringName, stinger_id: StringName = &"", in_step: bool = false) -> void:
	if track_id == current and stinger_id == &"":
		return
	_start_at = maxf(position(), 0.0) if in_step else 0.0
	current = track_id
	_waiting = &""
	for id: StringName in _voices:
		var voice: Voice = _voices[id]
		if voice.data.loops:
			voice.wanted = false
		elif voice.playing:
			_stop(voice)
	var stinger: Voice = _voices.get(stinger_id, null) as Voice
	if stinger != null:
		_start(stinger)
		stinger.gain = 1.0
		_waiting = track_id
		_wait_left = stinger.data.next_after
	elif track_id != &"":
		_begin(track_id)
	_apply_volumes()


## Legion Force right now: the layers follow it.
func set_force(force: float) -> void:
	_force = force


## Presence (0 to 1) of a layer of a track right now (tests, debugging).
func layer_level(track_id: StringName, layer: int) -> float:
	var voice: Voice = _voices.get(track_id, null) as Voice
	return voice.levels[layer] if voice != null else 0.0


func current_id() -> StringName:
	return current


func is_track_playing(track_id: StringName) -> bool:
	var voice: Voice = _voices.get(track_id, null) as Voice
	return voice != null and voice.playing


## Where the track that plays now is, in seconds (-1 = none).
func position() -> float:
	var voice: Voice = _voices.get(current, null) as Voice
	return voice.players[0].get_playback_position() if voice != null and voice.playing and not voice.players.is_empty() else -1.0


## Where each layer of a track is, in seconds (tests: they must agree).
func layer_positions(track_id: StringName) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	var voice: Voice = _voices.get(track_id, null) as Voice
	if voice != null:
		for player: AudioStreamPlayer in voice.players:
			out.append(player.get_playback_position())
	return out


## At quit: no playback may outlive the engine.
func shut_down() -> void:
	set_process(false)
	for id: StringName in _voices:
		for player: AudioStreamPlayer in _voices[id].players:
			player.stop()
			player.stream = null
	_voices.clear()
	current = &""


func _process(delta: float) -> void:
	# Slow motion must not slow the fades; with --fixed-fps (tests, videos) delta is right.
	var step: float = delta / Engine.time_scale if Engine.time_scale > 0.01 else 1.0 / 60.0
	advance(minf(step, 0.25))


## One step of the fades, the layers and the wait after a stinger.
func advance(step: float) -> void:
	if _waiting != &"":
		_wait_left -= step
		if _wait_left <= 0.0:
			var next: StringName = _waiting
			_waiting = &""
			_begin(next)
	var pause_goal: float = config.paused_volume if get_tree().paused else 1.0
	_pause_level = move_toward(_pause_level, pause_goal, step / config.pause_fade_seconds)
	for id: StringName in _voices:
		var voice: Voice = _voices[id]
		if not voice.playing or not voice.data.loops:
			continue
		var fade: float = voice.data.fade_in if voice.wanted else voice.data.fade_out
		voice.gain = move_toward(voice.gain, 1.0 if voice.wanted else 0.0, step / maxf(fade, 0.01))
		if voice.gain <= 0.0 and not voice.wanted:
			_stop(voice)
			continue
		for k: int in voice.levels.size():
			var goal: float = voice.data.layers[k].presence(_force)
			var seconds: float = config.layer_in_seconds if goal > voice.levels[k] else config.layer_out_seconds
			voice.levels[k] = move_toward(voice.levels[k], goal, step / seconds)
	_apply_volumes()


func _begin(track_id: StringName) -> void:
	var voice: Voice = _voices.get(track_id, null) as Voice
	if voice == null:
		return
	voice.wanted = true
	if not voice.playing:
		_start(voice)
		voice.gain = 0.0 if voice.data.fade_in > 0.0 else 1.0


func _start(voice: Voice) -> void:
	for k: int in voice.levels.size():
		voice.levels[k] = voice.data.layers[k].presence(_force)
	voice.playing = true
	# All the layers in the same mix of the audio thread.
	var from: float = 0.0
	if voice.data.loops and not voice.players.is_empty() and voice.players[0].stream != null:
		from = fposmod(_start_at, maxf(voice.players[0].stream.get_length(), 0.01))
	_start_at = 0.0
	AudioServer.lock()
	for player: AudioStreamPlayer in voice.players:
		player.volume_linear = SILENCE
		player.play(from)
	AudioServer.unlock()


func _stop(voice: Voice) -> void:
	voice.playing = false
	voice.wanted = false
	voice.gain = 0.0
	for player: AudioStreamPlayer in voice.players:
		player.stop()


func _apply_volumes() -> void:
	for id: StringName in _voices:
		var voice: Voice = _voices[id]
		if not voice.playing:
			continue
		# Stingers stay in front of everything, also while the game is paused.
		var level: float = db_to_linear(voice.data.volume_db) * voice.gain * (_pause_level if voice.data.loops else 1.0)
		for k: int in voice.players.size():
			var wanted_volume: float = maxf(level * voice.levels[k] * db_to_linear(voice.data.layers[k].volume_db), SILENCE)
			# Only when it changes: every write swaps the data that the audio thread of the
			# engine is reading (a rare crash inside the mixer came from there).
			if not is_equal_approx(voice.players[k].volume_linear, wanted_volume):
				voice.players[k].volume_linear = wanted_volume
