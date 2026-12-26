class_name ShopScreen
extends CanvasLayer
## Shop between waves. The grumpy piggy bank keeps it and mocks the player on every purchase,
## reroll and empty wallet (VendorConfig).
##
## Two pages with a tab each: the shop and the Mesa de Costura (SewingTable), whose tab glows and
## shows how many recipes are ready. Everything that is decided now is in sight: each offer says
## what it does on its own card (ShopCard) and its price is the button that buys it; below, the
## weapons in hand (WeaponsPanel) and the four attributes of the sock, before and after what is
## selected (StatsPanel). The rest is one touch away, in "Ver tudo" (StatsSheet). With the
## controller, A on a card goes to its price, B comes back, up reaches the padlock and LB / RB
## change the page. "Próxima onda" closes it. Runs while the game is paused.
##
## Everything is drawn on 1688 × 780, twice the size of a phone of 844 × 390, so that 24 units are
## 12 pixels there and a finger needs 88; it fills the width of any screen.

signal closed()

## How much a page of this size may grow on a computer or a phone.
const GROW: float = 1.6
const PAGE: Vector2 = Vector2(1688.0, 780.0)
const EDGE: float = 30.0
## Width of what is inside the margins.
const PAGE_WIDTH: float = PAGE.x - EDGE * 2.0
const HEAD_TOP: float = 6.0
const TAB_HEIGHT: float = 76.0
const CARDS_TOP: float = 104.0
const CARD_GAP: float = 9.0
## A card that was selected is a little higher.
const RAISE: float = 7.0
const BOTTOM_TOP: float = 491.0
const RIGHT_LEFT: float = 1332.0
const RIGHT_WIDTH: float = PAGE.x - EDGE - RIGHT_LEFT
const REROLL_HEIGHT: float = 92.0
const LIVING_TOP: float = 636.0
const LIVING_SIZE: Vector2 = Vector2(1286.0, 128.0)
## Diameter of the dots that say the play style of an item.
const DOT: float = 20.0
## Slots of the living Remendados on the page of the Mesa.
const OWNED_SIZE: Vector2 = Vector2(96.0, 96.0)
const LINE_ROOM: Vector2 = Vector2(516.0, 58.0)

var shop: ShopSystem
var stats_panel: StatsPanel
var stats_sheet: StatsSheet
var weapons_panel: WeaponsPanel
var table: SewingTable

## What is selected: an offer (its slot) or something in hand.
var selected_slot: int = -1
var selected_weapon: OwnedWeapon
var selected_relic: RelicData
## The offer whose credit was asked for once: the next touch takes it.
var credit_slot: int = -1

var _portrait: VendorPortrait
var _line: Label
var _last_line: StringName = &""
var _luz: ScrapsPatch
var _debt: DebtNote
var _sock: SockBust
## Who is playing (Main sets it): she is drawn with her finds.
var guardian: GuardianData
var _shop_tab: Button
var _table_tab: Button
var _table_words: Label
var _badge: PanelContainer
var _badge_count: Label
var _tab_glow: TabGlow
var _shop_page: Control
var _table_page: Control
var _offers_box: Control
var _cards: Array[ShopCard] = []
var _sparks: UiSparks
var _bounce_tween: Tween
var _reroll: Button
var _next: Button


func _init() -> void:
	stats_panel = StatsPanel.new()
	stats_panel.name = "Stats"
	stats_sheet = StatsSheet.new()
	stats_panel.sheet = stats_sheet
	weapons_panel = WeaponsPanel.new()
	table = SewingTable.new()
	table.name = "SewingTable"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func setup(shop_system: ShopSystem) -> void:
	shop = shop_system
	shop.offers_changed.connect(refresh)
	stats_sheet.setup(shop)
	stats_panel.rarity_color = shop.config.rarity_color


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
	table.guide.begin()
	if table.guide.running():
		# He says the first step himself: a balloon beside the tab would cover the offers.
		_speak(table.guide.text(), &"SEW_GUIDE_OPEN")
	elif shop.config.vendor != null:
		say(shop.config.vendor.gift if gifts else shop.config.vendor.greetings)
	UiStyle.focus(_card_or_next())


