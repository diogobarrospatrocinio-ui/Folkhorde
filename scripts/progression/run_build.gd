class_name RunBuild
extends RefCounted
## What the player picked this run: the weapons in hand (copies with a level each), the Dons
## and attributes of the level-ups, the relics (the common ones add up) and the Totens. Pure
## data, so the rules can be tested without a scene. WeaponSystem and RelicSystem listen.

signal weapon_added(weapon: OwnedWeapon)
## Its level (combination) or what it is (evolution) changed.
signal weapon_changed(weapon: OwnedWeapon)
signal weapon_removed(weapon: OwnedWeapon)
## A piece of toy lost its weapon (sold, or joined to one that already had a piece).
signal part_lost(part: WeaponPartData)
## The number of copies of a relic changed (0 = sold).
signal relic_changed(relic: RelicData, copies: int)
## A tribe was trained in the shop (TribeSystem counts it).
signal tribe_trained(unit_id: StringName, level: int)

var weapons: Array[OwnedWeapon] = []
var weapon_slots: int = 4
## Evolutions done this run (EvolutionData.id).
var evolutions: Array[StringName] = []
## Dons (they take slots) and attributes (they do not).
var boons: Array[BoonData] = []
var attributes: Array[BoonData] = []
var boon_levels: Dictionary[StringName, int] = {}
## One entry per kind of relic; copies and what was paid for them by id.
var relics: Array[RelicData] = []
var relic_copies: Dictionary[StringName, int] = {}
var relic_paid: Dictionary[StringName, int] = {}
## What is wrong with the finds bought as a bargain, by id.
var relic_defects: Dictionary[StringName, Array] = {}
var totems: Array[TotemData] = []
var totem_counts: Dictionary[StringName, int] = {}
## Levels of Treinar per unit id (+3 of Force each for the tribe thresholds).
var training: Dictionary[StringName, int] = {}
## The sock that plays: it decides what is on offer (RelicData.guardians, needs_allies).
var guardian_id: StringName = &""
var no_allies: bool = false
## Content the Caderno de Lendas still locks (relic and weapon ids). Set once when the run
## starts, so a challenge completed half way does not change the offers of the seed.
var locked: Dictionary[StringName, bool] = {}


## Highest level of the copies of a weapon (0 = none).
func weapon_level(weapon_id: StringName) -> int:
	var best: int = 0
	for weapon: OwnedWeapon in weapons:
		if weapon.data.id == weapon_id:
			best = maxi(best, weapon.level)
	return best


func has_weapon_room() -> bool:
	return weapons.size() < weapon_slots


## Another copy of the same weapon and level that can still grow, or null.
func twin_of(data: WeaponData, level: int, not_this: OwnedWeapon = null) -> OwnedWeapon:
	if level >= data.max_level:
		return null
	for weapon: OwnedWeapon in weapons:
		if weapon != not_this and weapon.data.id == data.id and weapon.level == level:
			return weapon
	return null


## There is a free hand, or an equal copy to combine with.
func can_take_weapon(data: WeaponData, level: int) -> bool:
	return has_weapon_room() or twin_of(data, level) != null


## Takes the weapon. With the hands full it combines with its equal at once. Null = refused.
func add_weapon(data: WeaponData, level: int = 1, price: int = 0) -> OwnedWeapon:
	if has_weapon_room():
		var weapon: OwnedWeapon = OwnedWeapon.new(data, clampi(level, 1, data.max_level), price)
		weapons.append(weapon)
		weapon_added.emit(weapon)
		return weapon
	var twin: OwnedWeapon = twin_of(data, level)
	if twin == null:
		return null
	twin.level += 1
	twin.paid += price
	weapon_changed.emit(twin)
	return twin


func can_combine(weapon: OwnedWeapon) -> bool:
	return weapons.has(weapon) and twin_of(weapon.data, weapon.level, weapon) != null


## Two equal copies become one of the next level.
func combine(weapon: OwnedWeapon) -> bool:
	if not can_combine(weapon):
		return false
	var twin: OwnedWeapon = twin_of(weapon.data, weapon.level, weapon)
	weapons.erase(twin)
	weapon.level += 1
	weapon.paid += twin.paid
	weapon.defects.append_array(twin.defects)
	var spare: WeaponPartData = twin.part
	twin.part = null
	if weapon.part == null:
		weapon.part = spare
		spare = null
	weapon_removed.emit(twin)
	if spare != null:
		part_lost.emit(spare)
	weapon_changed.emit(weapon)
	return true


func remove_weapon(weapon: OwnedWeapon) -> bool:
	if not weapons.has(weapon):
		return false
	weapons.erase(weapon)
	weapon_removed.emit(weapon)
	if weapon.part != null:
		part_lost.emit(weapon.part)
	return true


## One copy of [param data] goes out of a weapon that has grown since: it drops a level (an evolved
## one is again what it was before).
func step_down(weapon: OwnedWeapon, data: WeaponData) -> void:
	if weapon.data != data:
		weapon.data = data
		weapon.level = data.max_level - 1
	else:
		weapon.level = maxi(weapon.level - 1, 1)
	weapon_changed.emit(weapon)


