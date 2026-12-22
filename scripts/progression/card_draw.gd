class_name CardDraw
extends RefCounted
## Level-up card rules (design section 8.5): cards_per_level different cards, at least one
## Weapon and at least one Dom when both are possible. A card is a new item (if a slot is
## free) or the next level of an owned one (below its max). Uses the cards RNG stream, so
## the same seed draws the same cards. A weapon evolution that is ready takes one of the
## cards (golden).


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
	# An evolution that is ready always shows up (one golden card per level-up).
	var golden: Array[LevelUpCard] = evolutions(config, build)
	if not golden.is_empty():
		picked.append(_pick(golden, config, rng))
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
			var chosen: LevelUpCard = _pick(of_kind, config, rng)
			picked.append(chosen)
			pool.erase(chosen)
	while picked.size() < wanted and not pool.is_empty():
		var chosen: LevelUpCard = _pick(pool, config, rng)
		picked.append(chosen)
		pool.erase(chosen)
	# Shuffle the order with the same stream (Fisher–Yates), so the Weapon is not always first.
	for k: int in range(picked.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, k)
		var tmp: LevelUpCard = picked[k]
		picked[k] = picked[j]
		picked[j] = tmp
	return picked


## Weighted pick (tribal Dons are likelier in the late waves).
static func _pick(cards: Array[LevelUpCard], config: LevelUpConfig, rng: RandomNumberGenerator) -> LevelUpCard:
	var total: float = 0.0
	for card: LevelUpCard in cards:
		total += config.card_weight(card, GameState.wave)
	var roll: float = rng.randf() * total
	for card: LevelUpCard in cards:
		roll -= config.card_weight(card, GameState.wave)
		if roll < 0.0:
			return card
	return cards[cards.size() - 1]
