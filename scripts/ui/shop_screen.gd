class_name ShopScreen
extends CanvasLayer
## Shop between waves. The grumpy piggy bank keeps it and mocks the player on every purchase,
## reroll and empty wallet (VendorConfig).
##
## Two pages with a tab each: the shop and the Mesa de Costura (SewingTable), whose tab glows
## when something can be sewn. The shop has what is for sale; what is selected (its text and the
## four attributes of the sock, before and after; the 14 open over it, StatsSheet); and what the
## sock carries. Touching a card or an item only selects it: the button beside the text buys,
## sells or combines. With the controller, A on a card goes to that button, B comes back and
## LB / RB change the page. "Próxima onda" closes it. Runs while the game is paused.
##
## Everything is drawn for 1380 × 640 and grows to the screen: on a phone of 844 × 390 a text of
## 25 is 15 pixels tall.

signal closed()

const POOR_TINT: Color = Color(1.0, 1.0, 1.0, 0.55)
## How much the page may grow on a computer.
const GROW: float = 1.35
const PAGE_WIDTH: float = 1380.0
const CARD_SIZE: Vector2 = Vector2(264.0, 216.0)
const CARD_GAP: int = 15
const CARD_ICON: float = 78.0
const CARD_TITLE: Vector2 = Vector2(210.0, 58.0)
## Diameter of the dots that say the play style of an item.
const DOT: float = 20.0
const DETAIL_SIZE: Vector2 = Vector2(787.0, 274.0)
const DETAIL_ROOM: Vector2 = Vector2(452.0, 134.0)
const OWNED_ICON: float = 66.0
const OWNED_SIZE: Vector2 = Vector2(76.0, 76.0)
const ACTION_SIZE: Vector2 = Vector2(260.0, 72.0)
const LINE_ROOM: Vector2 = Vector2(420.0, 66.0)

var shop: ShopSystem
var stats_panel: StatsPanel
var stats_sheet: StatsSheet
var table: SewingTable

## What is selected: an offer (its slot) or something in hand.
var selected_slot: int = -1
var selected_weapon: OwnedWeapon
var selected_relic: RelicData

var _portrait: VendorPortrait
var _line: Label
var _last_line: StringName = &""
var _luz: ScrapsPatch
var _shop_tab: Button
var _table_tab: Button
var _tab_glow: TabGlow
var _shop_page: VBoxContainer
var _offers_box: HBoxContainer
var _cards: Array[Button] = []
var _owned_box: HBoxContainer
var _owned: Array[Button] = []
var _detail_title: Label
var _detail_kind: Label
var _detail_paths: HBoxContainer
var _detail_text: RichTextLabel
var _action: Button
var _second: Button
var _note: Label
var _sparks: UiSparks
var _bounce_tween: Tween
var _reroll: Button
var _next: Button


func _init() -> void:
	stats_panel = StatsPanel.new()
	stats_panel.name = "Stats"
	stats_sheet = StatsSheet.new()
	stats_panel.sheet = stats_sheet
	table = SewingTable.new()
	table.name = "SewingTable"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func setup(shop_system: ShopSystem) -> void:
	shop = shop_system
	shop.offers_changed.connect(refresh)


## The Mesa de Costura (without it the tab is not shown: tests of the shop alone).
func setup_table(patchworks: PatchworkSystem) -> void:
	table.setup(patchworks, self)
	patchworks.changed.connect(_refresh_tabs)


func open_screen() -> void:
	visible = true
	table.wave = shop.wave
	table.reset()
	show_page(false)
	_select(0)
	_portrait.config = shop.config.vendor
	var gifts: bool = false
	for offer: ShopOffer in shop.offers:
		gifts = gifts or (offer != null and offer.gift)
	if shop.config.vendor != null:
		say(shop.config.vendor.gift if gifts else shop.config.vendor.greetings)
	UiStyle.focus(_cards[0] if not _cards.is_empty() else _next)
	table.guide.begin()


## The Mesa de Costura (true) or the shop.
func show_page(sewing: bool) -> void:
	sewing = sewing and table.patchworks != null
	_shop_page.visible = not sewing
	table.visible = sewing
	_owned_box.visible = not sewing
	_reroll.visible = not sewing
	table.living_box.visible = sewing
	_refresh_tabs()
	if sewing:
		table.refresh()


func press_tab(sewing: bool) -> void:
	if sewing == table.visible:
		return
	show_page(sewing)
	if sewing:
		UiStyle.focus(table.first_focus())
	else:
		refresh()
		UiStyle.focus(_cards[maxi(selected_slot, 0)] if not _cards.is_empty() else _next)


