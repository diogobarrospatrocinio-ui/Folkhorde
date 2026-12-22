class_name TribeBonusData
extends Resource
## Bonuses of one tribe by its own Legion Force (design section 7).

@export var unit: UnitData
## Plural name shown in the HUD ("Sapos").
@export var name_key: StringName = &""
@export var tiers: Array[TribeTierData] = []


## Highest tier reached with [param force]: 0 = none, 1..tiers.size().
func tier_for(force: int) -> int:
	var tier: int = 0
	for k: int in tiers.size():
		if force >= tiers[k].threshold:
			tier = k + 1
	return tier
