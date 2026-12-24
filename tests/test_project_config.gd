extends UnitTest
## Fixed project configuration (CLAUDE.md sections 4 and 10, Etapa 1 item 2).

const AUTOLOADS: PackedStringArray = ["GameState", "EventBus", "SaveSystem", "AudioManager", "Settings"]


func test_renderer_is_compatibility_everywhere() -> void:
	for key: String in ["rendering/renderer/rendering_method", "rendering/renderer/rendering_method.mobile", "rendering/renderer/rendering_method.web"]:
		assert_eq(str(ProjectSettings.get_setting(key)), "gl_compatibility", key)


func test_untyped_declaration_is_error() -> void:
	assert_eq(int(ProjectSettings.get_setting("debug/gdscript/warnings/untyped_declaration")), 2, "untyped_declaration level")


func test_no_gdscript_warning_is_left_at_warn_level() -> void:
	for property: Dictionary in ProjectSettings.get_property_list():
		var key: String = property["name"]
		if key.begins_with("debug/gdscript/warnings/") and typeof(ProjectSettings.get_setting(key)) == TYPE_INT:
			assert_ne(int(ProjectSettings.get_setting(key)), 1, "%s is at Warn level (validate.sh could not see it)" % key)


func test_window_and_physics() -> void:
	assert_eq(int(ProjectSettings.get_setting("display/window/size/viewport_width")), 1920, "viewport width")
	assert_eq(int(ProjectSettings.get_setting("display/window/size/viewport_height")), 1080, "viewport height")
	assert_eq(str(ProjectSettings.get_setting("display/window/stretch/mode")), "canvas_items", "stretch mode")
	assert_eq(str(ProjectSettings.get_setting("display/window/stretch/aspect")), "expand", "stretch aspect")
	assert_eq(int(ProjectSettings.get_setting("physics/common/physics_ticks_per_second")), 60, "physics ticks")
	assert_eq(Engine.physics_ticks_per_second, 60, "engine physics ticks")


func test_main_scene_and_name() -> void:
	assert_eq(str(ProjectSettings.get_setting("application/config/name")), _title("pt_BR"), "the project has the name of GAME_TITLE (tools/game_name.py apply)")
	assert_eq(str(ProjectSettings.get_setting("application/run/main_scene")), "res://scenes/main/title.tscn", "main scene")


func test_autoloads_exist() -> void:
	for autoload_name: String in AUTOLOADS:
		assert_true(ProjectSettings.has_setting("autoload/" + autoload_name), "autoload %s missing" % autoload_name)
		assert_true(runner.get_tree().root.has_node(autoload_name), "autoload %s not in the tree" % autoload_name)


func test_default_locale_is_pt_br() -> void:
	assert_eq(TranslationServer.get_locale(), "pt_BR", "current locale")
	assert_eq(str(ProjectSettings.get_setting("internationalization/locale/fallback")), "pt_BR", "fallback locale")


func test_event_bus_declares_every_signal() -> void:
	var expected: Dictionary = {
		"enemy_killed": 3, "unit_converted": 3, "purification_wave": 2, "units_merged": 2,
		"ally_died": 2, "guardian_damaged": 2, "level_up": 2, "weapon_evolved": 2,
		"wave_started": 1, "wave_ended": 1, "boss_defeated": 1, "run_ended": 2,
		"vortices_merged": 1, "chime_rang": 1, "trick_landed": 2, "guardian_ability_used": 1, "ally_corrupted": 2, "boss_phase_changed": 3,
		"altar_activated": 2, "golden_elite_appeared": 2, "horde_cursed": 1, "challenge_completed": 1,
	}
	for signal_name: String in expected:
		assert_true(EventBus.has_signal(signal_name), "EventBus.%s missing" % signal_name)
	for info: Dictionary in EventBus.get_signal_list():
		var info_name: String = info["name"]
		if expected.has(info_name):
			var args: Array = info["args"]
			assert_eq(args.size(), int(expected[info_name]), "argument count of %s" % info_name)
			for arg: Dictionary in args:
				assert_ne(int(arg["type"]), TYPE_NIL, "%s.%s is untyped" % [info_name, arg["name"]])


func _title(locale: String) -> String:
	return str(TranslationServer.get_translation_object(locale).get_message(&"GAME_TITLE"))


## GAME_TITLE is the only place of the name: every copy outside the game is checked here.
func test_the_name_of_the_game_lives_in_one_place() -> void:
	var portuguese: String = _title("pt_BR")
	var english: String = _title("en")
	var presets: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	assert_eq(presets.count("application/product_name=\"%s\"" % portuguese), 2, "run tools/game_name.py apply")
	assert_eq(presets.count("application/file_description=\"%s / %s\"" % [portuguese, english]), 2, "run tools/game_name.py apply")
	assert_eq(str(ProjectSettings.get_setting("application/config/description")), "%s / %s" % [portuguese, english], "description")
	for path: String in SourceScan.files("res://scripts", [".gd"]) + SourceScan.files("res://scenes", [".tscn"]):
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if not line.strip_edges().begins_with("#"):
				assert_false(line.contains("\"%s\"" % portuguese) or line.contains("\"%s\"" % english), "%s writes the name of the game" % path)


## Renaming the game must never lose the progress of who already played.
func test_the_folder_of_the_save_stays() -> void:
	assert_true(bool(ProjectSettings.get_setting("application/config/use_custom_user_dir")), "own folder")
	assert_eq(str(ProjectSettings.get_setting("application/config/custom_user_dir_name")), "Godot/app_userdata/Folkhorde", "same folder as before the new name")
