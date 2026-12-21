class_name LevelUpConfig
extends Resource
## Level-up cards (design section 8.5): pools, slots and the draw rules' numbers.

@export var weapons: Array[WeaponData] = []
@export var boons: Array[BoonData] = []
@export_range(1, 10, 1) var weapon_slots: int = 4
@export_range(1, 10, 1) var boon_slots: int = 4
@export_range(1, 5, 1) var cards_per_level: int = 3
## Free rerolls per level-up.
@export_range(0, 10, 1) var free_rerolls: int = 1
## Luz given by "Pular".
@export_range(0, 1000, 1) var skip_luz: int = 10
