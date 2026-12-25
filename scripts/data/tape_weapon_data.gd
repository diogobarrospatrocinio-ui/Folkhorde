class_name TapeWeaponData
extends WeaponData
## Fita Métrica: a whip that unrolls straight through everybody on its way and snaps back.

@export_range(0.05, 3.0, 0.05, "suffix:m") var half_width: float = 0.45
## From the start of the blow until it hurts: the time the tape takes to get there.
@export_range(0.0, 0.5, 0.01, "suffix:s") var strike_delay: float = 0.07
@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([1.5, 1.4, 1.3, 1.2])
@export var damage: PackedFloat32Array = PackedFloat32Array([26, 35, 48, 62])
@export var reach: PackedFloat32Array = PackedFloat32Array([6, 6.5, 7, 7.5])
@export_group("Last level")
## Above 0: pulls the farthest enemy it hit up to this distance of the sock.
@export var pulls_to: PackedFloat32Array = PackedFloat32Array()
@export_range(0.5, 40.0, 0.5, "suffix:m/s") var pull_speed: float = 16.0


func create_runtime() -> WeaponRuntime:
	return TapeWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", reach, level, "m")
	return lines
