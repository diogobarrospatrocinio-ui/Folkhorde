extends Node
## Builds every model from primitives and saves the meshes (tools/build_models.sh).
## The game only loads the results in assets/models/.

const UNITS: Array[StringName] = [&"sapo", &"morcego", &"onca", &"saci", &"curupira", &"mula"]

const ToyBuilder: GDScript = preload("res://assets/brinquedos/workshop/build_toys.gd")

var _failed: bool = false


func _ready() -> void:
	for id: StringName in UNITS:
		var data: UnitData = load("res://data/units/%s.tres" % id) as UnitData
		# CrowdManager places a unit by the middle of its body.
		_save(UnitModels.build(id), "units/%s" % id, Vector3(0.0, -data.body_height * 0.5, 0.0))
		_save(UnitModels.build(id, true), "units/%s_simple" % id, Vector3(0.0, -data.body_height * 0.5, 0.0))
	# The heroines, the bear and the bedroom: the workshop of the toys.
	var workshop: ToyBuilder = ToyBuilder.new()
	if not workshop.build_all():
		_failed = true
	workshop.free()
	_save(CharacterModels.lobisomem(), "bosses/lobisomem")
	_save(CharacterModels.boitata_head(), "bosses/boitata_head")
	_save(CharacterModels.boitata_segment(), "bosses/boitata_segment")
	_save(CharacterModels.cuca(), "bosses/cuca")
	_save(CharacterModels.cauldron_pot(), "bosses/cauldron_pot")
	_save(CharacterModels.cauldron_brew(), "bosses/cauldron_brew")
	_save(AltarModels.light(), "altars/altar_luz")
	_save(AltarModels.challenge(), "altars/altar_desafio")
	_save(AltarModels.chest(), "altars/bau")
	_save(AltarModels.corrupted(), "altars/altar_corrompido")
	get_tree().quit(1 if _failed else 0)


func _save(kit: MeshKit, path: String, offset: Vector3 = Vector3.ZERO) -> void:
	var mesh: ArrayMesh = kit.build(null, offset)
	var file: String = "res://assets/models/%s.res" % path
	var error: Error = ResourceSaver.save(mesh, file, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		printerr("build_models: cannot save %s (%s)" % [file, error_string(error)])
		_failed = true
		return
	var box: AABB = mesh.get_aabb()
	print("%-24s %4d triangles, size %.2f x %.2f x %.2f" % [path, kit.triangle_count(), box.size.x, box.size.y, box.size.z])
