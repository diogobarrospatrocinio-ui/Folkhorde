class_name RunBuild
extends RefCounted
## What the player picked this run: weapons and Dons with their levels (4 + 4 slots), and
## the relics bought. Pure data, so the card-draw rules can be tested without a scene.

var weapons: Array[WeaponData] = []
var weapon_levels: Dictionary[StringName, int] = {}
var boons: Array[BoonData] = []
var boon_levels: Dictionary[StringName, int] = {}
var relics: Array[RelicData] = []


func weapon_level(weapon_id: StringName) -> int:
	return weapon_levels.get(weapon_id, 0)


func boon_level(boon_id: StringName) -> int:
	return boon_levels.get(boon_id, 0)


func has_relic(relic_id: StringName) -> bool:
	for relic: RelicData in relics:
		if relic.id == relic_id:
			return true
	return false


## Adds the weapon at level 1 or raises its level. Returns the new level (0 if refused:
## no free slot or already at max).
func level_weapon(weapon: WeaponData, slots: int) -> int:
	var level: int = weapon_level(weapon.id)
	if level == 0:
		if weapons.size() >= slots:
			return 0
		weapons.append(weapon)
	elif level >= weapon.max_level:
		return 0
	weapon_levels[weapon.id] = level + 1
	return level + 1


func level_boon(boon: BoonData, slots: int) -> int:
	var level: int = boon_level(boon.id)
	if level == 0:
		if boons.size() >= slots:
			return 0
		boons.append(boon)
	elif level >= boon.max_level:
		return 0
	boon_levels[boon.id] = level + 1
	return level + 1
