extends Node
## Builds every mesh and material of the proof into assets/brinquedos/ (deterministic):
##   godot --headless --path . res://scenes/prova_brinquedos/build_toys.tscn

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const SockModels: GDScript = preload("res://assets/brinquedos/workshop/sock_models.gd")
const MassToys: GDScript = preload("res://assets/brinquedos/workshop/mass_toys.gd")
const BearModel: GDScript = preload("res://assets/brinquedos/workshop/bear_model.gd")
const RoomModels: GDScript = preload("res://assets/brinquedos/workshop/room_models.gd")
const RoomPlan: GDScript = preload("res://assets/brinquedos/workshop/room_plan.gd")
const RoomShadows: GDScript = preload("res://assets/brinquedos/workshop/room_shadows.gd")
const SmallThings: GDScript = preload("res://assets/brinquedos/workshop/small_things.gd")
const FOLDER: String = "res://assets/brinquedos/"
## Priority of the Guardian of the game: over the horde and the marks on the ground.
const FRONT_PRIORITY: int = 8

var _failed: bool = false


func _ready() -> void:
	get_tree().quit(0 if build_all() else 1)


## Also called by scripts/art/build_models.gd.
func build_all() -> bool:
	for version: StringName in SockModels.versions():
		var sock: SockModels = SockModels.new()
		var mesh: ArrayMesh = sock.build(version)
		_save(mesh, "models/meia_%s.res" % version)
		print("%-22s %5d triangles" % ["meia_%s" % version, sock.triangles()])
		var chart: ImageTexture = ImageTexture.create_from_image(sock.chart)
		for front: bool in [false, true]:
			var body: ShaderMaterial = _character(front, chart, Color(1.0, 0.95, 0.84), 0.034)
			body.set_shader_parameter(&"shade_height", 0.7)
			_save(body, "materials/meia_%s%s.res" % [version, "_jogo" if front else ""])
		var rig: SockRigData = SockRigData.new()
		rig.joints = mesh.get_meta(&"joints") as PackedVector3Array
		rig.dangle_from = SockModels.UPPER if version == &"furada" else SockModels.NECK
		_save(rig, "models/meia_%s_rig.tres" % version)
	for id: StringName in MassToys.ids():
		var kit: ToyKit = MassToys.build(id)
		_save(kit.finish(false, Vector3(0.0, -MassToys.height(id) * 0.5, 0.0)), "models/%s.res" % id)
		_save(_unit(id), "materials/%s.tres" % id)
		print("%-22s %5d triangles" % [id, kit.triangle_count()])
	var bear: BearModel = BearModel.new()
	_save(bear.build(), "models/urso.res")
	print("%-22s %5d triangles" % ["urso", bear.triangles()])
	var fur: ShaderMaterial = _character(false, null, Color(0.07, 0.04, 0.09), 0.05)
	fur.set_shader_parameter(&"shade_height", 3.0)
	fur.set_shader_parameter(&"rim_strength", 0.7)
	fur.set_shader_parameter(&"glow_strength", 1.25)
	_save(fur, "materials/urso.tres")
	var room: ShaderMaterial = ShaderMaterial.new()
	room.shader = load(FOLDER + "shaders/toy_character.gdshader") as Shader
	room.set_shader_parameter(&"shade_height", 2.6)
	room.set_shader_parameter(&"rim_strength", 0.0)
	_save(room, "materials/quarto.tres")
	for name_of: StringName in RoomModels.ids():
		var prop: ToyKit = RoomModels.build(name_of)
		_save(prop.finish(true), "models/quarto_%s.res" % name_of)
		print("%-22s %5d triangles" % ["quarto_%s" % name_of, prop.triangle_count()])
	for side: StringName in RoomPlan.SIDES:
		_save(_side_of_the_room(side), "models/quarto_%s.res" % side)
	for name_of: StringName in RoomModels.arena_ids():
		var prop: ToyKit = RoomModels.build(name_of)
		_save(prop.finish(true), "models/%s.res" % name_of)
		print("%-22s %5d triangles" % [name_of, prop.triangle_count()])
	var on_the_rug: ShaderMaterial = _character(false, null, Color(0.05, 0.05, 0.09), 0.045)
	on_the_rug.set_shader_parameter(&"rigged", 0.0)
	(on_the_rug.next_pass as ShaderMaterial).set_shader_parameter(&"rigged", 0.0)
	on_the_rug.set_shader_parameter(&"shade_height", 0.7)
	on_the_rug.set_shader_parameter(&"rim_strength", 0.12)
	_save(on_the_rug, "materials/arena_obstaculos.tres")
	for name_of: StringName in SmallThings.ids():
		var small: ToyKit = SmallThings.build(name_of)
		_save(small.finish(false), "models/miudeza_%s.res" % name_of)
		print("%-22s %5d triangles" % ["miudeza_%s" % name_of, small.triangle_count()])
	_save(RoomShadows.paint(), "models/quarto_sombras.res")
	return not _failed


