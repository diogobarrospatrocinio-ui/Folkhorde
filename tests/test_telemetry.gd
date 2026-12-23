extends UnitTest
## Balance notes of a run (Etapa 11): one CSV per run, one row per wave.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const FOLDER: String = "user://test_telemetry"


func test_one_row_per_wave() -> void:
	var main: Main = MAIN_SCENE.instantiate() as Main
	runner.add_child(main)
	await tree().process_frame
	assert_true(main.get_node_or_null(^"Telemetry") == null, "the tests write no notes on their own")
	var notes: Telemetry = Telemetry.new()
	notes.folder = FOLDER
	notes.main = main
	main.add_child(notes)
	EventBus.wave_started.emit(1)
	GameState.add_luz(30)
	GameState.luz -= 12
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"aura")
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"purification")
	EventBus.unit_converted.emit(&"sapo", Vector3.ZERO, &"relic:gorro")
	EventBus.purification_wave.emit(Vector3.ZERO, 7)
	EventBus.wave_ended.emit(1)
	EventBus.wave_started.emit(2)
	EventBus.run_ended.emit(false, {})
	assert_eq(notes.rows.size(), 2, "one row per wave")
	var names: PackedStringArray = Telemetry.HEADER.split(",")
	var row: Dictionary = {}
	var cells: PackedStringArray = notes.rows[0].split(",")
	assert_eq(cells.size(), names.size(), "a value for each column")
	for k: int in mini(cells.size(), names.size()):
		row[names[k]] = cells[k]
	assert_eq(row["wave"], "1", "wave")
	assert_eq(row["result"], "cleared", "result")
	assert_eq(row["luz_earned"], "30", "earned")
	assert_eq(row["luz_spent"], "12", "spent")
	assert_eq(row["conv_aura"] + row["conv_purification"] + row["conv_relic"], "111", "conversions by source")
	assert_eq(row["biggest_purification"], "7", "biggest purification")
	assert_true(notes.rows[1].contains(",defeat,"), "the last row says how it ended")
	var file: FileAccess = FileAccess.open(notes.path, FileAccess.READ)
	assert_eq(file.get_as_text().strip_edges().split("\n").size(), 3, "header and two rows in the file")
	file.close()
	DirAccess.remove_absolute(notes.path)
	DirAccess.remove_absolute(FOLDER)
	main.queue_free()
	await tree().process_frame
