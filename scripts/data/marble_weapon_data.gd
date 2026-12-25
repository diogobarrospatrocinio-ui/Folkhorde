class_name MarbleWeaponData
extends WeaponData
## Bolinhas de Gude: marbles that roll on the floor through the enemies and bounce on the blocks
## and on the edges of the arena.

@export_range(0.05, 3.0, 0.05, "suffix:m") var half_width: float = 0.35
@export_range(0.0, 90.0, 1.0, "suffix:°") var spread_degrees: float = 16.0
@export_group("Per level")
@export var interval: PackedFloat32Array = PackedFloat32Array([2.4, 2.3, 2.2, 2.0])
@export var marbles: PackedFloat32Array = PackedFloat32Array([2, 3, 3, 4])
@export var damage: PackedFloat32Array = PackedFloat32Array([10, 13, 19, 24])
## Metres each one rolls.
@export var roll: PackedFloat32Array = PackedFloat32Array([16, 18, 20, 22])
@export_group("Last level")
## Times a marble can grow, one per bounce.
@export var growths: PackedFloat32Array = PackedFloat32Array()
## Size and damage are multiplied by this each time.
@export_range(1.0, 3.0, 0.05) var growth: float = 1.35


func create_runtime() -> WeaponRuntime:
	return MarbleWeaponRuntime.new(self)


func stat_lines(level: int) -> Array[Array]:
	var lines: Array[Array] = []
	stat_line(lines, &"WSTAT_DAMAGE", damage, level)
	stat_line(lines, &"WSTAT_MARBLES", marbles, level)
	stat_line(lines, &"WSTAT_INTERVAL", interval, level, "s")
	stat_line(lines, &"WSTAT_RANGE", roll, level, "m")
	return lines
