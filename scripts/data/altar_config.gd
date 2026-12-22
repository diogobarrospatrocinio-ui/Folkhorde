class_name AltarConfig
extends Resource
## Altares da Mata: how many appear per wave, when and where.

@export var altars: Array[AltarData] = []
@export_range(0, 6, 1) var min_per_wave: int = 1
@export_range(0, 6, 1) var max_per_wave: int = 2
## The first one appears this long into the wave, the others this much later each.
@export_range(0.0, 120.0, 0.5, "suffix:s") var first_seconds: float = 6.0
@export_range(0.0, 120.0, 0.5, "suffix:s") var spacing_seconds: float = 14.0
@export_group("Place")
## Distance from the border of the arena, from the obstacles and between two altars.
@export_range(0.0, 30.0, 0.5, "suffix:m") var inset: float = 7.0
@export_range(0.0, 20.0, 0.1, "suffix:m") var obstacle_gap: float = 3.2
@export_range(0.0, 60.0, 0.5, "suffix:m") var separation: float = 16.0
## Not right where the fight usually is.
@export_range(0.0, 30.0, 0.5, "suffix:m") var center_gap: float = 8.0
