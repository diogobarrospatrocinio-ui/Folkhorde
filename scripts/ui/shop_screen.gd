class_name ShopScreen
extends CanvasLayer
## Shop between waves (placeholder UI). Pedro Malasartes keeps it and mocks the player on every
## purchase, reroll and empty wallet (VendorConfig). Buy, lock and reroll with the mouse or
## the controller (focus + A); "Próxima onda" closes it. Runs while the game is paused
## (PROCESS_MODE_ALWAYS).

signal closed()

var shop: ShopSystem

const POOR_TINT: Color = Color(1.0, 1.0, 1.0, 0.5)

var _portrait: VendorPortrait
var _line: Label
var _last_line: StringName = &""
var _title: Label
var _luz: Label
var _offers_box: HBoxContainer
var _buy_buttons: Array[Button] = []
var _lock_buttons: Array[Button] = []
var _sparks: UiSparks
var _bounce_tween: Tween
var _reroll: Button
var _next: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func setup(shop_system: ShopSystem) -> void:
	shop = shop_system
	shop.offers_changed.connect(refresh)


func open_screen() -> void:
	visible = true
	refresh()
	_portrait.config = shop.config.vendor
	var gifts: bool = false
	for offer: ShopOffer in shop.offers:
		gifts = gifts or (offer != null and offer.gift)
	if shop.config.vendor != null:
		say(shop.config.vendor.gift if gifts else shop.config.vendor.greetings)
	if not _buy_buttons.is_empty() and shop.can_buy(0):
		_buy_buttons[0].grab_focus.call_deferred()
	else:
		_next.grab_focus.call_deferred()


func close_screen() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func refresh() -> void:
	if shop == null:
		return
	_title.text = tr(&"SHOP_TITLE") if shop.config.vendor == null else tr(&"SHOP_TITLE_OF") % tr(shop.config.vendor.name_key)
	_luz.text = tr(&"HUD_LUZ") % GameState.luz
	var focused: Control = get_viewport().gui_get_focus_owner() if visible else null
	var focus_slot: int = _buy_buttons.find(focused as Button)
	for child: Node in _offers_box.get_children():
		child.queue_free()
	_buy_buttons.clear()
	_lock_buttons.clear()
	for k: int in shop.offers.size():
		var offer: ShopOffer = shop.offers[k]
		var panel: PanelContainer = PanelContainer.new()
		panel.custom_minimum_size = Vector2(290.0, 330.0)
		var col: VBoxContainer = VBoxContainer.new()
		col.add_theme_constant_override(&"separation", 10)
		panel.add_child(col)
		var buy: Button
		var lock: Button
		if offer == null:
			panel.add_theme_stylebox_override(&"panel", UiStyle.panel_style(Color(0.3, 0.3, 0.35)))
			col.add_child(UiStyle.label(tr(&"SHOP_EMPTY"), 24, Color(0.6, 0.6, 0.65)))
			buy = UiStyle.button(tr(&"SHOP_BUY") % 0, 22, Vector2(250.0, 52.0))
			buy.disabled = true
			lock = UiStyle.button(tr(&"SHOP_LOCK"), 20, Vector2(250.0, 44.0))
			lock.disabled = true
			# Kept (hidden) so the button lists stay aligned with the offer slots.
			buy.visible = false
			lock.visible = false
		else:
			var color: Color = shop.rarity_color(offer)
			panel.add_theme_stylebox_override(&"panel", UiStyle.panel_style(color))
			var name_label: Label = UiStyle.label(offer.title(), 28, color)
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(name_label)
			col.add_child(UiStyle.label(tr(StringName("RARITY_%d" % offer.rarity)), 18, color))
			var desc: Label = UiStyle.label(offer.description(), 20, Color(0.9, 0.9, 0.95))
			desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc.custom_minimum_size = Vector2(250.0, 110.0)
			col.add_child(desc)
			buy = UiStyle.button(tr(&"SHOP_FREE") if offer.price == 0 else tr(&"SHOP_BUY") % offer.price, 22, Vector2(250.0, 52.0))
			# Too dear: still pressable, the vendor has something to say about it.
			buy.modulate = Color.WHITE if shop.can_buy(k) else POOR_TINT
			buy.pressed.connect(press_buy.bind(k))
			lock = UiStyle.button(tr(&"SHOP_UNLOCK") if offer.locked else tr(&"SHOP_LOCK"), 20, Vector2(250.0, 44.0))
			lock.pressed.connect(press_lock.bind(k))
		buy.name = "Buy%d" % (k + 1)
		lock.name = "Lock%d" % (k + 1)
		col.add_child(buy)
		col.add_child(lock)
		_offers_box.add_child(panel)
		_buy_buttons.append(buy)
		_lock_buttons.append(lock)
	_reroll.text = tr(&"SHOP_REROLL") % shop.reroll_cost()
	_reroll.modulate = Color.WHITE if GameState.luz >= shop.reroll_cost() else POOR_TINT
	if visible and focus_slot >= 0:
		var target: Button = _buy_buttons[focus_slot] if shop.can_buy(focus_slot) else _next
		target.grab_focus.call_deferred()


