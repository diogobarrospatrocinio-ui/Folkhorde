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
	_save(PropModels.giant_tree().drop_underside(), "props/giant_tree")
	_save(PropModels.tree_broad().drop_underside(), "props/tree_broad")
	_save(PropModels.tree_tall().drop_underside(), "props/tree_tall")
	_save(PropModels.palm().drop_underside(), "props/palm")
	_save(PropModels.bush().drop_underside(), "props/bush")
	_save(PropModels.grass().drop_underside(), "props/grass")
	_save(PropModels.fern().drop_underside(), "props/fern")
	_save(PropModels.broad_leaves().drop_underside(), "props/broad_leaves")
	_save(PropModels.flowers(Color(0.98, 0.95, 0.86), Color(0.95, 0.72, 0.2)).drop_underside(), "props/flowers_white")
	_save(PropModels.flowers(Color(0.98, 0.78, 0.2), Color(0.72, 0.36, 0.1)).drop_underside(), "props/flowers_yellow")
	_save(PropModels.flowers(Color(0.92, 0.36, 0.2), Color(0.98, 0.8, 0.3)).drop_underside(), "props/flowers_red")
	_save(PropModels.mushrooms(Color(0.78, 0.36, 0.2), false).drop_underside(), "props/mushrooms")
	_save(PropModels.mushrooms(PropModels.GLOW, true).drop_underside(), "props/mushrooms_glow")
	_save(PropModels.reeds().drop_underside(), "props/reeds")
	_save(PropModels.lilies().drop_underside(), "props/lilies")
	_save(PropModels.stepping_stone().drop_underside(), "props/stepping_stone")
	_save(PropModels.column().drop_underside(), "props/column")
	_save(PropModels.column_broken().drop_underside(), "props/column_broken")
	_save(PropModels.gate().drop_underside(), "props/gate")
	_save(PropModels.wall().drop_underside(), "props/wall")
	_save(PropModels.idol().drop_underside(), "props/idol")
	_save(PropModels.rock(1).drop_underside(), "props/rock_a")
	_save(PropModels.rock(2).drop_underside(), "props/rock_b")
	_save(PropModels.pebble().drop_underside(), "props/pebble")
	_save(PropModels.fallen_log().drop_underside(), "props/log")
	_paint_ground()
	get_tree().quit(1 if _failed else 0)


## The map of the ground needs the finished models (the shade under the trees).
func _paint_ground() -> void:
	var arena: ArenaData = load("res://data/arenas/arena_default.tres") as ArenaData
	var error: Error = GroundMap.paint(arena).save_png(GroundMap.PATH)
	if error != OK:
		printerr("build_models: cannot save the map of the ground (%s)" % error_string(error))
		_failed = true
	else:
		print("ground map painted")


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