## The Mesa de Costura (true) or the shop.
func show_page(sewing: bool) -> void:
	sewing = sewing and table.patchworks != null
	_shop_page.visible = not sewing
	_table_page.visible = sewing
	table.visible = sewing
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
		UiStyle.focus(_card_or_next())


## The page in use is yellow; the tab of the Mesa shines while something can be sewn and says how
## many recipes are ready.
func _refresh_tabs() -> void:
	_table_tab.visible = table.patchworks != null
	if table.patchworks == null:
		return
	var open: bool = table.visible
	Fabric.cloth_button(_shop_tab, Fabric.PAPER if open else Fabric.YELLOW)
	Fabric.cloth_button(_table_tab, Fabric.YELLOW if open else Fabric.PAPER)
	var ready_now: int = table.ready_count()
	_badge.visible = ready_now > 0
	_badge_count.text = str(ready_now)
	_tab_glow.lit = not open and ready_now > 0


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
	if slot != credit_slot:
		credit_slot = -1
	selected_slot = slot
	selected_weapon = weapon
	selected_relic = relic
	refresh()


func selected_offer() -> ShopOffer:
	return shop.offers[selected_slot] if shop != null and selected_slot >= 0 and selected_slot < shop.offers.size() else null


## A card was pressed: it is selected and the controller goes to its price.
func press_card(slot: int) -> void:
	if shop.offers[slot] == null or (slot < _cards.size() and _cards[slot].was_long()):
		return
	_select(slot)
	if shop.offers[slot].defect != null and shop.config.vendor != null:
		say(shop.config.vendor.bargain)
	if not _cards[slot].price.disabled:
		UiStyle.focus(_cards[slot].price)


## The whole text of an offer.
func press_full_text(slot: int) -> void:
	if shop.offers[slot] == null:
		return
	selected_slot = slot
	selected_weapon = null
	selected_relic = null
	refresh()
	press_see_all()


## Everything about the run, and the whole text of what is selected.
func press_see_all() -> void:
	stats_sheet.open_sheet(selected_offer(), shop.build, selected_weapon, selected_relic)


## Touching a weapon shows its buttons; touching it again leaves it.
func press_weapon(index: int) -> void:
	var weapon: OwnedWeapon = shop.build.weapons[index]
	if weapon == selected_weapon:
		_select(-1)
		UiStyle.focus(weapons_panel.buttons[index])
		return
	_select(-1, weapon)
	var goal: Button = weapons_panel.main_button()
	UiStyle.focus(goal if goal != null else weapons_panel.buttons[index])


func press_relic(index: int) -> void:
	_press_find(shop.build.relics[index])


func _press_find(relic: RelicData) -> void:
	_select(-1, null, relic)
	press_see_all()


## Moving with the controller or the keyboard already shows each card.
func _on_card_focus(slot: int) -> void:
	for action: StringName in UiStyle.MOVE_ACTIONS:
		if Input.is_action_pressed(action) and slot != selected_slot and shop.offers[slot] != null:
			_select(slot)
			return


func _card_or_next() -> Control:
	if selected_slot >= 0 and selected_slot < _cards.size() and not _cards[selected_slot].disabled:
		return _cards[selected_slot]
	return _next


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------

