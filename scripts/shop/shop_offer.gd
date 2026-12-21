class_name ShopOffer
extends RefCounted
## One slot of the shop (design section 9). Pluggable: relics now; consumables, units,
## Totens and Treinar arrive later as more ShopOffer kinds with the same interface.

var price: int = 0
var rarity: int = 0
var locked: bool = false


## Stable id (the same item is never offered twice at once).
func offer_id() -> StringName:
	return &""


func name_key() -> StringName:
	return &""


func description_key() -> StringName:
	return &""


## Gives the item to the player. Luz is already paid by ShopSystem.
func apply(_build: RunBuild) -> void:
	pass


## Price at [param wave] (ShopSystem calls it when the shop opens).
func update_price(_config: ShopConfig, _wave: int) -> void:
	pass
