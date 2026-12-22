class_name RunBuild
extends RefCounted
## What the player picked this run: weapons and Dons with their levels (4 + 4 slots), and
## the relics bought. Pure data, so the card-draw rules can be tested without a scene.

## A relic was bought or given (RelicSystem turns its effects on).
signal relic_added(relic: RelicData)
## A tribe was trained in the shop (TribeSystem counts it).
signal tribe_trained(unit_id: StringName, level: int)

var weapons: Array[WeaponData] = []
var weapon_levels: Dictionary[StringName, int] = {}
## Evolutions done this run (EvolutionData.id).
var evolutions: Array[StringName] = []
var boons: Array[BoonData] = []
var boon_levels: Dictionary[StringName, int] = {}
var relics: Array[RelicData] = []
var totems: Array[TotemData] = []
var totem_counts: Dictionary[StringName, int] = {}
## Levels of Treinar per unit id (+3 of Force each for the tribe thresholds).
var training: Dictionary[StringName, int] = {}
## Content the Caderno de Lendas still locks (relic and weapon ids). Set once when the run
## starts, so a challenge completed half way does not change the offers of the seed.
var locked: Dictionary[StringName, bool] = {}


func weapon_level(weapon_id: StringName) -> int:
	return weapon_levels.get(weapon_id, 0)


func is_locked(content_id: StringName) -> bool:
	return locked.has(content_id)


func has_evolved(evolution_id: StringName) -> bool:
	return evolutions.has(evolution_id)


## The evolved weapon takes the slot of the old one. The old id keeps its max level, so the
## cards never offer it again. False if the evolution is not ready.
func evolve(evolution: EvolutionData) -> bool:
	if not evolution.is_ready(self):
		return false
	var slot: int = weapons.find(evolution.weapon)
	if slot < 0:
		return false
	weapons[slot] = evolution.evolved
	weapon_levels[evolution.evolved.id] = 1
	evolutions.append(evolution.id)
	return true


func boon_level(boon_id: StringName) -> int:
	return boon_levels.get(boon_id, 0)


func has_relic(relic_id: StringName) -> bool:
	for relic: RelicData in relics:
		if relic.id == relic_id:
			return true
	return false


func add_relic(relic: RelicData) -> void:
	if not has_relic(relic.id):
		relics.append(relic)
		relic_added.emit(relic)


func training_level(unit_id: StringName) -> int:
	return training.get(unit_id, 0)


func add_training(unit_id: StringName) -> int:
	training[unit_id] = training_level(unit_id) + 1
	tribe_trained.emit(unit_id, training[unit_id])
	return training[unit_id]


func totem_count(totem_id: StringName) -> int:
	return totem_counts.get(totem_id, 0)


## Adds one copy. Returns how many copies are owned now.
func add_totem(totem: TotemData) -> int:
	var copies: int = totem_count(totem.id)
	if not totem.can_sell(copies):
		return copies
	if copies == 0:
		totems.append(totem)
	totem_counts[totem.id] = copies + 1
	return copies + 1


## Spawn weight multiplier of a tribe: 1 + (multiplier - 1) for every Totem copy.
func spawn_multiplier(unit_id: StringName) -> float:
	var total: float = 1.0
	for totem: TotemData in totems:
		if totem.tribe != null and totem.tribe.id == unit_id:
			total += (totem.spawn_weight_multiplier - 1.0) * float(totem_count(totem.id))
	return total


## Chance that an enemy of the tribe arrives already convertible (Totens).
func blessed_chance(unit_id: StringName) -> float:
	var total: float = 0.0
	for totem: TotemData in totems:
		if totem.tribe != null and totem.tribe.id == unit_id:
			total += totem.blessed_chance * float(totem_count(totem.id))
	return clampf(total, 0.0, 1.0)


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
