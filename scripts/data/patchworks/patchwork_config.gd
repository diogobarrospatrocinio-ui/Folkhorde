class_name PatchworkConfig
extends Resource
## The rules of the Mesa de Costura: Linhas Douradas, cost, levels and what a Remendado gives.

## Every recipe of the game, in the order of the album.
@export var recipes: Array[PatchworkData] = []

@export_group("Golden thread")
@export_range(0, 10, 1) var threads_per_elite: int = 1
@export_range(0, 10, 1) var threads_per_boss: int = 1
## Linhas Douradas that one sewing takes.
@export_range(0, 10, 1) var threads_per_sewing: int = 1

@export_group("Remendado")
## Force that it counts for the tribe of each of its two toys.
@export_range(0, 100, 1) var tribe_force: int = 3
## Small toys of each kind that come back when it falls.
@export_range(0, 20, 1) var toys_back: int = 2
## Life and damage at levels 1, 2 and 3 (times the ones of PatchworkData).
@export var level_hp: PackedFloat32Array = PackedFloat32Array([1.0, 1.6, 2.4])
@export var level_damage: PackedFloat32Array = PackedFloat32Array([1.0, 1.5, 2.2])
## How much stronger it gets each wave (0.08 = 8%, compounded), like the enemies.
@export_range(0.0, 1.0, 0.005) var hp_per_wave: float = 0.09
@export_range(0.0, 1.0, 0.005) var damage_per_wave: float = 0.09
## Seconds before the first power, and between the powers of two Remendados sewn together.
@export_range(0.0, 20.0, 0.1, "suffix:s") var first_rest: float = 1.5

@export_group("Parts of a weapon")
## The holey sock: pieces of one toy that a part takes (with a Linha Dourada).
@export_range(1, 50, 1) var parts_per_sewing: int = 6
@export var weapon_parts: Array[WeaponPartData] = []


func hp_factor(level: int, wave: int) -> float:
	return _of(level_hp, level) * pow(1.0 + hp_per_wave, float(maxi(wave, 1) - 1))


func damage_factor(level: int, wave: int) -> float:
	return _of(level_damage, level) * pow(1.0 + damage_per_wave, float(maxi(wave, 1) - 1))


func recipe(id: StringName) -> PatchworkData:
	for one: PatchworkData in recipes:
		if one.id == id:
			return one
	return null


## The recipe of two toys, in any order, or null.
func recipe_of(a: StringName, b: StringName) -> PatchworkData:
	for one: PatchworkData in recipes:
		if a != b and one.uses(a) and one.uses(b):
			return one
	return null


func part_of(unit_id: StringName) -> WeaponPartData:
	for part: WeaponPartData in weapon_parts:
		if part.unit.id == unit_id:
			return part
	return null


static func _of(table: PackedFloat32Array, level: int) -> float:
	return table[clampi(level, 1, table.size()) - 1] if not table.is_empty() else 1.0
