class_name ReplayConfig
extends Resource
## Replay of the best moment (design section 12.4): what is recorded and how it is shown.

@export_group("Recording")
@export_range(2, 30, 1, "suffix:per s") var frames_per_second: int = 10
## The best moment is the one with the most conversions within this time.
@export_range(0.2, 5.0, 0.1, "suffix:s") var peak_window: float = 1.2
## What is kept around the peak (game time).
@export_range(0.5, 10.0, 0.1, "suffix:s") var seconds_before: float = 1.8
@export_range(0.5, 10.0, 0.1, "suffix:s") var seconds_after: float = 2.4
## The memory that the recorder may use (the tests check it).
@export_range(0.5, 20.0, 0.5, "suffix:MB") var budget_mb: float = 2.0
@export var models: Array[ReplayModel] = []

@export_group("Playback")
## 0.35 = almost three times slower than the game.
@export_range(0.05, 1.0, 0.01) var speed: float = 0.4
## Even slower around the peak.
@export_range(0.05, 1.0, 0.01) var peak_speed: float = 0.22
@export_range(0.05, 3.0, 0.05, "suffix:s") var peak_slow_seconds: float = 0.7
@export_range(0.0, 5.0, 0.1, "suffix:s") var pause_between_loops: float = 0.8
@export_range(0.05, 2.0, 0.05, "suffix:s") var conversion_seconds: float = 0.45
## The Card da Partida shows the clip this long after the peak (the new allies are golden).
@export_range(0.0, 2.0, 0.05, "suffix:s") var still_after_peak: float = 0.3
@export_range(1, 32, 1) var particles_per_conversion: int = 5

@export_group("Camera")
@export_range(20.0, 90.0, 1.0, "suffix:°") var fov: float = 42.0
@export_range(10.0, 89.0, 1.0, "suffix:°") var pitch_degrees: float = 46.0
@export_range(4.0, 60.0, 0.5, "suffix:m") var distance_start: float = 25.0
@export_range(4.0, 60.0, 0.5, "suffix:m") var distance_peak: float = 19.0
## The camera turns this much around the horde from the first frame to the last.
@export_range(0.0, 180.0, 1.0, "suffix:°") var turn_degrees: float = 34.0


func ring_frames() -> int:
	return ceili((seconds_before + peak_window + seconds_after) * float(frames_per_second)) + 4


func model_index(id: StringName) -> int:
	for k: int in models.size():
		if models[k] != null and models[k].id == id:
			return k
	return -1
