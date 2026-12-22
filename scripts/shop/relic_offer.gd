class_name RelicOffer
extends ShopOffer
## A stat-modifier relic for sale. Buying it adds its modifiers to GameState.stats.

const SOURCE_PREFIX: String = "relic:"

var relic: RelicData


func _init(relic_data: RelicData) -> void:
	relic = relic_data
	rarity = relic.rarity


func offer_id() -> StringName:
	return relic.id


func name_key() -> StringName:
	return relic.name_key


func description_key() -> StringName:
	return relic.description_key


func apply(build: RunBuild) -> void:
	build.relics.append(relic)
	GameState.stats.set_source(StringName(SOURCE_PREFIX + String(relic.id)), relic.modifiers)


func update_price(config: ShopConfig, wave: int, _build: RunBuild) -> void:
	price = config.price_at_wave(relic.base_price, wave)
