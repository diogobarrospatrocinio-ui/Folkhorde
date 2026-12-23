class_name ChallengeData
extends Resource
## One challenge of the Caderno de Lendas (design section 11): what to do in one run (a number
## of RunStats.snapshot()) and the content it unlocks.

enum RewardKind { RELIC, WEAPON, GUARDIAN, MODE, LOOK }

@export_group("Identity")
@export var id: StringName = &""
@export_range(1, 99, 1) var number: int = 1
## What to do ("Chegar à onda 5"); also the hint of the silhouette.
@export var goal_key: StringName = &""

@export_group("Goal")
## Key of RunStats.snapshot(). A true/false value counts as 1/0.
@export var stat: StringName = &""
@export_range(1, 100000, 1) var target: int = 1
## Counts only in a run that ends in victory.
@export var needs_victory: bool = false
## Counts only if this stat is still false ("sem nunca usar o Escudo").
@export var forbidden_stat: StringName = &""

@export_group("Reward")
@export var reward_kind: RewardKind = RewardKind.RELIC
## Ids of the content that stays locked until then.
@export var reward_ids: Array[StringName] = []
@export var reward_name_key: StringName = &""
## The relic or weapon itself, for its picture and rarity; empty = the drawing of the kind.
@export var reward_item: Resource


## How far a run got, 0..target.
func progress(stats: Dictionary) -> int:
	if needs_victory and not bool(stats.get("victory", false)):
		return 0
	if forbidden_stat != &"" and bool(stats.get(String(forbidden_stat), false)):
		return 0
	var value: Variant = stats.get(String(stat), 0)
	var amount: int = (1 if value else 0) if value is bool else int(value as float)
	return clampi(amount, 0, target)


## Looks can be switched on and off in the Caderno.
func is_look() -> bool:
	return reward_kind == RewardKind.LOOK


func reward_icon() -> Texture2D:
	if reward_item is RelicData:
		return (reward_item as RelicData).icon
	return (reward_item as WeaponData).icon if reward_item is WeaponData else null


func reward_rarity() -> int:
	return (reward_item as RelicData).rarity if reward_item is RelicData else RelicData.Rarity.COMMON
