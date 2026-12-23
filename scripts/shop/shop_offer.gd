class_name ShopOffer
extends RefCounted
## One slot of the shop (design section 9). Pluggable: relics, Totens, Treinar... every kind
## of item is a ShopOffer with the same interface.

var price: int = 0
var rarity: int = 0
var locked: bool = false
## A present (Altar do Desafio, baú): it costs nothing.
var gift: bool = false


## Stable id (the same item is never offered twice at once).
func offer_id() -> StringName:
	return &""


func name_key() -> StringName:
	return &""


func description_key() -> StringName:
	return &""


func icon() -> Texture2D:
	return null


## Player-visible name and description (already translated).
func title() -> String:
	return tr(name_key())


func description() -> String:
	return tr(description_key())


## Gives the item to the player. Luz is already paid by ShopSystem.
func apply(_build: RunBuild) -> void:
	pass


## Price at [param wave] (ShopSystem calls it when the shop opens).
func update_price(_config: ShopConfig, _wave: int, _build: RunBuild) -> void:
	pass
