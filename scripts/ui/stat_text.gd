class_name StatText
extends RefCounted
## Words for the stats of a run. The 14 attributes are short ("+10% Ritmo") and explain themselves
## in one sentence; every other stat is a rule written on the item that has it. Items describe
## themselves with these lines, so the numbers are always the ones of the data.

## The attributes the player sees, by group: the Sock, its weapons, the crew and the powers.
const SOCK: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.GUARDIAN_MAX_HP, StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, StatModifierData.Stat.GUARDIAN_SPEED,
	StatModifierData.Stat.AURA_RADIUS, StatModifierData.Stat.LUZ_GAIN]
const WEAPONS: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.WEAPON_DAMAGE, StatModifierData.Stat.WEAPON_SPEED, StatModifierData.Stat.WEAPON_RANGE,
	StatModifierData.Stat.WEAPON_CRIT]
const CREW: Array[StatModifierData.Stat] = [StatModifierData.Stat.ALLY_CAP, StatModifierData.Stat.CREW_POWER]
const POWERS: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.ABILITY_COOLDOWN, StatModifierData.Stat.CLOCK_SPEED, StatModifierData.Stat.EFFECTS]
const ATTRIBUTES: Array[StatModifierData.Stat] = SOCK + WEAPONS + CREW + POWERS

const FLAT: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.AURA_RADIUS, StatModifierData.Stat.ALLY_CAP, StatModifierData.Stat.GUARDIAN_MAX_HP]
## Less is better.
const LOW_IS_GOOD: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, StatModifierData.Stat.ABILITY_COOLDOWN,
	StatModifierData.Stat.SHOP_PRICE, StatModifierData.Stat.ENEMY_COUNT, StatModifierData.Stat.FUSION_COUNT,
	StatModifierData.Stat.CHIME_MARKS]
## Shown the other way round: less damage taken is more armour.
const INVERTED: Array[StatModifierData.Stat] = [StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN]

const CROWD: CrowdConfig = preload("res://data/crowd_config.tres")


static func name_key(stat: StatModifierData.Stat) -> StringName:
	return StringName("STAT_%s" % _id(stat))


static func name_of(stat: StatModifierData.Stat) -> String:
	return TranslationServer.translate(name_key(stat))


static func is_good(stat: StatModifierData.Stat, change: float) -> bool:
	return change < 0.0 if LOW_IS_GOOD.has(stat) else change > 0.0


## "+12%", "-8", "+0,6 m": an attribute with its sign, or a total without it.
static func amount(stat: StatModifierData.Stat, value: float, signed: bool = true) -> String:
	var shown: float = -value if INVERTED.has(stat) else value
	var text: String
	if not FLAT.has(stat):
		var percent: float = absf(shown) * 100.0
		text = "%s%%" % (number(percent) if percent < 1.0 else str(roundi(percent)))
	elif stat == StatModifierData.Stat.AURA_RADIUS:
		text = "%s m" % number(absf(shown))
	else:
		text = str(roundi(absf(shown)))
	if shown < 0.0:
		return "-" + text
	return "+" + text if signed else text


## One decimal at most, with the comma of the language.
static func number(value: float) -> String:
	var text: String = str(roundi(value)) if is_equal_approx(value, roundf(value)) else "%.1f" % value
	return text.replace(".", ",") if TranslationServer.get_locale().begins_with("pt") else text


## How many units, not a share of something.
const COUNTS: Array[StatModifierData.Stat] = [
	StatModifierData.Stat.TRIBE_FORCE, StatModifierData.Stat.FUSION_COUNT, StatModifierData.Stat.FUSION_MAX_LEVEL,
	StatModifierData.Stat.DODGE_HEAL, StatModifierData.Stat.GATHERERS, StatModifierData.Stat.PATCHWORK_ROOM, StatModifierData.Stat.CHIME_MARKS]
## Rules that are simply on.
const SWITCHES: Array[StatModifierData.Stat] = [StatModifierData.Stat.FUSE_ALWAYS, StatModifierData.Stat.SWAP_DAMAGE_CREW]


