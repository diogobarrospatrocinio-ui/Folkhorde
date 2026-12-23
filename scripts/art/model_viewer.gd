extends Node3D
## Model sheet: every unit type as ally (levels 1, 2, 3) and as enemy (outside the aura,
## convertible, elite) in one picture. Open the scene and press play, or run it with
##   -- --shot=/path/file.png [--view=units|purify|low|guardian|bosses|props]
## to save a picture and quit (purify = the steps of a conversion, low = the Low quality).

const CONFIG: CrowdConfig = preload("res://data/crowd_config.tres")
const UNITS: Array[UnitData] = [
	preload("res://data/units/sapo.tres"), preload("res://data/units/morcego.tres"), preload("res://data/units/onca.tres"),
	preload("res://data/units/saci.tres"), preload("res://data/units/curupira.tres"), preload("res://data/units/mula.tres")]
const COLUMN: float = 2.2
const SHOT_FRAMES: int = 20

var _shot: String = ""
var _view: String = "units"
var _frames: int = 0

@onready var _camera: Camera3D = $Camera


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			_shot = arg.trim_prefix("--shot=")
		elif arg.begins_with("--view="):
			_view = arg.trim_prefix("--view=")
	match _view:
		"guardian":
			_show_models([["guardian/ibere", "guardian/ibere"]], 2.0, 1.1)
		"bosses":
			_show_models([["bosses/lobisomem", "bosses/lobisomem"], ["bosses/boitata_head", "bosses/boitata"], ["bosses/boitata_segment", "bosses/boitata"],
				["bosses/cuca", "bosses/cuca"], ["bosses/cauldron_pot", "bosses/cauldron"]], 5.0, 2.0)
		"props":
			_show_models([["props/tree_broad", "props/key_prop"], ["props/tree_tall", "props/key_prop"], ["props/palm", "props/key_prop"], ["props/bush", "props/key_prop"],
				["props/grass", "props/key_prop"], ["props/fern", "props/key_prop"], ["props/mushrooms", "props/key_prop"], ["props/rock_a", "props/key_prop"], ["props/log", "props/key_prop"]], 4.0, 2.0)
		_:
			_show_units()


func _process(_delta: float) -> void:
	_frames += 1
	if _shot != "" and _frames == SHOT_FRAMES:
		get_viewport().get_texture().get_image().save_png(_shot)
		get_tree().quit()


## Rows: ally level 1, 2, 3, enemy outside, enemy convertible, elite.
func _show_units() -> void:
	for t: int in UNITS.size():
		var unit: UnitData = UNITS[t]
		var material: ShaderMaterial = unit.material.duplicate() as ShaderMaterial
		var outline: ShaderMaterial = material.next_pass.duplicate() as ShaderMaterial
		material.next_pass = outline if _view != "low" else null
		material.set_shader_parameter(&"no_outline", 1.0 if _view == "low" else 0.0)
		for pass_material: ShaderMaterial in [material, outline]:
			pass_material.set_shader_parameter(&"body_half_height", unit.body_height * 0.5)
			pass_material.set_shader_parameter(&"guardian_position", Vector3(0.0, 0.0, 1000.0))
		material.set_shader_parameter(&"enemy_color", unit.base_color)
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = unit.mesh_simple if _view == "low" else unit.mesh
		mm.instance_count = 6
		for row: int in 6:
			var enemy: bool = row >= 3 and _view != "purify"
			var level: int = row + 1 if row < 3 and _view != "purify" else 1
			var size: float = 1.0 + CONFIG.size_per_level * float(level - 1)
			# codes: see unit_common.gdshaderinc (16 = blessed: convertible anywhere).
			var code: float = 2.0 * float(level - 1)
			if enemy:
				code = [1.0, 17.0, 9.0][row - 3]
				size = 1.6 if row == 5 else 1.0
			if _view == "purify":
				code = 0.98 - 0.19 * float(row)
			var at: Vector3 = Vector3((float(t) - 2.5) * COLUMN, unit.fly_height * 0.5 + unit.body_height * 0.5 * size, (float(row) - 2.5) * 2.0)
			mm.set_instance_transform(row, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), at))
			mm.set_instance_color(row, Color(unit.base_color if enemy else CONFIG.ally_color, 0.0))
			mm.set_instance_custom_data(row, Color(float(t * 6 + row) * 0.17, code, 0.6, 0.8) if row % 2 == 1 else Color(float(t * 6 + row) * 0.17, code, -2.0, 2.4))
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = material
		add_child(node)
	_camera.position = Vector3(0.0, 11.5, 8.2)
	_camera.look_at(Vector3(0.0, 0.0, 0.3))


## Unique models ([mesh, material] without the suffixes), turned to the camera: from the
## front in the back row, from the side in the front row.
func _show_models(models: Array[Array], gap: float, look_height: float) -> void:
	for k: int in models.size():
		for row: int in 2:
			var node: MeshInstance3D = MeshInstance3D.new()
			node.mesh = load("res://assets/models/%s.res" % models[k][0]) as Mesh
			node.material_override = load("res://assets/models/%s_material.tres" % models[k][1]) as ShaderMaterial
			node.position = Vector3((float(k) - float(models.size() - 1) * 0.5) * gap, 0.0, (float(row) - 0.5) * gap)
			if models.size() == 1:
				# A single model: front and three-quarter views side by side.
				node.position = Vector3((float(row) - 0.5) * gap * 1.3, 0.0, 0.0)
			node.rotation_degrees.y = 180.0 if row == 0 else 235.0
			add_child(node)
	var away: float = gap * (1.0 + 0.55 * float(models.size()))
	var height: float = 0.75 if models.size() > 1 else 0.35
	_camera.position = Vector3(0.0, away * height + look_height, away * 0.75 if models.size() > 1 else away * 1.1)
	_camera.look_at(Vector3(0.0, look_height * 0.6, 0.0))
