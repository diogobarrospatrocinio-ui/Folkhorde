class_name StatsPanel
extends PanelContainer
## The attributes in sight in the shop: only the four most useful for the sock of the run, large.
## A tap on one of them, or on the button, opens the sheet with the 14 (StatsSheet). For a weapon,
## a line tells what its family gives.

const CELL: Vector2 = Vector2(255.0, 54.0)
const FONT_SIZE: int = 27
const WIDTH: float = 578.0
const FAMILY_ROOM: Vector2 = Vector2(520.0, 66.0)

## Main fills these three.
var bases: Dictionary = {}
var limits: Dictionary = {}
var main_stats: Array[StatModifierData.Stat] = []
## The sheet over the shop (null outside of it).
var sheet: StatsSheet

var _grid: StatsGrid
var _more: Button
var _families: RichTextLabel
var _offer: ShopOffer
var _build: RunBuild


func _ready() -> void:
	add_theme_stylebox_override(&"panel", Fabric.panel(Fabric.THREAD, Fabric.FELT, 0.0, 28.0))
	custom_minimum_size = Vector2(WIDTH, 0.0)
	var page: VBoxContainer = UiStyle.column(8, BoxContainer.ALIGNMENT_BEGIN)
	add_child(page)
	_grid = StatsGrid.make(CELL, FONT_SIZE, 2)
	_grid.name = "Near"
	_grid.stat_pressed.connect(press_stat)
	page.add_child(_grid)
	_more = Fabric.sewing_button(UiStyle.button("", 25, Vector2(WIDTH - 58.0, 54.0)), 20.0)
	_more.name = "MoreStats"
	_more.pressed.connect(press_more)
	page.add_child(_more)
	_families = UiStyle.rich(24)
	_families.name = "Families"
	_families.custom_minimum_size = FAMILY_ROOM
	page.add_child(_families)


## Opens the 14 attributes.
func press_more() -> void:
	if sheet != null:
		sheet.open_sheet(_offer, _build)


func press_stat(stat: StatModifierData.Stat) -> void:
	press_more()
	if sheet != null:
		sheet.press_stat(stat)


## Shows the attributes now, or before and after taking [param offer].
func show_stats(offer: ShopOffer = null, build: RunBuild = null) -> void:
	_offer = offer
	_build = build
	for grid: StatsGrid in [_grid, sheet.grid if sheet != null else null] as Array[StatsGrid]:
		if grid != null:
			grid.bases = bases
			grid.limits = limits
			grid.main_stats = main_stats
	_grid.show_stats(offer, build, true)
	var more: int = 0
	for stat: StatModifierData.Stat in _grid.changed:
		more += 0 if main_stats.is_empty() or main_stats.has(stat) else 1
	_more.text = tr(&"STATS_MORE") if more == 0 else tr(&"STATS_MORE_CHANGE") % more
	if sheet != null and sheet.visible:
		sheet.show_stats(offer, build)


## The family of the weapon selected: how many of it are in hand and what two and three give.
func show_families(build: RunBuild, chosen: WeaponOffer = null) -> void:
	Fabric.fill_rich(_families, family_text(build, chosen), 25, 18, FAMILY_ROOM)
	if sheet != null:
		sheet.show_families(build, chosen)


static func family_text(build: RunBuild, chosen: WeaponOffer) -> String:
	if chosen == null:
		return StatText.paint(TranslationServer.translate(&"FAMILY_RULE"), UiStyle.MUTED)
	var family: WeaponFamilyData = WeaponFamilies.SET.find(chosen.weapon.family)
	if family == null:
		return ""
	# Only the next prize: the sheet has both.
	return "%s\n%s" % [count_text(build, family, chosen), gains(build, family, chosen)[1 if _then(build, family, chosen) > 2 else 0]]


## "Alfaiataria 1 → 2/3".
static func count_text(build: RunBuild, family: WeaponFamilyData, chosen: WeaponOffer) -> String:
	var now: int = WeaponFamilies.kinds(build, family.id)
	var mine: bool = chosen != null and chosen.weapon.family == family.id
	var then: int = _then(build, family, chosen) if mine else now
	var text: String = "%s %s/%d" % [TranslationServer.translate(family.name_key), str(now) if then == now else "%d → %d" % [now, then], WeaponFamilyData.TOP]
	return StatText.paint(text, family.color if now > 0 or mine else UiStyle.MUTED)


## What two and three weapons of the family give, the one reached now in gold.
static func gains(build: RunBuild, family: WeaponFamilyData, chosen: WeaponOffer) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for count: int in [2, 3]:
		var parts: PackedStringArray = PackedStringArray()
		for modifier: StatModifierData in family.modifiers_for(count):
			if not (build != null and build.no_allies and StatModifierData.HORDE_STATS.has(modifier.stat)):
				parts.append(StatText.line(modifier))
		out.append(StatText.paint("%s %s" % [TranslationServer.translate(&"FAMILY_WITH") % count, ", ".join(parts)],
			UiStyle.GOLD if mini(_then(build, family, chosen), WeaponFamilyData.TOP) == count else UiStyle.MUTED))
	return out


static func _then(build: RunBuild, family: WeaponFamilyData, chosen: WeaponOffer) -> int:
	return WeaponFamilies.kinds(build, family.id, chosen.weapon if chosen != null and (build == null or build.has_weapon_room()) else null)


## The value of a line, without colours (tests).
func line_text(stat: StatModifierData.Stat) -> String:
	return _grid.line_text(stat)


## What is in sight now (tests).
func shown() -> Array[StatModifierData.Stat]:
	return _grid.shown()