## The number of a card, always with its sign: "+12%", "-1", "+0,1 s". Empty for a rule that is
## simply on.
static func big_number(stat: StatModifierData.Stat, value: float) -> String:
	if SWITCHES.has(stat):
		return ""
	if ATTRIBUTES.has(stat):
		return amount(stat, value)
	var text: String
	if COUNTS.has(stat):
		text = RuleText.number(absf(value))
	elif stat == StatModifierData.Stat.DODGE_WINDOW:
		text = "%s s" % RuleText.number(absf(value))
	else:
		text = "%s%%" % RuleText.number(absf(value) * 100.0)
	return ("-" if value < 0.0 else "+") + text


static var _icons: Dictionary[StatModifierData.Stat, Texture2D] = {}


## The picture of an attribute is the one of its level card.
static func icon_of(stat: StatModifierData.Stat) -> Texture2D:
	if _icons.is_empty():
		var levels: LevelUpConfig = load("res://data/level_up_config.tres") as LevelUpConfig
		for boon: BoonData in levels.attributes:
			_icons[boon.modifiers_per_level[0].stat] = boon.icon
	return _icons.get(stat, null)


## The few words after the number of a card: "de ritmo".
static func short_words(stat: StatModifierData.Stat) -> String:
	return RuleText.fill(StringName("SHORT_%s" % _id(stat)), CROWD)


## The name of an attribute in one or two words, for the small plates of the shop.
static func tag_of(stat: StatModifierData.Stat) -> String:
	return TranslationServer.translate(StringName("TAG_%s" % _id(stat)))


static func line(modifier: StatModifierData, scale: float = 1.0) -> String:
	var value: float = modifier.value * scale
	if ATTRIBUTES.has(modifier.stat):
		return "%s %s" % [amount(modifier.stat, value), name_of(modifier.stat)]
	return RuleText.fill(rule_key(modifier.stat, value), CROWD, {&"v": value})


## The sentence of a stat that is not an attribute.
static func rule_key(stat: StatModifierData.Stat, value: float) -> StringName:
	return StringName("RULE_%s" % (_id(stat) + ("_LESS" if value < 0.0 else "")))


## An attribute explained in one sentence with its value now: "Ritmo +20%: suas armas atacam 20%
## mais rápido." [param base] is what the flat ones start from.
static func explain(stat: StatModifierData.Stat, value: float, base: float = 0.0) -> String:
	var less: bool = not FLAT.has(stat) and value < 0.0 and stat != StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN and stat != StatModifierData.Stat.ABILITY_COOLDOWN
	if (stat == StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN or stat == StatModifierData.Stat.ABILITY_COOLDOWN) and value > 0.0:
		less = true
	var key: StringName = StringName("EXPLAIN_%s" % (_id(stat) + ("_LESS" if less else "")))
	var total: float = base + value if FLAT.has(stat) else value
	var shown: float = roundf(total) if FLAT.has(stat) and stat != StatModifierData.Stat.AURA_RADIUS else (snappedf(total, 0.1) if FLAT.has(stat) else snappedf(total, 0.01))
	return "%s %s: %s" % [name_of(stat), text_of(stat, value, base), RuleText.fill(key, CROWD, {&"v": shown})]


## The value of an attribute as the panels show it.
static func text_of(stat: StatModifierData.Stat, value: float, base: float = 0.0) -> String:
	if FLAT.has(stat):
		return amount(stat, base + value, false)
	return amount(stat, value) if not is_zero_approx(value) else "0%"


## The lines of an item in the colours of what helps and what costs (BBCode).
static func rich_lines(modifiers: Array[StatModifierData], scale: float = 1.0) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for modifier: StatModifierData in modifiers:
		if modifier != null:
			out.append(paint(line(modifier, scale), UiStyle.MOSS if is_good(modifier.stat, modifier.value) else UiStyle.RED))
	return out


static func paint(text: String, color: Color) -> String:
	return "[color=#%s]%s[/color]" % [color.to_html(false), text]


static func _id(stat: StatModifierData.Stat) -> String:
	return StatModifierData.Stat.find_key(stat) as String
