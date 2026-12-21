class_name WaveData
extends Resource
## One wave of the run (design section 8, wave table). WaveManager plays the waves of a
## WaveSet in order. Everything here can be balanced in the Inspector.

@export_group("Timing")
@export_range(1, 99, 1) var wave_number: int = 1
## How long the wave lasts. Boss waves (5, 10, 15) last until the boss dies from Etapa 5/6;
## until then they run as normal waves of this length.
@export_range(1.0, 600.0, 1.0, "suffix:s") var duration_seconds: float = 20.0

@export_group("Spawning")
## Most enemies alive at once (capped by CrowdConfig.enemy_cap).
@export_range(0, 1000, 1) var max_alive: int = 20
## Unit types that can spawn and their relative weights (same order).
@export var units: Array[UnitData] = []
@export var weights: PackedFloat32Array = PackedFloat32Array()
## Seconds between spawn batches while below max_alive.
@export_range(0.05, 10.0, 0.05, "suffix:s") var spawn_interval: float = 0.35
@export_range(1, 50, 1) var spawn_batch: int = 2
## Distance from the arena border where enemies appear.
@export_range(0.0, 10.0, 0.1, "suffix:m") var edge_inset: float = 1.0

@export_group("Opening burst")
## Extra enemies spawned together at the start of the wave (wave 3: 25 Sapos escorting
## the first elite). They count towards max_alive.
@export var burst_unit: UnitData
@export_range(0, 250, 1) var burst_count: int = 0

@export_group("Horde burst")
## Wave 13: max_alive is multiplied for a while ("onda de horda, o dobro por 15 s").
@export_range(1.0, 5.0, 0.05) var horde_multiplier: float = 1.0
@export_range(0.0, 600.0, 1.0, "suffix:s") var horde_seconds: float = 0.0

@export_group("Special (later stages)")
## Elites spawned in this wave (elites arrive in Etapa 5; recorded now).
@export_range(0, 10, 1) var elite_count: int = 0
## Boss wave (Lobisomem 5, Boitatá 10, Cuca 15). Bosses arrive in Etapas 5 and 6; until
## then the wave plays as a normal wave of duration_seconds.
@export var is_boss_wave: bool = false
@export var boss_id: StringName = &""
## The Cuca's curse (Etapa 6) may happen in this wave.
@export var cuca_curse_eligible: bool = false


## Max alive at [param seconds] into the wave (horde burst included).
func max_alive_at(seconds: float) -> int:
	if horde_multiplier > 1.0 and seconds < horde_seconds:
		return roundi(float(max_alive) * horde_multiplier)
	return max_alive


func weight_of(k: int) -> float:
	return weights[k] if k < weights.size() else 1.0