func _side_of_the_room(side: StringName) -> ArrayMesh:
	var joined: ToyKit = ToyKit.new()
	for thing: Array in RoomPlan.THINGS:
		if RoomPlan.side_of(thing) != side:
			continue
		var one: ToyKit = RoomModels.build(thing[0] as StringName)
		var at: Transform3D = RoomPlan.place(thing)
		var first: int = joined._positions.size()
		joined._positions.append_array(at * one._positions)
		joined._normals.append_array(_turned(at.basis, one._normals))
		joined._uvs.append_array(one._uvs)
		joined._paints.append_array(one._paints)
		joined._fabric.append_array(one._fabric)
		joined._skin.append_array(one._skin)
		for id: int in one._indices:
			joined._indices.append(first + id)
	print("%-22s %5d triangles" % ["quarto_%s" % side, joined.triangle_count()])
	return joined.finish(true)


func _turned(turn: Basis, normals: PackedVector3Array) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for n: Vector3 in normals:
		out.append(turn * n)
	return out


func _character(front: bool, chart: ImageTexture, line: Color, width: float) -> ShaderMaterial:
	var body: ShaderMaterial = ShaderMaterial.new()
	var outline: ShaderMaterial = ShaderMaterial.new()
	body.shader = load(FOLDER + ("shaders/toy_character_front.gdshader" if front else "shaders/toy_character.gdshader")) as Shader
	outline.shader = load(FOLDER + ("shaders/toy_character_front_outline.gdshader" if front else "shaders/toy_character_outline.gdshader")) as Shader
	outline.set_shader_parameter(&"outline_color", line)
	outline.set_shader_parameter(&"outline_width", width)
	if chart != null:
		body.set_shader_parameter(&"chart", chart)
	for material: ShaderMaterial in [body, outline]:
		material.set_shader_parameter(&"rigged", 1.0)
		material.render_priority = FRONT_PRIORITY if front else 0
	body.next_pass = outline
	return body


func _unit(id: StringName) -> ShaderMaterial:
	var half: float = MassToys.height(id) * 0.5
	var numbers: Dictionary[StringName, Variant] = {&"body_half_height": half}
	match id:
		&"sapo_de_corda":
			numbers.merge({&"hop_height": 0.26, &"hop_speed": 5.5, &"squash_amount": 0.14, &"sway_amount": 0.04, &"lean_amount": 0.05, &"breathe_amount": 0.03,
				&"key_origin": Vector3(0.0, 0.47 - half, 0.24), &"key_axis": Vector3(0.0, 0.72, 0.69).normalized(), &"jerk": 0.16})
		&"piao":
			numbers.merge({&"hop_height": 0.02, &"hop_speed": 4.0, &"squash_amount": 0.0, &"sway_amount": 0.0, &"lean_amount": 0.16, &"breathe_amount": 0.0,
				&"spin_speed": 11.0, &"wobble": 0.24, &"jerk": 0.1})
		&"dinossauro":
			numbers.merge({&"hop_height": 0.1, &"hop_speed": 7.0, &"squash_amount": 0.05, &"sway_amount": 0.16, &"lean_amount": 0.04, &"breathe_amount": 0.02, &"leg_swing": 0.2, &"jerk": 0.15})
	var body: ShaderMaterial = ShaderMaterial.new()
	var outline: ShaderMaterial = ShaderMaterial.new()
	body.shader = load(FOLDER + "shaders/toy_unit.gdshader") as Shader
	outline.shader = load(FOLDER + "shaders/toy_unit_outline.gdshader") as Shader
	for material: ShaderMaterial in [body, outline]:
		for parameter: StringName in numbers:
			material.set_shader_parameter(parameter, numbers[parameter])
	body.next_pass = outline
	return body


func _save(thing: Resource, path: String) -> void:
	var error: Error = ResourceSaver.save(thing, FOLDER + path, ResourceSaver.FLAG_COMPRESS if path.ends_with(".res") else ResourceSaver.FLAG_NONE)
	if error != OK:
		printerr("build_toys: cannot save %s (%s)" % [path, error_string(error)])
		_failed = true