## The page in use is lit; the tab of the Mesa shines while something can be sewn.
func _refresh_tabs() -> void:
	_table_tab.visible = table.patchworks != null
	if table.patchworks == null:
		return
	var open: bool = table.visible
	_shop_tab.modulate = Color(1.0, 1.0, 1.0, 0.62) if open else Color.WHITE
	_table_tab.modulate = Color.WHITE
	_table_tab.text = "%s  %d" % [tr(&"SEW_TAB"), table.patchworks.threads]
	_tab_glow.lit = not open and table.anything_possible()


## The tab shines now (tests).
func table_calls() -> bool:
	return _tab_glow.lit


func close_screen() -> void:
	if not visible:
		return
	visible = false
	stats_sheet.close_sheet()
	closed.emit()


# ---------------------------------------------------------------------------
# Selection
# ---------------------------------------------------------------------------

func _select(slot: int, weapon: OwnedWeapon = null, relic: RelicData = null) -> void:
	selected_slot = slot
	selected_weapon = weapon
	selected_relic = relic
	refresh()


func selected_offer() -> ShopOffer:
	return shop.offers[selected_slot] if shop != null and selected_slot >= 0 and selected_slot < shop.offers.size() else null


## A card or an item was pressed: it is selected and the controller goes to its button.
func press_card(slot: int) -> void:
	if shop.offers[slot] == null:
		return
	_select(slot)
	if not _action.disabled:
		UiStyle.focus(_action)


func press_weapon(index: int) -> void:
	_select(-1, shop.build.weapons[index])
	UiStyle.focus(_action)


func press_relic(index: int) -> void:
	_select(-1, null, shop.build.relics[index])
	UiStyle.focus(_action)


## Moving with the controller or the keyboard already shows each card.
func _on_card_focus(slot: int) -> void:
	for action: StringName in UiStyle.MOVE_ACTIONS:
		if Input.is_action_pressed(action) and slot != selected_slot and shop.offers[slot] != null:
			_select(slot)
			return


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func refresh() -> void:
	if shop == null or _luz == null:
		return
	_luz.show_amount(GameState.luz)
	var focused: Control = get_viewport().gui_get_focus_owner() if visible else null
	var focus_card: int = _cards.find(focused as Button)
	var focus_owned: int = _owned.find(focused as Button)
	_check_selection()
	_fill_offers()
	_fill_owned()
	_fill_detail()
	stats_panel.show_stats(selected_offer(), shop.build)
	stats_panel.show_families(shop.build, _family_selected())
	_reroll.text = tr(&"SHOP_REROLL") % shop.reroll_cost()
	_reroll.modulate = Color.WHITE if GameState.luz >= shop.reroll_cost() else POOR_TINT
	_refresh_tabs()
	if not visible or table.visible or stats_sheet.visible:
		return
	if focus_card >= 0:
		UiStyle.focus(_cards[mini(focus_card, _cards.size() - 1)])
	elif focus_owned >= 0 and not _owned.is_empty():
		UiStyle.focus(_owned[mini(focus_owned, _owned.size() - 1)])
	elif focused == _action and _action.disabled:
		UiStyle.focus(_next)


## What was selected may be gone: the first offer left takes its place.
func _check_selection() -> void:
	var build: RunBuild = shop.build
	if selected_weapon != null and (build == null or not build.weapons.has(selected_weapon)):
		selected_weapon = null
	if selected_relic != null and (build == null or not build.has_relic(selected_relic.id)):
		selected_relic = null
	if selected_weapon != null or selected_relic != null or selected_offer() != null:
		return
	selected_slot = -1
	for k: int in shop.offers.size():
		if shop.offers[k] != null:
			selected_slot = k
			return


func _fill_offers() -> void:
	_clear(_offers_box)
	_cards.clear()
	for k: int in shop.offers.size():
		var card: Button = _offer_card(shop.offers[k], k)
		_offers_box.add_child(card)
		_cards.append(card)


