class_name MusicBoxWeaponData
extends WeaponData
## Caixinha de Música: it stays on the floor, opens, and the ballerina hurts whoever is around.

@export_range(1.0, 30.0, 0.1, "suffix:m") var reach: float = 6.0
@export_range(0.05, 2.0, 0.05, "suffix:s") var tick_seconds: float = 0.4
@export_group("Per level")
## From one opening to the next.
@export var interval: PackedFloat32Array = PackedFloat32Array([5.4, 5.2, 5.0, 4.8])
## Seconds it stays open.
@export var seconds: PackedFloat32Array = PackedFloat32Array([3, 3.1, 3.2, 3.4])
@export var damage_per_second: PackedFloat32Array = PackedFloat32Array([26, 36, 52, 74])
@export var radius: PackedFloat32Array = PackedFloat32Array([2.3, 2.6, 2.9, 3.3])
@export_group("Last level")
## Whoever is near dances (turns its back, does not attack, walks slowly) for this long.
@export var dance_seconds: PackedFloat32Array = PackedFloat32Array()


func create_runtime() -> WeaponRuntime:
	return MusicBoxWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage_per_second, level, "/s")
	stat_line(lines, &"WSTAT_LASTS", seconds, level, "s")
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", radius, level, "m")
	return lines
