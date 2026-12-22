class_name WaveData
extends Resource
## One wave of the run (design section 8, wave table). WaveManager plays the waves of a
## WaveSet in order. Everything here can be balanced in the Inspector.

@export_group("Timing")
@export_range(1, 99, 1) var wave_number: int = 1
## How long the wave lasts. In a boss wave with a boss: the most it can last (design: "até
## 90s"); it ends earlier when the boss joins the legion.
@export_range(1.0, 600.0, 1.0, "suffix:s") var duration_seconds: float = 20.0
## The wave only ends when its boss falls (Cuca: "até o fim").
@export var until_the_end: bool = false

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

@export_group("Elites")
## Elites spawned in this wave (design section 8: waves 3, 7, 9, 12 and 14).
@export_range(0, 10, 1) var elite_count: int = 0
## Unit type of the elites; empty = picked from this wave's units (spawn RNG stream).
@export var elite_unit: UnitData
## Seconds into the wave when the first elite appears, and between the next ones.
@export_range(0.0, 600.0, 0.5, "suffix:s") var elite_first_seconds: float = 4.0
@export_range(0.0, 600.0, 0.5, "suffix:s") var elite_spacing_seconds: float = 15.0
## Escort swarm spawned glued to each elite (wave 3: 25 Sapos, the "uau" moment).
@export var elite_escort_unit: UnitData
@export_range(0, 100, 1) var elite_escort_count: int = 0

@export_group("Special")
## Boss wave (Lobisomem 5, Boitatá 10, Cuca 15). With a [member boss] the wave lasts until
## the boss is defeated, at most duration_seconds (then the boss flees, no recruitment).
## With until_the_end there is no time limit.
@export var is_boss_wave: bool = false
@export var boss_id: StringName = &""
@export var boss: BossData
## The Cuca's curse (Etapa 8) may happen in this wave.
@export var cuca_curse_eligible: bool = false


## Max alive at [param seconds] into the wave (horde burst included).
func max_alive_at(seconds: float) -> int:
	if horde_multiplier > 1.0 and seconds < horde_seconds:
		return roundi(float(max_alive) * horde_multiplier)
	return max_alive


func weight_of(k: int) -> float:
	return weights[k] if k < weights.size() else 1.0
