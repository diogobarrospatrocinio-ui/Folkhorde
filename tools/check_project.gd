extends SceneTree
## Loads every script and resource in the project so that parse errors (and GDScript
## warnings, which this project raises to Error level) are reported even for files
## the main scene does not use. Run by tools/validate.sh; lives outside res://.

const EXTENSIONS: PackedStringArray = ["gd", "tscn", "tres"]

var _checked: int = 0
var _failed: int = 0


func _initialize() -> void:
	_scan("res://")
	print("check_project: %d arquivos carregados, %d falhas" % [_checked, _failed])
	quit(1 if _failed > 0 else 0)


func _scan(dir_path: String) -> void:
	if FileAccess.file_exists(dir_path.path_join(".gdignore")):
		return
	for file_name: String in DirAccess.get_files_at(dir_path):
		if file_name.get_extension() in EXTENSIONS:
			_check(dir_path.path_join(file_name))
	for sub_dir: String in DirAccess.get_directories_at(dir_path):
		if sub_dir.begins_with("."):
			continue
		_scan(dir_path.path_join(sub_dir))


func _check(path: String) -> void:
	_checked += 1
	var resource: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
	if resource == null:
		_failed += 1
		printerr("ERROR: check_project could not load %s" % path)
		return
	var script: GDScript = resource as GDScript
	if script != null and not script.can_instantiate():
		_failed += 1
		printerr("ERROR: check_project: script has errors: %s" % path)
