class_name LevelUpCard
extends RefCounted
## One card of the level-up screen: a new or upgraded weapon or Dom, or the golden card of a
## weapon evolution (its weapon is the evolved one).

enum Kind { WEAPON, BOON, EVOLUTION }

var kind: Kind = Kind.WEAPON
var weapon: WeaponData
var boon: BoonData
var evolution: EvolutionData
## Level the item reaches if this card is picked (1 = new).
var new_level: int = 1


static func for_weapon(item: WeaponData, level: int) -> LevelUpCard:
	var card: LevelUpCard = LevelUpCard.new()
	card.kind = Kind.WEAPON
	card.weapon = item
	card.new_level = level
	return card


static func for_boon(item: BoonData, level: int) -> LevelUpCard:
	var card: LevelUpCard = LevelUpCard.new()
	card.kind = Kind.BOON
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
	return boon.id if kind == Kind.BOON else weapon.id


func name_key() -> StringName:
	return boon.name_key if kind == Kind.BOON else weapon.name_key


func description_key() -> StringName:
	return boon.description_key if kind == Kind.BOON else weapon.description_key


func color() -> Color:
	if kind == Kind.EVOLUTION:
		return evolution.card_color
	return boon.card_color if kind == Kind.BOON else weapon.card_color
