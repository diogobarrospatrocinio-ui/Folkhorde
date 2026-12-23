class_name MusicLayerData
extends Resource
## One layer (stem) of a MusicTrackData. Every layer of a track plays all the time, in step;
## only its volume follows the Legion Force.

@export var stream: AudioStream
@export_range(-40.0, 12.0, 0.5, "suffix:dB") var volume_db: float = 0.0
## Silent up to this Legion Force…
@export_range(0, 5000, 1) var force_start: int = 0
## …and at full volume from this one on (0 = always at full volume).
@export_range(0, 5000, 1) var force_full: int = 0


## 0 (silent) to 1 (full volume) for a Legion Force.
func presence(force: float) -> float:
	if force_full <= 0:
		return 1.0
	return smoothstep(float(force_start), float(maxi(force_full, force_start + 1)), force)
