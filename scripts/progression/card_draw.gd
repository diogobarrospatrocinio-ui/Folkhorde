class_name CardDraw
extends RefCounted
## Level-up card rules (design section 8.5): cards_per_level different cards, at least one
## Weapon and at least one Dom when both are possible. A card is a new item (if a slot is
## free) or the next level of an owned one (below its max). Uses the cards RNG stream, so
## the same seed draws the same cards (StableDraw: also for players with different things
## unlocked). A weapon evolution that is ready takes one of the cards (golden).


## Every card that could be offered right now.
static func candidates(config: LevelUpConfig, build: RunBuild) -> Array[LevelUpCard]:
	var out: Array[LevelUpCard] = []
	for weapon: WeaponData in config.weapons:
		if weapon == null or build.is_locked(weapon.id):
			continue
		var level: int = build.weapon_level(weapon.id)
		if level == 0 and build.weapons.size() >= config.weapon_slots:
			continue
		if level >= weapon.max_level:
			continue
		out.append(LevelUpCard.for_weapon(weapon, level + 1))
	# The Guardian's own weapon (Arco da Lua) is in no pool, but it levels up like the others.
	for weapon: WeaponData in build.weapons:
		if not config.weapons.has(weapon) and build.weapon_level(weapon.id) < weapon.max_level:
			out.append(LevelUpCard.for_weapon(weapon, build.weapon_level(weapon.id) + 1))
	for boon: BoonData in config.boons:
		if boon == null:
			continue
		var level: int = build.boon_level(boon.id)
		if level == 0 and build.boons.size() >= config.boon_slots:
			continue
		if level >= boon.max_level:
			continue
		out.append(LevelUpCard.for_boon(boon, level + 1))
	return out


## Evolutions the build has earned and not taken yet.
static func evolutions(config: LevelUpConfig, build: RunBuild) -> Array[LevelUpCard]:
	var out: Array[LevelUpCard] = []
	for evolution: EvolutionData in config.evolutions:
		if evolution != null and evolution.is_ready(build):
			out.append(LevelUpCard.for_evolution(evolution))
	return out


static func draw(config: LevelUpConfig, build: RunBuild, rng: RandomNumberGenerator) -> Array[LevelUpCard]:
	var pool: Array[LevelUpCard] = candidates(config, build)
	var picked: Array[LevelUpCard] = []
	# The rolls first, always the same number of them: golden, Weapon, Dom, the rest, order.
	var rolls: Array[int] = []
	for k: int in 3 + config.cards_per_level * 2:
		rolls.append(rng.randi())
	# An evolution that is ready always shows up (one golden card per level-up).
	var golden: Array[LevelUpCard] = evolutions(config, build)
	if not golden.is_empty():
		picked.append(_pick(golden, config, rolls[0]))
	var wanted: int = mini(config.cards_per_level, pool.size() + picked.size())
	# One Weapon and one Dom first, when the pool has them.
	for kind: LevelUpCard.Kind in [LevelUpCard.Kind.WEAPON, LevelUpCard.Kind.BOON]:
		if picked.size() >= wanted:
			break
		var of_kind: Array[LevelUpCard] = []
		for card: LevelUpCard in pool:
			if card.kind == kind:
				of_kind.append(card)
		if not of_kind.is_empty():
			var chosen: LevelUpCard = _pick(of_kind, config, rolls[1 if kind == LevelUpCard.Kind.WEAPON else 2])
			picked.append(chosen)
			pool.erase(chosen)
	while picked.size() < wanted and not pool.is_empty():
		var chosen: LevelUpCard = _pick(pool, config, rolls[3 + picked.size()])
		picked.append(chosen)
		pool.erase(chosen)
	# Shuffle the order with the same stream (Fisher–Yates), so the Weapon is not always first.
	for k: int in range(picked.size() - 1, 0, -1):
		var j: int = rolls[3 + config.cards_per_level + k] % (k + 1)
		var tmp: LevelUpCard = picked[k]
		picked[k] = picked[j]
		picked[j] = tmp
	return picked


## Weighted pick (tribal Dons are likelier in the late waves).
static func _pick(cards: Array[LevelUpCard], config: LevelUpConfig, roll: int) -> LevelUpCard:
	var ids: Array[StringName] = []
	var weights: PackedFloat32Array = PackedFloat32Array()
	for card: LevelUpCard in cards:
		ids.append(card.name_key())
		weights.append(maxf(config.card_weight(card, GameState.wave), 0.0001))
	return cards[StableDraw.pick(ids, weights, roll)]
