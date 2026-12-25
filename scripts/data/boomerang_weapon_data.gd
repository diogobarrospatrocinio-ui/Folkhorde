class_name BoomerangWeaponData
extends WeaponData
## A hanger that goes around in a wide loop as far as its reach and comes back to the sock, hitting
## whoever is on its way once going and once coming back.

@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([2, 2, 2, 2])
@export var damage: PackedFloat32Array = PackedFloat32Array([10, 10, 10, 10])
@export var shot_range: PackedFloat32Array = PackedFloat32Array([9, 9, 9, 9])
@export var width: PackedFloat32Array = PackedFloat32Array([0.9, 0.9, 0.9, 0.9])
@export_range(2.0, 40.0, 0.5, "suffix:m/s") var speed: float = 15.0
## How far to each side the loop opens. Less than the width, so that who it aims at is hit going
## and coming back.
@export_range(0.0, 10.0, 0.05, "suffix:m") var loop_width: float = 1.4
@export_group("Last level")
## Loops before it comes back.
@export var loops: PackedFloat32Array = PackedFloat32Array([1, 1, 1, 1])


func create_runtime() -> WeaponRuntime:
	return BoomerangWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", shot_range, level, "m")
	return lines
