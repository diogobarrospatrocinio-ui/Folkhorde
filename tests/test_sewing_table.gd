extends UnitTest
## The Mesa de Costura on the screen: the tab that shines, the guided first sewing, the sum, the
## cinematic that cannot be skipped the first time, the icons of the panel, the big toys and the
## page of the album.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const CONFIG: PatchworkConfig = preload("res://data/patchwork_config.tres")
const COMMON: GuardianData = preload("res://data/guardians/ibere.tres")
const HOLEY: GuardianData = preload("res://data/guardians/jaci.tres")
const BABY: GuardianData = preload("res://data/guardians/bebe.tres")
const FROG: StringName = &"sapo_bomba"

var _main: Main


func _open(sock: GuardianData, seen: bool = false) -> void:
	SaveSystem.reset_progress()
	SaveSystem.set_setting(SewingShow.SEEN, seen)
	GameState.chosen_guardian = sock
	GameState.chosen_weapon = null
	_main = MAIN_SCENE.instantiate() as Main
	tree().root.add_child(_main)
	await tree().process_frame
	_main.set_physics_process(false)
	_main.waves.running = false
	_main.arena.crowd.set_physics_process(false)
	_main.guardian.set_physics_process(false)
	_main.guardian.weapons.set_physics_process(false)
	_main.arena.crowd.despawn_team(CrowdManager.TEAM_ENEMY)
	_main.arena.crowd.despawn_team(CrowdManager.TEAM_ALLY)


func _close() -> void:
	_main.queue_free()
	tree().paused = false
	GameState.chosen_guardian = null
	await tree().process_frame
	await tree().process_frame


func _allies(id: StringName, count: int) -> void:
	var crowd: CrowdManager = _main.arena.crowd
	for k: int in count:
		crowd.spawn_over_cap(crowd.type_index_of(id), Vector3(-4.0 - 0.6 * float(k % 6), 0.0, 5.0 + floorf(float(k) / 6.0)), 1)


func _shop(threads: int, wave: int = 4) -> ShopScreen:
	_main.waves.wave_number = wave - 1
	_main.patchworks.threads = threads
	_main.shop.open_shop(wave, _main.level_up.build)
	if not _main.shop_screen.visible:
		_main.shop_screen.open_screen()
	return _main.shop_screen


func _through_the_cinematic(show: SewingShow) -> void:
	for k: int in 600:
		if show.step == SewingShow.Step.AWAKE:
			return
		show._process(1.0 / 30.0)


func test_the_first_sewing_is_guided_in_three_steps() -> void:
	await _open(BABY)
	_allies(&"sapo", 8)
	_allies(&"morcego", 7)
	var shop: ShopScreen = _shop(1)
	var table: SewingTable = shop.table
	assert_true(shop.table_calls(), "the tab shines when something can be sewn")
	assert_true(table.guide.running(), "the first time is guided")
	assert_eq(SewingGuide.Step.size(), 3, "three steps at most")
	assert_eq(table.guide.step, SewingGuide.Step.OPEN, "first: open the Mesa")
	shop.press_tab(true)
	table.guide.look()
	assert_true(table.visible, "the page is open")
	assert_eq(table.guide.step, SewingGuide.Step.CHOOSE, "second: pick the toys")
	var recipe: PatchworkData = CONFIG.recipe(FROG)
	table.press_toy(recipe.toy_a)
	assert_false(table.can_sew(), "one toy is not enough")
	table.press_toy(recipe.toy_b)
	assert_eq(table.guide.step, SewingGuide.Step.SEW, "third: sew")
	assert_false(table.known(recipe), "the recipe is a secret until it is sewn")
	table.press_sew()
	assert_true(table.cinema.visible, "the sewing happens on the screen")
	assert_false(table.guide.running(), "the lesson is over")
	table.cinema.skip()
	assert_true(table.cinema.step != SewingShow.Step.AWAKE, "the first time is seen to the end")
	_through_the_cinematic(table.cinema)
	table.cinema.close()
	assert_false(table.cinema.visible, "closed")
	assert_true(SaveSystem.knows_recipe(FROG), "the album learned it")
	assert_eq([_main.patchworks.threads, _main.patchworks.living.size()], [0, 1], "paid and alive")
	assert_eq([_main.patchworks.force_of(recipe.toy_a), _main.patchworks.force_of(recipe.toy_b)], [5, 4], "the change went back")
	await _close()


