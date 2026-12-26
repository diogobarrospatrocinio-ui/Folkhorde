class_name ShopOffer
extends RefCounted
## One slot of the shop. Pluggable: weapons, relics, Totens, Treinar... every kind of item is
## a ShopOffer with the same interface.

var price: int = 0
var rarity: int = 0
var locked: bool = false
## A present (Altar do Desafio, baú): it costs nothing.
var gift: bool = false
## A bargain (Pechincha): much cheaper, and with this wrong with it. Null = a normal offer.
var defect: DefectData


## Stable id (the same item is never offered twice at once).
func offer_id() -> StringName:
	return &""


func name_key() -> StringName:
	return &""


func description_key() -> StringName:
	return &""


func icon() -> Texture2D:
	return null


## Player-visible name (already translated).
func title() -> String:
	return tr(name_key())


## What kind of thing it is, under the name.
func kind_line() -> String:
	return tr(StringName("RARITY_%d" % rarity))


## The same in one or two short lines, for the card.
func kind_words() -> PackedStringArray:
	return [kind_line()]


## What it does on its card: two lines at most, the number first.
func card_lines(_build: RunBuild = null) -> Array[EffectLine]:
	return EffectLine.parse(tr(description_key()))


## Player-visible description (BBCode): what helps in green, what costs in red.
func description(_build: RunBuild = null) -> String:
	return tr(description_key())


## Paths (PathData.id) of the item.
func paths() -> Array[StringName]:
	return []


## The source in GameState.stats that a purchase changes, what it will hold and how many times
## (the panel of attributes shows the difference). Empty id = the stats do not change.
func stat_source() -> StringName:
	return &""


func stat_modifiers(_build: RunBuild = null) -> Array[StatModifierData]:
	return []


func stat_scale(_build: RunBuild) -> float:
	return 1.0


## Why the player cannot take it now (translation key), or empty.
func refusal(_build: RunBuild) -> StringName:
	return &""


## Gives the item to the player. Luz is already paid by ShopSystem.
func apply(_build: RunBuild) -> void:
	pass


## The piggy bank takes it back (Fiado that was not paid).
## What is wrong with a bargain, for the whole text of the offer.
func defect_text() -> String:
	return "\n" + TranslationServer.translate(&"SHOP_DEFECT") % defect.card_line().plain() if defect != null else ""


func take_back(_build: RunBuild) -> void:
	pass


## Price at [param wave] (ShopSystem calls it when the shop opens).
func update_price(_config: ShopConfig, _wave: int, _build: RunBuild) -> void:
	pass