func refresh() -> void:
	if shop == null or _luz == null:
		return
	_luz.show_amount(GameState.luz)
	var focused: Control = get_viewport().gui_get_focus_owner() if visible else null
	var focus_name: String = String(focused.name) if focused != null and _shop_page.is_ancestor_of(focused) else ""
	_check_selection()
	_fill_offers()
	if shop.build != null:
		weapons_panel.show_hands(shop, selected_weapon)
	stats_panel.show_stats(selected_offer(), shop.build)
	_debt.show_debt(shop.debt)
	if guardian != null and shop.build != null:
		_sock.show_sock(guardian, shop.build.relics)
	_clear(_reroll)
	Fabric.price_on(_reroll, tr(&"SHOP_REROLL"), str(shop.reroll_cost()) if shop.reroll_cost() > 0 else tr(&"SHOP_FREE"), 32, Fabric.INK if GameState.luz >= shop.reroll_cost() else EffectLine.LOSS_DARK, Vector2(RIGHT_WIDTH, REROLL_HEIGHT))
	_refresh_tabs()
	if visible and not table.visible and not stats_sheet.visible and focus_name != "":
		_focus_again(focus_name)


## The cards and plates were made again: the one with the same name is selected, or the next thing
## that makes sense.
func _focus_again(node_name: String) -> void:
	var again: Control = _shop_page.find_child(node_name, true, false) as Control if node_name != "" else null
	var button: BaseButton = again as BaseButton
	if again != null and again.focus_mode != Control.FOCUS_NONE and again.is_visible_in_tree() and (button == null or not button.disabled):
		UiStyle.focus(again)
	else:
		UiStyle.focus(_card_or_next())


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
	var many: int = shop.offers.size()
	# With one offer more (prize of a door) the cards are narrower: every one is whole in sight.
	var width: float = minf(floorf((PAGE_WIDTH - CARD_GAP * float(many - 1)) / float(maxi(many, 1))), ShopCard.SIZE.x)
	var step: float = (PAGE_WIDTH - width) / float(maxi(many - 1, 1))
	for k: int in many:
		var card: ShopCard = _offer_card(shop.offers[k], k, width)
		_offers_box.add_child(card)
		card.position = Vector2(float(k) * step, -RAISE if k == selected_slot else 0.0)
		_cards.append(card)
	_link_cards()


func _offer_card(offer: ShopOffer, slot: int, width: float) -> ShopCard:
	var card: ShopCard = ShopCard.make(offer, shop.build, slot, shop.rarity_color(offer) if offer != null else Color.WHITE, width)
	if offer == null:
		return card
	var picked: bool = slot == selected_slot
	var refused: bool = offer.refusal(shop.build) != &""
	var sold: WeaponOffer = offer as WeaponOffer
	var twin: bool = sold != null and shop.build != null and shop.build.twin_of(sold.weapon, sold.level) != null
	card.paint(ShopCard.GROUNDS[clampi(offer.rarity, 0, ShopCard.GROUNDS.size() - 1)], ShopCard.GREEN if twin else (Fabric.ORANGE if picked else Color.TRANSPARENT))
	card.set_price(offer.price, GameState.luz >= offer.price, picked, tr(&"SHOP_NO_HAND") if refused else "")
	if not refused and shop.can_credit(slot):
		card.set_credit(shop.credit_price(slot), slot == credit_slot)
	if offer.defect != null:
		card.set_discount(roundi(shop.config.bargain_discount * 100.0))
	var relic: RelicOffer = offer as RelicOffer
	if refused:
		card.set_tag(tr(&"SHOP_TAG_FULL"), ShopCard.SALMON)
	elif twin:
		card.set_tag(tr(&"SHOP_TAG_COMBINE") % roman(sold.level + 1), ShopCard.GREEN)
	elif offer.defect != null:
		card.set_tag(tr(&"SHOP_BARGAIN") % roundi(shop.config.bargain_discount * 100.0), ShopCard.BARGAIN)
	elif offer.locked:
		card.set_tag(tr(&"SHOP_LOCKED"), Fabric.THREAD)
	elif relic != null and not relic.relic.guardians.is_empty() and GameState.chosen_guardian != null:
		card.set_tag(tr(&"SHOP_ONLY_FOR") % tr(GameState.chosen_guardian.short_name_key), Fabric.THREAD)
	elif picked:
		card.set_tag(tr(&"SHOP_TAG_PICKED"), Fabric.ORANGE)
	card.pressed.connect(press_card.bind(slot))
	card.buy_pressed.connect(press_buy.bind(slot))
	card.lock_pressed.connect(press_lock.bind(slot))
	card.full_text_asked.connect(press_full_text.bind(slot))
	for part: Control in [card, card.price, card.padlock] as Array[Control]:
		part.focus_entered.connect(_on_card_focus.bind(slot))
	return card