func _offer_card(offer: ShopOffer, slot: int) -> Button:
	var card: Button = UiStyle.button("", 24, CARD_SIZE)
	card.name = "Offer%d" % (slot + 1)
	if offer == null:
		Fabric.card_button(card, UiStyle.EDGE.darkened(0.35), Fabric.FELT.darkened(0.35))
		card.text = tr(&"SHOP_EMPTY")
		card.disabled = true
		card.focus_mode = Control.FOCUS_NONE
		return card
	var color: Color = shop.rarity_color(offer)
	Fabric.card_button(card, color, Fabric.FELT, slot == selected_slot)
	card.pressed.connect(press_card.bind(slot))
	card.focus_entered.connect(_on_card_focus.bind(slot))
	var box: VBoxContainer = UiStyle.column(2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	card.add_child(box)
	var icon: RewardIcon = RewardIcon.picture_of(offer.icon(), color, offer.rarity, CARD_ICON)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var can_pay: bool = GameState.luz >= offer.price
	var words: Label = UiStyle.label("", 26, UiStyle.BONE)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.custom_minimum_size = CARD_TITLE
	Fabric.fill_label(words, offer.title(), 26, 18, CARD_TITLE)
	box.add_child(words)
	if offer.price == 0:
		var free: Label = UiStyle.label(tr(&"SHOP_FREE_CARD"), 28, UiStyle.GOLD)
		free.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(free)
	else:
		box.add_child(Fabric.price(str(offer.price), 31, UiStyle.GOLD if can_pay else UiStyle.RED))
	if offer.locked:
		var pin: Label = UiStyle.label(tr(&"SHOP_LOCKED"), 22, UiStyle.GOLD)
		pin.position = Vector2(20.0, 14.0)
		card.add_child(pin)
	_add_paths(card, offer.paths())
	return card


## The paths of an item: a dot of each colour at the top right of its card.
func _add_paths(card: Control, ids: Array[StringName]) -> void:
	var set_of: PathSet = shop.config.paths
	if set_of == null:
		return
	var row: HBoxContainer = UiStyle.row(5, BoxContainer.ALIGNMENT_END)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 18)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	card.add_child(row)
	for id: StringName in ids:
		var path: PathData = set_of.find(id)
		if path != null:
			row.add_child(_dot(path))


static func _dot(path: PathData) -> Panel:
	var dot: Panel = Panel.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.custom_minimum_size = Vector2(DOT, DOT)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.add_theme_stylebox_override(&"panel", UiStyle.flat(path.color, int(DOT * 0.5)))
	return dot


## The play styles of what is selected: a dot and its name (the dots of the cards).
func _fill_paths(ids: Array[StringName]) -> void:
	_clear(_detail_paths)
	if shop.config.paths == null:
		return
	for id: StringName in ids:
		var path: PathData = shop.config.paths.find(id)
		if path != null:
			_detail_paths.add_child(_dot(path))
			_detail_paths.add_child(UiStyle.label(tr(path.name_key), 22, path.color.lightened(0.25)))


## Weapons first (with their level and the empty hands), then the relics with their copies.
func _fill_owned() -> void:
	_clear(_owned_box)
	_owned.clear()
	var build: RunBuild = shop.build
	if build == null:
		return
	for k: int in build.weapon_slots:
		if k < build.weapons.size():
			var weapon: OwnedWeapon = build.weapons[k]
			var b: Button = _owned_button(weapon.data.icon, weapon.level - 1, roman(weapon.level), weapon == selected_weapon, build.can_combine(weapon))
			SewingTable.add_part(b, weapon)
			b.name = "Hand%d" % (k + 1)
			b.pressed.connect(press_weapon.bind(k))
		else:
			var empty: Panel = Panel.new()
			empty.custom_minimum_size = OWNED_SIZE
			empty.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.EDGE.darkened(0.2), Fabric.FELT.darkened(0.45), 0.0, 8.0))
			_owned_box.add_child(empty)
	var gap: VSeparator = VSeparator.new()
	gap.custom_minimum_size = Vector2(12.0, 0.0)
	_owned_box.add_child(gap)
	for k: int in build.relics.size():
		var relic: RelicData = build.relics[k]
		var copies: int = build.relic_count(relic.id)
		var b: Button = _owned_button(relic.icon, relic.rarity, "" if copies < 2 else "×%d" % copies, relic == selected_relic, false)
		b.name = "Relic%d" % (k + 1)
		b.pressed.connect(press_relic.bind(k))


