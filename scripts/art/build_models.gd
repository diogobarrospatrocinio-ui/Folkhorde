extends Node
## Builds every model from primitives and saves the meshes (tools/build_models.sh).
## The game only loads the results in assets/models/.

const UNITS: Array[StringName] = [&"sapo", &"morcego", &"onca", &"saci", &"curupira", &"mula"]

var _failed: bool = false


func _ready() -> void:
	for id: StringName in UNITS:
		var data: UnitData = load("res://data/units/%s.tres" % id) as UnitData
		# CrowdManager places a unit by the middle of its body.
		_save(UnitModels.build(id), "units/%s" % id, Vector3(0.0, -data.body_height * 0.5, 0.0))
		_save(UnitModels.build(id, true), "units/%s_simple" % id, Vector3(0.0, -data.body_height * 0.5, 0.0))
	_save(CharacterModels.guardian(), "guardian/ibere")
	_save(CharacterModels.jaci(), "guardian/jaci")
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
	_save(PropModels.tree_broad().drop_underside(), "props/tree_broad")
	_save(PropModels.tree_tall().drop_underside(), "props/tree_tall")
	_save(PropModels.palm().drop_underside(), "props/palm")
	_save(PropModels.bush().drop_underside(), "props/bush")
	_save(PropModels.grass().drop_underside(), "props/grass")
	_save(PropModels.fern().drop_underside(), "props/fern")
	_save(PropModels.mushrooms().drop_underside(), "props/mushrooms")
	_save(PropModels.rock(1).drop_underside(), "props/rock_a")
	_save(PropModels.rock(2).drop_underside(), "props/rock_b")
	_save(PropModels.pebble().drop_underside(), "props/pebble")
	_save(PropModels.fallen_log().drop_underside(), "props/log")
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
