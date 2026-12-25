class_name ShopScreen
extends CanvasLayer
## Shop between waves. Pedro Malasartes keeps it and mocks the player on every purchase,
## reroll and empty wallet (VendorConfig).
##
## Three rows: what is for sale; what is selected (its text, and the attributes before and
## after); what the Guardian carries. Touching a card or an item only selects it: the button
## under the text buys, sells or combines. With the controller, A on a card goes to that
## button and B comes back. "Próxima onda" closes it. Runs while the game is paused.

signal closed()

const POOR_TINT: Color = Color(1.0, 1.0, 1.0, 0.55)
const CARD_SIZE: Vector2 = Vector2(334.0, 246.0)
## Diameter of the dots that say the play style of an item.
const DOT: float = 20.0
const CARD_ICON: float = 92.0
const DETAIL_SIZE: Vector2 = Vector2(610.0, 336.0)
const OWNED_ICON: float = 72.0
const OWNED_SIZE: Vector2 = Vector2(82.0, 82.0)
const ACTION_SIZE: Vector2 = Vector2(330.0, 66.0)
const SMALL_ACTION_SIZE: Vector2 = Vector2(214.0, 66.0)

var shop: ShopSystem
var stats_panel: StatsPanel

## What is selected: an offer (its slot) or something in hand.
var selected_slot: int = -1
var selected_weapon: OwnedWeapon
var selected_relic: RelicData

var _portrait: VendorPortrait
var _line: Label
var _last_line: StringName = &""
var _title: Label
var _luz: ScrapsPatch
var _offers_box: HBoxContainer
var _legend: HBoxContainer
var _cards: Array[Button] = []
var _owned_box: HBoxContainer
var _owned: Array[Button] = []
var _detail_title: Label
var _detail_kind: Label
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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func setup(shop_system: ShopSystem) -> void:
	shop = shop_system
	shop.offers_changed.connect(refresh)


func open_screen() -> void:
	visible = true
	_select(0)
	_portrait.config = shop.config.vendor
	var gifts: bool = false
	for offer: ShopOffer in shop.offers:
		gifts = gifts or (offer != null and offer.gift)
	if shop.config.vendor != null:
		say(shop.config.vendor.gift if gifts else shop.config.vendor.greetings)
	UiStyle.focus(_cards[0] if not _cards.is_empty() else _next)


func close_screen() -> void:
	if not visible:
		return
	visible = false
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
	if shop == null or _title == null:
		return
	_title.text = tr(&"SHOP_TITLE") if shop.config.vendor == null else tr(&"SHOP_TITLE_OF") % tr(shop.config.vendor.name_key)
	_luz.show_amount(GameState.luz)
	var focused: Control = get_viewport().gui_get_focus_owner() if visible else null
	var focus_card: int = _cards.find(focused as Button)
	var focus_owned: int = _owned.find(focused as Button)
	_check_selection()
	if _legend.get_child_count() == 0:
		_fill_legend()
	_fill_offers()
	_fill_owned()
	_fill_detail()
	stats_panel.show_stats(selected_offer(), shop.build)
	stats_panel.show_families(shop.build, _family_selected())
	_reroll.text = tr(&"SHOP_REROLL") % shop.reroll_cost()
	_reroll.modulate = Color.WHITE if GameState.luz >= shop.reroll_cost() else POOR_TINT
	if not visible:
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
	var box: VBoxContainer = UiStyle.column(3)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	card.add_child(box)
	var icon: RewardIcon = RewardIcon.picture_of(offer.icon(), color, offer.rarity, CARD_ICON)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var can_pay: bool = GameState.luz >= offer.price
	for line: Array in [[offer.title(), 26, UiStyle.BONE], [offer.kind_line(), 20, color]]:
		var words: Label = UiStyle.label(line[0] as String, line[1] as int, line[2] as Color)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.clip_text = true
		box.add_child(words)
	if offer.price == 0:
		var free: Label = UiStyle.label(tr(&"SHOP_FREE_CARD"), 28, UiStyle.GOLD)
		free.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(free)
	else:
		box.add_child(Fabric.price(str(offer.price), 32, UiStyle.GOLD if can_pay else UiStyle.RED))
	if offer.locked:
		var pin: Label = UiStyle.label(tr(&"SHOP_LOCKED"), 20, UiStyle.BONE)
		pin.position = Vector2(26.0, 20.0)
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
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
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


