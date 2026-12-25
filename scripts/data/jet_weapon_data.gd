class_name JetWeaponData
extends WeaponData
## Pistola de Água: a jet that goes on for a while, sweeps from side to side and pushes.

@export_range(0.05, 3.0, 0.05, "suffix:m") var half_width: float = 0.5
@export_range(0.05, 1.0, 0.01, "suffix:s") var tick_seconds: float = 0.1
## How far to each side it sweeps, and how long a whole sweep takes.
@export_range(0.0, 90.0, 1.0, "suffix:°") var sweep_degrees: float = 32.0
@export_range(0.1, 10.0, 0.05, "suffix:s") var sweep_seconds: float = 1.1
@export_group("Per level")
## From one jet to the next.
@export var interval: PackedFloat32Array = PackedFloat32Array([3.0, 2.9, 2.8, 2.6])
@export var seconds: PackedFloat32Array = PackedFloat32Array([1.5, 1.6, 1.7, 1.8])
@export var damage_per_second: PackedFloat32Array = PackedFloat32Array([44, 60, 86, 120])
@export var reach: PackedFloat32Array = PackedFloat32Array([6, 6.5, 7, 7.5])
## Speed given to whoever is in the jet, each tick.
@export var push: PackedFloat32Array = PackedFloat32Array([1.4, 1.6, 1.8, 2.0])
@export_group("Last level")
## Whoever gets wet slips (cannot move nor attack) for this long and knocks down who is behind.
@export var slip_seconds: PackedFloat32Array = PackedFloat32Array()
@export_range(0.05, 3.0, 0.05, "suffix:s") var wet_seconds: float = 0.2
@export_range(0.1, 5.0, 0.05, "suffix:m") var knock_distance: float = 1.3


func create_runtime() -> WeaponRuntime:
	return JetWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage_per_second, level, "/s")
	stat_line(lines, &"WSTAT_LASTS", seconds, level, "s")
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", reach, level, "m")
	return lines
