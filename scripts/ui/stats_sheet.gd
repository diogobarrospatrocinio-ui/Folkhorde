class_name StatsSheet
extends Control
## "Ver tudo", over the shop: the whole text of what is selected (an offer, a weapon in hand or an
## Achado, which is sold here), the 14 attributes, all the Achados, the bonus of the families of
## weapons and what the colours of the styles mean. A touch on an attribute explains it. Esc, B or
## the button closes it.

signal sell_pressed(relic: RelicData)
signal closed()

const PAGE: Vector2 = Vector2(1688.0, 780.0)
const EDGE: float = 30.0
const TOP_HEIGHT: float = 214.0
const ABOUT_SIZE: Vector2 = Vector2(1100.0, 118.0)
const CELL: Vector2 = Vector2(392.0, 60.0)
const FONT_SIZE: int = 26
const RIGHT: float = 862.0
const RIGHT_WIDTH: float = PAGE.x - EDGE - RIGHT
const FIND_SIZE: Vector2 = Vector2(88.0, 88.0)
const SMALL: int = 24
const LINE: float = 30.0
const FINDS_LEFT: float = 130.0
const FAMILY_LEFT: float = 200.0

var grid: StatsGrid
## The attribute that is explained, or -1.
var explained: int = -1
## The Achado that was touched here (it can be sold), or null.
var relic: RelicData
var config: ShopConfig

var _icon_box: Control
var _title: Label
var _kind: HBoxContainer
var _about: RichTextLabel
var _sell: Button
var _finds_box: HBoxContainer
var _finds_title: Label
var _families: Array[RichTextLabel] = []
var _styles: GridContainer
var _back: Button
var _return_to: String = ""
var _offer: ShopOffer
var _weapon: OwnedWeapon
var _build: RunBuild
var _sell_price: Callable = func(_r: RelicData) -> int: return 0


func _init() -> void:
	name = "StatsSheet"
	visible = false


func setup(shop: ShopSystem) -> void:
	config = shop.config
	_sell_price = shop.relic_sell_price


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(Fabric.night())
	var page: Control = Control.new()
	page.name = "Page"
	page.custom_minimum_size = PAGE
	var box: FitBox = UiStyle.fit(page, 0.0)
	box.name = "SheetFit"
	box.grow = ShopScreen.GROW
	add_child(box)
	_build_top(page)
	grid = StatsGrid.make(CELL, FONT_SIZE, 2)
	grid.name = "All"
	grid.stat_pressed.connect(press_stat)
	grid.add_theme_constant_override(&"v_separation", 7)
	page.add_child(grid)
	grid.position = Vector2(EDGE, EDGE + TOP_HEIGHT + 20.0)
	_build_right(page)


func _build_top(page: Control) -> void:
	var panel: Panel = Panel.new()
	panel.name = "Item"
	panel.add_theme_stylebox_override(&"panel", Fabric.quiet_panel())
	Fabric.put(page, panel, Rect2(EDGE, 16.0, PAGE.x - EDGE * 2.0, TOP_HEIGHT))
	_icon_box = Control.new()
	_icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(panel, _icon_box, Rect2(26.0, 26.0, 120.0, 120.0))
	_title = UiStyle.label("", 36, UiStyle.GOLD)
	_title.name = "Title"
	Fabric.put(panel, _title, Rect2(170.0, 18.0, 620.0, 44.0))
	_kind = UiStyle.row(10, BoxContainer.ALIGNMENT_END)
	_kind.name = "Kind"
	Fabric.put(panel, _kind, Rect2(800.0, 24.0, 470.0, 34.0))
	_about = UiStyle.rich(28)
	_about.name = "About"
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Fabric.put(panel, _about, Rect2(Vector2(170.0, 72.0), Vector2(ABOUT_SIZE.x, 0.0)))
	_back = Fabric.cloth_button(UiStyle.button_key(&"LEGENDS_BACK", 30, Vector2.ZERO, &"ui_back"))
	_back.name = "CloseStats"
	_back.pressed.connect(close_sheet)
	Fabric.put(panel, _back, Rect2(PAGE.x - EDGE * 2.0 - 310.0, 16.0, 290.0, 88.0))
	_sell = Fabric.cloth_button(UiStyle.button("", 28, Vector2.ZERO, &""))
	_sell.name = "SellFind"
	_sell.pressed.connect(func() -> void: sell_pressed.emit(relic))
	Fabric.put(panel, _sell, Rect2(PAGE.x - EDGE * 2.0 - 310.0, 114.0, 290.0, 88.0))


