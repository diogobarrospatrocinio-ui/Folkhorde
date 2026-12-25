extends Node
## Progress and records in user://save.json (the only JSON in the project): unlocked content,
## progress of the challenges, evolutions found, records, looks and options.
##
## Safe by design: the file is written to a temporary one and renamed over the old one, which
## stays as a backup; a missing, broken or strange file gives the defaults and never an error.
## A run started by the test robot, the tests or the picture tools lives in memory only.

## Something changed (screens refresh).
signal changed()

const SAVE_PATH: String = "user://save.json"
const VERSION: int = 1
const TEMP_SUFFIX: String = ".tmp"
const BACKUP_SUFFIX: String = ".bak"
const BROKEN_SUFFIX: String = ".corrompido"
const NO_SAVE_ARG: String = "--no-save"
const UNLOCK_ALL_ARG: String = "--autoplay-unlocks"
const RECORD_KEYS: Array[String] = ["max_force", "biggest_purification", "best_wave", "wins", "runs"]
## Whoever won with a sock passed every wave.
const WAVE_OF_A_VICTORY: int = 15
const ALL_SOCKS: Array[StringName] = [&"ibere", &"general", &"jaci", &"bebe"]
const NIGHTS: NightSet = preload("res://data/modes/night_set.tres")
const CHALLENGES: ChallengeSet = preload("res://data/challenges/challenge_set.tres")
## Look of the crew earned with the page of the Remendados.
const LOOK_PATCHES: StringName = &"turma_costurada"
const PATCHWORKS: PatchworkConfig = preload("res://data/patchwork_config.tres")

## The file in use; empty = memory only.
var path: String = ""
## What the last load found: "ok", "missing", "backup" or "broken".
var load_result: String = "missing"

var _done: Dictionary[StringName, bool] = {}
var _progress: Dictionary[StringName, int] = {}
var _evolutions: Dictionary[StringName, bool] = {}
## Recipes of the Mesa de Costura made at least once.
var _recipes: Dictionary[StringName, bool] = {}
var _records: Dictionary[String, int] = {}
## The last night open (winning one opens the next).
var _night: int = 1
## Best Noite won with each sock (GuardianData.id).
var _sock_nights: Dictionary[StringName, int] = {}
## Furthest wave reached with each sock: it unlocks her second Truque.
var _sock_waves: Dictionary[StringName, int] = {}
var _daily: Dictionary[String, int] = {}
var _looks: Dictionary[StringName, bool] = {}
var _settings: Dictionary[String, Variant] = {}
var _dirty: bool = false


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.has(NO_SAVE_ARG) or DebugArgs.robot():
		use_memory()
		if args.has(UNLOCK_ALL_ARG):
			unlock_everything()
	else:
		open(SAVE_PATH)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		flush()


## Forgets everything and stops touching the disk (tests, robot, tools).
func use_memory() -> void:
	path = ""
	_clear()
	changed.emit()


## Loads [param file_path] and writes there from now on.
func open(file_path: String) -> void:
	path = file_path
	_clear()
	load_result = "missing"
	var data: Dictionary = _read(path)
	if data.is_empty() and FileAccess.file_exists(path):
		load_result = "broken"
		print("[save] AVISO: %s não pôde ser lido; guardei uma cópia e uso o backup ou o padrão" % path)
		DirAccess.copy_absolute(path, path + BROKEN_SUFFIX)
	if data.is_empty():
		data = _read(path + BACKUP_SUFFIX)
		if not data.is_empty():
			load_result = "backup"
	elif load_result == "missing":
		load_result = "ok"
	from_dictionary(data)
	_dirty = false
	print("[save] %s: %s, %d/%d challenges" % [path, load_result, _done.size(), CHALLENGES.challenges.size()])
	changed.emit()


## Writes now if something changed. True if the disk is up to date.
func flush() -> bool:
	if path == "" or not _dirty:
		return path != ""
	var file: FileAccess = FileAccess.open(path + TEMP_SUFFIX, FileAccess.WRITE)
	if file == null:
		print("[save] AVISO: não consegui escrever %s (erro %d)" % [path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(to_dictionary(), "\t"))
	var ok: bool = file.get_error() == OK
	file.close()
	if not ok:
		print("[save] AVISO: a escrita de %s falhou" % path)
		return false
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + BACKUP_SUFFIX)
	if DirAccess.rename_absolute(path + TEMP_SUFFIX, path) != OK:
		print("[save] AVISO: não consegui trocar %s" % path)
		return false
	_dirty = false
	return true


