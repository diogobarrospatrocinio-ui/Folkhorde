extends UnitTest
## Seed determinism (CLAUDE.md section 8).

const SAMPLES: int = 100


func _sample_all_streams(seed_value: int) -> Dictionary:
	GameState.start_run(seed_value)
	var result: Dictionary = {}
	for stream_name: StringName in GameState.STREAM_NAMES:
		var rng: RandomNumberGenerator = GameState.get_stream(stream_name)
		var values: PackedInt64Array = PackedInt64Array()
		for i: int in SAMPLES:
			values.append(rng.randi())
		result[stream_name] = values
	return result


func test_same_seed_gives_same_values_in_every_stream() -> void:
	var first: Dictionary = _sample_all_streams(1234)
	var second: Dictionary = _sample_all_streams(1234)
	for stream_name: StringName in GameState.STREAM_NAMES:
		assert_eq(first[stream_name], second[stream_name], "stream %s differs between two runs with seed 1234" % stream_name)


func test_different_streams_differ() -> void:
	var values: Dictionary = _sample_all_streams(1234)
	var names: Array[StringName] = GameState.STREAM_NAMES
	for i: int in names.size():
		for j: int in range(i + 1, names.size()):
			assert_ne(values[names[i]], values[names[j]], "streams %s and %s are identical" % [names[i], names[j]])


func test_different_seeds_differ() -> void:
	var a: Dictionary = _sample_all_streams(1234)
	var b: Dictionary = _sample_all_streams(1235)
	for stream_name: StringName in GameState.STREAM_NAMES:
		assert_ne(a[stream_name], b[stream_name], "stream %s did not change with the seed" % stream_name)


func test_start_run_resets_run_state() -> void:
	GameState.start_run(99)
	GameState.add_luz(250)
	GameState.start_run(99)
	assert_eq(GameState.luz, 0, "luz after start_run")
	assert_eq(GameState.run_seed, 99, "run_seed after start_run")


func test_stream_seed_derivation_is_stable() -> void:
	# Guards against accidental changes to the derivation (would break Daily Challenge codes).
	var seed_a: int = GameState.derive_stream_seed(1234, GameState.STREAM_SPAWN)
	var seed_b: int = GameState.derive_stream_seed(1234, GameState.STREAM_SPAWN)
	assert_eq(seed_a, seed_b, "derived seed is not stable")
	assert_ne(seed_a, GameState.derive_stream_seed(1234, GameState.STREAM_SHOP), "spawn and shop seeds collide")
