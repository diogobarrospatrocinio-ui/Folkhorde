class_name MusicTrackData
extends Resource
## A piece of music (MusicPlayer): a loop with one or more layers, or a stinger, played once.

@export var id: StringName = &""
@export var layers: Array[MusicLayerData] = []
@export var loops: bool = true
@export_range(-40.0, 12.0, 0.5, "suffix:dB") var volume_db: float = 0.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var fade_in: float = 0.6
@export_range(0.0, 10.0, 0.05, "suffix:s") var fade_out: float = 0.8
## Stingers: the next track starts this long after the stinger.
@export_range(0.0, 30.0, 0.1, "suffix:s") var next_after: float = 3.0
