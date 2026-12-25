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
		assert_true(sock.ability.icon != null and not seen.has(sock.ability.icon), "%s" % sock.ability.id)
		seen[sock.ability.icon] = true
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
			assert_true(title.select._pro.text.contains(tr(sock.pro_key)) and title.select._con.text.contains(tr(sock.con_key)), "%s: pro and con" % sock.id)
			title.select.open_details()
			await tree().process_frame
			await tree().process_frame
			assert_true(title.select.details.visible, "Ver mais")
			for node: Node in title.select.find_children("*", "FitBox", true, false):
				var box: FitBox = node as FitBox
				assert_true(Rect2(Vector2.ZERO, box.size).grow(1.0).encloses(box.content_rect()), "%s in %s: %s does not fit" % [sock.id, locale, box.get_parent().name])
			title.select.close_details()
			assert_false(title.select.details.visible, "closed")
	TranslationServer.set_locale(previous)
	assert_true("\n".join(SockDetails.rules_of(load("res://data/guardians/jaci.tres") as GuardianData)).contains("80%"), "the holey sock tells the top of her bonus")
	title.free()
