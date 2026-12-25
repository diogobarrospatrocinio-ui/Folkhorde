class_name DartWeaponData
extends WeaponData
## Shots at the nearest enemies: the slingshot of buttons and the pincushion.
## Every table has one entry per level.

@export_group("Per level")
@export var darts: PackedFloat32Array = PackedFloat32Array([1, 2, 2, 3, 3])
@export var damage: PackedFloat32Array = PackedFloat32Array([8, 9, 11, 12, 14])
## Seconds between volleys (1.5 per second = 0.66 s at level 1).
@export var interval: PackedFloat32Array = PackedFloat32Array([0.66, 0.62, 0.56, 0.5, 0.44])
@export var shot_range: PackedFloat32Array = PackedFloat32Array([8, 8, 8.5, 8.5, 9])

@export_group("Last level")
## Enemies each shot jumps to after the first one.
@export var ricochets: PackedFloat32Array = PackedFloat32Array()
## Pins on one enemy that make it burst and throw them at the others.
@export var burst_pins: PackedFloat32Array = PackedFloat32Array()
@export_range(0.5, 20.0, 0.1, "suffix:m") var ricochet_range: float = 5.0
## Share of the blow of each jump, and of each pin that is thrown on.
@export_range(0.0, 1.0, 0.01) var ricochet_damage: float = 0.3


func create_runtime() -> WeaponRuntime:
	return DartWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_DARTS", darts, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", shot_range, level, "m")
	return lines
