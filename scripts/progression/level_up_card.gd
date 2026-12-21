class_name LevelUpCard
extends RefCounted
## One card of the level-up screen: a new or upgraded weapon or Dom.

enum Kind { WEAPON, BOON }

var kind: Kind = Kind.WEAPON
var weapon: WeaponData
var boon: BoonData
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


func item_id() -> StringName:
	return weapon.id if kind == Kind.WEAPON else boon.id


func name_key() -> StringName:
	return weapon.name_key if kind == Kind.WEAPON else boon.name_key


func description_key() -> StringName:
	return weapon.description_key if kind == Kind.WEAPON else boon.description_key


func color() -> Color:
	return weapon.card_color if kind == Kind.WEAPON else boon.card_color
