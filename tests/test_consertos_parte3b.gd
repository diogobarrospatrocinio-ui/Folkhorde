extends UnitTest
## The two repairs that open Part 3B: the sock never disappears when it is hit, and the hints of a
## player with a touch screen never name a key, the mouse or the controller.

const STRINGS: String = "res://translations/strings.csv"
const INPUTS: String = "(?i)\\b(tecla|teclas|key|keys|mouse|controle|controller|teclado|keyboard|shift|esc|espaço|space|clique|click|LB|RB)\\b|\\bQ / E\\b"
## They hold one of those words, and are not hints: names of things, or shown only without touch.
const NOT_HINTS: Array[String] = ["HUD_KEY_ABILITY", "HUD_KEY_OFFERING", "HUD_KEY_FORMATION", "HUD_KEY_PAUSE", "HUD_PAD_FORMATION",
	"PATH_CONTROLE", "RELIC_CORDA_DE_TUCUM_NAME", "UNIT_SAPO_TAG"]


func test_the_sock_never_disappears_when_hit() -> void:
	GameState.start_run(5)
	var main: Main = (load("res://scenes/main/main.tscn") as PackedScene).instantiate() as Main
	tree().root.add_child(main)
	await wait_physics_frames(3)
	var visual: Node3D = main.guardian.get_node("Visual") as Node3D
	main.body_patches.patches = 0
	main.guardian.take_damage(3.0, &"melee")
	assert_almost(main.guardian.hit_flash(), 1.0, 0.001, "white at the blow")
	var white: int = 0
	for frame: int in 60:
		await tree().process_frame
		assert_true(visual.is_visible_in_tree(), "the body stays on the screen, frame %d" % frame)
		white += 1 if main.guardian.hit_flash() > 0.0 else 0
	assert_true(white >= 1, "the white is seen")
	await wait_physics_frames(30)
	assert_almost(main.guardian.hit_flash(), 0.0, 0.001, "and it is short")
	main.queue_free()
	await wait_physics_frames(2)


func test_touch_hints_name_no_key_mouse_or_controller() -> void:
	var words: RegEx = RegEx.create_from_string(INPUTS)
	var file: FileAccess = FileAccess.open(STRINGS, FileAccess.READ)
	file.get_csv_line()
	var texts: Dictionary[String, String] = {}
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() >= 3:
			texts[row[0]] = row[1] + " | " + row[2]
	for key: String in texts:
		if NOT_HINTS.has(key) or TouchControls.TOUCH_HINTS.has(StringName(key)):
			continue
		assert_true(words.search(texts[key]) == null, "%s names an input and has no text for touch: %s" % [key, texts[key]])
	for key: StringName in TouchControls.TOUCH_HINTS:
		assert_true(texts.has(String(TouchControls.TOUCH_HINTS[key])), "%s exists" % TouchControls.TOUCH_HINTS[key])


func test_the_screens_follow_the_way_of_playing() -> void:
	var controls: TouchControls = TouchControls.new()
	tree().root.add_child(controls)
	controls.set_enabled(true)
	assert_eq(TouchControls.hint(&"TOAST_CLOCK"), &"TOAST_CLOCK_TOUCH", "fingers")
	controls.set_enabled(false)
	assert_eq(TouchControls.hint(&"TOAST_CLOCK"), &"TOAST_CLOCK", "keys")
	controls.set_enabled(true)
	tree().root.remove_child(controls)
	assert_eq(TouchControls.hint(&"TOAST_CLOCK"), &"TOAST_CLOCK", "nothing is left behind by the run")
	controls.free()
