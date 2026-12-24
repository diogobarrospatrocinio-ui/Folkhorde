extends UnitTest
## export_presets.cfg: Windows and Web presets as required (CLAUDE.md sections 14 and 15).

const PRESETS_PATH: String = "res://export_presets.cfg"


func _find_preset(config: ConfigFile, preset_name: String) -> String:
	for section: String in config.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options"):
			if str(config.get_value(section, "name", "")) == preset_name:
				return section
	return ""


func test_windows_preset() -> void:
	var config: ConfigFile = ConfigFile.new()
	assert_eq(config.load(PRESETS_PATH), OK, "cannot read export_presets.cfg")
	var section: String = _find_preset(config, "Windows Desktop")
	assert_ne(section, "", "Windows Desktop preset missing")
	if section.is_empty():
		return
	assert_eq(str(config.get_value(section, "platform")), "Windows Desktop", "platform")
	assert_eq(str(config.get_value(section, "export_path")), "builds/windows/meia-noite.exe", "export path")
	assert_eq(str(config.get_value(section + ".options", "binary_format/architecture")), "x86_64", "architecture")


func test_web_preset_without_threads() -> void:
	var config: ConfigFile = ConfigFile.new()
	assert_eq(config.load(PRESETS_PATH), OK, "cannot read export_presets.cfg")
	var section: String = _find_preset(config, "Web")
	assert_ne(section, "", "Web preset missing")
	if section.is_empty():
		return
	assert_eq(str(config.get_value(section, "platform")), "Web", "platform")
	assert_eq(str(config.get_value(section, "export_path")), "builds/web/index.html", "export path")
	assert_eq(config.get_value(section + ".options", "variant/thread_support"), false, "thread support must be off")


## A release carries only the game; the debug builds keep the robot and the benchmark (F9).
func test_release_presets_leave_the_test_tools_out() -> void:
	var config: ConfigFile = ConfigFile.new()
	assert_eq(config.load(PRESETS_PATH), OK, "cannot read export_presets.cfg")
	for preset_name: String in ["Windows Desktop", "Web"] as Array[String]:
		var filter: String = str(config.get_value(_find_preset(config, preset_name), "exclude_filter"))
		for wanted: String in ["tests/*", "scripts/art/*", "scenes/art/*", "scenes/benchmark/*", "scripts/debug/benchmark.gd", "scripts/debug/autoplay_bot.gd"] as Array[String]:
			assert_true(filter.contains(wanted), "%s must leave out %s" % [preset_name, wanted])
		var debug_section: String = _find_preset(config, preset_name + " (debug)")
		assert_ne(debug_section, "", "%s (debug) preset missing" % preset_name)
		var debug_filter: String = str(config.get_value(debug_section, "exclude_filter"))
		assert_true(debug_filter.contains("tests/*") and not debug_filter.contains("benchmark"), "%s (debug) keeps the benchmark" % preset_name)


## No script of the game may name a class that is not in the release builds.
func test_the_game_does_not_need_the_test_tools() -> void:
	var pattern: RegEx = RegEx.create_from_string("(?m)^[^#\\n]*\\b(AutoplayBot|DodgePilot|FrameProbe|Benchmark|SceneShots|MeshKit)\\b")
	for path: String in SourceScan.files("res://scripts", [".gd"]):
		if path.begins_with("res://scripts/debug/") or path.begins_with("res://scripts/art/"):
			continue
		assert_true(pattern.search(FileAccess.get_file_as_string(path)) == null, "%s uses a test tool" % path)
