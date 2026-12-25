extends UnitTest
## Grande Atualização, section 4: the ficha and the rules of every item are written with the
## numbers of the data, so no text can promise something else than what the game does.

const SOCKS: SockSet = preload("res://data/guardians/sock_set.tres")
const CHIMES: ChimeConfig = preload("res://data/chime_config.tres")
const SHOP: ShopConfig = preload("res://data/shop_config.tres")
const LEVEL_UP: LevelUpConfig = preload("res://data/level_up_config.tres")
const CROWD: CrowdConfig = preload("res://data/crowd_config.tres")
const LOCALES: PackedStringArray = ["pt_BR", "en"]
## Numbers of a GuardianData that every sock shows in the line below its ficha.
const BASE_KEYS: Array[StringName] = [&"SOCK_BASE", &"SOCK_BASE_CREW", &"SOCK_BASE_HIT"]


func _in_both(check: Callable) -> void:
	var before: String = TranslationServer.get_locale()
	for locale: String in LOCALES:
		TranslationServer.set_locale(locale)
		check.call(locale)
	TranslationServer.set_locale(before)


## The sentence exists, has no digit typed in it and every {place} is a number of the data.
func _check(key: StringName, data: Resource, over: Dictionary = {}) -> void:
	_in_both(func(locale: String) -> void:
		var raw: String = TranslationServer.translate(key)
		assert_ne(raw, String(key), "%s has a text in %s" % [key, locale])
		var words: String = raw
		for place: String in RuleText.places(raw):
			words = words.replace("{%s}" % place, "")
			var path: String = place.trim_suffix("%").trim_suffix("+").trim_suffix("-")
			var found: Variant = RuleText.look_up(path, data, over)
			assert_true(found is float or found is int, "%s (%s): {%s} is a number of the data" % [key, locale, place])
		assert_true(RegEx.create_from_string("[0-9]").search(words) == null, "%s (%s) has a number typed by hand: %s" % [key, locale, raw]))


func test_every_truque_and_upgrade_says_its_own_numbers() -> void:
	var count: int = 0
	for sock: GuardianData in SOCKS.socks:
		for trick: TrickData in sock.tricks:
			count += 1
			_check(trick.rule_key, trick)
			assert_true(trick.cooldown >= 6.0 and trick.cooldown <= 8.0, "%s: 6 to 8 s" % trick.id)
			for pair: Array[TrickUpgradeData] in [trick.first_upgrades, trick.second_upgrades] as Array[Array]:
				assert_eq(pair.size(), 2, "%s: 1 of 2" % trick.id)
				for upgrade: TrickUpgradeData in pair:
					_check(upgrade.rule_key, trick, upgrade.changes)
					assert_true(not upgrade.changes.is_empty(), "%s changes something" % upgrade.id)
					for property: StringName in upgrade.changes:
						assert_true(property in trick, "%s: %s is a value of the Truque" % [upgrade.id, property])
						assert_ne(trick.get(property), upgrade.changes[property], "%s: %s really changes" % [upgrade.id, property])
	assert_eq(count, 8, "8 Truques")


func test_every_badalada_says_its_own_numbers() -> void:
	assert_eq(CHIMES.chimes.size(), 8, "8 Badaladas")
	var free: int = 0
	var winners: Array[StringName] = []
	for chime: ChimeData in CHIMES.chimes:
		_check(chime.rule_key, chime)
		if chime.alone_rule_key != &"":
			_check(chime.alone_rule_key, chime)
		assert_true(chime.duration >= 5.0 and chime.duration <= 8.0, "%s: 5 to 8 s" % chime.id)
		if chime.unlock_sock == &"":
			free += 1
		else:
			assert_false(winners.has(chime.unlock_sock), "one for each sock")
			winners.append(chime.unlock_sock)
	assert_eq([free, winners.size()], [4, 4], "4 free, 4 to win")


