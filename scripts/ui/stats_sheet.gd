class_name StatsSheet
extends Control
## The 14 attributes over the shop, large: a tap on one explains it in a sentence. Below them, the
## families of weapons in hand. Esc, B or the button closes it.

const CELL: Vector2 = Vector2(436.0, 62.0)
const FONT_SIZE: int = 29
const ABOUT_ROOM: Vector2 = Vector2(1330.0, 74.0)
const FAMILY_ROOM: Vector2 = Vector2(1330.0, 74.0)

var grid: StatsGrid
## The one that is explained, or -1.
var explained: int = -1

var _about: Label
var _families: RichTextLabel
var _back: Button
var _return_to: Control


func _init() -> void:
	name = "StatsSheet"
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiStyle.dim())
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD, Fabric.FELT, 0.0, 28.0))
	var box: FitBox = UiStyle.fit(panel, 14.0)
	box.name = "SheetFit"
	box.grow = ShopScreen.GROW
	add_child(box)
	var page: VBoxContainer = UiStyle.column(10)
	panel.add_child(page)
	var head: HBoxContainer = UiStyle.row(20)
	page.add_child(head)
	var title: Label = UiStyle.heading_key(&"STATS_TITLE", 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_back = Fabric.sewing_button(UiStyle.button_key(&"LEGENDS_BACK", 29, Vector2(250.0, 64.0), &"ui_back"))
	_back.name = "CloseStats"
	_back.pressed.connect(close_sheet)
	head.add_child(_back)
	grid = StatsGrid.make(CELL, FONT_SIZE, 3)
	grid.name = "All"
	grid.stat_pressed.connect(press_stat)
	page.add_child(grid)
	_about = UiStyle.label("", 28, UiStyle.BONE)
	_about.name = "About"
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.custom_minimum_size = ABOUT_ROOM
	_about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page.add_child(_about)
	_families = UiStyle.rich(26)
	_families.name = "AllFamilies"
	_families.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_families.custom_minimum_size = FAMILY_ROOM
	page.add_child(_families)


func open_sheet(offer: ShopOffer, build: RunBuild) -> void:
	_return_to = get_viewport().gui_get_focus_owner()
	visible = true
	explained = -1
	grid.mark(-1)
	show_stats(offer, build)
	UiStyle.focus(_back)


func close_sheet() -> void:
	if not visible:
		return
	visible = false
	if _return_to != null and is_instance_valid(_return_to) and _return_to.is_visible_in_tree():
		UiStyle.focus(_return_to)


func show_stats(offer: ShopOffer, build: RunBuild) -> void:
	grid.show_stats(offer, build, false)
	_explain()


## The sentence of an attribute, with its value now.
func press_stat(stat: StatModifierData.Stat) -> void:
	explained = stat
	grid.mark(stat)
	_explain()
	if visible:
		UiStyle.focus(grid.button_of(stat))


func _explain() -> void:
	Fabric.fill_label(_about, explanation() if explained >= 0 else tr(&"STATS_TAP"), 28, 20, ABOUT_ROOM)
	_about.add_theme_color_override(&"font_color", UiStyle.BONE if explained >= 0 else UiStyle.MUTED)


func explanation() -> String:
	return grid.explanation(explained as StatModifierData.Stat) if explained >= 0 else ""


## Every family with how many of its weapons are in hand.
func show_families(build: RunBuild, chosen: WeaponOffer) -> void:
	var counts: PackedStringArray = PackedStringArray()
	var rule: String = StatText.paint(tr(&"FAMILY_RULE"), UiStyle.MUTED)
	for family: WeaponFamilyData in WeaponFamilies.SET.families:
		counts.append(StatsPanel.count_text(build, family, chosen))
		if chosen != null and chosen.weapon.family == family.id:
			rule = "    ".join(StatsPanel.gains(build, family, chosen))
	Fabric.fill_rich(_families, "%s\n%s" % ["    ".join(counts), rule], 26, 18, FAMILY_ROOM)


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_sheet()
