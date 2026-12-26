class_name StatsGrid
extends GridContainer
## The 14 attributes on small plates of felt (StatsSheet), a name and its value each: now or, with
## an offer, before and after (green when it gets better, red when it gets worse).

signal stat_pressed(stat: StatModifierData.Stat)

var cell: Vector2 = Vector2(272.0, 58.0)
var font_size: int = 27
## What the flat stats start from (hp of the guardian, limit of the horde...).
var bases: Dictionary = {}
## Where a flat stat stops for this sock.
var limits: Dictionary = {}
var main_stats: Array[StatModifierData.Stat] = []
## Attributes that the offer changes.
var changed: Array[StatModifierData.Stat] = []

var _cells: Dictionary[StatModifierData.Stat, Button] = {}
var _values: Dictionary[StatModifierData.Stat, RichTextLabel] = {}
var _names: Dictionary[StatModifierData.Stat, Label] = {}


static func make(plate: Vector2, font: int, across: int) -> StatsGrid:
	var grid: StatsGrid = StatsGrid.new()
	grid.cell = plate
	grid.font_size = font
	grid.columns = across
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 8)
	for stat: StatModifierData.Stat in StatText.ATTRIBUTES:
		grid.add_child(grid._cell(stat))
	return grid


func _cell(stat: StatModifierData.Stat) -> Button:
	var button: Button = UiStyle.button("", font_size, cell)
	button.name = "Stat_%s" % (StatModifierData.Stat.find_key(stat) as String)
	Fabric.plate_button(button)
	button.pressed.connect(stat_pressed.emit.bind(stat))
	var line: HBoxContainer = UiStyle.row(6, BoxContainer.ALIGNMENT_BEGIN)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	button.add_child(line)
	var words: Label = UiStyle.label("", font_size, Fabric.CREAM)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.clip_text = true
	line.add_child(words)
	var value: RichTextLabel = UiStyle.rich(font_size)
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_child(value)
	_names[stat] = words
	_values[stat] = value
	_cells[stat] = button
	return button


## Shows the attributes now, or before and after taking [param offer]. [param only_main] = the
## four of the sock.
func show_stats(offer: ShopOffer, build: RunBuild, only_main: bool) -> void:
	var stats: StatModifiers = GameState.stats
	var alone: bool = build != null and build.no_allies
	changed.clear()
	for stat: StatModifierData.Stat in _values:
		var now: float = within(stat, stats.lasting(stat))
		var then: float = within(stat, value_after(stat, offer, build))
		var fits: bool = not (alone and StatModifierData.HORDE_STATS.has(stat))
		if fits and not is_equal_approx(now, then):
			changed.append(stat)
		_write(stat, now, then)
		_cells[stat].visible = fits and (not only_main or main_stats.is_empty() or main_stats.has(stat))


## The attribute with [param offer] bought.
static func value_after(stat: StatModifierData.Stat, offer: ShopOffer, build: RunBuild) -> float:
	if offer == null or offer.stat_source() == &"":
		return GameState.stats.lasting(stat)
	return GameState.stats.value_with(stat, offer.stat_source(), offer.stat_modifiers(build), offer.stat_scale(build)) \
		+ (offer.defect.value_of(stat) if offer.defect != null else 0.0)


## A bonus above the limit of the sock is not worth anything: what is shown is what the run has.
static func limited(stat: StatModifierData.Stat, value: float, from: Dictionary, most: Dictionary) -> float:
	return minf(value, (most[stat] as float) - (from.get(stat, 0.0) as float)) if most.has(stat) else value


func within(stat: StatModifierData.Stat, value: float) -> float:
	return limited(stat, value, bases, limits)


func mark(stat: int) -> void:
	for other: StatModifierData.Stat in _cells:
		Fabric.plate_button(_cells[other], other as int == stat)


func button_of(stat: StatModifierData.Stat) -> Button:
	return _cells[stat]


func _write(stat: StatModifierData.Stat, now: float, then: float) -> void:
	var text: String = StatText.paint(text_of(stat, now), UiStyle.BONE if is_zero_approx(now) else _tint(stat, now))
	var changes: bool = not is_equal_approx(now, then)
	if changes:
		text = "%s › %s" % [text, StatText.paint(text_of(stat, then), UiStyle.MOSS if StatText.is_good(stat, then - now) else UiStyle.RED)]
	_names[stat].text = StatText.name_of(stat)
	_values[stat].text = text
	# The longest names give way to the number, never the other way round.
	var room: float = cell.x - 30.0 - Fabric.width_of(Fabric.plain_text(text), font_size)
	_names[stat].add_theme_font_size_override(&"font_size", Fabric.font_size_for(_names[stat].text, font_size, room))


func _tint(stat: StatModifierData.Stat, value: float) -> Color:
	return UiStyle.MOSS if StatText.is_good(stat, value) else UiStyle.RED


func text_of(stat: StatModifierData.Stat, value: float) -> String:
	return StatText.text_of(stat, value, bases.get(stat, 0.0) as float)


func explanation(stat: StatModifierData.Stat) -> String:
	return StatText.explain(stat, within(stat, GameState.stats.lasting(stat)), bases.get(stat, 0.0) as float)


## The value of a plate, without colours.
func line_text(stat: StatModifierData.Stat) -> String:
	return _values[stat].get_parsed_text()


func shown() -> Array[StatModifierData.Stat]:
	var out: Array[StatModifierData.Stat] = []
	for stat: StatModifierData.Stat in _cells:
		if _cells[stat].visible:
			out.append(stat)
	return out
