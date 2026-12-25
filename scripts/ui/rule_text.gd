class_name RuleText
extends RefCounted
## Writes the rules of the game with the numbers of the data, so that a text can never lie:
##   {radius}          the property as it is ("3,5")
##   {cut_below%}      a share as a percentage ("30%")
##   {rest_factor-%}   what a multiplier takes away ("50%" for 0.5)
##   {growth+%}        what a multiplier adds ("100%" for 2.0)
##   {freed_power.per_toy%}   a property of a resource inside the resource
##   {triggers.0.interval}    the same through an item of a list
##   {mod.WEAPON_DAMAGE%}     a modifier of the list passive_modifiers, without its sign
## A bar parts the big number of a card from its words (EffectLine); in a sentence it is a space.
## No digit is ever typed in one of these sentences (tests/test_rule_text.gd).

const MODIFIER: String = "mod."
const MODIFIER_LISTS: Array[StringName] = [&"passive_modifiers", &"modifiers"]


## The translation of [param key] filled from [param data]; [param over] has values that win
## (the changes of an upgrade).
static func fill(key: StringName, data: Resource, over: Dictionary = {}) -> String:
	return fill_bars(key, data, over).replace(EffectLine.BAR, " ")


## The same text with its bars, and the lines it has as a card (EffectLine).
static func lines(key: StringName, data: Resource, over: Dictionary = {}) -> Array[EffectLine]:
	return EffectLine.parse(fill_bars(key, data, over))


static func fill_bars(key: StringName, data: Resource, over: Dictionary = {}) -> String:
	var text: String = TranslationServer.translate(key)
	# A number never leaves its unit in the line above.
	for unit: String in ["s", "m"]:
		text = text.replace("} " + unit, "}\u00a0" + unit)
	for place: String in places(text):
		text = text.replace("{%s}" % place, value_text(place, data, over))
	return text


## The names between braces, without repeats.
static func places(text: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var from: int = text.find("{")
	while from >= 0:
		var to: int = text.find("}", from)
		if to < 0:
			break
		var place: String = text.substr(from + 1, to - from - 1)
		if not out.has(place):
			out.append(place)
		from = text.find("{", to)
	return out


static func value_text(place: String, data: Resource, over: Dictionary = {}) -> String:
	var path: String = place.trim_suffix("%").trim_suffix("+").trim_suffix("-")
	var found: Variant = look_up(path, data, over)
	if not (found is float or found is int):
		push_error("RuleText: %s has no number '%s'" % [data.resource_path, path])
		return "?"
	var value: float = found
	if place.ends_with("+%"):
		value = (value - 1.0) * 100.0
	elif place.ends_with("-%"):
		value = (1.0 - value) * 100.0
	elif place.ends_with("%"):
		value = absf(value) * 100.0
	else:
		value = absf(value)
	var text: String = number(value)
	return text + "%" if place.ends_with("%") else text


## The value behind a path, or null.
static func look_up(path: String, data: Resource, over: Dictionary = {}) -> Variant:
	if path.begins_with(MODIFIER):
		return _modifier(path.trim_prefix(MODIFIER), data)
	var parts: PackedStringArray = path.split(".")
	var value: Variant = over[StringName(parts[0])] if over.has(StringName(parts[0])) else _inside(data, parts[0])
	for k: int in range(1, parts.size()):
		value = _inside(value, parts[k])
	return value


## A property of a resource, or an item of a list ("triggers.0").
static func _inside(here: Variant, part: String) -> Variant:
	if here is Array:
		var list: Array = here
		return list[part.to_int()] if part.is_valid_int() and part.to_int() < list.size() else null
	if here is PackedFloat32Array:
		# The values of a weapon by level: "damage.3" is the one of level IV.
		var table: PackedFloat32Array = here
		if part.is_valid_int() and not table.is_empty():
			return table[mini(part.to_int(), table.size() - 1)]
		return null
	if not here is Object:
		return null
	var object: Object = here
	return object.get(part) if StringName(part) in object else null


static func _modifier(stat_name: String, data: Resource) -> Variant:
	var stat: int = StatModifierData.Stat.get(stat_name, -1)
	for list: StringName in MODIFIER_LISTS:
		if list in data:
			for modifier: StatModifierData in data.get(list) as Array[StatModifierData]:
				if modifier.stat == stat:
					return modifier.value
	return null


## Two decimals at most, without zeros at the end, with the comma of the language.
static func number(value: float) -> String:
	var text: String = ("%.2f" % value).rstrip("0").rstrip(".") if not is_equal_approx(value, roundf(value)) else str(roundi(value))
	return text.replace(".", ",") if TranslationServer.get_locale().begins_with("pt") else text