func _owned_button(picture: Texture2D, rarity: int, tag: String, picked: bool, shines: bool) -> Button:
	var b: Button = UiStyle.button("", 20, OWNED_SIZE)
	Fabric.card_button(b, UiStyle.GOLD if picked else (UiStyle.MOSS if shines else UiStyle.EDGE), Fabric.FELT, picked)
	var icon: RewardIcon = RewardIcon.picture_of(picture, shop.config.rarity_color(rarity), rarity, OWNED_ICON)
	icon.position = (OWNED_SIZE - Vector2(OWNED_ICON, OWNED_ICON)) * 0.5
	icon.size = Vector2(OWNED_ICON, OWNED_ICON)
	b.add_child(icon)
	if tag != "":
		var words: Label = UiStyle.label(tag, 24, UiStyle.GOLD)
		words.position = Vector2(10.0, 40.0)
		b.add_child(words)
	_owned_box.add_child(b)
	_owned.append(b)
	return b


static func roman(level: int) -> String:
	return ["I", "II", "III", "IV", "V"][clampi(level, 1, 5) - 1]


func _fill_detail() -> void:
	var offer: ShopOffer = selected_offer() if selected_weapon == null and selected_relic == null else null
	_second.visible = false
	_note.text = ""
	_action.disabled = true
	_action.modulate = Color.WHITE
	_action.icon = Fabric.SCRAPS_ICON
	var paths: Array[StringName] = []
	if offer != null:
		_write_detail(offer.title(), offer.kind_line(), offer.description(shop.build))
		paths = offer.paths()
		_action.disabled = false
		_action.text = tr(&"SHOP_FREE") if offer.price == 0 else tr(&"SHOP_BUY") % offer.price
		_action.icon = null if offer.price == 0 else Fabric.SCRAPS_ICON
		_action.modulate = Color.WHITE if shop.can_buy(selected_slot) else POOR_TINT
		var why: StringName = offer.refusal(shop.build)
		_note.text = tr(why) if why != &"" else ""
		_second.visible = true
		_second.text = tr(&"SHOP_UNLOCK") if offer.locked else tr(&"SHOP_LOCK")
	elif selected_weapon != null:
		var lines: String = WeaponOffer.describe(selected_weapon.data, selected_weapon.level)
		if selected_weapon.part != null:
			lines += "\n" + StatText.paint("%s: %s" % [tr(selected_weapon.part.name_key), selected_weapon.part.rule_text()], UiStyle.GOLD)
		_write_detail(tr(selected_weapon.data.name_key), WeaponOffer.kind_of(selected_weapon.data, selected_weapon.level), lines)
		paths = selected_weapon.data.paths
		_action.text = tr(&"SHOP_SELL") % shop.sell_price_of(selected_weapon)
		_action.disabled = not shop.can_sell_weapon(selected_weapon)
		_note.text = tr(&"SHOP_LAST_WEAPON") if _action.disabled else ""
		_second.visible = shop.build.can_combine(selected_weapon)
		_second.text = tr(&"SHOP_COMBINE")
	elif selected_relic != null:
		_write_detail(tr(selected_relic.name_key), tr(StringName("RARITY_%d" % selected_relic.rarity)),
			RelicOffer.describe(selected_relic, shop.build.relic_count(selected_relic.id)))
		paths = selected_relic.paths
		_action.text = tr(&"SHOP_SELL") % shop.relic_sell_price(selected_relic)
		_action.disabled = false
	else:
		_write_detail(tr(&"SHOP_EMPTY"), "", "")
		_action.text = "—"
		_action.icon = null
	_fill_paths(paths)


func _write_detail(title: String, kind: String, text: String) -> void:
	_detail_title.add_theme_font_size_override(&"font_size", Fabric.font_size_for(title, 36, DETAIL_ROOM.x))
	_detail_title.text = title
	_detail_kind.text = kind
	Fabric.fill_rich(_detail_text, text, 27, 18, DETAIL_ROOM)


## The weapon whose family is explained: the one for sale or in hand that is selected.
func _family_selected() -> WeaponOffer:
	if selected_weapon != null:
		return WeaponOffer.new(selected_weapon.data, selected_weapon.level)
	return selected_offer() as WeaponOffer


static func _clear(box: Node) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()


# ---------------------------------------------------------------------------
# Actions
# ---------------------------------------------------------------------------

## The main button: buys the offer selected, or sells what is in hand.
func press_action() -> void:
	if selected_weapon != null:
		if shop.sell_weapon(selected_weapon):
			_sold()
	elif selected_relic != null:
		if shop.sell_relic(selected_relic):
			_sold()
	elif selected_offer() != null:
		press_buy(selected_slot)


## The second button: keeps an offer for the next shop, or combines two weapons.
func press_second() -> void:
	if selected_weapon != null:
		if shop.combine(selected_weapon):
			AudioManager.play_sfx(&"fusion")
			_sparks.burst_on(_owned_box, UiStyle.GOLD, 26)
			UiStyle.focus(_action if not _action.disabled else _next)
	elif selected_offer() != null:
		press_lock(selected_slot)


