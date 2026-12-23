class_name DartWeaponData
extends WeaponData
## Zarabatana (Iberê's starting weapon): darts at the nearest enemies.
## Every table has one entry per level (1..5).

@export_group("Per level")
@export var darts: PackedFloat32Array = PackedFloat32Array([1, 2, 2, 3, 3])
@export var damage: PackedFloat32Array = PackedFloat32Array([8, 9, 11, 12, 14])
## Seconds between volleys (1.5 per second = 0.66 s at level 1).
@export var interval: PackedFloat32Array = PackedFloat32Array([0.66, 0.62, 0.56, 0.5, 0.44])
@export var shot_range: PackedFloat32Array = PackedFloat32Array([8, 8, 8.5, 8.5, 9])

## Enemies each dart jumps to after the first one (Dardo da Coruja: 2 = three enemies).
@export_range(0, 10, 1) var ricochets: int = 0
@export_range(0.5, 20.0, 0.1, "suffix:m") var ricochet_range: float = 5.0


func create_runtime() -> WeaponRuntime:
	return DartWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_DARTS", darts, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", shot_range, level, "m")
	return lines