func to_dictionary() -> Dictionary:
	var challenges: Dictionary = {}
	for challenge: ChallengeData in CHALLENGES.challenges:
		challenges[String(challenge.id)] = {"progress": progress_of(challenge), "done": is_done(challenge.id)}
	var unlocked: Array[String] = []
	for challenge: ChallengeData in CHALLENGES.challenges:
		if is_done(challenge.id):
			for content: StringName in challenge.reward_ids:
				unlocked.append(String(content))
	var records: Dictionary = {"daily": _daily.duplicate()}
	for key: String in RECORD_KEYS:
		records[key] = record(key)
	var looks: Dictionary = {}
	for look: StringName in _looks:
		looks[String(look)] = _looks[look]
	var found: Array[String] = []
	for evolution: StringName in _evolutions:
		found.append(String(evolution))
	var recipes: Array[String] = []
	for recipe: StringName in _recipes:
		recipes.append(String(recipe))
	var sock_nights: Dictionary = {}
	for sock: StringName in _sock_nights:
		sock_nights[String(sock)] = _sock_nights[sock]
	var sock_waves: Dictionary = {}
	for sock: StringName in _sock_waves:
		sock_waves[String(sock)] = _sock_waves[sock]
	return {
		"sock_nights": sock_nights, "sock_waves": sock_waves,
		"version": VERSION, "unlocked": unlocked, "challenges": challenges, "evolutions": found, "recipes": recipes,
		"night": _night, "records": records, "looks": looks, "settings": _settings.duplicate(),
	}


## Reads only what has the expected shape; anything else is ignored.
func from_dictionary(data: Dictionary) -> void:
	_clear()
	var unlocked: Array = _array_of(data, "unlocked")
	var challenges: Dictionary = _dictionary_of(data, "challenges")
	for challenge: ChallengeData in CHALLENGES.challenges:
		var entry: Dictionary = _dictionary_of(challenges, String(challenge.id))
		_progress[challenge.id] = clampi(_int_of(entry, "progress"), 0, challenge.target)
		var by_content: bool = not challenge.reward_ids.is_empty() and unlocked.has(String(challenge.reward_ids[0]))
		if entry.get("done") is bool and bool(entry["done"]) or by_content:
			_done[challenge.id] = true
			_progress[challenge.id] = challenge.target
	for evolution: Variant in _array_of(data, "evolutions"):
		if evolution is String:
			_evolutions[StringName(evolution as String)] = true
	for recipe: Variant in _array_of(data, "recipes"):
		if recipe is String and PATCHWORKS.recipe(StringName(recipe as String)) != null:
			_recipes[StringName(recipe as String)] = true
	var records: Dictionary = _dictionary_of(data, "records")
	for key: String in RECORD_KEYS:
		_records[key] = maxi(_int_of(records, key), 0)
	var daily: Dictionary = _dictionary_of(records, "daily")
	for date: Variant in daily:
		if date is String:
			_daily[date as String] = _int_of(daily, date as String)
	# A save from before the Noites: who has already won starts with the second one open.
	_night = clampi(_int_of(data, "night"), 2 if record("wins") > 0 else 1, NIGHTS.count())
	var sock_nights: Dictionary = _dictionary_of(data, "sock_nights")
	for sock: Variant in sock_nights:
		if sock is String and _int_of(sock_nights, sock as String) > 0:
			_sock_nights[StringName(sock as String)] = mini(_int_of(sock_nights, sock as String), NIGHTS.count())
	var sock_waves: Dictionary = _dictionary_of(data, "sock_waves")
	for sock: Variant in sock_waves:
		if sock is String and _int_of(sock_waves, sock as String) > 0:
			_sock_waves[StringName(sock as String)] = _int_of(sock_waves, sock as String)
	var looks: Dictionary = _dictionary_of(data, "looks")
	for look: Variant in looks:
		if look is String and looks[look] is bool:
			_looks[StringName(look as String)] = bool(looks[look])
	var settings: Dictionary = _dictionary_of(data, "settings")
	for key: Variant in settings:
		if key is String and (settings[key] is bool or settings[key] is float or settings[key] is int or settings[key] is String):
			# JSON has only floats: whole numbers come back as int.
			var value: Variant = settings[key]
			_settings[key as String] = int(value as float) if value is float and value == floorf(value as float) else value


