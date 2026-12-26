class_name OwnedWeapon
extends RefCounted
## One copy of a weapon in the hands of the Guardian. Two copies of the same weapon and level
## can be combined into one of the next level (RunBuild.combine).

var data: WeaponData
var level: int = 1
## Luz it is worth to the shop (all the copies inside it).
var paid: int = 0
## Piece of a toy sewn onto it (the holey sock), or null.
var part: WeaponPartData
## What is wrong with it (bargains of the piggy bank).
var defects: Array[DefectData] = []


func _init(weapon: WeaponData, weapon_level: int = 1, price: int = 0) -> void:
	data = weapon
	level = weapon_level
	paid = price


func can_grow() -> bool:
	return level < data.max_level
