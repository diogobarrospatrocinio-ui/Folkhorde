class_name RelicOffer
extends ShopOffer
## A relic for sale. RelicSystem turns its effects on when it joins the build.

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
	build.add_relic(relic)


func update_price(config: ShopConfig, wave: int, _build: RunBuild) -> void:
	price = config.price_at_wave(relic.base_price, wave)


func icon() -> Texture2D:
	return relic.icon
