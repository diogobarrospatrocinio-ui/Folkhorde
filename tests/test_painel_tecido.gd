extends UnitTest
## Panel of cloth ("Painel de Tecido"): the pieces of the run, the scraps on the ground and the
## "Ver mais" of the socks.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const TITLE: PackedScene = preload("res://scenes/main/title.tscn")
const LUZ_CONFIG: LuzPickupConfig = preload("res://data/luz_pickup_config.tres")


func _main() -> Main:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	return main


func _close(main: Main) -> void:
	main.queue_free()
	await tree().process_frame


## The sizes of the letters that Fabric chooses, against the room of each piece.
func test_three_digits_fit_in_every_piece() -> void:
	for text: String in ["999", "1999", "Livres", "Freed", "+180%"]:
		var room: float = 82.0
		assert_true(Fabric.width_of(text, Fabric.font_size_for(text, 39, room)) <= room + 0.5, "%s in the patch of the scraps" % text)
	for word: String in ["ONDA", "WAVE"]:
		assert_true(Fabric.width_of(word, Fabric.font_size_for(word, 23, 76.0)) <= 76.5, "%s on the tag" % word)
	# Three digits keep a size that can be read on a phone (30 canvas pixels = 15 points).
	assert_true(Fabric.font_size_for("999", 39, 82.0) >= 30, "999 stays large")


func test_the_tag_shows_the_time_and_only_the_wave_with_a_boss() -> void:
	var tag: WaveTag = WaveTag.new()
	runner.add_child(tag)
	tag.show_wave("ONDA", 3, 62)
	assert_eq(tag.time_text(), "1:02", "clock")
	assert_false(tag.is_urgent(), "one minute left")
	tag.show_wave("ONDA", 3, 5)
	assert_true(tag.is_urgent(), "the last five seconds are red")
	tag.show_wave("ONDA", 5, -1)
	assert_eq(tag.time_text(), "", "no clock with a boss")
	assert_false(tag.is_urgent(), "and no hurry")
	tag.free()


func test_the_heart_is_torn_with_little_life() -> void:
	var life: LifeBar = LifeBar.new()
	runner.add_child(life)
	life.show_life(100.0, 100.0)
	assert_false(life.is_low() or life.heart.torn, "whole")
	life.show_life(34.0, 100.0)
	assert_true(life.is_low() and life.heart.torn, "below 35%")
	life.show_life(35.0, 100.0)
	assert_false(life.is_low() or life.heart.torn, "sewn again")
	life.free()


func test_the_clock_of_the_big_show_is_only_full_when_it_can_be_used() -> void:
	assert_eq(SkillSlot.marks_lit(0.0, false), 0, "empty")
	assert_eq(SkillSlot.marks_lit(0.5, false), 6, "half way")
	assert_eq(SkillSlot.marks_lit(1.0, false), 11, "one still missing")
	assert_eq(SkillSlot.marks_lit(1.0, true), 12, "ready")


func test_the_names_show_in_the_first_run_and_in_the_pause() -> void:
	SaveSystem.reset_progress()
	SaveSystem.set_setting(Hud.NAMES_SEEN, false)
	var main: Main = await _main()
	assert_true(main.hud.names_shown(), "the first run says the names")
	main.hud._process(Hud.NAMES_SECONDS + 0.1)
	assert_false(main.hud.names_shown(), "for three seconds")
	main.open_pause()
	assert_true(main.hud.names_shown(), "and again in the pause")
	main.pause_screen.visible = false
	assert_false(main.hud.names_shown(), "gone with it")
	tree().paused = false
	await _close(main)
	main = await _main()
	assert_false(main.hud.names_shown(), "the second run only has pictures")
	await _close(main)