## The controller goes along the cards, or along their prices, or along their padlocks.
func _link_cards() -> void:
	var open: Array[ShopCard] = []
	for card: ShopCard in _cards:
		if not card.disabled:
			open.append(card)
	for k: int in open.size():
		var card: ShopCard = open[k]
		var left: ShopCard = open[posmod(k - 1, open.size())]
		var right: ShopCard = open[posmod(k + 1, open.size())]
		var can_buy: bool = not card.price.disabled
		card.focus_neighbor_left = left.get_path()
		card.focus_neighbor_right = right.get_path()
		card.focus_neighbor_top = card.padlock.get_path()
		card.focus_neighbor_bottom = card.price.get_path() if can_buy else NodePath("")
		card.padlock.focus_neighbor_left = left.padlock.get_path()
		card.padlock.focus_neighbor_right = right.padlock.get_path()
		card.padlock.focus_neighbor_bottom = card.get_path()
		card.price.focus_neighbor_top = card.get_path()
		card.price.focus_neighbor_left = (left.price if not left.price.disabled else left as Button).get_path()
		card.price.focus_neighbor_right = (right.price if not right.price.disabled else right as Button).get_path()


static func _dot(path: PathData) -> Panel:
	var dot: Panel = Panel.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.custom_minimum_size = Vector2(DOT, DOT)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.add_theme_stylebox_override(&"panel", UiStyle.flat(path.color, int(DOT * 0.5)))
	return dot


static func roman(level: int) -> String:
	return ["I", "II", "III", "IV", "V"][clampi(level, 1, 5) - 1]


static func _clear(box: Node) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()


# ---------------------------------------------------------------------------
# Actions
# ---------------------------------------------------------------------------

## Buys the offer selected, or sells what is in hand.
func press_action() -> void:
	if selected_weapon != null:
		if shop.sell_weapon(selected_weapon):
			_sold()
	elif selected_relic != null:
		_sell_find(selected_relic)
	elif selected_offer() != null:
		press_buy(selected_slot)


## Keeps an offer for the next shop, or combines two weapons.
func press_second() -> void:
	if selected_weapon != null:
		if shop.combine(selected_weapon):
			AudioManager.play_sfx(&"fusion")
			_sparks.burst_on(weapons_panel, UiStyle.GOLD, 26)
			refresh()
			var goal: Button = weapons_panel.main_button()
			UiStyle.focus(goal if goal != null else _card_or_next())
	elif selected_offer() != null:
		press_lock(selected_slot)


func press_buy(slot: int) -> void:
	var offer: ShopOffer = shop.offers[slot] if slot < shop.offers.size() else null
	if offer == null:
		return
	if shop.can_credit(slot):
		_press_credit(slot)
	elif shop.buy(slot):
		AudioManager.play_sfx(&"shop")
		_sparks.burst_on(_cards[slot], shop.rarity_color(offer))
		_bounce(_luz)
		if shop.config.vendor != null:
			say(shop.config.vendor.bought)
		refresh()
		UiStyle.focus(_card_or_next())
	elif shop.config.vendor != null:
		say(shop.config.vendor.broke)


