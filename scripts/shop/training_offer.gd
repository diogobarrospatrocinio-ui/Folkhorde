class_name TrainingOffer
extends ShopOffer
## Treinar (design section 9): +1 tribe level for one type, worth +3 of Force for the
## tribe thresholds. Only from the third shop on.

const ID_PREFIX: String = "train:"

var bonus: TribeBonusData
var training: TrainingConfig


func _init(tribe: TribeBonusData, config: TrainingConfig) -> void:
	bonus = tribe
	training = config
	rarity = config.rarity


func offer_id() -> StringName:
	return StringName(ID_PREFIX + String(bonus.unit.id))


func name_key() -> StringName:
	return &"TRAIN_NAME"


func description_key() -> StringName:
	return &"TRAIN_DESC"


func title() -> String:
	return tr(name_key()) % tr(bonus.name_key)


func kind_line() -> String:
	return tr(&"SHOP_KIND_TRAINING")


func card_lines(_build: RunBuild = null) -> Array[EffectLine]:
	return EffectLine.parse(tr(&"SHOP_TRAINING_LINE") % [training.force_per_level, tr(bonus.name_key)])


func description(_build: RunBuild = null) -> String:
	return tr(description_key()) % [training.force_per_level, tr(bonus.name_key)]


func paths() -> Array[StringName]:
	return training.paths


func apply(build: RunBuild) -> void:
	build.add_training(bonus.unit.id)


func take_back(build: RunBuild) -> void:
	build.remove_training(bonus.unit.id)


func update_price(config: ShopConfig, wave: int, build: RunBuild) -> void:
	var levels: int = build.training_level(bonus.unit.id) if build != null else 0
	price = config.price_at_wave(training.base_price + training.level_price_step * levels, wave)


func icon() -> Texture2D:
	return training.icon
