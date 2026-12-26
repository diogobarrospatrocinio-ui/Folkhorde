class_name WeaponOffer
extends ShopOffer
## A weapon for sale, at any level. With the hands full it can only be bought to be combined
## with its equal.

const ID_PREFIX: String = "weapon:"

var weapon: WeaponData
var level: int = 1
## The copy in hand, once it is bought.
var taken: OwnedWeapon
## For a sock without crew (known when the card is written).
var _alone: bool = false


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
	return kind_of(weapon, level)


## The level is in the name when it is not the first.
func title() -> String:
	return tr(weapon.name_key) if level <= 1 else "%s %s" % [tr(weapon.name_key), ShopScreen.roman(level)]


## The family and the attribute that makes it grow, with its value now.
func kind_words() -> PackedStringArray:
	var family: WeaponFamilyData = WeaponFamilies.SET.find(weapon.family)
	return [tr(family.name_key), WeaponPower.growth_words(weapon, _alone)] if family != null else [tr(&"SHOP_KIND_WEAPON")]


func card_lines(build: RunBuild = null) -> Array[EffectLine]:
	_alone = build != null and build.no_allies
	var lines: Array[EffectLine] = WeaponPower.card_lines(weapon, level, _alone)
	if defect != null:
		# What is wrong with it matters more than what waits for it at the last level.
		if lines.size() > 2:
			lines.resize(2)
		lines.append(defect.card_line())
	return lines


## "Alfaiataria · Nível 2".
static func kind_of(item: WeaponData, item_level: int) -> String:
	var family: WeaponFamilyData = WeaponFamilies.SET.find(item.family)
	return "%s · %s" % [TranslationServer.translate(family.name_key if family != null else &"SHOP_KIND_WEAPON"), TranslationServer.translate(&"LEVELUP_LEVEL") % item_level]


func description(build: RunBuild = null) -> String:
	var alone: bool = build != null and build.no_allies
	if build != null and build.twin_of(weapon, level) != null:
		# The player already has one: what they become matters more than what it is.
		return describe(weapon, level, alone, StatText.paint(tr(&"SHOP_COMBINES") % (level + 1), UiStyle.GOLD))
	return describe(weapon, level, alone)


## [param first]: the first line, instead of what the weapon is.
static func describe(item: WeaponData, item_level: int, alone: bool = false, first: String = "") -> String:
	var parts: PackedStringArray = PackedStringArray()
	for line: Array in item.stat_lines(item_level):
		var value: float = line[1] as float
		var unit: String = line[2] as String
		var number: String = "+%d%%" % roundi(value * 100.0) if unit == "%" else StatText.number(value) + ("" if unit == "" else (unit if unit.begins_with("/") else " " + unit))
		parts.append("%s %s" % [TranslationServer.translate(line[0] as StringName), StatText.paint(number, UiStyle.GOLD)])
	if item.crit_bonus > 0.0:
		parts.append("%s %s" % [TranslationServer.translate(&"WSTAT_CRIT"), StatText.paint("+%d%%" % roundi(item.crit_bonus * 100.0), UiStyle.GOLD)])
	if first == "":
		first = TranslationServer.translate(item.description_key)
	var out: String = "%s\n%s" % [first, "  ·  ".join(parts)]
	out += "\n" + WeaponPower.growth_line(item, alone)
	var last: String = item.last_rule(alone)
	if last != "":
		last = TranslationServer.translate(&"WEAPON_LAST_LINE") % last
		out += "\n" + (last if item_level >= item.max_level else StatText.paint(last, Fabric.THREAD.darkened(0.25)))
	return out


## The bonus of the family with this weapon in hand too (StatsPanel shows before and after).
func stat_source() -> StringName:
	return WeaponFamilies.source_of(weapon.family)


func stat_modifiers(build: RunBuild = null) -> Array[StatModifierData]:
	var family: WeaponFamilyData = WeaponFamilies.SET.find(weapon.family)
	var takes_a_hand: bool = build == null or build.has_weapon_room()
	return family.modifiers_for(WeaponFamilies.kinds(build, family.id, weapon if takes_a_hand else null)) if family != null else [] as Array[StatModifierData]


func paths() -> Array[StringName]:
	return weapon.paths


func refusal(build: RunBuild) -> StringName:
	return &"" if build == null or build.can_take_weapon(weapon, level) else &"SHOP_HANDS_FULL"


func apply(build: RunBuild) -> void:
	taken = build.add_weapon(weapon, level, price)
	if taken != null and defect != null:
		taken.defects.append(defect)


## A copy that joined another one leaves it a level lower.
func take_back(build: RunBuild) -> void:
	if taken == null or not build.weapons.has(taken):
		return
	taken.defects.erase(defect)
	if taken.data != weapon or taken.level > level:
		build.step_down(taken, weapon)
	else:
		build.remove_weapon(taken)


func update_price(config: ShopConfig, wave: int, _build: RunBuild) -> void:
	price = config.weapon_price(weapon, level, wave)


func icon() -> Texture2D:
	return weapon.icon
