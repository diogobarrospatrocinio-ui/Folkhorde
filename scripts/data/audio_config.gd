class_name AudioConfig
extends Resource
## The music of the game (data/audio/audio_config.tres): the tracks, how fast the layers follow
## the Legion Force, and how much the music steps back.

@export var tracks: Array[MusicTrackData] = []
## A layer needs this long to come in completely when the horde grows…
@export_range(0.1, 20.0, 0.1, "suffix:s") var layer_in_seconds: float = 2.5
## …and this long to leave when it shrinks (slower, so a bad second does not empty the music).
@export_range(0.1, 30.0, 0.1, "suffix:s") var layer_out_seconds: float = 6.0
## Volume of the music behind the shop, the cards and the pause menu.
@export_range(0.0, 1.0, 0.05) var paused_volume: float = 0.55
@export_range(0.05, 5.0, 0.05, "suffix:s") var pause_fade_seconds: float = 0.35
## Everything is mixed this much lower, so that a full horde, the music of the boss and a
## purification together never reach the ceiling of the sound card (it would crackle).
@export_range(-12.0, 0.0, 0.5, "suffix:dB") var headroom_db: float = 0.0


func track(track_id: StringName) -> MusicTrackData:
	for data: MusicTrackData in tracks:
		if data != null and data.id == track_id:
			return data
	return null
