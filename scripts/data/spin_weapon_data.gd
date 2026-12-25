class_name SpinWeaponData
extends WeaponData
## Borduna: a spinning blow around the Guardian. One table entry per level (1..5).

@export_group("Per level")
@export var radius: PackedFloat32Array = PackedFloat32Array([2.5, 2.8, 3.1, 3.4, 3.8])
@export var damage: PackedFloat32Array = PackedFloat32Array([12, 14, 16, 19, 22])
@export var interval: PackedFloat32Array = PackedFloat32Array([2.0, 1.9, 1.8, 1.7, 1.6])
## Speed (m/s) given to enemies hit, away from the Guardian.
@export var knockback: PackedFloat32Array = PackedFloat32Array([0, 0, 6, 8, 10])

@export_group("Last level")
## Whoever is thrown against another enemy: both take this share of the blow.
@export var bump_damage: PackedFloat32Array = PackedFloat32Array()


func create_runtime() -> WeaponRuntime:
	return SpinWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", radius, level, "m")
	return lines
