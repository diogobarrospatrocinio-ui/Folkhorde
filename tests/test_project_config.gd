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
	assert_eq(str(ProjectSettings.get_setting("application/config/name")), "Folkhorde", "project name")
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
		"vortices_merged": 1, "offering_used": 2, "guardian_ability_used": 1, "ally_corrupted": 2, "boss_phase_changed": 3,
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
