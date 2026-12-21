class_name SpawnerStubData
extends Resource
## Temporary enemy spawner settings (Etapa 2). Replaced by WaveData in Etapa 4.

## Unit types the stub can spawn and their relative weights (same length).
@export var unit_types: Array[UnitData] = []
@export var weights: PackedFloat32Array = PackedFloat32Array()
## Most enemies alive at once, per wave (design section 8 wave table: wave 1 = 20, ...).
## Waves past the end of the list use the last value.
@export var max_alive_by_wave: PackedInt32Array = PackedInt32Array([20, 30, 45, 50, 40, 60, 75, 90, 100, 80, 120, 135, 150, 170])
@export_group("Wave length (design section 2)")
## Wave 1 lasts this long; each later wave lasts wave_seconds_step longer, up to the max.
@export_range(1.0, 600.0, 1.0, "suffix:s") var wave_seconds_first: float = 20.0
@export_range(0.0, 60.0, 1.0, "suffix:s") var wave_seconds_step: float = 5.0
@export_range(1.0, 600.0, 1.0, "suffix:s") var wave_seconds_max: float = 60.0


func max_alive_for_wave(wave: int) -> int:
	if max_alive_by_wave.is_empty():
		return 0
	return max_alive_by_wave[clampi(wave, 1, max_alive_by_wave.size()) - 1]


func seconds_for_wave(wave: int) -> float:
	return minf(wave_seconds_first + wave_seconds_step * float(maxi(wave, 1) - 1), wave_seconds_max)
@export_range(0.01, 10.0, 0.01, "suffix:s") var spawn_interval: float = 0.35
## Enemies spawned per interval.
@export_range(1, 50, 1) var spawn_batch: int = 2
## Distance inside the arena border where enemies appear.
@export_range(0.0, 10.0, 0.1, "suffix:m") var edge_inset: float = 1.0
