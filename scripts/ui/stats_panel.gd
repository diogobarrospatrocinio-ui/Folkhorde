class_name StatsPanel
extends PanelContainer
## The attributes of the run: the four most useful for the sock of the run and, with one tap, the
## 14 of them. A tap on one explains it in a sentence. With an offer selected, the ones it changes
## are shown too, before and after: green when it gets better, red when it gets worse.

const COLUMNS: int = 3
const ROWS: int = 5
const FONT_SIZE: int = 23
const CELL: Vector2 = Vector2(346.0, 40.0)

## What the flat stats start from (hp of the guardian, limit of the horde...): Main fills it.
var bases: Dictionary = {}
## Where a flat stat stops for this sock (the life of the baby one): Main fills it.
var limits: Dictionary = {}
## The four of the sock of the run (GuardianData.main_stats).
var main_stats: Array[StatModifierData.Stat] = []
var open: bool = false
## The one that is explained, or -1.
var explained: int = -1

var _grid: GridContainer
var _cells: Dictionary[StatModifierData.Stat, Button] = {}
var _values: Dictionary[StatModifierData.Stat, RichTextLabel] = {}
var _names: Dictionary[StatModifierData.Stat, Label] = {}
var _gap: Control
var _about: Label
var _more: Button
var _families: RichTextLabel
var _offer: ShopOffer
var _build: RunBuild


func _ready() -> void:
	add_theme_stylebox_override(&"panel", Fabric.panel(Fabric.THREAD, Fabric.FELT, 0.0, 22.0))
	var page: VBoxContainer = UiStyle.column(6, BoxContainer.ALIGNMENT_BEGIN)
	add_child(page)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override(&"h_separation", 14)
	_grid.add_theme_constant_override(&"v_separation", 3)
	page.add_child(_grid)
	# Row by row: the Sock, the weapons, the crew and the powers in three columns.
	var last: Array[StatModifierData.Stat] = StatText.CREW + StatText.POWERS
	for row: int in ROWS:
		for column: Array[StatModifierData.Stat] in [StatText.SOCK, StatText.WEAPONS, last] as Array[Array]:
			if row < column.size():
				_grid.add_child(_cell(column[row]))
			else:
				_gap = Control.new()
				_gap.custom_minimum_size = CELL
				_grid.add_child(_gap)
	var foot: HBoxContainer = UiStyle.row(14, BoxContainer.ALIGNMENT_BEGIN)
	page.add_child(foot)
	_more = Fabric.sewing_button(UiStyle.button("", FONT_SIZE, Vector2(320.0, 50.0)), 26.0)
	_more.name = "MoreStats"
	_more.pressed.connect(press_more)
	foot.add_child(_more)
	_about = UiStyle.label("", FONT_SIZE, UiStyle.BONE)
	_about.name = "About"
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.custom_minimum_size = Vector2(740.0, 62.0)
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(_about)
	_families = UiStyle.rich(FONT_SIZE)
	_families.name = "Families"
	page.add_child(_families)


func _cell(stat: StatModifierData.Stat) -> Button:
	var cell: Button = UiStyle.button("", FONT_SIZE, CELL)
	cell.name = "Stat_%s" % (StatModifierData.Stat.find_key(stat) as String)
	Fabric.plate_button(cell)
	cell.pressed.connect(press_stat.bind(stat))
	var line: HBoxContainer = UiStyle.row(6, BoxContainer.ALIGNMENT_BEGIN)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	cell.add_child(line)
	var words: Label = UiStyle.label("", FONT_SIZE, UiStyle.MUTED)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.clip_text = true
	line.add_child(words)
	var value: RichTextLabel = UiStyle.rich(FONT_SIZE)
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	value.custom_minimum_size = Vector2(64.0, 0.0)
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(value)
	_names[stat] = words
	_values[stat] = value
	_cells[stat] = cell
	return cell


func press_more() -> void:
	open = not open
	show_stats(_offer, _build)


## The sentence of an attribute, with its value now.
func press_stat(stat: StatModifierData.Stat) -> void:
	for other: StatModifierData.Stat in _cells:
		if other == stat or other == explained:
			Fabric.plate_button(_cells[other], other == stat)
	explained = stat
	_explain()


func _explain() -> void:
	_about.text = explanation() if explained >= 0 else tr(&"STATS_TAP")
	_about.add_theme_color_override(&"font_color", UiStyle.BONE if explained >= 0 else UiStyle.MUTED)


func explanation() -> String:
	var stat: StatModifierData.Stat = explained as StatModifierData.Stat
	return StatText.explain(stat, _within(stat, GameState.stats.lasting(stat)), bases.get(stat, 0.0) as float)


## Shows the stats now, or before and after taking [param offer].
func show_stats(offer: ShopOffer = null, build: RunBuild = null) -> void:
	_offer = offer
	_build = build
	var stats: StatModifiers = GameState.stats
	var alone: bool = build != null and build.no_allies
	for stat: StatModifierData.Stat in _values:
		var now: float = stats.lasting(stat)
		var then: float = now
		if offer != null and offer.stat_source() != &"":
			then = stats.value_with(stat, offer.stat_source(), offer.stat_modifiers(build), offer.stat_scale(build))
		now = _within(stat, now)
		then = _within(stat, then)
		_write(stat, now, then)
		var wanted: bool = open or main_stats.is_empty() or main_stats.has(stat) or not is_equal_approx(now, then)
		_cells[stat].visible = wanted and not (alone and StatModifierData.HORDE_STATS.has(stat))
	_gap.visible = open
	# Two by two while only a few are shown.
	_grid.columns = COLUMNS if open or _shown_count() > 4 else 2
	_more.text = tr(&"STATS_LESS") if open else tr(&"STATS_MORE")
	_explain()


## A bonus above the limit of the sock is not worth anything: the panel shows what the run has.
func _within(stat: StatModifierData.Stat, value: float) -> float:
	return minf(value, (limits[stat] as float) - (bases.get(stat, 0.0) as float)) if limits.has(stat) else value


func _shown_count() -> int:
	var count: int = 0
	for stat: StatModifierData.Stat in _cells:
		count += 1 if _cells[stat].visible else 0
	return count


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
	_names[stat].add_theme_color_override(&"font_color", Fabric.CREAM if changes or main_stats.has(stat) else Fabric.THREAD)
	_values[stat].text = text


func _tint(stat: StatModifierData.Stat, value: float) -> Color:
	return UiStyle.MOSS if StatText.is_good(stat, value) else UiStyle.RED


func text_of(stat: StatModifierData.Stat, value: float) -> String:
	return StatText.text_of(stat, value, bases.get(stat, 0.0) as float)


## The text of a line, without colours (tests).
func line_text(stat: StatModifierData.Stat) -> String:
	return _values[stat].get_parsed_text()


## What is on the screen now (tests).
func shown() -> Array[StatModifierData.Stat]:
	var out: Array[StatModifierData.Stat] = []
	for stat: StatModifierData.Stat in _cells:
		if _cells[stat].visible:
			out.append(stat)
	return out