## Everything that is wrong with what the player has.
func defect_modifiers() -> Array[StatModifierData]:
	var out: Array[StatModifierData] = []
	for weapon: OwnedWeapon in weapons:
		for defect: DefectData in weapon.defects:
			out.append_array(defect.modifiers)
	for id: StringName in relic_defects:
		for defect: DefectData in relic_defects[id]:
			out.append_array(defect.modifiers)
	return out


func add_relic_defect(relic: RelicData, defect: DefectData) -> void:
	if not relic_defects.has(relic.id):
		relic_defects[relic.id] = []
	relic_defects[relic.id].append(defect)


## Sews a piece of toy onto a weapon that has none (PatchworkSystem pays for it).
func set_part(weapon: OwnedWeapon, part: WeaponPartData) -> void:
	weapon.part = part
	weapon_changed.emit(weapon)


func is_locked(content_id: StringName) -> bool:
	return locked.has(content_id)


func has_evolved(evolution_id: StringName) -> bool:
	return evolutions.has(evolution_id)


## The evolved weapon takes the place of a copy at the top level. False if it is not ready.
func evolve(evolution: EvolutionData) -> bool:
	if not evolution.is_ready(self):
		return false
	for weapon: OwnedWeapon in weapons:
		if weapon.data == evolution.weapon and weapon.level >= weapon.data.max_level:
			weapon.data = evolution.evolved
			weapon.level = 1
			evolutions.append(evolution.id)
			weapon_changed.emit(weapon)
			return true
	return false


func boon_level(boon_id: StringName) -> int:
	return boon_levels.get(boon_id, 0)


func relic_count(relic_id: StringName) -> int:
	return relic_copies.get(relic_id, 0)


func has_relic(relic_id: StringName) -> bool:
	return relic_count(relic_id) > 0


## One more copy, up to RelicData.max_copies. False if there is no room for another.
func add_relic(relic: RelicData, price: int = 0) -> bool:
	var copies: int = relic_count(relic.id)
	if copies >= relic.copy_limit():
		return false
	if copies == 0:
		relics.append(relic)
	relic_copies[relic.id] = copies + 1
	relic_paid[relic.id] = relic_paid.get(relic.id, 0) + price
	relic_changed.emit(relic, copies + 1)
	return true


## Takes one copy away. Returns the Luz that was paid for it (average of the copies).
func remove_relic(relic: RelicData) -> int:
	var copies: int = relic_count(relic.id)
	if copies <= 0:
		return 0
	var worth: int = roundi(float(relic_paid.get(relic.id, 0)) / float(copies))
	relic_paid[relic.id] = relic_paid.get(relic.id, 0) - worth
	if copies == 1:
		relics.erase(relic)
		relic_copies.erase(relic.id)
		relic_paid.erase(relic.id)
	else:
		relic_copies[relic.id] = copies - 1
	if relic_defects.has(relic.id):
		relic_defects[relic.id].pop_back()
	relic_changed.emit(relic, copies - 1)
	return worth


## How much the build already follows a path (PathData.id): one point per copy, level or Dom
## that belongs to it.
func path_points(path_id: StringName) -> float:
	var points: float = 0.0
	for weapon: OwnedWeapon in weapons:
		if weapon.data.paths.has(path_id):
			points += float(weapon.level)
	for relic: RelicData in relics:
		if relic.paths.has(path_id):
			points += float(relic_count(relic.id))
	for boon: BoonData in boons + attributes:
		if boon.paths.has(path_id):
			points += float(boon_level(boon.id))
	return points


func training_level(unit_id: StringName) -> int:
	return training.get(unit_id, 0)


func add_training(unit_id: StringName) -> int:
	training[unit_id] = training_level(unit_id) + 1
	tribe_trained.emit(unit_id, training[unit_id])
	return training[unit_id]


func remove_training(unit_id: StringName) -> void:
	training[unit_id] = maxi(training_level(unit_id) - 1, 0)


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


func remove_totem(totem: TotemData) -> void:
	var copies: int = totem_count(totem.id) - 1
	if copies > 0:
		totem_counts[totem.id] = copies
	else:
		totems.erase(totem)
		totem_counts.erase(totem.id)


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


## Next level of a Dom or attribute (0 if refused: no free slot or already at the top).
func level_boon(boon: BoonData, slots: int) -> int:
	var level: int = boon_level(boon.id)
	if level >= boon.max_level:
		return 0
	if level == 0:
		if boon.attribute:
			attributes.append(boon)
		elif boons.size() >= slots:
			return 0
		else:
			boons.append(boon)
	boon_levels[boon.id] = level + 1
	return level + 1


## The whole build in one line (console, robots): "zarabatana:3+borduna:1|curare+presa_de_onca:2|...".
func summary() -> String:
	var hands: PackedStringArray = PackedStringArray()
	for weapon: OwnedWeapon in weapons:
		hands.append("%s:%d" % [weapon.data.id, weapon.level])
	var bag: PackedStringArray = PackedStringArray()
	for relic: RelicData in relics:
		bag.append("%s:%d" % [relic.id, relic_count(relic.id)])
	var cards: PackedStringArray = PackedStringArray()
	for boon: BoonData in boons + attributes:
		cards.append("%s:%d" % [boon.id, boon_level(boon.id)])
	return "|".join(PackedStringArray(["+".join(hands), "+".join(bag), "+".join(cards)]))
