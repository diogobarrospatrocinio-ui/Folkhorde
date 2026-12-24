class_name StatText
extends RefCounted
## Words for the stats of a run: "+10% Dano da horda". Items describe themselves with these
## lines, so a new relic or attribute needs no text of its own and the numbers never lie.

const FLAT: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.AURA_RADIUS, StatModifierData.Stat.ALLY_CAP, StatModifierData.Stat.GUARDIAN_MAX_HP,
	StatModifierData.Stat.TRIBE_FORCE, StatModifierData.Stat.OFFERING_COST, StatModifierData.Stat.FUSION_COUNT,
	StatModifierData.Stat.FUSION_MAX_LEVEL, StatModifierData.Stat.FUSE_ALWAYS, StatModifierData.Stat.DODGE_HEAL,
	StatModifierData.Stat.DODGE_WINDOW]
## Less is better.
const LOW_IS_GOOD: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, StatModifierData.Stat.ABILITY_COOLDOWN, StatModifierData.Stat.OFFERING_COST,
	StatModifierData.Stat.SHOP_PRICE, StatModifierData.Stat.ENEMY_COUNT, StatModifierData.Stat.FUSION_COUNT]


static func name_key(stat: StatModifierData.Stat) -> StringName:
	return StringName("STAT_%s" % (StatModifierData.Stat.find_key(stat) as String))


static func name_of(stat: StatModifierData.Stat) -> String:
	return TranslationServer.translate(name_key(stat))


static func is_good(stat: StatModifierData.Stat, change: float) -> bool:
	return change < 0.0 if LOW_IS_GOOD.has(stat) else change > 0.0


## "+12%", "-8", "+0,6 m".
static func amount(stat: StatModifierData.Stat, value: float, signed: bool = true) -> String:
	var text: String
	if not FLAT.has(stat):
		var percent: float = absf(value) * 100.0
		text = "%s%%" % (number(percent) if percent < 1.0 else str(roundi(percent)))
	elif stat == StatModifierData.Stat.DODGE_WINDOW:
		text = "%s s" % ("%.2f" % absf(value)).replace(".", "," if TranslationServer.get_locale().begins_with("pt") else ".")
	elif stat == StatModifierData.Stat.AURA_RADIUS:
		text = "%s m" % number(absf(value))
	else:
		text = str(roundi(absf(value)))
	if value < 0.0:
		return "-" + text
	return "+" + text if signed else text


## One decimal at most, with the comma of the language.
static func number(value: float) -> String:
	var text: String = str(roundi(value)) if is_equal_approx(value, roundf(value)) else "%.1f" % value
	return text.replace(".", ",") if TranslationServer.get_locale().begins_with("pt") else text


static func line(modifier: StatModifierData, scale: float = 1.0) -> String:
	if modifier.stat == StatModifierData.Stat.FUSE_ALWAYS:
		return name_of(modifier.stat)
	return "%s %s" % [amount(modifier.stat, modifier.value * scale), name_of(modifier.stat)]


## The lines of an item in the colours of what helps and what costs (BBCode).
static func rich_lines(modifiers: Array[StatModifierData], scale: float = 1.0) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for modifier: StatModifierData in modifiers:
		if modifier != null:
			out.append(paint(line(modifier, scale), UiStyle.MOSS if is_good(modifier.stat, modifier.value) else UiStyle.RED))
	return out


static func paint(text: String, color: Color) -> String:
	return "[color=#%s]%s[/color]" % [color.to_html(false), text]
