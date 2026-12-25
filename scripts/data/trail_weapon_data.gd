class_name TrailWeaponData
extends WeaponData
## Fogo de Tocha: the Guardian leaves a trail of zones where it walks. One table entry per
## level (1..5); the zone itself (look, ticks) is a GroundEffectData.

@export var effect: GroundEffectData
@export_range(0.1, 10.0, 0.05, "suffix:m") var spacing: float = 0.9
@export_group("Per level")
## Damage per second of one zone.
@export var damage_per_second: PackedFloat32Array = PackedFloat32Array([5, 6, 8, 10, 13])
@export var radius: PackedFloat32Array = PackedFloat32Array([0.9, 1.0, 1.15, 1.3, 1.5])
@export var seconds: PackedFloat32Array = PackedFloat32Array([3.0, 3.4, 3.8, 4.3, 5.0])

@export_group("Last level")
## Drips already on the ground near a new one that make them all join in a big flame.
@export var joins: PackedFloat32Array = PackedFloat32Array()
## The zone of the big flame.
@export var flame: GroundEffectData
@export_range(0.1, 5.0, 0.05, "suffix:m") var join_distance: float = 1.6
## The big flame: how many times wider and stronger than a drip, and for how long.
@export_range(1.0, 5.0, 0.05) var flame_size: float = 1.5
@export_range(1.0, 10.0, 0.05) var flame_power: float = 1.6
@export_range(0.1, 20.0, 0.1, "suffix:s") var flame_seconds: float = 2.4


func create_runtime() -> WeaponRuntime:
	return TrailWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_FIRE", damage_per_second, level, "/s")
	stat_line(lines, &"WSTAT_LASTS", seconds, level, "s")
	stat_line(lines, &"WSTAT_RANGE", radius, level, "m")
	return lines
