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
	return false


func test_the_focus_brings_a_sock_to_life() -> void:
	await _open()
	for sock: GuardianData in SOCKS.socks:
		var peg: Clothesline.Peg = _title.select.line.peg_of(sock)
		peg.grab_focus()
		assert_eq(_title.select.guardian, sock, "%s is the one" % sock.id)
		for other: Clothesline.Peg in _title.select.line.pegs:
			if other.portrait != null:
				assert_eq(other.portrait.turning, other == peg, "only the picture of %s moves" % sock.id)
		for text: String in sock.card_texts(true) + sock.card_texts(false):
			assert_true(_shown(text), "%s: %s" % [sock.id, text])
		assert_eq(_title.select.weapon_buttons().size(), 3, "its three weapons")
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
