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

## The attribute that makes the weapons of this family hit harder. CREW counts the living allies
## or, for a sock without crew, the toys set free in the wave.
enum Grows { CRIT, RANGE, CREW, EFFECTS }
@export_group("Growth")
@export var grows_with: Grows = Grows.CRIT
## Damage added for each 100% of the attribute (0.5 = +10% with +20%); with CREW, for every
## crew_group allies.
@export_range(0.0, 3.0, 0.01) var growth: float = 0.5
@export_range(1, 100, 1) var crew_group: int = 10
## Never more than this.
@export_range(0.0, 3.0, 0.01) var growth_most: float = 0.4

const TOP: int = 3


## How much of the attribute the run has now (a share, or a number of toys for CREW).
func grown() -> float:
	match grows_with:
		Grows.CRIT:
			return maxf(GameState.stats.value(StatModifierData.Stat.WEAPON_CRIT), 0.0)
		Grows.RANGE:
			return maxf(GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE) - 1.0, 0.0)
		Grows.EFFECTS:
			return maxf(GameState.stats.multiplier(StatModifierData.Stat.EFFECTS) - 1.0, 0.0)
	return float(GameState.crew_size)


## The damage that it adds to the weapons now (0.1 = +10%).
func bonus_now() -> float:
	var steps: float = grown() / float(crew_group) if grows_with == Grows.CREW else grown()
	return clampf(steps * growth, 0.0, growth_most)


func modifiers_for(kinds: int) -> Array[StatModifierData]:
	if kinds >= TOP:
		return with_three
	if kinds == TOP - 1:
		return with_two
	return [] as Array[StatModifierData]