func _build_right(page: Control) -> void:
	var top: float = EDGE + TOP_HEIGHT + 14.0
	_finds_title = _heading(page, top + 28.0, &"SHOP_FINDS")
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = "AllFinds"
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	Fabric.put(page, scroll, Rect2(RIGHT + FINDS_LEFT, top, RIGHT_WIDTH - FINDS_LEFT, FIND_SIZE.y + 12.0))
	_finds_box = UiStyle.row(0, BoxContainer.ALIGNMENT_BEGIN)
	scroll.add_child(_finds_box)
	top += FIND_SIZE.y + 14.0
	_heading(page, top, &"SHOP_FAMILIES")
	top += 34.0
	for k: int in WeaponFamilies.SET.families.size() * 3:
		# The name with how many are in hand; at its right, what two and three of them give.
		var line: RichTextLabel = UiStyle.rich(SMALL)
		line.name = "Family%d" % (k + 1)
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
		var left: float = 0.0 if k % 3 == 0 else FAMILY_LEFT
		Fabric.put(page, line, Rect2(RIGHT + left, top + LINE * (floorf(float(k) / 3.0) * 2.0 + (1.0 if k % 3 == 2 else 0.0)), RIGHT_WIDTH - left, LINE))
		_families.append(line)
	top += LINE * 2.0 * float(WeaponFamilies.SET.families.size()) + 8.0
	_heading(page, top, &"SHOP_STYLES")
	_styles = GridContainer.new()
	_styles.name = "Styles"
	_styles.columns = 2
	_styles.add_theme_constant_override(&"h_separation", 12)
	_styles.add_theme_constant_override(&"v_separation", 0)
	Fabric.put(page, _styles, Rect2(RIGHT, top + 34.0, RIGHT_WIDTH, 100.0))


func _heading(page: Control, top: float, key: StringName) -> Label:
	var out: Label = UiStyle.label_key(key, 26, UiStyle.GOLD)
	Fabric.put(page, out, Rect2(RIGHT, top, RIGHT_WIDTH, 32.0))
	return out


# ---------------------------------------------------------------------------

func open_sheet(offer: ShopOffer, build: RunBuild, weapon: OwnedWeapon = null, find: RelicData = null) -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	_return_to = String(focused.name) if focused != null else ""
	visible = true
	explained = -1
	relic = find
	_weapon = weapon
	grid.mark(-1)
	show_stats(offer, build)
	UiStyle.focus(_back)


func close_sheet() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Name of what was selected before it opened (the shop selects it again).
func return_to() -> String:
	return _return_to


func show_stats(offer: ShopOffer, build: RunBuild) -> void:
	_offer = offer
	_build = build
	if relic != null and (build == null or not build.has_relic(relic.id)):
		relic = null
	grid.show_stats(offer, build, false)
	_fill_finds()
	_fill_families()
	_fill_styles()
	_explain()


## The sentence of an attribute, with its value now.
func press_stat(stat: StatModifierData.Stat) -> void:
	explained = stat
	grid.mark(stat)
	_explain()
	if visible:
		UiStyle.focus(grid.button_of(stat))


func press_find(what: RelicData) -> void:
	explained = -1
	grid.mark(-1)
	relic = what
	_weapon = null
	_explain()


## The top panel: the attribute that was touched, or the whole text of what is selected.
func _explain() -> void:
	ShopScreen._clear(_icon_box)
	ShopScreen._clear(_kind)
	_sell.visible = false
	if explained >= 0:
		var stat: StatModifierData.Stat = explained as StatModifierData.Stat
		_write(StatText.name_of(stat), explanation())
		_picture(StatText.icon_of(stat), Fabric.THREAD, 0)
	elif relic != null:
		_write(tr(relic.name_key), RelicOffer.describe(relic, _build.relic_count(relic.id)))
		_picture(relic.icon, config.rarity_color(relic.rarity), relic.rarity)
		_about_kind(tr(StringName("RARITY_%d" % relic.rarity)), relic.paths)
		_sell.visible = true
		Fabric.sell_on(_sell, (_sell_price.call(relic) as int), 28)
	elif _weapon != null:
		var lines: String = WeaponOffer.describe(_weapon.data, _weapon.level, _build != null and _build.no_allies)
		if _weapon.part != null:
			lines += "\n" + StatText.paint("%s: %s" % [tr(_weapon.part.name_key), _weapon.part.rule_text()], UiStyle.GOLD)
		_write(tr(_weapon.data.name_key), lines)
		_picture(_weapon.data.icon, config.rarity_color(_weapon.level - 1), _weapon.level - 1)
		_about_kind(WeaponOffer.kind_of(_weapon.data, _weapon.level), _weapon.data.paths)
	elif _offer != null:
		_write(_offer.title(), _offer.description(_build))
		_picture(_offer.icon(), config.rarity_color(_offer.rarity) if config != null else Fabric.THREAD, _offer.rarity)
		_about_kind(_offer.kind_line(), _offer.paths())
	else:
		_write(tr(&"STATS_TITLE"), tr(&"STATS_TAP"))


