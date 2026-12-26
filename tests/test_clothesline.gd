extends UnitTest
## Etapa Personagens: the choice of the sock on the clothesline.

const TITLE: PackedScene = preload("res://scenes/main/title.tscn")
const SOCKS: SockSet = preload("res://data/guardians/sock_set.tres")

var _title: TitleScreen


func _open() -> void:
	SaveSystem.reset_progress()
	GameState.chosen_guardian = null
	GameState.chosen_mode = null
	_title = TITLE.instantiate() as TitleScreen
	runner.add_child(_title)
	_title.press_play()
	await runner.get_tree().process_frame


func _close() -> void:
	_title.free()
	GameState.chosen_guardian = null
	SaveSystem.reset_progress()


func _shown(text: String) -> bool:
	for node: Node in _title.select.find_children("*", "Label", true, false):
		if (node as Label).text.contains(text):
			return true
	# The line of the power has a word in gold.
	for node: Node in _title.select.find_children("*", "RichTextLabel", true, false):
		if Fabric.plain_text((node as RichTextLabel).text).contains(Fabric.plain_text(text)):
			return true
	return false


func test_the_focus_brings_a_sock_to_life() -> void:
	await _open()
	for sock: GuardianData in SOCKS.socks:
		var peg: Clothesline.Peg = _title.select.line.peg_of(sock)
		peg.grab_focus()
		assert_eq(_title.select.guardian, sock, "%s is the one" % sock.id)
		for other: Clothesline.Peg in _title.select.line.pegs:
			assert_eq(other.chosen, other == peg, "only the portrait of %s is marked" % sock.id)
			if other.portrait != null:
				assert_false(other.portrait.turning, "the portraits stand still")
		for id: StringName in _title.select._living:
			assert_eq(_title.select._living[id].turning, id == sock.id, "only the big %s moves" % sock.id)
		for line: EffectLine in GuardianSelect.lines_for(sock, true) + GuardianSelect.lines_for(sock, false):
			var power: bool = line.words.contains("[b]")
			assert_true(line.number != "" or power, "%s: a big number first ('%s')" % [sock.id, line.words])
			assert_true((power or _shown(line.number)) and _shown(line.words), "%s: %s" % [sock.id, line.plain()])
		var numbers: PackedFloat32Array = SockStats.numbers_of(sock)
		for k: int in numbers.size():
			assert_eq(_title.select._stats.value_text(k), RuleText.number(numbers[k]), "%s: number %d" % [sock.id, k + 1])
		assert_eq(_title.select.options_for(GuardianSelect.Kind.WEAPON).size(), 3, "its three weapons")
	_close()


## Everything with the keyboard or the controller: the portrait, "Começar", the three buttons and
## their options.
func test_the_way_without_a_mouse() -> void:
	await _open()
	var select: GuardianSelect = _title.select
	var general: GuardianData = SOCKS.socks[1]
	select.line.peg_of(general).grab_focus()
	select.line.peg_of(general).pressed.emit()
	await runner.get_tree().process_frame
	assert_true(select.start_button().has_focus(), "after the sock comes Começar")
	assert_eq(select.start_button().find_valid_focus_neighbor(SIDE_LEFT), select.line.peg_of(general), "back to the same sock, not to the last one")
	assert_eq(select.start_button().find_valid_focus_neighbor(SIDE_TOP), select.cards()[2], "up to the Badalada")
	select.cards()[0].pressed.emit()
	await runner.get_tree().process_frame
	assert_true(select.options.visible, "the options of the weapon")
	assert_true(select.options.buttons()[0].has_focus(), "on the chosen one")
	select.options.buttons()[1].pressed.emit()
	assert_eq(select.weapon, general.starting_weapons[1], "another weapon")
	assert_true(select.options.visible, "with its whole rule below")
	select.options.buttons()[1].pressed.emit()
	await runner.get_tree().process_frame
	assert_false(select.options.visible, "again goes back")
	assert_true(select.cards()[0].has_focus(), "to its card")
	assert_eq(select.cards()[0].words.text, tr(general.starting_weapons[1].name_key), "which shows it")
	select.open_options(GuardianSelect.Kind.TRICK)
	assert_false(select.options.options[1].open, "the second Truque is locked")
	assert_true(_shown(tr(&"MENU_TRICK_LOCKED") % [GameState.TRICKS.unlock_wave, tr(general.display_name_key)]), "and says how to unlock it")
	select.options.press(1)
	assert_eq(select.trick, general.tricks[0], "it cannot be chosen")
	select.options.close()
	_close()


## 44 points of a phone of 844 × 390 are 88 units of the page.
func test_every_target_is_large_enough_for_a_finger() -> void:
	await _open()
	var select: GuardianSelect = _title.select
	select.open_options(GuardianSelect.Kind.CHIME)
	select.details.open(select.guardian)
	await runner.get_tree().process_frame
	var seen: int = 0
	for node: Node in select.find_children("*", "Button", true, false):
		var b: Button = node as Button
		if b.is_visible_in_tree() and b.focus_mode != Control.FOCUS_NONE:
			seen += 1
			assert_true(b.size.x >= 88.0 and b.size.y >= 88.0, "%s: %s" % [b.name, b.size])
	assert_true(seen >= 18, "all of them (%d)" % seen)
	_close()


func test_the_best_night_belongs_to_each_sock() -> void:
	SaveSystem.reset_progress()
	SaveSystem.win_night(2, &"bebe")
	SaveSystem.win_night(1, &"bebe")
	assert_eq([SaveSystem.sock_night(&"bebe"), SaveSystem.sock_night(&"ibere")], [2, 0], "the best one is kept")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(SaveSystem.to_dictionary())) as Dictionary
	SaveSystem.from_dictionary({})
	assert_eq(SaveSystem.sock_night(&"bebe"), 0, "an old save has none")
	SaveSystem.from_dictionary(saved)
	assert_eq(SaveSystem.sock_night(&"bebe"), 2, "saved and loaded")
	SaveSystem.reset_progress()


func test_a_line_with_more_than_twenty_socks_scrolls() -> void:
	var line: Clothesline = Clothesline.new()
	runner.add_child(line)
	line.size = Vector2(Clothesline.VIEW_WIDTH, Clothesline.SLOT.y)
	var many: SockSet = SockSet.new()
	for k: int in 24:
		var sock: GuardianData = SOCKS.socks[k % 4].duplicate() as GuardianData
		many.socks.append(sock)
	line.fill(many)
	assert_eq(line.buttons().size(), 24, "every one can be chosen")
	line.select(many.socks[23])
	for k: int in 4:
		await runner.get_tree().process_frame
	var last: Clothesline.Peg = line.peg_of(many.socks[23])
	var at: float = last.global_position.x - line.global_position.x
	assert_true(at >= -1.0 and at + Clothesline.SLOT.x <= Clothesline.VIEW_WIDTH + 1.0, "the chosen one is in sight (%.0f)" % at)
	assert_true(line.peg_of(many.socks[0]).global_position.x < line.global_position.x, "the first ones went out on the left")
	line.free()
