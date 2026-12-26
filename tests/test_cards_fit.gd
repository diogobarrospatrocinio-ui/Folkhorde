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
func _check(box: Control, about: String, seam: float = SEAM) -> void:
	var inside: Rect2 = box.get_global_rect().grow(-seam * box.get_global_transform().get_scale().x)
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
		# The label at the top of an offer sits on the border of the card, on its own piece of cloth.
		if words.get_parent().name == &"Tag":
			assert_true((words.get_parent() as Control).get_global_rect().grow(1.0).encloses(area), "%s: '%s' leaves its tag" % [about, text])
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
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		for offer: ShopOffer in offers:
			offer.price = 1234
			offer.locked = true
			shop.offers[0] = offer
			screen.refresh()
			await tree().process_frame
			await tree().process_frame
			var card: ShopCard = screen.find_child("Offer1", true, false) as ShopCard
			var about: String = "%s card %s" % [locale, offer.offer_id()]
			_check(card, about)
			_check_lines(card.effects, about)
			_check_price(card, about)
	# The whole text of each one, in "Ver tudo".
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		for offer: ShopOffer in offers:
			shop.offers[0] = offer
			screen.refresh()
			screen.press_full_text(0)
			await tree().process_frame
			await tree().process_frame
			_check(screen.stats_sheet.find_child("Item", true, false) as Control, "%s whole text of %s" % [locale, offer.offer_id()])
			screen.stats_sheet.close_sheet()
	screen.queue_free()
	shop.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	TranslationServer.set_locale("pt_BR")


## At most three lines on a card, never smaller than 12 pixels on a phone.
func _check_lines(effects: RichTextLabel, about: String) -> void:
	assert_true(effects.get_line_count() <= ShopCard.MOST_LINES, "%s: %d lines ('%s')" % [about, effects.get_line_count(), effects.get_parsed_text()])
	assert_true(effects.get_theme_font_size(&"normal_font_size") >= ShopCard.SMALLEST, "%s: large enough" % about)


## The price is under the text, never over it.
func _check_price(card: ShopCard, about: String) -> void:
	var ends: float = card.effects.position.y + float(card.effects.get_content_height())
	assert_true(ends <= card.price.position.y, "%s: the text ends at %.0f, the price starts at %.0f ('%s')" % [about, ends, card.price.position.y, card.effects.get_parsed_text()])


## The door that gives one offer more: the six are whole on the page, side by side, with every
## text inside its card and above its price.
func test_six_offers_are_whole_in_sight() -> void:
	GameState.start_run(5)
	var shop: ShopSystem = ShopSystem.new()
	shop.config = SHOP
	runner.add_child(shop)
	var build: RunBuild = RunBuild.new()
	build.add_weapon(SHOP.weapons[0], 1, 20)
	var screen: ShopScreen = ShopScreen.new()
	runner.add_child(screen)
	screen.setup(shop)
	shop.extra_offers = 1
	shop.open_shop(3, build)
	screen.open_screen()
	assert_eq(shop.offers.size(), 6, "six offers")
	var offers: Array[ShopOffer] = []
	for relic: RelicData in SHOP.relics:
		offers.append(RelicOffer.new(relic))
	for totem: TotemData in SHOP.totems:
		offers.append(TotemOffer.new(totem))
	for weapon: WeaponData in SHOP.weapons:
		for level: int in range(1, weapon.max_level + 1):
			offers.append(WeaponOffer.new(weapon, level))
		for defect: DefectData in SHOP.defects:
			var bargain: WeaponOffer = WeaponOffer.new(weapon, 1)
			bargain.defect = defect
			offers.append(bargain)
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		for from: int in range(0, offers.size(), 6):
			for k: int in 6:
				shop.offers[k] = offers[(from + k) % offers.size()]
				shop.offers[k].price = 1234
			for picked: int in [0, 5] as Array[int]:
				screen.press_card(picked)
				await tree().process_frame
				await tree().process_frame
				var page: Rect2 = (screen.find_child("Page", true, false) as Control).get_global_rect()
				var before: Rect2 = Rect2()
				for k: int in 6:
					var card: ShopCard = screen.find_child("Offer%d" % (k + 1), true, false) as ShopCard
					var area: Rect2 = card.get_global_rect()
					var about: String = "%s six offers, %s" % [locale, shop.offers[k].offer_id()]
					assert_true(page.encloses(area), "%s: whole on the page" % about)
					assert_true(k == 0 or before.end.x <= area.position.x, "%s: beside the one before it" % about)
					before = area
					_check(card, about)
					_check_price(card, about)
					assert_true(card.effects.get_theme_font_size(&"normal_font_size") >= ShopCard.SMALLEST, "%s: large enough" % about)
					if shop.offers[k].defect != null:
						assert_true(card.effects.get_parsed_text().contains(shop.offers[k].defect.card_line().number), "%s: the defect is in sight" % about)
	screen.queue_free()
	shop.queue_free()
	await tree().process_frame
	GameState.start_run(0)
	TranslationServer.set_locale("pt_BR")