func test_the_second_time_can_be_skipped_and_is_not_guided() -> void:
	await _open(COMMON, true)
	_allies(&"sapo", 4)
	_allies(&"morcego", 4)
	var shop: ShopScreen = _shop(1)
	assert_false(shop.table.guide.running(), "no lesson")
	shop.press_tab(true)
	assert_true(shop.table.can_sew(), "the sum comes ready with 4 of Força for the Comum")
	shop.table.press_sew()
	shop.table.cinema.skip()
	assert_eq(shop.table.cinema.step, SewingShow.Step.AWAKE, "skipped")
	shop.table.cinema.close()
	await _close()


func test_the_tab_is_quiet_without_a_thread() -> void:
	await _open(BABY)
	_allies(&"sapo", 8)
	_allies(&"morcego", 8)
	var shop: ShopScreen = _shop(0)
	assert_false(shop.table_calls(), "no thread, no shine")
	assert_false(shop.table.guide.running(), "and no lesson yet")
	shop.press_tab(true)
	assert_false(shop.table.can_sew(), "the button waits")
	shop.table.press_sew()
	assert_eq(_main.patchworks.living.size(), 0, "nothing was sewn")
	await _close()


func test_the_holey_sock_sews_a_piece_on_the_screen() -> void:
	await _open(HOLEY)
	var frog: UnitData = CONFIG.recipe(FROG).toy_a
	_main.arena.crowd.freed_by_type[_main.arena.crowd.type_index_of(frog.id)] = 7
	var shop: ShopScreen = _shop(1)
	assert_true(shop.table.guide.running(), "her first sewing is guided too")
	shop.press_tab(true)
	shop.table.press_toy(frog)
	assert_true(shop.table.can_sew(), "a weapon and six pieces")
	shop.table.press_sew()
	_through_the_cinematic(shop.table.cinema)
	shop.table.cinema.close()
	assert_eq(_main.level_up.build.weapons[0].part.unit, frog, "on the weapon")
	await _close()


func test_the_panel_shows_each_living_patchwork_and_the_threads() -> void:
	await _open(BABY)
	var row: PatchworkRow = _main.hud.find_child("Patches", true, false) as PatchworkRow
	_main.hud._process(0.0)
	assert_false(row.visible, "nothing to show yet")
	_allies(&"sapo", 6)
	_allies(&"morcego", 6)
	_main.patchworks.threads = 2
	_main.patchworks.sew(CONFIG.recipe(FROG))
	row.show_state(_main.patchworks)
	assert_true(row.visible, "now it does")
	assert_eq([row.count(), row.threads], [1, 1], "one friend and one thread")
	await _close()


func test_big_toys_explain_themselves_with_real_numbers() -> void:
	await _open(BABY)
	assert_eq(_main.big_text(&"sapo", 2), "3 Sapos viraram 1 Sapo Grandão, com a força de 3!", "a Grandão")
	assert_eq(_main.big_text(&"mula", 3), "3 Carrinhos Grandões viraram 1 Carrinho Chefão, com a força de 9!", "a Chefão")
	var crowd: CrowdManager = _main.arena.crowd
	_allies(&"sapo", 3)
	var big: int = crowd.fuse(crowd.type_index_of(&"sapo"), 1)
	assert_true(big >= 0 and crowd.get_level(big) == 2, "three equal ones become one")
	assert_eq(crowd.legion_force_of_type(crowd.type_index_of(&"sapo")), 3, "with the force of 3")
	await _close()


