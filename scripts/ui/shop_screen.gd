class_name ShopScreen
extends CanvasLayer
## Shop between waves (placeholder UI; the vendor is just the word "Loja"). Buy, lock and
## reroll with the mouse or the controller (focus + A); "Próxima onda" closes it. Runs
## while the game is paused (PROCESS_MODE_ALWAYS). Until the options menu (Etapa 10) it
## also holds the damage numbers switch (Settings.show_damage_numbers).

signal closed()

var shop: ShopSystem

var _title: Label
var _luz: Label
var _offers_box: HBoxContainer
var _buy_buttons: Array[Button] = []
var _lock_buttons: Array[Button] = []
var _reroll: Button
var _next: Button
var _damage_numbers: Button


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
	if not _buy_buttons.is_empty() and not _buy_buttons[0].disabled:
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
	_title.text = tr(&"SHOP_TITLE")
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
			var name_label: Label = UiStyle.label(tr(offer.name_key()), 28, color)
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(name_label)
			col.add_child(UiStyle.label(tr(StringName("RARITY_%d" % offer.rarity)), 18, color))
			var desc: Label = UiStyle.label(tr(offer.description_key()), 20, Color(0.9, 0.9, 0.95))
			desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc.custom_minimum_size = Vector2(250.0, 110.0)
			col.add_child(desc)
			buy = UiStyle.button(tr(&"SHOP_BUY") % offer.price, 22, Vector2(250.0, 52.0))
			buy.disabled = not shop.can_buy(k)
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
	_damage_numbers.text = tr(&"OPTION_DAMAGE_NUMBERS_ON") if Settings.show_damage_numbers else tr(&"OPTION_DAMAGE_NUMBERS_OFF")
	_reroll.text = tr(&"SHOP_REROLL") % shop.reroll_cost()
	_reroll.disabled = GameState.luz < shop.reroll_cost()
	if visible and focus_slot >= 0:
		var target: Button = _buy_buttons[focus_slot] if not _buy_buttons[focus_slot].disabled else _next
		target.grab_focus.call_deferred()


func press_buy(slot: int) -> void:
	if shop.buy(slot):
		AudioManager.play_sfx(&"shop")
		refresh()


func press_lock(slot: int) -> void:
	shop.toggle_lock(slot)


## Damage numbers on / off (provisional place for the option, see the class comment).
func press_damage_numbers() -> void:
	Settings.show_damage_numbers = not Settings.show_damage_numbers
	refresh()


func press_reroll() -> void:
	if shop.reroll():
		refresh()


func _build() -> void:
	add_child(UiStyle.dim())
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 20)
	center.add_child(box)
	_title = UiStyle.label("", 64, Color(1.0, 0.85, 0.4))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_luz = UiStyle.label("", 30, Color(1.0, 0.9, 0.5))
	_luz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_luz)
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
	_damage_numbers = UiStyle.button("", 20, Vector2(320.0, 46.0))
	_damage_numbers.name = "DamageNumbers"
	_damage_numbers.pressed.connect(press_damage_numbers)
	var option_row: HBoxContainer = HBoxContainer.new()
	option_row.alignment = BoxContainer.ALIGNMENT_CENTER
	option_row.add_child(_damage_numbers)
	box.add_child(option_row)
