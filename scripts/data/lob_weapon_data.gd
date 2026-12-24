class_name LobWeaponData
extends WeaponData
## Throws puddles on the enemies: each one is a ground zone that hurts and slows.

@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([3, 3, 3, 3])
## Puddles per throw.
@export var count: PackedFloat32Array = PackedFloat32Array([1, 1, 1, 1])
@export var damage_per_second: PackedFloat32Array = PackedFloat32Array([10, 10, 10, 10])
@export var radius: PackedFloat32Array = PackedFloat32Array([1.8, 1.8, 1.8, 1.8])
@export var seconds: PackedFloat32Array = PackedFloat32Array([4, 4, 4, 4])
@export_range(1.0, 30.0, 0.1, "suffix:m") var reach: float = 9.0
## The puddle; its numbers are replaced by the tables above.
@export var effect: GroundEffectData


func create_runtime() -> WeaponRuntime:
	return LobWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_PUDDLES", count, level)
	stat_line(lines, &"WSTAT_DAMAGE", damage_per_second, level, "/s")
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", radius, level, "m")
	return lines
