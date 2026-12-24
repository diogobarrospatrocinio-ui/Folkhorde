class_name ChimeConfig
extends Resource
## The Relógio (12 marks; at midnight the Badalada is ready) and the event around a Badalada.

## All of them, in the order of the menu.
@export var chimes: Array[ChimeData] = []
@export_range(1, 24, 1) var marks: int = 12

@export_group("What fills it")
## Marks of each toy set free, in the first wave and in the last one (there are more of them).
@export_range(0.0, 2.0, 0.005) var per_freed_first: float = 0.3
@export_range(0.0, 2.0, 0.005) var per_freed_last: float = 0.08
@export_range(0.0, 12.0, 0.05) var per_dodge: float = 0.5
## A Truque that hits this many enemies or more.
@export_range(1, 60, 1) var several: int = 5
@export_range(0.0, 12.0, 0.05) var per_trick: float = 0.75
@export_range(0.0, 12.0, 0.05) var per_elite: float = 2.0
## Leaving an attack this late counts as a dodge at the last instant.
@export_range(0.05, 1.0, 0.01, "suffix:s") var dodge_window: float = 0.3
## Seconds between two dodges that count.
@export_range(0.0, 10.0, 0.1, "suffix:s") var dodge_pause: float = 1.0

@export_group("The event")
@export_range(0.0, 1.0, 0.01, "suffix:s") var stop_seconds: float = 0.25
@export_range(0.0, 1.0, 0.05) var trauma: float = 0.5
## Seconds for the light of the room to change and to come back.
@export_range(0.05, 3.0, 0.05, "suffix:s") var light_seconds: float = 0.5
@export_range(0.0, 3.0, 0.05) var light_energy: float = 1.25
@export var music: StringName = &"midnight"


func per_freed(wave: int, last_wave: int) -> float:
	# The toys set free in a wave grow almost in a straight line: what each one is worth falls the
	# opposite way, and every wave fills about the same.
	var part: float = clampf(float(wave - 1) / float(maxi(last_wave - 1, 1)), 0.0, 1.0)
	return 1.0 / lerpf(1.0 / maxf(per_freed_first, 0.001), 1.0 / maxf(per_freed_last, 0.001), part)