## Every line of the ficha is filled from the data, and everything a sock has of its own is in
## one of them.
func test_the_ficha_tells_everything() -> void:
	for sock: GuardianData in SOCKS.socks:
		var told: String = ""
		var good: int = 0
		var bad: int = 0
		for line: SockLineData in sock.card_lines:
			_check(line.key, sock)
			if line.ready:
				told += TranslationServer.translate(line.key)
				good += 1 if line.good else 0
				bad += 0 if line.good else 1
		assert_true(good > 0 and bad > 0, "%s has an advantage and a price" % sock.id)
		for key: StringName in BASE_KEYS:
			_check(key, sock)
			told += TranslationServer.translate(key)
		for modifier: StatModifierData in sock.passive_modifiers:
			assert_true(told.contains("{mod.%s" % StatModifierData.Stat.find_key(modifier.stat)), "%s: the ficha tells %s" % [sock.id, StatModifierData.Stat.find_key(modifier.stat)])
		for rule: Array in [
				[sock.ally_cap_hard > 0, "{ally_cap_hard}"], [sock.max_hp_limit > 0.0, "{max_hp_limit}"],
				[not is_equal_approx(sock.wave_heal_factor, 1.0), "{wave_heal_factor-%}"], [sock.freed_power != null, "{freed_power.per_toy%}"],
				[sock.freed_power != null, "{freed_power.most%}"], [sock.freed_power != null, "{freed_power.keep%}"], [sock.freed_power != null, "{freed_power.heal}"], [sock.freed_power != null, "{freed_power.toys_per_heal}"], [sock.dodge_blast != null, "{dodge_blast.damage}"],
				[sock.dodge_blast != null, "{dodge_blast.crit_per_dodge%}"], [sock.dodge_blast != null, "{dodge_blast.crit_most%}"],
				[not is_equal_approx(sock.body_scale, 1.0), "{body_scale%}"]] as Array[Array]:
			if rule[0] as bool:
				assert_true(told.contains(rule[1] as String), "%s: the ficha tells %s" % [sock.id, rule[1]])


## Parte 2 turned on the lines that spoke of the Remendados and of the pieces on the weapons.
func test_every_line_of_the_ficha_is_shown() -> void:
	var shown: String = ""
	for sock: GuardianData in SOCKS.socks:
		for line: SockLineData in sock.card_lines:
			assert_true(line.ready, "%s is shown" % line.key)
		shown += "\n".join(sock.card_texts(true)) + "\n"
	for text: String in ["Remendados custam 4 de Força", "Começa com 1 Linha Dourada", "Até 6 Remendados", "Costura peças de brinquedo nas armas"]:
		assert_true(shown.contains(text), text)


func test_changing_the_data_changes_the_text() -> void:
	var sock: GuardianData = SOCKS.socks[0].duplicate() as GuardianData
	sock.ally_cap_hard = 37
	assert_true("\n".join(sock.card_texts(false)).contains("37"), "the ficha follows the data")
	var trick: TrickData = SOCKS.socks[0].tricks[0].duplicate() as TrickData
	trick.set(&"radius", 4.7)
	assert_true(trick.rule_text().contains(RuleText.number(4.7)), "and so does a Truque: %s" % trick.rule_text())


## Finds, Bordados and attributes: the words come from the stats and from their own sentence.
func test_every_item_of_the_shop_and_of_the_cards_says_its_numbers() -> void:
	var asked: int = 0
	for relic: RelicData in SHOP.relics:
		asked += _check_modifiers(relic.modifiers, 1.0)
		if relic.description_key != &"":
			_check(relic.description_key, relic)
		else:
			assert_true(not relic.modifiers.is_empty(), "%s says something" % relic.id)
	for boon: BoonData in LEVEL_UP.boons + LEVEL_UP.attributes:
		asked += _check_modifiers(boon.modifiers_per_level, 1.0)
		if boon.description_key != &"":
			_check(boon.description_key, boon.at_level(1))
	assert_true(asked > 60, "%d lines" % asked)


func _check_modifiers(modifiers: Array[StatModifierData], scale: float) -> int:
	for modifier: StatModifierData in modifiers:
		if StatText.ATTRIBUTES.has(modifier.stat):
			continue
		_check(StatText.rule_key(modifier.stat, modifier.value * scale), CROWD, {&"v": modifier.value})
	return modifiers.size()


func test_every_attribute_explains_itself_with_its_value() -> void:
	for stat: StatModifierData.Stat in StatText.ATTRIBUTES:
		for value: float in [0.0, 0.2, -0.2]:
			if StatText.FLAT.has(stat) and value < 0.0:
				continue
			_in_both(func(locale: String) -> void:
				var text: String = StatText.explain(stat, value, 10.0 if StatText.FLAT.has(stat) else 0.0)
				assert_true(text.contains(StatText.name_of(stat)) and not text.contains("EXPLAIN_") and not text.contains("{"), "%s: %s" % [locale, text])
				if not StatText.FLAT.has(stat):
					assert_true(text.contains(StatText.text_of(stat, value)), "%s: its value now: %s" % [locale, text]))


func test_the_weapons_say_their_numbers() -> void:
	for weapon: WeaponData in SHOP.weapons:
		_in_both(func(_locale: String) -> void:
			for level: int in range(1, weapon.max_level + 1):
				var text: String = WeaponOffer.describe(weapon, level)
				assert_true(RegEx.create_from_string("[0-9]").search(text) != null, "%s level %d has numbers" % [weapon.id, level])
				assert_false(text.contains("{") or text.contains("_"), "%s: %s" % [weapon.id, text]))