# --- Challenges and unlocked content ---

func is_done(challenge_id: StringName) -> bool:
	return _done.get(challenge_id, false)


func done_count() -> int:
	return _done.size()


func progress_of(challenge: ChallengeData) -> int:
	return _progress.get(challenge.id, 0)


## Keeps the best run. True if the bar moved.
func set_progress(challenge: ChallengeData, amount: int) -> bool:
	if is_done(challenge.id) or amount <= progress_of(challenge):
		return false
	_progress[challenge.id] = mini(amount, challenge.target)
	_dirty = true
	return true


## Marks the challenge as done, unlocks its content and writes the file.
func complete(challenge: ChallengeData) -> bool:
	if is_done(challenge.id):
		return false
	_done[challenge.id] = true
	_progress[challenge.id] = challenge.target
	if challenge.is_look():
		for look: StringName in challenge.reward_ids:
			_looks[look] = true
	_dirty = true
	flush()
	EventBus.challenge_completed.emit(challenge.id)
	changed.emit()
	return true


## Content that no challenge guards is always unlocked.
func is_unlocked(content_id: StringName) -> bool:
	var challenge: ChallengeData = CHALLENGES.challenge_for(content_id)
	return challenge == null or is_done(challenge.id)


## Ids still locked, for RunBuild.locked.
func locked_content() -> Dictionary[StringName, bool]:
	var out: Dictionary[StringName, bool] = {}
	for challenge: ChallengeData in CHALLENGES.challenges:
		if not is_done(challenge.id):
			for content: StringName in challenge.reward_ids:
				out[content] = true
	return out


func find_evolution(evolution_id: StringName) -> void:
	if not _evolutions.has(evolution_id):
		_evolutions[evolution_id] = true
		_dirty = true


## A recipe was sewn: the Mesa and the album show everything about it from now on.
## True = it was the last one missing: the look of the crew made of patches is unlocked (and on).
func find_recipe(recipe_id: StringName) -> bool:
	if _recipes.has(recipe_id):
		return false
	_recipes[recipe_id] = true
	_dirty = true
	if not all_recipes():
		return false
	_looks[LOOK_PATCHES] = true
	return true


func all_recipes() -> bool:
	return _recipes.size() >= PATCHWORKS.recipes.size()


func knows_recipe(recipe_id: StringName) -> bool:
	return _recipes.get(recipe_id, false)


func recipes_known() -> int:
	return _recipes.size()


func has_found(evolution_id: StringName) -> bool:
	return _evolutions.get(evolution_id, false)


# --- Nights ---

## The last night open.
func open_night() -> int:
	return _night


## Best night won with this sock (0 = none yet).
func sock_night(sock: StringName) -> int:
	return _sock_nights.get(sock, 0)


## Furthest wave reached with this sock. Who has already won with her has seen them all.
func sock_wave(sock: StringName) -> int:
	return maxi(_sock_waves.get(sock, 0), WAVE_OF_A_VICTORY if sock_night(sock) > 0 else 0)


## A wave started. Returns true if it unlocked the second Truque of the sock.
func reach_wave(sock: StringName, wave: int) -> bool:
	var before: int = sock_wave(sock)
	if wave <= before:
		return false
	_sock_waves[sock] = wave
	_dirty = true
	return before < GameState.TRICKS.unlock_wave and wave >= GameState.TRICKS.unlock_wave


## The first Truque of a sock is free.
func is_trick_open(guardian: GuardianData, trick: TrickData) -> bool:
	return guardian.tricks.find(trick) == 0 or sock_wave(guardian.id) >= GameState.TRICKS.unlock_wave


## Badaladas without a sock are free; the others need a victory with it, in any Noite.
func is_chime_open(chime: ChimeData) -> bool:
	return chime.unlock_sock == &"" or sock_night(chime.unlock_sock) > 0


## Winning a night opens the next one. Returns the number of the night that opened, or 0.
func win_night(number: int, sock: StringName = &"") -> int:
	if sock != &"" and number > sock_night(sock):
		_sock_nights[sock] = number
		_dirty = true
	if number < _night or _night >= NIGHTS.count():
		return 0
	_night = number + 1
	_dirty = true
	changed.emit()
	return _night