## What the dots of the cards mean: one line under the offers, a dot and a name per path.
func _fill_legend() -> void:
	_clear(_legend)
	if shop.config.paths == null:
		return
	_legend.add_child(UiStyle.label_key(&"SHOP_DOTS", 23, UiStyle.MUTED))
	for path: PathData in shop.config.paths.paths:
		var pair: HBoxContainer = UiStyle.row(7)
		pair.add_child(_dot(path))
		pair.add_child(UiStyle.label_key(path.name_key, 23, path.color.lightened(0.25)))
		_legend.add_child(pair)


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
			b.name = "Hand%d" % (k + 1)
			b.pressed.connect(press_weapon.bind(k))
		else:
			var empty: Panel = Panel.new()
			empty.custom_minimum_size = OWNED_SIZE
			empty.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.EDGE.darkened(0.2), Fabric.FELT.darkened(0.45), 0.0, 8.0))
			_owned_box.add_child(empty)
	var gap: VSeparator = VSeparator.new()
	gap.custom_minimum_size = Vector2(18.0, 0.0)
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
		words.position = Vector2(12.0, 44.0)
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
	if offer != null:
		_detail_title.text = offer.title()
		_detail_kind.text = _kind_and_paths(offer.kind_line(), offer.paths())
		_detail_text.text = offer.description(shop.build)
		_action.disabled = false
		_action.text = tr(&"SHOP_FREE") if offer.price == 0 else tr(&"SHOP_BUY") % offer.price
		_action.icon = null if offer.price == 0 else Fabric.SCRAPS_ICON
		_action.modulate = Color.WHITE if shop.can_buy(selected_slot) else POOR_TINT
		var why: StringName = offer.refusal(shop.build)
		_note.text = tr(why) if why != &"" else ""
		_second.visible = true
		_second.text = tr(&"SHOP_UNLOCK") if offer.locked else tr(&"SHOP_LOCK")
	elif selected_weapon != null:
		_detail_title.text = tr(selected_weapon.data.name_key)
		_detail_kind.text = _kind_and_paths(WeaponOffer.kind_of(selected_weapon.data, selected_weapon.level), selected_weapon.data.paths)
		_detail_text.text = WeaponOffer.describe(selected_weapon.data, selected_weapon.level)
		_action.text = tr(&"SHOP_SELL") % shop.sell_price_of(selected_weapon)
		_action.disabled = not shop.can_sell_weapon(selected_weapon)
		_note.text = tr(&"SHOP_LAST_WEAPON") if _action.disabled else ""
		_second.visible = shop.build.can_combine(selected_weapon)
		_second.text = tr(&"SHOP_COMBINE")
	elif selected_relic != null:
		_detail_title.text = tr(selected_relic.name_key)
		_detail_kind.text = _kind_and_paths(tr(StringName("RARITY_%d" % selected_relic.rarity)), selected_relic.paths)
		_detail_text.text = RelicOffer.describe(selected_relic, shop.build.relic_count(selected_relic.id))
		_action.text = tr(&"SHOP_SELL") % shop.relic_sell_price(selected_relic)
		_action.disabled = false
	else:
		_detail_title.text = tr(&"SHOP_EMPTY")
		_detail_kind.text = ""
		_detail_text.text = ""
		_action.text = "—"
		_action.icon = null


## The weapon whose family is explained: the one for sale or in hand that is selected.
func _family_selected() -> WeaponOffer:
	if selected_weapon != null:
		return WeaponOffer.new(selected_weapon.data, selected_weapon.level)
	return selected_offer() as WeaponOffer


