extends UnitTest
## Etapa 10: final menus. Options that persist, every menu with keyboard, controller and
## mouse, language that changes at once, screens that fit every window, and names and bars of
## the bosses that never cover them.

const TITLE_SCENE: PackedScene = preload("res://scenes/main/title.tscn")
const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1920, 1080), Vector2i(1600, 740)]


func _title() -> TitleScreen:
	SaveSystem.use_memory()
	SaveSystem.reset_progress()
	var title: TitleScreen = TITLE_SCENE.instantiate() as TitleScreen
	runner.add_child(title)
	await tree().process_frame
	return title


func _main() -> Main:
	GameState.set_guardian_invincible(true)
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	return main


func _close(node: Node) -> void:
	node.queue_free()
	await tree().process_frame
	tree().paused = false
	Engine.time_scale = 1.0
	GameState.set_guardian_invincible(false)
	GameState.chosen_mode = null
	GameState.chosen_guardian = null
	SaveSystem.use_memory()
	SaveSystem.reset_progress()


## Presses and releases a key or a button of the controller, like the player would.
func _press(key: Key, button: JoyButton = JOY_BUTTON_INVALID) -> void:
	for down: bool in [true, false]:
		var event: InputEvent
		if button != JOY_BUTTON_INVALID:
			var pad: InputEventJoypadButton = InputEventJoypadButton.new()
			pad.button_index = button
			pad.pressed = down
			event = pad
		else:
			var on_keyboard: InputEventKey = InputEventKey.new()
			on_keyboard.keycode = key
			on_keyboard.physical_keycode = key
			on_keyboard.pressed = down
			event = on_keyboard
		tree().root.push_input(event)
		await tree().process_frame


func _focused() -> String:
	var control: Control = tree().root.gui_get_focus_owner()
	return String(control.name) if control != null else ""


# --- options ----------------------------------------------------------------------------------