## The ficha, the three cards, the options and the details of each sock, in both languages.
func test_every_text_of_each_sock_fits() -> void:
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
			_check(select.find_child("About", true, false) as Control, "%s ficha %s" % [locale, sock.id])
			for card: PickCard in select.cards():
				_check(card, "%s %s %s" % [locale, sock.id, card.name], 8.0)
				assert_true(card.sentence_lines() <= PickCard.MOST_LINES, "%s %s: '%s'" % [locale, card.name, card.sentence.text])
			for strip: Node in select.find_child("Lines", true, false).get_children():
				_check(strip as Control, "%s %s %s" % [locale, sock.id, strip.name], 3.0)
			select.open_details()
			await tree().process_frame
			_check(select.details.find_child("Panel", true, false) as Control, "%s details of %s" % [locale, sock.id])
			select.close_details()
			for kind: GuardianSelect.Kind in GuardianSelect.Kind.values() as Array[GuardianSelect.Kind]:
				select.open_options(kind)
				await tree().process_frame
				for k: int in select.options.buttons().size():
					select.options.tell(k)
					var option: PickCard = select.options.buttons()[k] as PickCard
					_check(option, "%s %s" % [locale, option.name], 3.0)
					assert_true(option.sentence_lines() <= PickCard.MOST_LINES, "%s %s: '%s'" % [locale, option.name, option.sentence.text])
					_check(select.options.find_child("RulePanel", true, false) as Control, "%s rule of %s" % [locale, option.name])
				select.options.close()
	select.queue_free()
	await tree().process_frame
	TranslationServer.set_locale("pt_BR")


func test_the_defect_of_a_bargain_is_always_in_sight() -> void:
	var most: float = float(ShopCard.MOST_LINES)
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		for defect: DefectData in SHOP.defects:
			for weapon: WeaponData in SHOP.weapons:
				var offer: WeaponOffer = WeaponOffer.new(weapon, 1)
				offer.defect = defect
				assert_true(EffectLine.measure(offer.card_lines(), ShopCard.SMALLEST, ShopCard.WIDTH, 1.12).x <= most, "%s: %s with %s" % [locale, weapon.id, defect.id])
			for relic: RelicData in SHOP.relics:
				if relic.rarity != RelicData.Rarity.COMMON or relic.modifiers.size() != 1 or relic.short_key != &"":
					continue
				var find: RelicOffer = RelicOffer.new(relic)
				find.defect = defect
				assert_true(EffectLine.measure(find.card_lines(), ShopCard.SMALLEST, ShopCard.WIDTH, 1.12).x <= most, "%s: %s with %s" % [locale, relic.id, defect.id])
	TranslationServer.set_locale("pt_BR")
