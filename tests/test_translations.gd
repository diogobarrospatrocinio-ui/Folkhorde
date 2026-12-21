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
	assert_eq(tr(&"AURA_OF_LIGHT"), "Aura de Luz", "pt_BR")
	TranslationServer.set_locale("en")
	assert_eq(tr(&"AURA_OF_LIGHT"), "Aura of Light", "en")
	TranslationServer.set_locale(previous)
