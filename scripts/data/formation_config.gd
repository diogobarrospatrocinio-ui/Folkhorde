class_name FormationConfig
extends Resource
## The formations the player cycles with formation_prev / formation_next (design 6.3).

@export var formations: Array[FormationData] = []
## Index of the formation used at the start of a run (Escudo).
@export_range(0, 10, 1) var default_index: int = 0
## Formations can be changed from this wave on (a pop-up says so).
@export_range(1, 15, 1) var unlock_wave: int = 4
## "Used Escudo this run" counts only after this many seconds of Escudo after the unlock
## (time to press Q/E when wave 4 starts).
@export_range(0.0, 30.0, 0.5, "suffix:s") var escudo_grace_seconds: float = 3.0