## Fiado: the first touch says what it costs, the second one takes it.
func _press_credit(slot: int) -> void:
	var vendor: VendorConfig = shop.config.vendor
	if credit_slot != slot:
		_select(slot)
		credit_slot = slot
		refresh()
		UiStyle.focus(_cards[slot].price)
		if vendor != null:
			_speak(tr(vendor.credit_offer) % shop.credit_price(slot), vendor.credit_offer)
		return
	credit_slot = -1
	var color: Color = shop.rarity_color(shop.offers[slot])
	if shop.buy_on_credit(slot):
		AudioManager.play_sfx(&"shop")
		_sparks.burst_on(_cards[slot], color)
		if vendor != null:
			say(vendor.credit_given)
		refresh()
		UiStyle.focus(_card_or_next())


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


func _sell_find(relic: RelicData) -> void:
	if not shop.sell_relic(relic):
		return
	_sold()
	if stats_sheet.visible and not shop.build.has_relic(relic.id):
		stats_sheet.close_sheet()


func _sold() -> void:
	AudioManager.play_sfx(&"luz_pickup")
	_bounce(_luz)
	refresh()
	UiStyle.focus(_card_or_next())


## "Ver tudo" closed: back to what was selected before it.
func _on_sheet_closed() -> void:
	if not visible:
		return
	if selected_relic != null:
		_select(-1)
	_focus_again(stats_sheet.return_to())


## B goes from a price, a padlock or the buttons of a weapon back to the card or the weapon.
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
	if selected_weapon != null:
		var index: int = shop.build.weapons.find(selected_weapon)
		get_viewport().set_input_as_handled()
		_select(-1)
		UiStyle.focus(weapons_panel.buttons[index])
		return
	var focused: Control = get_viewport().gui_get_focus_owner()
	for card: ShopCard in _cards:
		if not card.disabled and (focused == card.price or focused == card.padlock):
			UiStyle.focus(card)
			get_viewport().set_input_as_handled()
			return


## One line of the vendor.
func say(lines: Array[StringName]) -> void:
	var key: StringName = shop.config.vendor.pick(lines, _last_line)
	if key == &"":
		return
	_speak(tr(key), key)


func _speak(text: String, key: StringName) -> void:
	_last_line = key
	Fabric.fill_label(_line, text, 26, ShopCard.SMALLEST, LINE_ROOM)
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
	add_child(Fabric.night())
	var page: Control = Control.new()
	page.name = "Page"
	page.custom_minimum_size = PAGE
	var fit: FitBox = UiStyle.fit(page, 0.0)
	fit.grow = GROW
	add_child(fit)
	_build_head(page)
	_shop_page = _layer(page, "ShopPage")
	_offers_box = _layer(_shop_page, "Offers")
	_offers_box.position = Vector2(EDGE, CARDS_TOP)
	Fabric.put(_shop_page, weapons_panel, Rect2(Vector2(EDGE, BOTTOM_TOP), WeaponsPanel.SIZE))
	weapons_panel.weapon_pressed.connect(press_weapon)
	weapons_panel.combine_pressed.connect(press_second)
	weapons_panel.sell_pressed.connect(press_action)
	Fabric.put(_shop_page, stats_panel, Rect2(Vector2(EDGE + WeaponsPanel.SIZE.x + 20.0, BOTTOM_TOP), StatsPanel.SIZE))
	stats_panel.relic_pressed.connect(_press_find)
	stats_panel.all_asked.connect(press_see_all)
	_reroll = Fabric.cloth_button(UiStyle.button("", 32, Vector2.ZERO, &""))
	_reroll.name = "Reroll"
	_reroll.pressed.connect(press_reroll)
	Fabric.put(_shop_page, _reroll, Rect2(RIGHT_LEFT, BOTTOM_TOP, RIGHT_WIDTH, REROLL_HEIGHT))
	_table_page = _layer(page, "TablePage")
	_table_page.add_child(table)
	table.position = Vector2(EDGE, 96.0)
	var living: PanelContainer = PanelContainer.new()
	living.name = "LivingPanel"
	living.add_theme_stylebox_override(&"panel", Fabric.quiet_panel(16.0))
	living.add_child(table.living_box)
	Fabric.put(_table_page, living, Rect2(Vector2(EDGE, LIVING_TOP), LIVING_SIZE))
	# The largest button, below the other one and apart from it.
	_next = Fabric.cloth_button(UiStyle.button_key(&"SHOP_NEXT_WAVE", 40, Vector2.ZERO), Fabric.ORANGE)
	_next.name = "NextWave"
	_next.pressed.connect(close_screen)
	Fabric.put(page, _next, Rect2(RIGHT_LEFT, BOTTOM_TOP + 114.0, RIGHT_WIDTH, 159.0))
	_sparks = UiSparks.new()
	_sparks.name = "Sparks"
	add_child(stats_sheet)
	stats_sheet.closed.connect(_on_sheet_closed)
	stats_sheet.sell_pressed.connect(_sell_find)
	add_child(table.guide)
	add_child(table.cinema)
	add_child(_sparks)


