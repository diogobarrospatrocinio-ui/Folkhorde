extends UnitTest
## Etapa Tema: nothing of the old folklore theme may be seen by the player, in Portuguese or in
## English. The ids inside the code and the data stay (saves, codes and seeds depend on them),
## so this looks only at what reaches the screen.

const CSV_PATH: String = "res://translations/strings.csv"
const CODES: ChallengeCodeConfig = preload("res://data/challenge_code.tres")
const TITLE: PackedScene = preload("res://scenes/main/title.tscn")

## Whole words (and their beginnings, with *) of the old theme.
const OLD_PT: PackedStringArray = [
	"folk*", "folclor*", "lenda*", "cuca", "saci*", "iara", "boitat*", "lobisom*", "curupira*", "caipora*", "mula*", "onça*", "cururu*", "sapo-cururu",
	"morcego*", "vampir*", "malasartes", "uirapuru*", "jabuti*", "jatob*", "tucum", "angico", "malagueta*", "guiné", "curare", "sucuri*", "muiraquit*",
	"maraca*", "borduna*", "zarabatana*", "boleadeira*", "tocha*", "berrante*", "cocar*", "cipó*", "mata", "matas", "floresta*", "altar*", "totem*", "totens",
	"relíquia*", "horda*", "legião", "legiões", "guardiã*", "guardião", "guardiões", "luz da mata", "purifica*", "oferenda*", "tribo*", "caldeir*", "feitiç*", "poção*",
	"iberê", "jaci", "cacique*", "pajé*", "aldeia*", "indígena*", "índio*", "cachimbo*", "redemoinho encantado", "flecha*", "dardo*", "bruxa*", "jacaré*",
	"dom", "dons", "criatura*", "ancestra*", "tacho*", "cuia*", "esteira*", "figa", "coruja*", "serpente*", "cobras", "cobra-grande", "cobra de fogo", "uivo*", "grito da mata", "caderno de lendas"]
const OLD_EN: PackedStringArray = [
	"folk*", "legends", "cuca", "saci*", "iara", "boitat*", "werewol*", "curupira*", "caipora*", "mule*", "jaguar*", "toad*", "bat", "bats", "vampire*",
	"malasartes", "uirapuru*", "tortoise*", "jatob*", "tucum", "angico", "guinea", "curare", "anaconda*", "muiraquit*", "maraca*", "war club", "blowgun*", "bolas",
	"torch*", "headdress*", "vine*", "forest*", "woods", "altar*", "totem*", "relic*", "horde*", "legion*", "guardian*", "purif*", "offering*", "tribe*", "tribal*",
	"cauldron*", "spell*", "potion*", "ibere*", "jaci", "chief", "shaman*", "village*", "arrow*", "dart*", "witch*", "alligator*", "boon*", "creature*", "ancestor*",
	"owl*", "serpent*", "snake*", "howl*", "tupi*", "straw", "pipe"]
## "the arrow on the edge of the screen" is the arrow of the interface, not a weapon.
const ALLOWED: Dictionary[StringName, Array] = {&"TOAST_ALTAR": ["arrow*"]}


func _found(text: String, old: PackedStringArray, key: StringName = &"") -> String:
	var allowed: Array = ALLOWED.get(key, [])
	# The names between braces are places for numbers, never shown.
	text = RegEx.create_from_string("\\{[^}]*\\}").sub(text, "", true)
	for term: String in old:
		if allowed.has(term):
			continue
		var pattern: String = "(?i)(?<![\\p{L}])%s%s" % [term.trim_suffix("*"), "" if term.ends_with("*") else "(?![\\p{L}])"]
		if RegEx.create_from_string(pattern).search(text) != null:
			return term
	return ""


func test_no_old_word_in_the_texts() -> void:
	var file: FileAccess = FileAccess.open(CSV_PATH, FileAccess.READ)
	file.get_csv_line()
	var rows: int = 0
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() != 3:
			continue
		rows += 1
		for text: String in [row[1], row[2]] as Array[String]:
			assert_eq(_found(text, OLD_PT, StringName(row[0])), "", "%s: \"%s\"" % [row[0], text])
			assert_eq(_found(text, OLD_EN, StringName(row[0])), "", "%s: \"%s\"" % [row[0], text])
	assert_true(rows > 400, "the whole table was read")


## The words of the codes are shown; the old ones still open the same runs but are never shown.
func test_the_codes_have_the_new_words() -> void:
	for word: String in CODES.words:
		assert_eq(_found(word, OLD_PT), "", "word of the codes %s" % word)
	assert_eq(CODES.words.size(), CODES.old_words.size(), "one old word for each new one")
	for k: int in CODES.words.size():
		assert_eq(CODES.word_index(CODES.words[k]), k, "%s opens its own place" % CODES.words[k])
		assert_eq(CODES.word_index(CODES.old_words[k]), k, "%s still opens the same runs" % CODES.old_words[k])
		var old_code: ChallengeCode.Run = ChallengeCode.decode("%s-4821" % CODES.old_words[k])
		var new_code: ChallengeCode.Run = ChallengeCode.decode("%s-4821" % CODES.words[k])
		assert_true((old_code == null) == (new_code == null), "both words are read the same way")
		if old_code != null and new_code != null:
			assert_eq(old_code.seed_value, new_code.seed_value, "%s: same seed as %s" % [CODES.old_words[k], CODES.words[k]])


## Everything written by the menus as they are built, in both languages.
func test_no_old_word_on_the_screens() -> void:
	var before: String = TranslationServer.get_locale()
	var title: TitleScreen = TITLE.instantiate() as TitleScreen
	runner.add_child(title)
	for locale: String in ["pt_BR", "en"] as Array[String]:
		TranslationServer.set_locale(locale)
		title.press_play()
		await tree().process_frame
		for node: Node in title.find_children("*", "Control", true, false):
			var text: String = ""
			if node is Label:
				text = (node as Label).text
			elif node is Button:
				text = (node as Button).text
			elif node is RichTextLabel:
				text = (node as RichTextLabel).text
			# A key that is translated by the control itself.
			text = tr(StringName(text)) if text != "" else ""
			assert_eq(_found(text, OLD_PT if locale == "pt_BR" else OLD_EN), "", "%s: %s" % [locale, text])
		title.select.close_screen()
	TranslationServer.set_locale(before)
	title.free()


func test_the_empty_pegs_cannot_be_chosen() -> void:
	var title: TitleScreen = TITLE.instantiate() as TitleScreen
	runner.add_child(title)
	title.press_play()
	assert_eq(title.select.buttons().size(), 4, "four socks can be chosen")
	assert_eq(title.select.line.pegs.size(), 4 + title.socks.empty_pegs, "and there are empty pegs for the next ones")
	title.free()
