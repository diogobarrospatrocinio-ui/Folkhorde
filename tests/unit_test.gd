class_name UnitTest
extends RefCounted
## Base class for tests. Every file tests/test_*.gd extends it; every method whose
## name starts with "test_" is a test. Tests may `await` (e.g. physics frames).

## Set by the runner before each test.
var runner: Node
var _failures: PackedStringArray = PackedStringArray()


func tree() -> SceneTree:
	return runner.get_tree()


## Called by the runner before each test method.
func reset_failures() -> void:
	_failures = PackedStringArray()


func failures() -> PackedStringArray:
	return _failures


func fail(message: String) -> void:
	_failures.append(message)


func assert_true(condition: bool, message: String = "expected true") -> void:
	if not condition:
		fail(message)


func assert_false(condition: bool, message: String = "expected false") -> void:
	if condition:
		fail(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if typeof(actual) != typeof(expected) or actual != expected:
		fail("%s (got %s, expected %s)" % [message, var_to_str(actual), var_to_str(expected)])


func assert_ne(actual: Variant, unexpected: Variant, message: String = "") -> void:
	if typeof(actual) == typeof(unexpected) and actual == unexpected:
		fail("%s (both are %s)" % [message, var_to_str(actual)])


func assert_almost(actual: float, expected: float, tolerance: float, message: String = "") -> void:
	if absf(actual - expected) > tolerance:
		fail("%s (got %f, expected %f ± %f)" % [message, actual, expected, tolerance])


## Waits for [param count] physics frames.
func wait_physics_frames(count: int) -> void:
	for i: int in count:
		await tree().physics_frame


## Waits by the clock on the wall (audio, which does not follow --fixed-fps).
func wait_seconds_real(seconds: float) -> void:
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await tree().process_frame