func test_options_persist_and_apply_when_the_game_opens() -> void:
	SaveSystem.use_memory()
	Settings.set_master_volume(0.5)
	Settings.set_music_volume(0.0)
	Settings.set_sfx_volume(0.8)
	Settings.set_language("en")
	Settings.set_damage_numbers(false)
	Settings.set_reduced_shake(true)
	Settings.set_show_fps(true)
	Settings.set_fullscreen(true)
	# As if the game were opened again.
	Settings.master_volume = 1.0
	Settings.music_volume = 1.0
	Settings.sfx_volume = 1.0
	Settings.locale = "pt_BR"
	Settings.show_damage_numbers = true
	Settings.reduced_shake = false
	Settings.show_fps = false
	Settings.fullscreen = false
	TranslationServer.set_locale("pt_BR")
	Settings.load_from_save()
	assert_almost(Settings.master_volume, 0.5, 0.001, "master volume")
	assert_almost(Settings.music_volume, 0.0, 0.001, "music volume")
	assert_almost(Settings.sfx_volume, 0.8, 0.001, "volume of the effects")
	assert_eq(TranslationServer.get_locale(), "en", "language applied")
	assert_false(Settings.show_damage_numbers, "damage numbers off")
	assert_true(Settings.reduced_shake, "reduced shake")
	assert_true(Settings.show_fps, "FPS counter")
	assert_true(Settings.fullscreen, "full screen")
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(AudioManager.BUS_MUSIC)) or AudioServer.get_bus_volume_db(AudioServer.get_bus_index(AudioManager.BUS_MUSIC)) < -50.0, "the music is silent")
	assert_true(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Master")) < -1.0, "the master bus is lower")
	Settings.set_fullscreen(false)
	SaveSystem.use_memory()
	Settings.load_from_save()
	assert_almost(Settings.music_volume, 1.0, 0.001, "a new player hears everything")
	assert_eq(TranslationServer.get_locale(), "pt_BR", "and reads Portuguese")


func test_an_option_of_an_unknown_language_goes_back_to_portuguese() -> void:
	SaveSystem.use_memory()
	SaveSystem.set_setting("locale", "xx")
	SaveSystem.set_setting("master_volume", 900)
	Settings.load_from_save()
	assert_eq(Settings.locale, "pt_BR", "unknown language")
	assert_almost(Settings.master_volume, 1.0, 0.001, "a volume over the top")
	SaveSystem.use_memory()
	Settings.load_from_save()


# --- flow -------------------------------------------------------------------------------------

func test_the_whole_menu_with_the_keyboard_and_with_the_controller() -> void:
	for with_pad: bool in [false, true]:
		var title: TitleScreen = await _title()
		var opened: Array[bool] = []
		title.open_game = func() -> void: opened.append(true)
		var ok: JoyButton = JOY_BUTTON_A if with_pad else JOY_BUTTON_INVALID
		var back: JoyButton = JOY_BUTTON_B if with_pad else JOY_BUTTON_INVALID
		var down: JoyButton = JOY_BUTTON_DPAD_DOWN if with_pad else JOY_BUTTON_INVALID
		var way: String = "controller" if with_pad else "keyboard"
		assert_eq(_focused(), "Play", "%s: Play is selected" % way)
		await _press(KEY_DOWN, down)
		assert_eq(_focused(), "Code", "%s: the locked Daily Challenge is skipped" % way)
		await _press(KEY_ENTER, ok)
		assert_true(title.code_screen.visible, "%s: the code screen" % way)
		await _press(KEY_ESCAPE, back)
		await tree().process_frame
		assert_false(title.code_screen.visible, "%s: and back" % way)
		await _press(KEY_DOWN, down)
		await _press(KEY_ENTER, ok)
		assert_true(title.legends.visible, "%s: the Caderno" % way)
		await _press(KEY_ESCAPE, back)
		await tree().process_frame
		assert_eq(_focused(), "Legends", "%s: the focus comes back to where it was" % way)
		await _press(KEY_DOWN, down)
		await _press(KEY_ENTER, ok)
		assert_true(title.options.visible, "%s: the options" % way)
		await _press(KEY_ESCAPE, back)
		await tree().process_frame
		title._play.grab_focus()
		await _press(KEY_ENTER, ok)
		await tree().process_frame
		assert_true(title.select.visible, "%s: choice of the guardian" % way)
		await _press(KEY_ENTER, ok)
		assert_eq(_focused(), "Start", "%s: then the start" % way)
		assert_true(opened.is_empty(), "%s: not yet in the game" % way)
		await _press(KEY_UP, JOY_BUTTON_DPAD_UP if with_pad else JOY_BUTTON_INVALID)
		assert_eq(_focused(), "Chime", "%s: up to the Badalada" % way)
		await _press(KEY_ENTER, ok)
		assert_eq(_focused(), "Pick_turma_gigante", "%s: its options" % way)
		await _press(KEY_ESCAPE, back)
		await tree().process_frame
		assert_eq(_focused(), "Chime", "%s: back closes only them" % way)
		await _press(KEY_DOWN, down)
		assert_eq(_focused(), "Start", "%s: down to the start again" % way)
		await _press(KEY_ENTER, ok)
		assert_eq(opened.size(), 1, "%s: the game opens" % way)
		assert_eq(GameState.chosen_guardian, title.socks.socks[0], "%s: with Iberê" % way)
		await _close(title)


func test_pause_options_and_back_to_the_game() -> void:
	var main: Main = await _main()
	await _press(KEY_ESCAPE)
	assert_true(main.pause_screen.visible and tree().paused, "Esc pauses")
	await tree().process_frame
	assert_eq(_focused(), "Continue", "continue is selected")
	await _press(KEY_DOWN)
	await _press(KEY_ENTER)
	assert_true(main.options.visible, "options over the pause")
	main.options.press_language("en")
	var text: String = (main.pause_screen.find_child("Continue", true, false) as Button).text
	assert_eq(String(TranslationServer.translate(StringName(text))), "Continue", "the pause under it follows the language")
	await _press(KEY_ESCAPE)
	await tree().process_frame
	assert_true(main.pause_screen.visible and tree().paused, "Esc only closes the options")
	assert_eq(_focused(), "Options", "the focus comes back")
	Settings.set_language("pt_BR")
	await _press(KEY_ESCAPE)
	assert_false(main.pause_screen.visible or tree().paused, "and then the pause")
	await _close(main)


# --- language ---------------------------------------------------------------------------------

func _visible_texts(root: Node, out: PackedStringArray) -> void:
	for child: Node in root.get_children():
		var layer: CanvasLayer = child as CanvasLayer
		var control: Control = child as Control
		if (layer != null and not layer.visible) or (control != null and not control.visible):
			continue
		var text: String = ""
		if child is Label:
			text = (child as Label).text
		elif child is Button:
			text = (child as Button).text
		if text != "":
			out.append(tree().root.tr(text) if child.can_auto_translate() else text)
		_visible_texts(child, out)


## Patterns of the Portuguese texts that are different in English.
func _portuguese() -> Array[RegEx]:
	var out: Array[RegEx] = []
	var special: RegEx = RegEx.create_from_string("([.*+?^${}()|\\[\\]\\\\])")
	var file: FileAccess = FileAccess.open("res://translations/strings.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 3 and row[1] != row[2] and row[1].replace("%s", "").replace("%d", "").strip_edges().length() > 3:
			out.append(RegEx.create_from_string("^%s$" % special.sub(row[1], "\\$1", true).replace("%s", ".*").replace("%d", "[0-9]+")))
	return out


func _check_language(root: Node, where: String, patterns: Array[RegEx]) -> void:
	var texts: PackedStringArray = PackedStringArray()
	_visible_texts(root, texts)
	assert_true(texts.size() > 1, "%s has texts" % where)
	for text: String in texts:
		for pattern: RegEx in patterns:
			for line: String in text.split("\n"):
				assert_true(pattern.search(line) == null, "%s still says \"%s\"" % [where, line])


func test_the_language_changes_every_visible_text_at_once() -> void:
	var patterns: Array[RegEx] = _portuguese()
	assert_true(patterns.size() > 200, "patterns of the Portuguese texts")
	var title: TitleScreen = await _title()
	SaveSystem.unlock_everything()
	title.refresh()
	for screen: Array in [["title", func() -> void: pass, func() -> void: pass], ["guardians", title.press_play, title.select.close_screen],
			["code", title.press_code, title.code_screen.close_screen], ["Caderno", title.press_legends, title.legends.close_screen],
			["options", title.press_options, title.options.close_screen]]:
		Settings.set_language("pt_BR")
		(screen[1] as Callable).call()
		Settings.set_language("en")
		await tree().process_frame
		_check_language(title, screen[0] as String, patterns)
		(screen[2] as Callable).call()
	Settings.set_language("pt_BR")
	await _close(title)
	var main: Main = await _main()
	main.chime.marks = float(main.chime.config.marks)
	main.hud.formation = main.current_formation()
	main.hud.refresh()
	main.open_pause()
	Settings.set_language("en")
	await tree().process_frame
	_check_language(main, "game and pause", patterns)
	main.pause_screen.close_screen()
	Settings.set_language("pt_BR")
	await _close(main)


# --- layout -----------------------------------------------------------------------------------

func _check_fits(screen: Node, where: String) -> void:
	var fit: FitBox = screen.find_child("Fit", true, false) as FitBox
	if fit == null:
		fail("%s has no FitBox" % where)
		return
	var view: Rect2 = Rect2(Vector2.ZERO, tree().root.get_visible_rect().size).grow(1.0)
	assert_true(view.encloses(fit.content_rect()), "%s fits: %s in %s" % [where, fit.content_rect(), view.size])


func test_every_menu_fits_every_window() -> void:
	var before: Vector2i = tree().root.size
	var title: TitleScreen = await _title()
	SaveSystem.unlock_everything()
	var main: Main = await _main()
	var stats: Dictionary = main.stats.snapshot()
	stats["code"] = "SACI-4821"
	for window: Vector2i in SIZES:
		tree().root.size = window
		await tree().process_frame
		for entry: Array in [[title, "title", func() -> void: pass, func() -> void: pass],
				[title.select, "guardians", title.press_play, title.select.close_screen], [title.code_screen, "code", title.press_code, title.code_screen.close_screen],
				[title.legends, "Caderno", title.press_legends, title.legends.close_screen], [title.options, "options", title.press_options, title.options.close_screen],
				[main.pause_screen, "pause", main.pause_screen.open_screen, main.pause_screen.close_screen],
				[main.shop_screen, "shop", _open_shop.bind(main), main.shop_screen.close_screen],
				[main.defeat_screen, "result", main.defeat_screen.show_stats.bind(stats), main.defeat_screen.hide]]:
			(entry[2] as Callable).call()
			await tree().process_frame
			await tree().process_frame
			_check_fits(entry[0] as Node, "%s at %s" % [entry[1], window])
			(entry[3] as Callable).call()
	tree().root.size = before
	title.queue_free()
	await _close(main)


func _open_shop(main: Main) -> void:
	main.shop.open_shop(3, main.level_up.build)
	main.shop_screen.open_screen()


func test_the_numbers_of_the_result_are_on_the_dark_board() -> void:
	var main: Main = await _main()
	for victory: bool in [false, true]:
		main.defeat_screen.show_stats(main.stats.snapshot(), victory)
		await tree().process_frame
		await tree().process_frame
		var board: Rect2 = main.defeat_screen.board_rect().grow(1.0)
		for label: Label in [main.defeat_screen._names_label, main.defeat_screen._values_label] as Array[Label]:
			assert_true(board.encloses(label.get_global_rect()), "numbers inside the board")
	var box: StyleBoxFlat = main.defeat_screen._board.get_theme_stylebox(&"panel") as StyleBoxFlat
	assert_true(box.bg_color.a > 0.95 and box.bg_color.get_luminance() < 0.1, "a dark board that is almost solid")
	await _close(main)


# --- bosses -----------------------------------------------------------------------------------

func test_the_bar_and_the_name_never_cover_the_boss() -> void:
	var main: Main = await _main()
	for number: int in [5, 15]:
		var data: BossData = main.waves.wave_set.wave(number).boss
		var boss: Boss = data.scene.instantiate() as Boss
		boss.data = data
		main.add_child(boss)
		boss.setup(main.arena.crowd, main.guardian, main.arena.half_size(), null)
		boss.set_physics_process(false)
		boss.state = Boss.State.FIGHTING
		main.boss_bar.show_boss(boss)
		main.boss_bar.set_process(false)
		main.boss_bar._box.visible = true
		var moved: Dictionary[bool, int] = {false: 0, true: 0}
		for k: int in 96:
			var way: Vector2 = Vector2.from_angle(TAU * float(k) / 16.0) * (4.0 + 1.5 * floorf(float(k) / 16.0))
			boss.global_position = main.guardian.global_position + Vector3(way.x, 0.0, way.y)
			main.boss_bar._stayed = BossBar.STAY_SECONDS
			main.boss_bar.keep_clear()
			moved[main.boss_bar._at_top] += 1
			assert_eq(BossBar.covered(main.boss_bar.bar_rect(), main.boss_bar.boss_points()), 0, "%s at %s is behind its bar" % [data.id, way])
		assert_true(moved[false] > 0 and moved[true] > moved[false], "%s: mostly under the tag of the wave, away when it has to be (%s)" % [data.id, moved])
		boss.global_position = main.guardian.global_position + Vector3(0.0, 0.0, 5.0)
		main.boss_bar.keep_clear()
		main.effects.overlay.big_text("X", 1.0, Color.WHITE, 90)
		assert_true(main.effects.overlay._big.anchor_bottom < 0.5, "the giant text goes over the Guardian when the boss is under it")
		boss.queue_free()
		main.boss_bar.show_boss(null)
	main.effects.overlay.name_card("CUCA", 2.0, "tag")
	await tree().process_frame
	var view: Vector2 = tree().root.get_visible_rect().size
	assert_true(main.effects.overlay.name_card_rect().position.y >= view.y * (1.0 - JuiceOverlay.LETTERBOX_FRACTION) - 1.0, "the name is inside the black bar")
	await _close(main)


func test_a_new_creature_is_presented_once() -> void:
	var main: Main = await _main()
	main.toast.clear()
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	assert_eq(main.toast.current_text(), "", "the first ones are already there")
	EventBus.unit_converted.emit(&"saci", Vector3.ZERO, &"aura")
	assert_true(main.toast.current_text().contains(tr(&"UNIT_SACI_TAG")), "who the Saci is")
	main.toast.clear()
	EventBus.unit_converted.emit(&"saci", Vector3.ZERO, &"aura")
	assert_eq(main.toast.current_text(), "", "only once")
	await _close(main)
