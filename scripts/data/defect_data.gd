class_name DefectData
extends Resource
## What is wrong with a bargain of the piggy bank: a small loss that stays with the item.

@export var id: StringName = &""
@export var modifiers: Array[StatModifierData] = []


## A sock without crew is never offered a defect of the crew, and an item never has a defect of
## what it gives.
func fits(build: RunBuild, given: Array[StatModifierData]) -> bool:
	for modifier: StatModifierData in modifiers:
		if build != null and build.no_allies and StatModifierData.HORDE_STATS.has(modifier.stat):
			return false
		for gift: StatModifierData in given:
			if gift.stat == modifier.stat:
				return false
	return true


func value_of(stat: StatModifierData.Stat) -> float:
	var total: float = 0.0
	for modifier: StatModifierData in modifiers:
		if modifier.stat == stat:
			total += modifier.value
	return total


## "-6% de ritmo (defeito)".
func card_line() -> EffectLine:
	return EffectLine.of(modifiers[0])
