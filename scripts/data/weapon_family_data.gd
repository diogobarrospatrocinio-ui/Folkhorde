class_name WeaponFamilyData
extends Resource
## One of the four families of the arsenal. Two or three DIFFERENT weapons of the family in
## hand give a bonus that grows (WeaponFamilies sets it in GameState.stats).

@export var id: StringName = &""
@export var name_key: StringName = &""
@export var color: Color = Color.WHITE
## Whole bonus with 2 and with 3 different weapons (they do not add up).
@export var with_two: Array[StatModifierData] = []
@export var with_three: Array[StatModifierData] = []

const TOP: int = 3


func modifiers_for(kinds: int) -> Array[StatModifierData]:
	if kinds >= TOP:
		return with_three
	if kinds == TOP - 1:
		return with_two
	return [] as Array[StatModifierData]