func _layer(on: Control, id: String) -> Control:
	var out: Control = Control.new()
	out.name = id
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(out)
	return out


## The piggy bank with what he says, the two tabs, and the scraps.
func _build_head(page: Control) -> void:
	_portrait = VendorPortrait.new()
	_portrait.name = "Vendor"
	Fabric.put(page, _portrait, Rect2(EDGE, 8.0, 78.0, 78.0))
	var paper: PanelContainer = PanelContainer.new()
	paper.name = "Speech"
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_theme_stylebox_override(&"panel", Fabric.quiet_panel(12.0, Color("ffe9c4"), Color("d9573f")))
	Fabric.put(page, paper, Rect2(122.0, 5.0, LINE_ROOM.x + 40.0, LINE_ROOM.y + 24.0))
	_line = Fabric.ink_label("", 26)
	_line.name = "Line"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_line.add_theme_constant_override(&"line_spacing", -6)
	paper.add_child(_line)
	_shop_tab = Fabric.cloth_button(UiStyle.button_key(&"SHOP_TITLE", 32, Vector2.ZERO), Fabric.YELLOW)
	_shop_tab.name = "ShopTab"
	_shop_tab.pressed.connect(press_tab.bind(false))
	Fabric.put(page, _shop_tab, Rect2(702.0, HEAD_TOP, 170.0, TAB_HEIGHT))
	_table_tab = Fabric.cloth_button(UiStyle.button("", 32, Vector2.ZERO))
	_table_tab.name = "TableTab"
	_table_tab.visible = false
	_table_tab.pressed.connect(press_tab.bind(true))
	Fabric.put(page, _table_tab, Rect2(890.0, HEAD_TOP, 360.0, TAB_HEIGHT))
	var line: HBoxContainer = UiStyle.row(12)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Fabric.put(_table_tab, line, Rect2(10.0, 4.0, 340.0, TAB_HEIGHT - 15.0))
	_table_words = Fabric.ink_label(&"SEW_TAB", 32)
	_table_words.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
	line.add_child(_table_words)
	_badge = PanelContainer.new()
	_badge.name = "Ready"
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_badge.custom_minimum_size = Vector2(38.0, 36.0)
	_badge.add_theme_stylebox_override(&"panel", UiStyle.flat(Color("f0485a"), 18))
	_badge_count = UiStyle.label("", 26, Color.WHITE)
	_badge_count.add_theme_constant_override(&"outline_size", 0)
	_badge_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.add_child(_badge_count)
	line.add_child(_badge)
	_tab_glow = TabGlow.new()
	_table_tab.add_child(_tab_glow)
	_sock = SockBust.new()
	Fabric.put(page, _sock, Rect2(1256.0, 0.0, 112.0, 100.0))
	_debt = DebtNote.new()
	Fabric.put(page, _debt, Rect2(1368.0, HEAD_TOP, 110.0, TAB_HEIGHT))
	_luz = ScrapsPatch.new()
	_luz.name = "Scraps"
	page.add_child(_luz)
	_luz.position = Vector2(PAGE.x - EDGE - _luz.size.x, 4.0)

