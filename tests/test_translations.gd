extends UnitTest
## translations/strings.csv: every key has Portuguese and English text.

const CSV_PATH: String = "res://translations/strings.csv"


func test_csv_header_and_complete_rows() -> void:
	var file: FileAccess = FileAccess.open(CSV_PATH, FileAccess.READ)
	assert_true(file != null, "cannot open strings.csv")
	if file == null:
		return
	var header: PackedStringArray = file.get_csv_line()
	assert_eq(header, PackedStringArray(["keys", "pt_BR", "en"]), "header")
	var keys: Dictionary = {}
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 1 and row[0].strip_edges().is_empty():
			continue
		assert_eq(row.size(), 3, "row %s column count" % ",".join(row))
		if row.size() < 3:
			continue
		assert_false(keys.has(row[0]), "duplicate key %s" % row[0])
		keys[row[0]] = true
		assert_false(row[1].strip_edges().is_empty(), "%s has no pt_BR text" % row[0])
		assert_false(row[2].strip_edges().is_empty(), "%s has no en text" % row[0])


func test_both_locales_translate() -> void:
	var previous: String = TranslationServer.get_locale()
	TranslationServer.set_locale("pt_BR")
	assert_eq(tr(&"HUD_LEGION_FORCE"), "FORÇA DA LEGIÃO", "pt_BR")
	TranslationServer.set_locale("en")
	assert_eq(tr(&"HUD_LEGION_FORCE"), "LEGION FORCE", "en")
	TranslationServer.set_locale(previous)


func _texts(locale: String) -> Dictionary[String, String]:
	var out: Dictionary[String, String] = {}
	var column: int = 1 if locale == "pt_BR" else 2
	var file: FileAccess = FileAccess.open(CSV_PATH, FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 3:
			out[row[0]] = row[column]
	return out


## "%s" and "%d" in the same order in both languages: otherwise the text would not be formatted.
func test_the_numbers_and_names_go_to_the_same_places() -> void:
	var places: RegEx = RegEx.create_from_string("%[-+0-9.]*[sdf%]")
	var portuguese: Dictionary[String, String] = _texts("pt_BR")
	var english: Dictionary[String, String] = _texts("en")
	for key: String in portuguese:
		var lists: Array[PackedStringArray] = [PackedStringArray(), PackedStringArray()]
		for m: RegExMatch in places.search_all(portuguese[key]):
			lists[0].append(m.get_string())
		for m: RegExMatch in places.search_all(english[key]):
			lists[1].append(m.get_string())
		if (portuguese[key] + english[key]).contains(" %") and lists[0].size() == lists[1].size() and lists[0] == lists[1]:
			continue
		assert_eq(lists[0], lists[1], "%s: different places" % key)


## Every key written in a script, a scene or a resource has a text, and every text is used.
func test_every_key_exists_and_is_used() -> void:
	var known: Dictionary[String, String] = _texts("pt_BR")
	var used: Dictionary[String, bool] = {}
	var pattern: RegEx = RegEx.create_from_string("&\"([A-Z][A-Z0-9_]{2,})\"")
	var families: PackedStringArray = PackedStringArray()
	var built: RegEx = RegEx.create_from_string("\"([A-Z][A-Z0-9_]*_)%[sd]\"")
	for path: String in SourceScan.files("res://scripts", [".gd"]) + SourceScan.files("res://scenes", [".tscn"]) + SourceScan.files("res://data", [".tres"]):
		var source: String = FileAccess.get_file_as_string(path)
		for m: RegExMatch in pattern.search_all(source):
			# Names of audio buses.
			if AudioServer.get_bus_index(m.get_string(1)) >= 0:
				continue
			used[m.get_string(1)] = true
			assert_true(known.has(m.get_string(1)), "%s has no text (%s)" % [m.get_string(1), path])
		for m: RegExMatch in built.search_all(source):
			families.append(m.get_string(1))
	assert_true(used.size() > 250, "the search works (%d keys)" % used.size())
	for key: String in known:
		var found: bool = used.has(key)
		for family: String in families:
			found = found or key.begins_with(family)
		assert_true(found, "%s is not used anywhere" % key)


## No text the player can read is written in a script or a scene: only keys.
func test_no_visible_text_is_hard_coded() -> void:
	var in_scripts: RegEx = RegEx.create_from_string("(?:\\.text = |(?<![A-Za-z_])(?:label|heading|button|show_message|big_text|name_card|_text)\\(|draw_string(?:_outline)?\\([^\"]*)\"((?:[^\"\\\\]|\\\\.)*)\"")
	var in_scenes: RegEx = RegEx.create_from_string("(?m)^(?:text|title|tooltip_text|placeholder_text) = \"([^\"]*)\"")
	var letters: RegEx = RegEx.create_from_string("[A-Za-zÀ-ú]{2,}")
	var noise: RegEx = RegEx.create_from_string("\\\\u[0-9a-fA-F]{4}|\\\\.|%[-+0-9.]*[sdf%]")
	assert_true(in_scripts.is_valid() and in_scenes.is_valid(), "patterns")
	assert_true(in_scripts.search("l.text = \"Vida %d\"") != null and in_scripts.search("x(UiStyle.label(\"Oi\", 3))") != null, "finds a planted text")
	for path: String in SourceScan.files("res://scripts", [".gd"]):
		if path.contains("/art/") or path.contains("/debug/"):
			continue
		for m: RegExMatch in in_scripts.search_all(FileAccess.get_file_as_string(path)):
			var text: String = noise.sub(m.get_string(1), "", true)
			# The name of the game is the same everywhere.
			assert_true(letters.search(text) == null or text == "FOLKHORDE", "%s: \"%s\"" % [path.get_file(), m.get_string(1)])
	for path: String in SourceScan.files("res://scenes", [".tscn"]):
		if path.contains("/art/") or path.contains("/benchmark/"):
			continue
		for m: RegExMatch in in_scenes.search_all(FileAccess.get_file_as_string(path)):
			fail("%s: \"%s\"" % [path.get_file(), m.get_string(1)])