func _write(title: String, text: String) -> void:
	_title.add_theme_font_size_override(&"font_size", Fabric.font_size_for(title, 36, _title.size.x))
	_title.text = title
	Fabric.fill_rich(_about, text, 28, SMALL, ABOUT_SIZE)


func _picture(image: Texture2D, color: Color, rank: int) -> void:
	Fabric.put(_icon_box, RewardIcon.picture_of(image, color, rank, 120.0), Rect2(0.0, 0.0, 120.0, 120.0))


## What it is and its styles, each with the dot of its colour.
func _about_kind(kind: String, ids: Array[StringName]) -> void:
	_kind.add_child(UiStyle.label(kind, SMALL, Fabric.THREAD))
	if config == null or config.paths == null:
		return
	for id: StringName in ids:
		var path: PathData = config.paths.find(id)
		if path != null:
			_kind.add_child(ShopScreen._dot(path))


func explanation() -> String:
	return grid.explanation(explained as StatModifierData.Stat) if explained >= 0 else ""


func _fill_finds() -> void:
	ShopScreen._clear(_finds_box)
	var count: int = _build.relics.size() if _build != null else 0
	_finds_title.text = &"SHOP_FINDS" if count > 0 else &"SHOP_NO_FINDS"
	for k: int in range(count - 1, -1, -1):
		var item: RelicData = _build.relics[k]
		var b: Button = item_button(item.icon, config.rarity_color(item.rarity) if config != null else Fabric.THREAD, item.rarity, _build.relic_count(item.id), FIND_SIZE, 70.0)
		b.name = "Find%d" % (k + 1)
		b.pressed.connect(press_find.bind(item))
		_finds_box.add_child(b)


func _fill_families() -> void:
	var chosen: WeaponOffer = _offer as WeaponOffer
	if _weapon != null:
		chosen = WeaponOffer.new(_weapon.data, _weapon.level)
	for k: int in WeaponFamilies.SET.families.size():
		var family: WeaponFamilyData = WeaponFamilies.SET.families[k]
		var gains: PackedStringArray = StatsPanel.gains(_build, family, chosen)
		_family_line(k * 3, StatsPanel.count_text(_build, family, chosen), FAMILY_LEFT - 8.0)
		_family_line(k * 3 + 1, gains[0], RIGHT_WIDTH - FAMILY_LEFT)
		_family_line(k * 3 + 2, gains[1], RIGHT_WIDTH - FAMILY_LEFT)


func _family_line(k: int, text: String, room: float) -> void:
	_families[k].add_theme_font_size_override(&"normal_font_size", Fabric.font_size_for(Fabric.plain_text(text), SMALL, room - 4.0))
	_families[k].text = text


func _fill_styles() -> void:
	ShopScreen._clear(_styles)
	if config == null or config.paths == null:
		return
	for path: PathData in config.paths.paths:
		var line: HBoxContainer = UiStyle.row(8, BoxContainer.ALIGNMENT_BEGIN)
		line.custom_minimum_size = Vector2((RIGHT_WIDTH - 12.0) * 0.5, 0.0)
		line.add_child(ShopScreen._dot(path))
		line.add_child(UiStyle.label("%s: %s" % [tr(path.name_key), tr(path.about_key)], SMALL, path.color.lightened(0.35)))
		_styles.add_child(line)


## An item with its copies, on a place large enough for a finger.
static func item_button(picture: Texture2D, color: Color, rarity: int, copies: int, place: Vector2, side: float) -> Button:
	var b: Button = UiStyle.button("", 24, place)
	for state: StringName in [&"normal", &"disabled", &"pressed", &"hover", &"focus"] as Array[StringName]:
		var box: StyleBoxFlat = UiStyle.flat(Color(1.0, 1.0, 1.0, 0.0 if state == &"normal" or state == &"disabled" else 0.25), 18)
		b.add_theme_stylebox_override(state, box)
	if picture == null:
		return b
	Fabric.put(b, RewardIcon.picture_of(picture, color, rarity, side), Rect2((place - Vector2(side, side)) * 0.5, Vector2(side, side)))
	if copies > 1:
		var tag: Label = UiStyle.label("×%d" % copies, 24, Fabric.CREAM)
		tag.add_theme_constant_override(&"outline_size", 10)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		Fabric.put(b, tag, Rect2(place.x - 60.0, place.y - 34.0, 56.0, 32.0))
	return b


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_sheet()