func test_the_old_words_are_gone() -> void:
	var file: FileAccess = FileAccess.open("res://translations/strings.csv", FileAccess.READ)
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		for k: int in range(1, row.size()):
			for word: String in [" veteran", " fusão", " fusões", " fusion", " fundir"]:
				assert_false((" " + row[k].to_lower()).contains(word), "%s still says %s" % [row[0], word])


func test_the_album_page_goes_from_silhouettes_to_the_prize() -> void:
	SaveSystem.reset_progress()
	var screen: LegendsScreen = LegendsScreen.new()
	runner.add_child(screen)
	screen.open_screen()
	assert_false(screen.recipes.visible, "the stickers come first")
	screen.press_tab(true)
	assert_true(screen.recipes.visible, "the page of the Remendados")
	assert_eq(screen.recipes.get_child_count(), CONFIG.recipes.size() + 1, "seven recipes and the prize")
	var recipe: PatchworkData = CONFIG.recipe(FROG)
	assert_false(RecipesPage.recipe_text(recipe, false).contains(tr(recipe.name_key)), "a secret")
	assert_true(RecipesPage.recipe_text(recipe, true).length() > 20, "its power afterwards")
	assert_true(screen.recipes.look_button == null, "no prize yet")
	for k: int in CONFIG.recipes.size():
		assert_eq(SaveSystem.find_recipe(CONFIG.recipes[k].id), k == CONFIG.recipes.size() - 1, "only the last one gives the prize")
	assert_true(SaveSystem.is_look_on(SaveSystem.LOOK_PATCHES), "and it is worn at once")
	screen.refresh()
	screen.recipes.press_look()
	assert_false(SaveSystem.is_look_on(SaveSystem.LOOK_PATCHES), "it can be put away")
	screen.queue_free()
	await tree().process_frame


## 844×390 and 1920×1080, in both languages: no text leaves its card on the page.
func test_the_texts_of_the_page_fit() -> void:
	SaveSystem.unlock_everything()
	for known: bool in [true, false]:
		if not known:
			SaveSystem.reset_progress()
		for locale: String in ["pt_BR", "en"]:
			TranslationServer.set_locale(locale)
			var page: RecipesPage = RecipesPage.new()
			runner.add_child(page)
			page.refresh()
			await tree().process_frame
			await tree().process_frame
			for card: Node in page.get_children():
				assert_true((card as Control).size.is_equal_approx(RecipesPage.CARD), "%s %s keeps its size: %s" % [locale, card.name, (card as Control).size])
			page.queue_free()
	TranslationServer.set_locale("pt_BR")


func _press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		await tree().process_frame
		await tree().process_frame


## Only with the buttons of a controller (the keyboard uses the same actions): to the Mesa, sew,
## go on, back to the shop.
func test_everything_is_done_with_a_controller() -> void:
	await _open(COMMON, true)
	_allies(&"sapo", 5)
	_allies(&"morcego", 5)
	var shop: ShopScreen = _shop(1)
	tree().paused = true
	await _press(&"formation_next")
	assert_true(shop.table.visible, "RB opens the Mesa")
	var focus: Control = shop.get_viewport().gui_get_focus_owner()
	assert_true(focus != null and focus.name == &"Sew", "the focus waits on the button: %s" % focus)
	await _press(&"ui_accept")
	assert_eq(_main.patchworks.living.size(), 1, "A sews")
	assert_true(shop.table.cinema.visible, "the cinematic plays")
	shop.table.cinema.skip()
	await tree().process_frame
	await _press(&"ui_accept")
	assert_false(shop.table.cinema.visible, "A goes on")
	focus = shop.get_viewport().gui_get_focus_owner()
	assert_true(focus != null and shop.is_ancestor_of(focus) and focus.is_visible_in_tree(), "something is selected again: %s" % focus)
	await _press(&"formation_prev")
	assert_false(shop.table.visible, "LB goes back to the shop")
	await _close()
