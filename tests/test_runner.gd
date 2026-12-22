extends Node
## Small self-written test runner (no addon). Discovers res://tests/test_*.gd,
## runs every test_* method, prints PASS/FAIL per test and quits with exit code 1
## if anything failed. The user argument --files=test_a.gd,test_b.gd runs only those files
## (tools/test.sh runs one process per file, several at a time).

const TEST_DIR: String = "res://tests/"
const RUNNER_FILE: String = "test_runner.gd"


func _ready() -> void:
	# The tests never touch the player's save.
	SaveSystem.use_memory()
	Settings.load_from_save()
	_run_all.call_deferred()


func _run_all() -> void:
	var passed: int = 0
	var failed: int = 0
	var wanted: PackedStringArray = _wanted_files()
	for file_name: String in _test_files():
		if not wanted.is_empty() and not wanted.has(file_name):
			continue
		var path: String = TEST_DIR.path_join(file_name)
		var script: GDScript = load(path) as GDScript
		if script == null or not script.can_instantiate():
			print("FAIL %s (não carregou)" % file_name)
			failed += 1
			continue
		var suite: UnitTest = script.new() as UnitTest
		if suite == null:
			print("FAIL %s (não estende UnitTest)" % file_name)
			failed += 1
			continue
		suite.runner = self
		for method_name: String in _test_methods(script):
			suite.reset_failures()
			await suite.call(method_name)
			var problems: PackedStringArray = suite.failures()
			if problems.is_empty():
				print("PASS %s::%s" % [file_name.get_basename(), method_name])
				passed += 1
			else:
				print("FAIL %s::%s" % [file_name.get_basename(), method_name])
				for problem: String in problems:
					print("  - %s" % problem)
				failed += 1
	print("Resultado: %d passaram, %d falharam" % [passed, failed])
	if failed == 0 and passed > 0:
		print("TESTES OK")
		AudioManager.quit_after_silence(0)
	else:
		print("TESTES FALHARAM")
		AudioManager.quit_after_silence(1)


func _test_files() -> PackedStringArray:
	var files: PackedStringArray = PackedStringArray()
	for file_name: String in DirAccess.get_files_at(TEST_DIR):
		if file_name.begins_with("test_") and file_name.ends_with(".gd") and file_name != RUNNER_FILE:
			files.append(file_name)
	files.sort()
	return files


## Test files asked for in the command line (empty = all).
func _wanted_files() -> PackedStringArray:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--files="):
			return arg.trim_prefix("--files=").split(",", false)
	return PackedStringArray()


func _test_methods(script: GDScript) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for method: Dictionary in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_") and not names.has(method_name):
			names.append(method_name)
	return names
