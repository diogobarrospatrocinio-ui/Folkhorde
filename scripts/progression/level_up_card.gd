class_name LevelUpCard
extends RefCounted
## One card of the level-up screen: an attribute, a new or upgraded Dom, or the golden card of
## a weapon evolution (its weapon is the evolved one). Weapons come from the shop.

enum Kind { BOON, ATTRIBUTE, EVOLUTION }

var kind: Kind = Kind.BOON
var weapon: WeaponData
var boon: BoonData
var evolution: EvolutionData
## Level the item reaches if this card is picked (1 = new).
var new_level: int = 1


static func for_boon(item: BoonData, level: int) -> LevelUpCard:
	var card: LevelUpCard = LevelUpCard.new()
	card.kind = Kind.ATTRIBUTE if item.attribute else Kind.BOON
	card.boon = item
	card.new_level = level
	return card


static func for_evolution(item: EvolutionData) -> LevelUpCard:
	var card: LevelUpCard = LevelUpCard.new()
	card.kind = Kind.EVOLUTION
	card.evolution = item
	card.weapon = item.evolved
	card.new_level = 1
	return card


func item_id() -> StringName:
	return weapon.id if kind == Kind.EVOLUTION else boon.id


func name_key() -> StringName:
	return weapon.name_key if kind == Kind.EVOLUTION else boon.name_key


func description_key() -> StringName:
	return weapon.description_key if kind == Kind.EVOLUTION else boon.description_key


func icon() -> Texture2D:
	return weapon.icon if kind == Kind.EVOLUTION else boon.icon


## Paths (PathData.id) of the item.
func paths() -> Array[StringName]:
	return weapon.paths if kind == Kind.EVOLUTION else boon.paths


## What one more level adds.
func modifiers() -> Array[StatModifierData]:
	return [] as Array[StatModifierData] if kind == Kind.EVOLUTION else boon.modifiers_per_level