func press_buy(slot: int) -> void:
	var offer: ShopOffer = shop.offers[slot] if slot < shop.offers.size() else null
	if shop.buy(slot):
		AudioManager.play_sfx(&"shop")
		_sparks.burst_on(_buy_buttons[slot].get_parent() as Control, shop.rarity_color(offer))
		_bounce(_luz)
		if shop.config.vendor != null:
			say(shop.config.vendor.bought)
		refresh()
	elif shop.config.vendor != null and slot < shop.offers.size() and shop.offers[slot] != null:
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


## One line of the vendor.
func say(lines: Array[StringName]) -> void:
	var key: StringName = shop.config.vendor.pick(lines, _last_line)
	if key == &"":
		return
	_last_line = key
	_line.text = "\u201c%s\u201d" % tr(key)
	_portrait.speak()
	AudioManager.play_sfx(&"malasartes")


## The Luz counter jumps when it changes.
func _bounce(label: Label) -> void:
	if _bounce_tween != null:
		_bounce_tween.kill()
	label.pivot_offset = Vector2(0.0, label.size.y * 0.5)
	label.scale = Vector2.ONE * 1.35
	_bounce_tween = create_tween()
	_bounce_tween.tween_property(label, ^"scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The last line said (translation key; tests).
func last_line() -> StringName:
	return _last_line


func _build() -> void:
	add_child(UiStyle.dim())
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 20)
	center.add_child(box)
	var head: HBoxContainer = HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override(&"separation", 24)
	box.add_child(head)
	_portrait = VendorPortrait.new()
	_portrait.name = "Vendor"
	head.add_child(_portrait)
	var words: VBoxContainer = VBoxContainer.new()
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.custom_minimum_size = Vector2(820.0, 0.0)
	head.add_child(words)
	_title = UiStyle.label("", 44, Color(1.0, 0.85, 0.4))
	words.add_child(_title)
	_line = UiStyle.label("", 26, Color(0.95, 0.93, 1.0))
	_line.name = "Line"
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_line)
	_luz = UiStyle.label("", 28, Color(1.0, 0.9, 0.5))
	words.add_child(_luz)
	_offers_box = HBoxContainer.new()
	_offers_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_offers_box.add_theme_constant_override(&"separation", 20)
	box.add_child(_offers_box)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 24)
	box.add_child(row)
	_reroll = UiStyle.button("", 26, Vector2(320.0, 62.0))
	_reroll.name = "Reroll"
	_reroll.pressed.connect(press_reroll)
	row.add_child(_reroll)
	_next = UiStyle.button(tr(&"SHOP_NEXT_WAVE"), 26, Vector2(320.0, 62.0))
	_next.name = "NextWave"
	_next.pressed.connect(close_screen)
	row.add_child(_next)
	_sparks = UiSparks.new()
	_sparks.name = "Sparks"
	add_child(_sparks)
