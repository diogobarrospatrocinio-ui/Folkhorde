class_name CardDraw
extends RefCounted
## Level-up card rules: cards_per_level different cards, at least one attribute and at least
## one Dom when both are possible. A card is a new item (a Dom needs a free slot) or the next
## level of an owned one (below its max). Weapons are not here: the shop sells them. Uses the cards RNG stream, so
## the same seed draws the same cards (StableDraw: also for players with different things
## unlocked). A weapon evolution that is ready takes one of the cards (golden).


## Every card that could be offered right now.
static func candidates(config: LevelUpConfig, build: RunBuild) -> Array[LevelUpCard]:
	var out: Array[LevelUpCard] = []
	for boon: BoonData in config.boons:
		if boon == null or not boon.fits(build):
			continue
		var level: int = build.boon_level(boon.id)
		if level == 0 and build.boons.size() >= config.boon_slots:
			continue
		if level >= boon.max_level:
			continue
		out.append(LevelUpCard.for_boon(boon, level + 1))
	for attribute: BoonData in config.attributes:
		if attribute != null and attribute.fits(build) and build.boon_level(attribute.id) < attribute.max_level:
			out.append(LevelUpCard.for_boon(attribute, build.boon_level(attribute.id) + 1))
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
	# The rolls first, always the same number of them: golden, attribute, Dom, the rest, order.
	var rolls: Array[int] = []
	for k: int in 3 + config.cards_per_level * 2:
		rolls.append(rng.randi())
	# An evolution that is ready always shows up (one golden card per level-up).
	var golden: Array[LevelUpCard] = evolutions(config, build)
	if not golden.is_empty():
		picked.append(_pick(golden, config, build, rolls[0]))
	var wanted: int = mini(config.cards_per_level, pool.size() + picked.size())
	# One attribute and one Dom first, when the pool has them.
	for kind: LevelUpCard.Kind in [LevelUpCard.Kind.ATTRIBUTE, LevelUpCard.Kind.BOON]:
		if picked.size() >= wanted:
			break
		var of_kind: Array[LevelUpCard] = []
		for card: LevelUpCard in pool:
			if card.kind == kind:
				of_kind.append(card)
		if not of_kind.is_empty():
			var chosen: LevelUpCard = _pick(of_kind, config, build, rolls[1 if kind == LevelUpCard.Kind.ATTRIBUTE else 2])
			picked.append(chosen)
			pool.erase(chosen)
	while picked.size() < wanted and not pool.is_empty():
		var chosen: LevelUpCard = _pick(pool, config, build, rolls[3 + picked.size()])
		picked.append(chosen)
		pool.erase(chosen)
	# Shuffle the order with the same stream (Fisher–Yates), so the attribute is not always first.
	for k: int in range(picked.size() - 1, 0, -1):
		var j: int = rolls[3 + config.cards_per_level + k] % (k + 1)
		var tmp: LevelUpCard = picked[k]
		picked[k] = picked[j]
		picked[j] = tmp
	return picked


## Weighted pick (tribal Dons are likelier in the late waves, and so is the path of the build).
static func _pick(cards: Array[LevelUpCard], config: LevelUpConfig, build: RunBuild, roll: int) -> LevelUpCard:
	var ids: Array[StringName] = []
	var weights: PackedFloat32Array = PackedFloat32Array()
	for card: LevelUpCard in cards:
		ids.append(card.name_key())
		weights.append(maxf(config.card_weight(card, GameState.wave, build), 0.0001))
	return cards[StableDraw.pick(ids, weights, roll)]
