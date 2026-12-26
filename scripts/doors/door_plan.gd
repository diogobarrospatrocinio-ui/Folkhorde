class_name DoorPlan
extends RefCounted
## All the doors of a run, drawn from its seed when it starts: nothing the player does changes
## them, so a seed (Desafio Diário, Código de Desafio) has the same doors for everybody.
##
## The two doors of a wave are always of different kinds and never bring the same two toys. The
## kind with an elite appears elite_least to elite_most times; the others take turns.

var pairs: Dictionary[int, Array] = {}


static func make(config: DoorConfig, wave_set: WaveSet, rng: RandomNumberGenerator) -> DoorPlan:
	var plan: DoorPlan = DoorPlan.new()
	var kinds: Array[Array] = _kinds(config, rng)
	for k: int in config.waves.size():
		var number: int = config.waves[k]
		var wave: WaveData = wave_set.wave(number)
		var toys: Array[UnitData] = _shuffled(wave.units, rng) if wave != null else [] as Array[UnitData]
		if toys.size() < 2:
			continue
		var pair: Array[WaveDoor] = []
		var free: Array[UnitData] = toys.duplicate()
		for kind: DoorData in kinds[k]:
			pair.append(WaveDoor.new(kind, _two_toys(kind, free, toys), config))
		plan.pairs[number] = pair
	return plan


func doors_before(wave: int) -> Array[WaveDoor]:
	var out: Array[WaveDoor] = []
	out.assign(pairs.get(wave, []))
	return out


## The two kinds of each wave.
static func _kinds(config: DoorConfig, rng: RandomNumberGenerator) -> Array[Array]:
	var elite: DoorData = null
	var usual: Array[DoorData] = []
	for door: DoorData in config.doors:
		if door.extra_elites > 0:
			elite = door
		else:
			usual.append(door)
	var places: Array[int] = []
	for k: int in config.waves.size():
		if config.waves[k] >= config.elite_from_wave:
			places.append(k)
	var with_elite: Array[int] = []
	var wanted: int = rng.randi_range(config.elite_least, config.elite_most)
	while elite != null and with_elite.size() < wanted and not places.is_empty():
		with_elite.append(places.pop_at(rng.randi() % places.size()) as int)
	# The others come in rounds, so that none of them is missing for long.
	var bag: Array[DoorData] = []
	var out: Array[Array] = []
	for k: int in config.waves.size():
		var pair: Array[DoorData] = []
		if with_elite.has(k):
			pair.append(elite)
		while pair.size() < 2:
			if bag.is_empty() or (bag.size() == 1 and pair.has(bag[0])):
				bag.append_array(usual)
			var pick: DoorData = bag[rng.randi() % bag.size()]
			if pair.has(pick):
				continue
			bag.erase(pick)
			pair.append(pick)
		if rng.randf() < 0.5:
			pair.reverse()
		out.append(pair)
	return out


## Two toys that no other door of the wave took; with few toys known, only one may come again.
## A door full of marks needs somebody who makes them.
static func _two_toys(kind: DoorData, free: Array[UnitData], all: Array[UnitData]) -> Array[UnitData]:
	var out: Array[UnitData] = []
	if kind.marks > 1.0:
		var first: UnitData = _first_that_marks(free)
		if first == null:
			first = _first_that_marks(all)
		if first != null:
			out.append(first)
	for list: Array[UnitData] in [free, all] as Array[Array]:
		for toy: UnitData in list:
			if out.size() < 2 and not out.has(toy):
				out.append(toy)
	for toy: UnitData in out:
		free.erase(toy)
	return out


static func _first_that_marks(toys: Array[UnitData]) -> UnitData:
	for toy: UnitData in toys:
		for ability: AbilityData in toy.abilities:
			if ability != null and ability.hazard != null:
				return toy
	return null


static func _shuffled(from: Array[UnitData], rng: RandomNumberGenerator) -> Array[UnitData]:
	var out: Array[UnitData] = []
	var left: Array[UnitData] = from.duplicate()
	while not left.is_empty():
		out.append(left.pop_at(rng.randi() % left.size()) as UnitData)
	return out
