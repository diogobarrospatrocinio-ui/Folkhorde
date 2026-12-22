class_name RunModeData
extends Resource
## A way to play the run (Modo Noite Eterna; the Pactos da Cuca later): multipliers over the
## normal waves.

@export var id: StringName = &""
@export var name_key: StringName = &""
@export var description_key: StringName = &""
## Enemies alive at once and enemies per second (never over the cap of the crowd).
@export_range(0.1, 5.0, 0.05) var enemy_count_multiplier: float = 1.0
