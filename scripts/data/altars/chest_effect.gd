class_name ChestEffect
extends AltarEffectData
## Baú do Malasartes: one prize by weight, sometimes only a joke. The draw was made when the
## altar was planned (events RNG stream), so the same seed holds the same prizes.

@export var prizes: Array[ChestPrizeData] = []


func run(system: AltarSystem, altar: Altar) -> bool:
	var prize: ChestPrizeData = prize_for(altar.roll)
	if prize == null:
		return true
	if prize.effect != null:
		prize.effect.run(system, altar)
	system.say(prize.message_key)
	print("[altar] chest: %s" % prize.id)
	return true


## [param roll] in 0..1.
func prize_for(roll: float) -> ChestPrizeData:
	var total: float = 0.0
	for prize: ChestPrizeData in prizes:
		total += prize.weight if prize != null else 0.0
	var left: float = roll * total
	for prize: ChestPrizeData in prizes:
		if prize == null:
			continue
		left -= prize.weight
		if left < 0.0:
			return prize
	return prizes[prizes.size() - 1] if not prizes.is_empty() else null