# --- Looks and options ---

func is_look_on(look: StringName) -> bool:
	return is_unlocked(look) and _looks.get(look, false)


func set_look(look: StringName, on: bool) -> void:
	_looks[look] = on
	_dirty = true
	flush()
	changed.emit()


func setting(key: String, fallback: Variant) -> Variant:
	var value: Variant = _settings.get(key, fallback)
	# A value of another type is ignored.
	if fallback is float and value is int:
		return float(value as int)
	return value if typeof(value) == typeof(fallback) else fallback


func set_setting(key: String, value: Variant) -> void:
	if typeof(_settings.get(key)) == typeof(value) and _settings[key] == value:
		return
	_settings[key] = value
	_dirty = true
	flush()


# --- Records ---

func record(key: String) -> int:
	return _records.get(key, 0)


## Counts a finished run. Returns the records it broke (never on the very first value).
func record_run(stats: Dictionary) -> Array[String]:
	var broken: Array[String] = []
	var values: Dictionary[String, int] = {
		"max_force": int(stats.get("max_force", 0)),
		"biggest_purification": int(stats.get("biggest_purification", 0)),
		"best_wave": int(stats.get("wave", 0)),
	}
	for key: String in values:
		if values[key] > record(key):
			if record(key) > 0:
				broken.append(key)
			_records[key] = values[key]
	_records["runs"] = record("runs") + 1
	if bool(stats.get("victory", false)):
		_records["wins"] = record("wins") + 1
	_dirty = true
	changed.emit()
	return broken


## Desafio Diário (Etapa 9): best result per date ("2026-12-22"). True if it is a record.
func set_daily_record(date: String, value: int) -> bool:
	if value <= daily_record(date):
		return false
	_daily[date] = value
	_dirty = true
	return true


func daily_record(date: String) -> int:
	return _daily.get(date, 0)


# --- Debug ---

## Everything locked and forgotten again (the options stay).
func reset_progress() -> void:
	var settings: Dictionary[String, Variant] = _settings.duplicate()
	_clear()
	_settings = settings
	_dirty = true
	flush()
	print("[save] progress reset")
	changed.emit()


func unlock_everything() -> void:
	for challenge: ChallengeData in CHALLENGES.challenges:
		_done[challenge.id] = true
		_progress[challenge.id] = challenge.target
		if challenge.is_look():
			for look: StringName in challenge.reward_ids:
				_looks[look] = true
	for evolution: EvolutionData in CHALLENGES.evolutions:
		_evolutions[evolution.id] = true
	for recipe: PatchworkData in PATCHWORKS.recipes:
		_recipes[recipe.id] = true
	_looks[LOOK_PATCHES] = true
	for sock: StringName in ALL_SOCKS:
		_sock_nights[sock] = maxi(sock_night(sock), 1)
	_night = NIGHTS.count()
	_dirty = true
	flush()
	print("[save] everything unlocked")
	changed.emit()


func _clear() -> void:
	_night = 1
	_sock_nights.clear()
	_sock_waves.clear()
	_done.clear()
	_progress.clear()
	_evolutions.clear()
	_recipes.clear()
	_records.clear()
	_daily.clear()
	_looks.clear()
	_settings.clear()
	_dirty = false


## The dictionary in the file, or an empty one if it is missing or broken.
func _read(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {}
	var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {}
	var bytes: PackedByteArray = file.get_buffer(file.get_length())
	file.close()
	# Binary garbage is not text: do not even try (the UTF-8 parser would complain).
	if bytes.is_empty() or bytes[0] != 123 or bytes.has(0):
		return {}
	var json: JSON = JSON.new()
	if json.parse(bytes.get_string_from_utf8()) != OK or not json.data is Dictionary:
		return {}
	return json.data as Dictionary


func _dictionary_of(data: Dictionary, key: String) -> Dictionary:
	return data[key] as Dictionary if data.get(key) is Dictionary else {}


func _array_of(data: Dictionary, key: String) -> Array:
	return data[key] as Array if data.get(key) is Array else []


func _int_of(data: Dictionary, key: String) -> int:
	var value: Variant = data.get(key)
	if value is float and is_finite(value as float):
		return int(value as float)
	return value as int if value is int else 0
