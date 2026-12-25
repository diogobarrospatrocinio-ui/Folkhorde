extends UnitTest
## The shop with the effect on each card ("loja nova"): the price is the button that buys, my
## weapons with their damage per second, what a purchase would change, "Ver tudo", and all of it
## with a finger, a mouse, a keyboard or a controller.

const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const ZARABATANA: WeaponData = preload("res://data/weapons/zarabatana.tres")
const BORDUNA: WeaponData = preload("res://data/weapons/borduna.tres")

var _shop: ShopSystem
var _screen: ShopScreen
var _build: RunBuild


func _open(slots: int = 4) -> void:
	GameState.start_run(5)
	_shop = ShopSystem.new()
	_shop.config = SHOP
	runner.add_child(_shop)
	_build = RunBuild.new()
	_build.weapon_slots = slots
	_build.add_weapon(ZARABATANA, 1, 20)
	_screen = ShopScreen.new()
	runner.add_child(_screen)
	_screen.setup(_shop)
	GameState.luz = 1000
	_shop.open_shop(3, _build)
	_shop.offers[0] = _offer(WeaponOffer.new(BORDUNA, 2), 40)
	_shop.offers[1] = _offer(RelicOffer.new(load("res://data/relics/voto_de_silencio.tres") as RelicData), 30)
	_screen.open_screen()
	await tree().process_frame


func _offer(offer: ShopOffer, cost: int) -> ShopOffer:
	offer.price = cost
	return offer


func _close() -> void:
	_screen.queue_free()
	_shop.queue_free()
	await tree().process_frame
	GameState.start_run(0)


func _card(slot: int) -> ShopCard:
	return _screen.find_child("Offer%d" % (slot + 1), true, false) as ShopCard


func _halo(b: Control) -> Color:
	return (b.get_theme_stylebox(&"normal") as StitchBox).halo


func _click(button: MouseButton, pressed: bool) -> InputEventMouseButton:
	var out: InputEventMouseButton = InputEventMouseButton.new()
	out.button_index = button
	out.pressed = pressed
	return out


func test_the_price_buys_and_the_card_only_selects() -> void:
	await _open()
	_card(0).pressed.emit()
	assert_eq([_screen.selected_slot, _shop.purchases], [0, 0], "the card only selects")
	_card(0).padlock.pressed.emit()
	assert_true(_shop.offers[0].locked, "the padlock keeps it")
	assert_eq(_card(0).tag, tr(&"SHOP_LOCKED"), "and the card says so")
	_card(1).price.pressed.emit()
	assert_eq([_shop.purchases, _build.relics.size()], [1, 1], "the price buys")
	await _close()


func test_the_damage_per_second_follows_the_attributes() -> void:
	GameState.start_run(5)
	var base: float = WeaponPower.per_second(BORDUNA, 1)
	var critical: float = clampf(BORDUNA.crit_bonus + GameState.stats.value(StatModifierData.Stat.WEAPON_CRIT), 0.0, 1.0)
	var spin: SpinWeaponData = BORDUNA as SpinWeaponData
	assert_almost(base, spin.damage[0] / spin.interval[0] * (1.0 + critical * (WeaponSystem.CRIT_MULTIPLIER - 1.0)), 0.01, "damage, rhythm and the average of the criticals")
	var more: StatModifierData = StatModifierData.new()
	more.stat = StatModifierData.Stat.WEAPON_DAMAGE
	more.value = 0.5
	GameState.stats.set_source(&"test", [more] as Array[StatModifierData])
	assert_almost(WeaponPower.per_second(BORDUNA, 1), base * 1.5, 0.01, "+50% damage")
	for weapon: WeaponData in SHOP.weapons:
		for level: int in range(1, weapon.max_level + 1):
			assert_true(WeaponPower.per_second(weapon, level) > 0.0, "%s %d does damage" % [weapon.id, level])
			assert_eq(WeaponPower.card_lines(weapon, level, false).size(), 3 if weapon.last_key != &"" else 2, "%s: the damage, the effect and what the last level brings" % weapon.id)
	GameState.start_run(0)


