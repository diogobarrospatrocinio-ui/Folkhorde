class_name ArrowWeaponData
extends WeaponData
## Agulha e Linha: needles that fly straight through several enemies in a line. Every table has
## one entry per level.

@export_group("Per level")
@export var arrows: PackedFloat32Array = PackedFloat32Array([1, 1, 2, 2, 3])
## Enemies one arrow goes through.
@export var pierce: PackedFloat32Array = PackedFloat32Array([4, 5, 5, 6, 8])
@export var damage: PackedFloat32Array = PackedFloat32Array([10, 12, 13, 15, 17])
@export var interval: PackedFloat32Array = PackedFloat32Array([1.0, 1.0, 0.95, 0.9, 0.85])
@export_group("Flight")
@export_range(1.0, 60.0, 0.5, "suffix:m") var shot_range: float = 11.0
## Half width of the line hit, besides the body of each enemy.
@export_range(0.0, 5.0, 0.05, "suffix:m") var half_width: float = 0.3
## Angle between two arrows of the same volley.
@export_range(0.0, 90.0, 0.5, "suffix:°") var spread_degrees: float = 14.0

@export_group("Last level")
## The thread tightens: everybody it went through takes this share of the blow again.
@export var thread_damage: PackedFloat32Array = PackedFloat32Array()
@export_range(0.0, 2.0, 0.05, "suffix:s") var thread_delay: float = 0.3


func create_runtime() -> WeaponRuntime:
	return ArrowWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_ARROWS", arrows, level)
	stat_line(lines, &"WSTAT_PIERCE", pierce, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	return lines
