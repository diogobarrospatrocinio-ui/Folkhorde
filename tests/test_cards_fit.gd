extends UnitTest
## No text of a card leaves its border, in Portuguese and in English: every Costura and
## attribute at each level, every evolution, every upgrade of a Truque, every weapon and find of
## the shop. Each card is laid out for real and measured.

const LEVELS: LevelUpConfig = preload("res://data/level_up_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const LOCALES: PackedStringArray = ["pt_BR", "en"]
## The seam of the card runs this far from its edge.
const SEAM: float = 12.0


## Everything written inside [param box] stays inside its seam. Call it two frames after the
## cards were added.
func _check(box: Control, about: String) -> void:
	var inside: Rect2 = box.get_global_rect().grow(-SEAM * box.get_global_transform().get_scale().x)
	var written: int = 0
	for node: Node in box.find_children("*", "Control", true, false):
		var words: Control = node as Control
		var area: Rect2 = words.get_global_rect()
		var text: String = ""
		var k: float = words.get_global_transform().get_scale().x
		if words is RichTextLabel:
			var rich: RichTextLabel = words
			text = rich.get_parsed_text()
			area.size.y = maxf(area.size.y, float(rich.get_content_height()) * k)
			area.size.x = maxf(area.size.x, float(rich.get_content_width()) * k)
		elif words is Label or words is Button:
			text = str(words.get(&"text"))
			area.size = area.size.max(words.get_combined_minimum_size() * k)
		if text == "" or not words.is_visible_in_tree():
			continue
		written += 1
		assert_true(inside.encloses(area), "%s: '%s' %s leaves %s" % [about, text.left(30), area, inside])
	assert_true(written > 0, "%s: has text" % about)


func _check_all(cards: Dictionary[Control, String]) -> void:
	await tree().process_frame
	await tree().process_frame
	for card: Control in cards:
		_check(card, cards[card])
		card.queue_free()
	await tree().process_frame


func test_every_level_up_card_keeps_its_text_inside() -> void:
	var screen: LevelUpScreen = LevelUpScreen.new()
	screen.system = LevelUpSystem.new()
	screen.system.config = LEVELS
	runner.add_child(screen)
	var cards: Array[LevelUpCard] = []
	for boon: BoonData in LEVELS.boons + LEVELS.attributes:
		for level: int in range(1, boon.max_level + 1):
			cards.append(LevelUpCard.for_boon(boon, level))
	for item: EvolutionData in LEVELS.evolutions:
		cards.append(LevelUpCard.for_evolution(item))
	assert_true(cards.size() > 40, "all the cards were found (%d)" % cards.size())
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		var made: Dictionary[Control, String] = {}
		for card: LevelUpCard in cards:
			var b: Button = screen.make_card(card, 0)
			runner.add_child(b)
			made[b] = "%s %s %d" % [locale, card.name_key(), card.new_level]
		await _check_all(made)
	screen.system.free()
	screen.queue_free()
	TranslationServer.set_locale("pt_BR")


func test_every_upgrade_of_a_trick_keeps_its_text_inside() -> void:
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		var made: Dictionary[Control, String] = {}
		for file: String in DirAccess.get_files_at("res://data/tricks"):
			var trick: TrickData = load("res://data/tricks/" + file) as TrickData
			for upgrade: TrickUpgradeData in trick.first_upgrades + trick.second_upgrades:
				var b: Button = TrickScreen.card_for(trick, upgrade, 1, 0)
				runner.add_child(b)
				made[b] = "%s %s" % [locale, upgrade.name_key]
		assert_true(made.size() >= 16, "all the upgrades were found")
		await _check_all(made)
	TranslationServer.set_locale("pt_BR")


func test_every_offer_of_the_shop_keeps_its_text_inside() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	runner.add_child(shop)
	var build: RunBuild = RunBuild.new()
	build.add_weapon(SHOP.weapons[0], 1, 20)
	var screen: ShopScreen = ShopScreen.new()
	runner.add_child(screen)
	screen.setup(shop)
	shop.open_shop(3, build)
	screen.open_screen()
	var offers: Array[ShopOffer] = []
	for relic: RelicData in SHOP.relics:
		offers.append(RelicOffer.new(relic))
	for weapon: WeaponData in SHOP.weapons:
		for level: int in range(1, weapon.max_level + 1):
			offers.append(WeaponOffer.new(weapon, level))
	var detail: Control = screen.find_child("Detail", true, false) as Control
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		for offer: ShopOffer in offers:
			offer.price = 1234
			offer.locked = true
			shop.offers[0] = offer
			screen.refresh()
			await tree().process_frame
			await tree().process_frame
			_check(screen.find_child("Offer1", true, false) as Control, "%s card %s" % [locale, offer.offer_id()])
			_check(detail, "%s detail %s" % [locale, offer.offer_id()])
			assert_true(detail.get_combined_minimum_size().y <= ShopScreen.DETAIL_SIZE.y + 1.0, "%s detail %s grew to %s" % [locale, offer.offer_id(), detail.get_combined_minimum_size()])
	screen.queue_free()
	shop.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	TranslationServer.set_locale("pt_BR")


## The lines of the ficha take all the room and never more than it, in both languages.
func test_the_ficha_of_each_sock_fits_with_large_letters() -> void:
	var socks: SockSet = load("res://data/guardians/sock_set.tres") as SockSet
	var select: GuardianSelect = GuardianSelect.new()
	select.socks = socks
	runner.add_child(select)
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		select.open_screen(false)
		for sock: GuardianData in socks.socks:
			select.look_at_sock(sock)
			await tree().process_frame
			await tree().process_frame
			var about: Control = select.find_child("About", true, false) as Control
			_check(about, "%s ficha %s" % [locale, sock.id])
			_check(select.find_child("Detail", true, false) as Control, "%s power %s" % [locale, sock.id])
			assert_true(about.get_combined_minimum_size().y <= GuardianSelect.PANEL_HEIGHT + 1.0, "%s %s: %s" % [locale, sock.id, about.get_combined_minimum_size()])
			var letters: int = GuardianSelect.letters_for(sock.card_texts(true), sock.card_texts(false))
			assert_true(letters >= 44, "%s %s: letters of %d" % [locale, sock.id, letters])
	select.queue_free()
	await tree().process_frame
	TranslationServer.set_locale("pt_BR")