func _kind_and_paths(kind: String, ids: Array[StringName]) -> String:
	var names: PackedStringArray = PackedStringArray([kind])
	for id: StringName in ids:
		var path: PathData = shop.config.paths.find(id) if shop.config.paths != null else null
		if path != null:
			names.append(tr(path.name_key))
	return "  ·  ".join(names)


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
	if not visible or not event.is_action_pressed(&"ui_cancel"):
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
	_line.text = "\u201c%s\u201d" % tr(key)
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
	var box: VBoxContainer = UiStyle.column(12)
	add_child(UiStyle.fit(box, 14.0))
	box.add_child(_build_head())
	_offers_box = UiStyle.row(16)
	box.add_child(_offers_box)
	_legend = UiStyle.row(18)
	_legend.name = "Legend"
	box.add_child(_legend)
	var middle: HBoxContainer = UiStyle.row(16)
	box.add_child(middle)
	middle.add_child(_build_detail())
	stats_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_child(stats_panel)
	var row: HBoxContainer = UiStyle.row(20, BoxContainer.ALIGNMENT_BEGIN)
	box.add_child(row)
	_owned_box = UiStyle.row(6, BoxContainer.ALIGNMENT_BEGIN)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0.0, OWNED_SIZE.y + 12.0)
	scroll.follow_focus = true
	scroll.add_child(_owned_box)
	row.add_child(scroll)
	_reroll = UiStyle.button("", 27, Vector2(330.0, 72.0), &"")
	_reroll.name = "Reroll"
	Fabric.with_scraps(Fabric.sewing_button(_reroll))
	_reroll.pressed.connect(press_reroll)
	row.add_child(_reroll)
	_next = UiStyle.button_key(&"SHOP_NEXT_WAVE", 29, Vector2(330.0, 72.0))
	_next.name = "NextWave"
	Fabric.sewing_button(_next)
	_next.pressed.connect(close_screen)
	row.add_child(_next)
	_sparks = UiSparks.new()
	_sparks.name = "Sparks"
	add_child(_sparks)


func _build_head() -> PanelContainer:
	var head: PanelContainer = PanelContainer.new()
	head.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.EDGE, Fabric.FELT, 0.0, 18.0))
	var line: HBoxContainer = UiStyle.row(26, BoxContainer.ALIGNMENT_BEGIN)
	head.add_child(line)
	_portrait = VendorPortrait.new()
	_portrait.name = "Vendor"
	line.add_child(_portrait)
	var words: VBoxContainer = UiStyle.column(0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(words)
	_title = UiStyle.heading("", 44)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	words.add_child(_title)
	_line = UiStyle.label("", 26, UiStyle.BONE)
	_line.name = "Line"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_line)
	_luz = ScrapsPatch.new()
	_luz.name = "Scraps"
	_luz.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(_luz)
	return head


func _build_detail() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Detail"
	panel.custom_minimum_size = DETAIL_SIZE
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD.darkened(0.1), Fabric.FELT, 0.0, 26.0))
	var column: VBoxContainer = UiStyle.column(4, BoxContainer.ALIGNMENT_BEGIN)
	panel.add_child(column)
	_detail_title = UiStyle.heading("", 36)
	_detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	column.add_child(_detail_title)
	_detail_kind = UiStyle.label("", 21, UiStyle.MUTED)
	column.add_child(_detail_kind)
	_detail_text = UiStyle.rich(24)
	_detail_text.name = "Text"
	_detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_detail_text)
	_note = UiStyle.label("", 21, UiStyle.RED)
	column.add_child(_note)
	var row: HBoxContainer = UiStyle.row(14, BoxContainer.ALIGNMENT_BEGIN)
	column.add_child(row)
	# The sale has a sound of its own.
	_action = UiStyle.button("", 29, ACTION_SIZE, &"")
	_action.name = "Action"
	Fabric.with_scraps(Fabric.sewing_button(_action))
	_action.pressed.connect(press_action)
	row.add_child(_action)
	_second = UiStyle.button("", 24, SMALL_ACTION_SIZE)
	_second.name = "Second"
	Fabric.sewing_button(_second)
	_second.pressed.connect(press_second)
	row.add_child(_second)
	return panel
