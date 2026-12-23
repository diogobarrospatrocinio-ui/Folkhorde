class_name WeaponOffer
extends ShopOffer
## A weapon for sale, at any level. With the hands full it can only be bought to be combined
## with its equal.

const ID_PREFIX: String = "weapon:"

var weapon: WeaponData
var level: int = 1


func _init(weapon_data: WeaponData, weapon_level: int) -> void:
	weapon = weapon_data
	level = weapon_level
	rarity = level - 1


func offer_id() -> StringName:
	return StringName(ID_PREFIX + String(weapon.id))


func name_key() -> StringName:
	return weapon.name_key


func description_key() -> StringName:
	return weapon.description_key


func kind_line() -> String:
	return "%s · %s" % [tr(&"SHOP_KIND_WEAPON"), tr(&"LEVELUP_LEVEL") % level]


func description(build: RunBuild = null) -> String:
	var text: String = describe(weapon, level)
	if build != null and build.twin_of(weapon, level) != null:
		text += "\n" + StatText.paint(tr(&"SHOP_COMBINES") % (level + 1), UiStyle.GOLD)
	return text


static func describe(item: WeaponData, item_level: int) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for line: Array in item.stat_lines(item_level):
		var value: float = line[1] as float
		var unit: String = line[2] as String
		var number: String = "+%d%%" % roundi(value * 100.0) if unit == "%" else StatText.number(value) + ("" if unit == "" else (unit if unit.begins_with("/") else " " + unit))
		parts.append("%s %s" % [TranslationServer.translate(line[0] as StringName), StatText.paint(number, UiStyle.GOLD)])
	return "%s\n%s" % [TranslationServer.translate(item.description_key), "  ·  ".join(parts)]


func paths() -> Array[StringName]:
	return weapon.paths


func refusal(build: RunBuild) -> StringName:
	return &"" if build == null or build.can_take_weapon(weapon, level) else &"SHOP_HANDS_FULL"


func apply(build: RunBuild) -> void:
	build.add_weapon(weapon, level, price)


func update_price(config: ShopConfig, wave: int, _build: RunBuild) -> void:
	price = config.weapon_price(weapon, level, wave)


func icon() -> Texture2D:
	return weapon.icon
