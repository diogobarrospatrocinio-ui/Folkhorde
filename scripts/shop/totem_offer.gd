class_name TotemOffer
extends ShopOffer
## A Totem for sale: its tribe appears more often from the next wave on.

const ID_PREFIX: String = "totem:"

var totem: TotemData


func _init(totem_data: TotemData) -> void:
	totem = totem_data
	rarity = totem.rarity


func offer_id() -> StringName:
	return StringName(ID_PREFIX + String(totem.id))


func name_key() -> StringName:
	return totem.name_key


func description_key() -> StringName:
	return &"TOTEM_DESC"


func kind_line() -> String:
	return tr(&"SHOP_KIND_TOTEM")


func card_lines(_build: RunBuild = null) -> Array[EffectLine]:
	var lines: Array[EffectLine] = EffectLine.parse(tr(&"SHOP_POSTER_LINE") % [RuleText.number(totem.spawn_weight_multiplier), tr(totem.tribe.display_name_key)])
	lines[0].mood = EffectLine.Mood.GAIN
	return lines


func description(_build: RunBuild = null) -> String:
	return tr(description_key()) % tr(totem.tribe.display_name_key)


func paths() -> Array[StringName]:
	return totem.paths


func apply(build: RunBuild) -> void:
	build.add_totem(totem)


func take_back(build: RunBuild) -> void:
	build.remove_totem(totem)


func update_price(config: ShopConfig, wave: int, build: RunBuild) -> void:
	var copies: int = build.totem_count(totem.id) if build != null else 0
	price = config.price_at_wave(totem.base_price + totem.copy_price_step * copies, wave)


func icon() -> Texture2D:
	return totem.icon