func test_green_and_yellow_are_only_for_weapons_that_combine() -> void:
	await _open()
	assert_eq(_halo(_screen.weapons_panel.buttons[0]), Color.TRANSPARENT, "nothing to combine with")
	_shop.offers[0] = _offer(WeaponOffer.new(ZARABATANA, 1), 40)
	_screen._select(-1)
	assert_eq(_halo(_screen.weapons_panel.buttons[0]), ShopCard.GREEN, "green: my weapon")
	assert_eq(_halo(_card(0)), ShopCard.GREEN, "and the offer")
	assert_eq(_card(0).tag, tr(&"SHOP_TAG_COMBINE") % ShopScreen.roman(2), "which says what it becomes")
	for slot: int in range(1, _shop.offers.size()):
		if _shop.offers[slot] != null and not _shop.offers[slot] is WeaponOffer:
			assert_false(_halo(_card(slot)) in [ShopCard.GREEN, Fabric.YELLOW], "offer %d has no such colour" % slot)
	_shop.offers[0] = null
	_build.add_weapon(ZARABATANA, 1, 20)
	_screen.refresh()
	for k: int in 2:
		assert_eq(_halo(_screen.weapons_panel.buttons[k]), Fabric.YELLOW, "yellow: two of mine")
	assert_true((_screen.find_child("Notice", true, false) as Label).text.contains(tr(ZARABATANA.name_key)), "with a notice")
	_screen.weapons_panel.buttons[0].pressed.emit()
	assert_true((_screen.find_child("Combine", true, false) as Button).visible, "touching one offers to combine")
	assert_true((_screen.find_child("Sell", true, false) as Button).visible, "or to sell")
	(_screen.find_child("Combine", true, false) as Button).pressed.emit()
	assert_eq([_build.weapons.size(), _build.weapons[0].level], [1, 2], "combined")
	await _close()


func test_an_attribute_that_changes_takes_the_place_of_one_that_does_not() -> void:
	await _open()
	var usual: Array[StatModifierData.Stat] = _screen.stats_panel.shown()
	assert_eq(usual.size(), 4, "four in sight")
	var relic: RelicData = null
	for item: RelicData in SHOP.relics:
		if item.modifiers.size() == 1 and StatText.ATTRIBUTES.has(item.modifiers[0].stat) and not usual.has(item.modifiers[0].stat) and not item.modifiers[0].stat in usual:
			relic = item
			break
	assert_true(relic != null, "an item that changes another one")
	_shop.offers[1] = _offer(RelicOffer.new(relic), 30)
	_screen.press_card(1)
	assert_eq(_screen.stats_panel.shown().size(), 4, "still four")
	assert_true(_screen.stats_panel.shown().has(relic.modifiers[0].stat), "%s is in sight" % relic.id)
	assert_true(_screen.stats_panel.changed().has(relic.modifiers[0].stat), "with before and after")
	assert_true(_screen.stats_panel.line_text(relic.modifiers[0].stat).contains("›"), _screen.stats_panel.line_text(relic.modifiers[0].stat))
	_screen._select(-1)
	assert_eq(_screen.stats_panel.shown(), usual, "back to the four of the sock")
	await _close()