func test_the_pieces_stay_inside_the_safe_area_and_apart() -> void:
	# A phone with the camera at the left and round corners.
	var safe: Vector4 = SafeArea.of(Vector2(2340.0, 1080.0), Rect2(90.0, 0.0, 2160.0, 1050.0), Vector2(1669.0, 771.0))
	assert_almost(safe.x, 64.2, 0.1, "left")
	assert_almost(safe.z, 64.2, 0.1, "right")
	assert_almost(safe.w, 21.4, 0.1, "bottom")
	assert_eq(SafeArea.of(Vector2(100.0, 100.0), Rect2(), Vector2(100.0, 100.0)), Vector4.ZERO, "unknown: everything is free")
	var main: Main = await _main()
	var rects: Array[Rect2] = main.hud.used_rects()
	var view: Rect2 = Rect2(Vector2.ZERO, main.hud._root.size)
	for a: int in rects.size():
		assert_true(view.encloses(rects[a]), "piece %d is on the screen" % a)
		for b: int in range(a + 1, rects.size()):
			# The transparent margins of the pictures may touch.
			assert_false(rects[a].grow(-8.0).intersects(rects[b].grow(-8.0)), "pieces %d and %d" % [a, b])
	await _close(main)


func test_every_toy_and_every_trick_has_its_picture() -> void:
	var main: Main = await _main()
	var seen: Dictionary[Texture2D, bool] = {}
	for unit: UnitData in main.arena.crowd.unit_types:
		assert_true(unit.hud_icon != null and not seen.has(unit.hud_icon), "%s" % unit.id)
		seen[unit.hud_icon] = true
	for sock: GuardianData in (preload("res://data/guardians/sock_set.tres") as SockSet).socks:
		for trick: TrickData in sock.tricks:
			assert_true(trick.icon != null and not seen.has(trick.icon), "Truque %s" % trick.id)
			assert_true(trick.icon.resource_path.begins_with("res://assets/ui/"), "%s in the cloth style" % trick.id)
			seen[trick.icon] = true
	for chime: ChimeData in main.chime.config.chimes:
		assert_true(chime.icon != null and not seen.has(chime.icon), "Badalada %s" % chime.id)
		assert_true(chime.icon.resource_path.begins_with("res://assets/ui/"), "%s in the cloth style" % chime.id)
		seen[chime.icon] = true
	await _close(main)


# --- the powers of Part 1 on the panel --------------------------------------------------------

func test_the_clock_lights_the_real_marks_of_the_badalada() -> void:
	var main: Main = await _main()
	main.hud.set_touch_layout(false)
	var slot: SkillSlot = main.hud._chime_slot
	assert_eq(main.chime.config.marks, SkillSlot.MARKS, "as many marks as the drawing has")
	for marks: int in main.chime.config.marks + 1:
		main.chime.marks = float(marks)
		main.hud.refresh()
		assert_eq(SkillSlot.marks_lit(1.0 - slot.cooldown, slot.ready_to_use), marks, "%d marks" % marks)
		assert_eq(slot.ready_to_use, marks == main.chime.config.marks, "ready only when full")
	assert_eq(slot.icon, main.chime.chime.icon, "with the picture of the Badalada")
	await _close(main)


func test_the_patch_of_the_holey_sock_shows_the_bonus_of_the_run() -> void:
	GameState.chosen_guardian = load("res://data/guardians/jaci.tres") as GuardianData
	var main: Main = await _main()
	for k: int in 7:
		EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	main.hud.refresh()
	assert_true(main.freed.bonus() > 0.0, "seven toys are worth something")
	assert_true(main.hud.crew_text().ends_with("+%d%%" % roundi(main.freed.bonus() * 100.0)), "after 7 toys: %s" % main.hud.crew_text())
	main.freed._on_wave_ended(1)
	main.hud.refresh()
	assert_true(main.freed.kept > 0.0, "a part stays")
	assert_true(main.hud.crew_text().ends_with("+%d%%" % roundi(main.freed.kept * 100.0)), "the part that stays for the next wave: %s" % main.hud.crew_text())
	GameState.chosen_guardian = null
	await _close(main)


# --- scraps on the ground ---------------------------------------------------------------------