func press_buy(slot: int) -> void:
	var offer: ShopOffer = shop.offers[slot] if slot < shop.offers.size() else null
	if offer == null:
		return
	if shop.buy(slot):
		AudioManager.play_sfx(&"shop")
		_sparks.burst_on(_cards[slot], shop.rarity_color(offer))
		_bounce(_luz)
		if shop.config.vendor != null:
			say(shop.config.vendor.bought)
		refresh()
		UiStyle.focus(_cards[selected_slot] if selected_slot >= 0 else _next)
	elif shop.config.vendor != null:
		say(shop.config.vendor.broke)


func press_lock(slot: int) -> void:
	shop.toggle_lock(slot)


func press_reroll() -> void:
	if shop.reroll():
		AudioManager.play_sfx(&"luz_pickup", 0.8)
		_sparks.burst_on(_reroll, Color(1.0, 0.9, 0.5), 12)
		_bounce(_luz)
		if shop.config.vendor != null:
			say(shop.config.vendor.rerolled)
		refresh()
	elif shop.config.vendor != null:
		say(shop.config.vendor.broke)


func _sold() -> void:
	AudioManager.play_sfx(&"luz_pickup")
	_bounce(_luz)
	refresh()
	UiStyle.focus(_cards[selected_slot] if selected_slot >= 0 else _next)


## B goes from the button back to the card.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or stats_sheet.visible or table.cinema.visible:
		return
	if table.patchworks != null and (event.is_action_pressed(&"formation_next") or event.is_action_pressed(&"formation_prev")):
		get_viewport().set_input_as_handled()
		press_tab(not table.visible)
		return
	if not event.is_action_pressed(&"ui_cancel"):
		return
	if table.visible:
		get_viewport().set_input_as_handled()
		press_tab(false)
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	if (focused == _action or focused == _second) and selected_slot >= 0:
		UiStyle.focus(_cards[selected_slot])
		get_viewport().set_input_as_handled()


## One line of the vendor.
func say(lines: Array[StringName]) -> void:
	var key: StringName = shop.config.vendor.pick(lines, _last_line)
	if key == &"":
		return
	_last_line = key
	Fabric.fill_label(_line, "\u201c%s\u201d" % tr(key), 24, 17, LINE_ROOM)
	_portrait.speak()
	AudioManager.play_sfx(&"malasartes")


## The patch of the scraps jumps when it changes.
func _bounce(label: Control) -> void:
	if _bounce_tween != null:
		_bounce_tween.kill()
	label.pivot_offset = label.size * 0.5
	label.scale = Vector2.ONE * 1.25
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(label, ^"scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The last line said (translation key; tests).
func last_line() -> StringName:
	return _last_line


# ---------------------------------------------------------------------------

func _build() -> void:
	add_child(UiStyle.dim())
	var box: VBoxContainer = UiStyle.column(10)
	box.custom_minimum_size = Vector2(PAGE_WIDTH, 0.0)
	var fit: FitBox = UiStyle.fit(box, 10.0)
	fit.grow = GROW
	add_child(fit)
	box.add_child(_build_head())
	_shop_page = UiStyle.column(10)
	_shop_page.name = "ShopPage"
	box.add_child(_shop_page)
	_offers_box = UiStyle.row(CARD_GAP)
	_shop_page.add_child(_offers_box)
	var middle: HBoxContainer = UiStyle.row(CARD_GAP)
	_shop_page.add_child(middle)
	middle.add_child(_build_detail())
	middle.add_child(stats_panel)
	box.add_child(table)
	var row: HBoxContainer = UiStyle.row(14, BoxContainer.ALIGNMENT_BEGIN)
	box.add_child(row)
	_owned_box = UiStyle.row(6, BoxContainer.ALIGNMENT_BEGIN)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0.0, OWNED_SIZE.y + 14.0)
	scroll.follow_focus = true
	var things: HBoxContainer = UiStyle.row(0, BoxContainer.ALIGNMENT_BEGIN)
	things.add_child(_owned_box)
	things.add_child(table.living_box)
	# Room for the thick border of the selected one, which would be cut at the edge.
	var room: MarginContainer = MarginContainer.new()
	room.add_theme_constant_override(&"margin_top", 7)
	room.add_theme_constant_override(&"margin_bottom", 7)
	room.add_child(things)
	scroll.add_child(room)
	row.add_child(scroll)
	_reroll = UiStyle.button("", 25, Vector2(320.0, 72.0), &"")
	_reroll.name = "Reroll"
	Fabric.with_scraps(Fabric.sewing_button(_reroll, 24.0), 36)
	_reroll.pressed.connect(press_reroll)
	row.add_child(_reroll)
	_next = UiStyle.button_key(&"SHOP_NEXT_WAVE", 28, Vector2(270.0, 72.0))
	_next.name = "NextWave"
	Fabric.sewing_button(_next, 24.0)
	_next.pressed.connect(close_screen)
	row.add_child(_next)
	_sparks = UiSparks.new()
	_sparks.name = "Sparks"
	add_child(stats_sheet)
	add_child(table.guide)
	add_child(table.cinema)
	add_child(_sparks)