func test_the_whole_text_with_a_long_touch_or_the_right_button() -> void:
	await _open()
	_card(1)._gui_input(_click(MOUSE_BUTTON_LEFT, true))
	_card(1)._process(ShopCard.HOLD_SECONDS + 0.1)
	assert_true(_screen.stats_sheet.visible, "a long touch opens Ver tudo")
	assert_eq(_screen.selected_slot, 1, "about that card")
	assert_eq(_shop.purchases, 0, "and buys nothing")
	_screen.stats_sheet.close_sheet()
	_card(0)._gui_input(_click(MOUSE_BUTTON_RIGHT, true))
	assert_true(_screen.stats_sheet.visible, "so does the right button")
	assert_eq(_screen.selected_slot, 0, "about the other card")
	assert_eq(_screen.stats_sheet.find_child("All", true, false).get_child_count(), StatText.ATTRIBUTES.size(), "the 14 attributes")
	_screen.stats_sheet.close_sheet()
	(_screen.find_child("SeeAll", true, false) as Button).pressed.emit()
	assert_true(_screen.stats_sheet.visible, "and its own button")
	await _close()


func test_six_weapons_and_many_finds_fit() -> void:
	await _open(6)
	for k: int in 5:
		_build.add_weapon(SHOP.weapons[k + 1], 1 + k % 3, 20)
	for relic: RelicData in SHOP.relics:
		if _build.relics.size() < 9:
			_build.add_relic(relic)
	_screen.refresh()
	await tree().process_frame
	var inside: Rect2 = _screen.weapons_panel.get_global_rect()
	assert_eq(_screen.weapons_panel.buttons.size(), 6, "six weapons")
	for b: Button in _screen.weapons_panel.buttons:
		assert_true(inside.encloses(b.get_global_rect()), "%s is inside" % b.name)
	var more: Label = _screen.find_child("MoreFinds", true, false).find_children("*", "Label", true, false)[0] as Label
	var seen: int = _screen.stats_panel.find_children("Relic*", "Button", true, false).size()
	assert_true(more.visible and more.text == "+%d" % (_build.relics.size() - seen), "the others are counted: %s" % more.text)
	assert_true(_screen.find_child("Relic%d" % _build.relics.size(), true, false) != null, "the newest one is in sight")
	await _close()


## 88 units are 44 points of a phone of 844 × 390; 24 are 12.
func test_everything_is_large_enough_for_a_phone() -> void:
	await _open(6)
	for k: int in 5:
		_build.add_weapon(SHOP.weapons[k + 1], 1, 20)
	_screen.refresh()
	_screen.press_weapon(0)
	await tree().process_frame
	for node: Node in _screen.find_children("*", "Button", true, false):
		var b: Button = node as Button
		# The four attributes only show; the text of each one is in "Ver tudo".
		if not b.is_visible_in_tree() or b.focus_mode == Control.FOCUS_NONE or b is StatPlate:
			continue
		assert_true(b.size.y >= 76.0 and b.size.x >= 76.0, "%s: %s" % [b.name, b.size])
	for called: String in ["Combine", "Sell"]:
		var b: Button = _screen.find_child(called, true, false) as Button
		assert_true(_screen.weapons_panel.get_global_rect().encloses(b.get_global_rect()), "%s stays in its panel" % called)
	for node: Node in _screen.find_children("*", "Label", true, false):
		var words: Label = node as Label
		if words.is_visible_in_tree() and words.text.length() > 3:
			assert_true(words.get_theme_font_size(&"font_size") >= 22, "'%s' has letters of %d" % [words.text, words.get_theme_font_size(&"font_size")])
	await _close()


func test_the_controller_reaches_card_price_padlock_and_weapons() -> void:
	await _open()
	var card: ShopCard = _card(0)
	assert_eq(card.find_valid_focus_neighbor(SIDE_BOTTOM), card.price, "down: the price")
	assert_eq(card.find_valid_focus_neighbor(SIDE_TOP), card.padlock, "up: the padlock")
	assert_eq(card.find_valid_focus_neighbor(SIDE_RIGHT), _card(1), "right: the next one")
	assert_true(card.price.find_valid_focus_neighbor(SIDE_BOTTOM) != null, "and on to the weapons")
	card.grab_focus()
	card.pressed.emit()
	await tree().process_frame
	assert_eq(String(_screen.get_viewport().gui_get_focus_owner().name), "Buy1", "A goes to the price")
	await _close()