func test_the_scraps_are_light_and_the_worth_decides_the_shape() -> void:
	for shape: int in ScrapMeshes.Shape.size():
		var mesh: ArrayMesh = ScrapMeshes.build(shape as ScrapMeshes.Shape, 0.26)
		var triangles: int = roundi(float((mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3.0)
		assert_true(triangles >= 10 and triangles <= 60, "shape %d has %d triangles" % [shape, triangles])
	var pickups: LuzPickups = LuzPickups.new()
	pickups.config = LUZ_CONFIG
	assert_eq(pickups.shape_for(LUZ_CONFIG.value), ScrapMeshes.Shape.SQUARE, "the usual ones")
	assert_eq(pickups.shape_for(LUZ_CONFIG.bow_from), ScrapMeshes.Shape.BOW, "worth more")
	assert_eq(pickups.shape_for(LUZ_CONFIG.roll_from), ScrapMeshes.Shape.ROLL, "the best")
	for cloth: Color in LUZ_CONFIG.cloths:
		assert_false(cloth.h > 0.7 and cloth.h < 0.93, "never the purple of the enemies")
	pickups.free()


func test_the_jump_of_a_scrap_changes_nothing_of_its_worth() -> void:
	var pickups: LuzPickups = LuzPickups.new()
	pickups.config = LUZ_CONFIG
	runner.add_child(pickups)
	pickups.set_physics_process(false)
	pickups.drop(Vector3(10.0, 0.0, 0.0), 4)
	var before: int = GameState.luz
	assert_eq(pickups.active_count(), 4, "four on the ground at once, while they still jump")
	assert_eq(pickups.collect_all(), 4 * LUZ_CONFIG.value, "all of them count")
	assert_eq(GameState.luz - before, 4 * LUZ_CONFIG.value, "and are paid")
	pickups.free()


func test_scraps_in_a_row_sound_higher() -> void:
	assert_almost(JuiceSystem.scrap_pitch(0), 1.0, 0.001, "the first one")
	for note: int in range(1, JuiceSystem.SCRAP_SCALE.size()):
		assert_true(JuiceSystem.scrap_pitch(note) > JuiceSystem.scrap_pitch(note - 1), "note %d" % note)
	assert_almost(JuiceSystem.scrap_pitch(500), JuiceSystem.scrap_pitch(8), 0.001, "and it stops climbing")


# --- choice of the sock -----------------------------------------------------------------------

func _powers(select: GuardianSelect, sock: GuardianData) -> Array[Resource]:
	var out: Array[Resource] = []
	out.append_array(sock.starting_weapons)
	out.append_array(sock.tricks)
	out.append_array(select.CHIMES.chimes)
	return out


func _check_fit(select: GuardianSelect, what: String) -> void:
	for node: Node in select.find_children("*", "FitBox", true, false):
		var box: FitBox = node as FitBox
		assert_true(Rect2(Vector2.ZERO, box.size).grow(1.0).encloses(box.content_rect()), "%s: %s does not fit" % [what, box.get_parent().name])


func test_the_choice_shows_pros_and_cons_and_the_rest_behind_a_button() -> void:
	SaveSystem.reset_progress()
	var previous: String = TranslationServer.get_locale()
	var title: TitleScreen = TITLE.instantiate() as TitleScreen
	runner.add_child(title)
	title.press_play()
	for locale: String in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for sock: GuardianData in title.socks.socks:
			title.select.look_at_sock(sock)
			assert_eq(title.select._good.get_child_count(), sock.card_texts(true).size(), "%s: what is good" % sock.id)
			assert_eq(title.select._bad.get_child_count(), sock.card_texts(false).size(), "%s: what it pays" % sock.id)
			await tree().process_frame
			for power: Resource in _powers(title.select, sock):
				title.select.tell(power)
				await tree().process_frame
				await tree().process_frame
				_check_fit(title.select, "%s in %s" % [sock.id, locale])
			title.select.open_details()
			await tree().process_frame
			await tree().process_frame
			assert_true(title.select.details.visible, "Ver mais")
			_check_fit(title.select, "%s in %s" % [sock.id, locale])
			assert_eq(title.select.details._numbers.get_child_count(), SockDetails.numbers_of(sock).size(), "the numbers of %s" % sock.id)
			title.select.close_details()
			assert_false(title.select.details.visible, "closed")
	TranslationServer.set_locale(previous)
	title.free()
