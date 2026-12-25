class_name StatsPanel
extends PanelContainer
## The attributes of the run in three columns. With an offer selected each line also shows
## what it becomes: green when it gets better, red when it gets worse.

## Rows per column: the Guardian, its weapons, the horde and the Oferenda.
const COLUMNS: Array[Array] = [
	[StatModifierData.Stat.GUARDIAN_MAX_HP, StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, StatModifierData.Stat.WAVE_HEAL,
		StatModifierData.Stat.GUARDIAN_SPEED, StatModifierData.Stat.AURA_RADIUS, StatModifierData.Stat.ABILITY_COOLDOWN,
		StatModifierData.Stat.LUZ_GAIN, StatModifierData.Stat.SHOP_PRICE],
	[StatModifierData.Stat.WEAPON_DAMAGE, StatModifierData.Stat.WEAPON_SPEED, StatModifierData.Stat.WEAPON_RANGE,
		StatModifierData.Stat.WEAPON_CRIT, StatModifierData.Stat.WEAPON_REPEAT, StatModifierData.Stat.FIRE_DAMAGE,
		StatModifierData.Stat.CONTROL_DURATION, StatModifierData.Stat.CONTROLLED_DAMAGE],
	[StatModifierData.Stat.ALLY_CAP, StatModifierData.Stat.ALLY_DAMAGE, StatModifierData.Stat.ALLY_HP,
		StatModifierData.Stat.ALLY_ATTACK_SPEED, StatModifierData.Stat.VETERAN_POWER, StatModifierData.Stat.OFFERING_POWER,
		StatModifierData.Stat.OFFERING_COST, StatModifierData.Stat.ENEMY_COUNT]]
const FONT_SIZE: int = 23
const COLUMN_WIDTH: float = 338.0

## What the flat stats start from (hp of the guardian, limit of the horde...): Main fills it.
var bases: Dictionary = {}

var _values: Dictionary[StatModifierData.Stat, RichTextLabel] = {}
var _families: RichTextLabel
var _names: Dictionary[StatModifierData.Stat, Label] = {}


func _ready() -> void:
	add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.EDGE, Fabric.FELT, 0.0, 26.0))
	var page: VBoxContainer = UiStyle.column(10, BoxContainer.ALIGNMENT_BEGIN)
	add_child(page)
	var row: HBoxContainer = UiStyle.row(26)
	page.add_child(row)
	_families = UiStyle.rich(FONT_SIZE)
	_families.name = "Families"
	page.add_child(_families)
	for stats: Array in COLUMNS:
		var column: VBoxContainer = UiStyle.column(3, BoxContainer.ALIGNMENT_BEGIN)
		column.custom_minimum_size = Vector2(COLUMN_WIDTH, 0.0)
		row.add_child(column)
		for item: Variant in stats:
			var stat: StatModifierData.Stat = item as StatModifierData.Stat
			var line: HBoxContainer = UiStyle.row(6, BoxContainer.ALIGNMENT_BEGIN)
			column.add_child(line)
			var words: Label = UiStyle.label("", FONT_SIZE, UiStyle.MUTED)
			words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			words.clip_text = true
			line.add_child(words)
			var value: RichTextLabel = UiStyle.rich(FONT_SIZE)
			value.autowrap_mode = TextServer.AUTOWRAP_OFF
			value.custom_minimum_size = Vector2(64.0, 0.0)
			value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			line.add_child(value)
			_names[stat] = words
			_values[stat] = value


## Shows the stats now, or before and after taking [param offer].
func show_stats(offer: ShopOffer = null, build: RunBuild = null) -> void:
	var stats: StatModifiers = GameState.stats
	var alone: bool = build != null and build.no_allies
	for stat: StatModifierData.Stat in _values:
		var now: float = stats.lasting(stat)
		var then: float = now
		if offer != null and offer.stat_source() != &"":
			then = stats.value_with(stat, offer.stat_source(), offer.stat_modifiers(build), offer.stat_scale(build))
		_write(stat, now, then)
		(_names[stat].get_parent() as Control).visible = not (alone and StatModifierData.HORDE_STATS.has(stat))


## The families of weapons: how many different ones of each are in hand and, for the weapon
## selected, what two and three of them give.
func show_families(build: RunBuild, chosen: WeaponOffer = null) -> void:
	var counts: PackedStringArray = PackedStringArray()
	var gains: PackedStringArray = PackedStringArray()
	for family: WeaponFamilyData in WeaponFamilies.SET.families:
		var now: int = WeaponFamilies.kinds(build, family.id)
		var mine: bool = chosen != null and chosen.weapon.family == family.id
		var then: int = WeaponFamilies.kinds(build, family.id, chosen.weapon) if mine and (build == null or build.has_weapon_room()) else now
		var text: String = "%s %s/%d" % [tr(family.name_key), str(now) if then == now else "%d → %d" % [now, then], WeaponFamilyData.TOP]
		counts.append(StatText.paint(text, family.color if now > 0 or mine else UiStyle.MUTED))
		if not mine:
			continue
		for count: int in [2, 3]:
			var parts: PackedStringArray = PackedStringArray()
			for modifier: StatModifierData in family.modifiers_for(count):
				if not (build != null and build.no_allies and StatModifierData.HORDE_STATS.has(modifier.stat)):
					parts.append(StatText.line(modifier))
			gains.append(StatText.paint("%s %s" % [tr(&"FAMILY_WITH") % count, ", ".join(parts)], UiStyle.GOLD if mini(then, WeaponFamilyData.TOP) == count else UiStyle.MUTED))
	if gains.is_empty():
		gains.append(StatText.paint(tr(&"FAMILY_RULE"), UiStyle.MUTED))
	_families.text = "%s\n%s" % ["   ".join(counts), "\n".join(gains)]


func _write(stat: StatModifierData.Stat, now: float, then: float) -> void:
	_names[stat].text = StatText.name_of(stat)
	var text: String = StatText.paint(text_of(stat, now), UiStyle.BONE if is_zero_approx(now) else _tint(stat, now))
	var changes: bool = not is_equal_approx(now, then)
	if changes:
		text = "%s → %s" % [text, StatText.paint(text_of(stat, then), UiStyle.MOSS if StatText.is_good(stat, then - now) else UiStyle.RED)]
	_names[stat].add_theme_color_override(&"font_color", UiStyle.BONE if changes else UiStyle.MUTED)
	_values[stat].text = text


func _tint(stat: StatModifierData.Stat, value: float) -> Color:
	return UiStyle.MOSS if StatText.is_good(stat, value) else UiStyle.RED


func text_of(stat: StatModifierData.Stat, value: float) -> String:
	if bases.has(stat):
		return StatText.amount(stat, (bases[stat] as float) + value, false)
	return StatText.amount(stat, value) if not is_zero_approx(value) else "0%"


## The text of a line, without colours (tests).
func line_text(stat: StatModifierData.Stat) -> String:
	return _values[stat].get_parsed_text()