## The two tabs, the piggy bank with what he says, and the scraps.
func _build_head() -> HBoxContainer:
	var line: HBoxContainer = UiStyle.row(12, BoxContainer.ALIGNMENT_BEGIN)
	line.name = "Head"
	_shop_tab = Fabric.sewing_button(UiStyle.button_key(&"SHOP_TITLE", 28, Vector2(140.0, 72.0)), 26.0)
	_shop_tab.name = "ShopTab"
	_shop_tab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_shop_tab.pressed.connect(press_tab.bind(false))
	line.add_child(_shop_tab)
	_table_tab = Fabric.sewing_button(UiStyle.button("", 28, Vector2(384.0, 72.0)), 28.0)
	_table_tab.name = "TableTab"
	_table_tab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	Fabric.with_scraps(_table_tab, 46)
	_table_tab.icon = Fabric.GOLDEN_THREAD
	_table_tab.visible = false
	_table_tab.pressed.connect(press_tab.bind(true))
	line.add_child(_table_tab)
	_tab_glow = TabGlow.new()
	_table_tab.add_child(_tab_glow)
	_portrait = VendorPortrait.new()
	_portrait.name = "Vendor"
	line.add_child(_portrait)
	_portrait.custom_minimum_size = Vector2(76.0, 76.0)
	_line = UiStyle.label("", 24, UiStyle.BONE)
	_line.name = "Line"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_line.custom_minimum_size = LINE_ROOM
	_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(_line)
	_luz = ScrapsPatch.new()
	_luz.name = "Scraps"
	_luz.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(_luz)
	return line


func _build_detail() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Detail"
	panel.custom_minimum_size = DETAIL_SIZE
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD.darkened(0.1), Fabric.FELT, 0.0, 29.0))
	var line: HBoxContainer = UiStyle.row(16, BoxContainer.ALIGNMENT_BEGIN)
	panel.add_child(line)
	var column: VBoxContainer = UiStyle.column(2, BoxContainer.ALIGNMENT_BEGIN)
	column.custom_minimum_size = Vector2(DETAIL_ROOM.x, 0.0)
	line.add_child(column)
	_detail_title = UiStyle.heading("", 36)
	_detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	column.add_child(_detail_title)
	var about: HBoxContainer = UiStyle.row(16, BoxContainer.ALIGNMENT_BEGIN)
	column.add_child(about)
	_detail_kind = UiStyle.label("", 22, UiStyle.MUTED)
	about.add_child(_detail_kind)
	_detail_paths = UiStyle.row(7, BoxContainer.ALIGNMENT_BEGIN)
	_detail_paths.name = "Paths"
	about.add_child(_detail_paths)
	_detail_text = UiStyle.rich(27)
	_detail_text.name = "Text"
	_detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_text.custom_minimum_size = Vector2(DETAIL_ROOM.x, 0.0)
	column.add_child(_detail_text)
	var buttons: VBoxContainer = UiStyle.column(12)
	buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(buttons)
	# The sale has a sound of its own.
	_action = UiStyle.button("", 26, ACTION_SIZE, &"")
	_action.name = "Action"
	Fabric.with_scraps(Fabric.sewing_button(_action, 26.0), 36)
	_action.pressed.connect(press_action)
	buttons.add_child(_action)
	_second = UiStyle.button("", 26, Vector2(ACTION_SIZE.x, 62.0))
	_second.name = "Second"
	Fabric.sewing_button(_second, 24.0)
	_second.pressed.connect(press_second)
	buttons.add_child(_second)
	_note = UiStyle.label("", 21, UiStyle.RED)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.custom_minimum_size = Vector2(ACTION_SIZE.x, 0.0)
	buttons.add_child(_note)
	return panel
