extends Node
## Builds every mesh and material of the proof into assets/brinquedos/ (deterministic):
##   godot --headless --path . res://scenes/prova_brinquedos/build_toys.tscn

const ToyKit: GDScript = preload("res://assets/brinquedos/workshop/toy_kit.gd")
const SockModels: GDScript = preload("res://assets/brinquedos/workshop/sock_models.gd")
const MassToys: GDScript = preload("res://assets/brinquedos/workshop/mass_toys.gd")
const BearModel: GDScript = preload("res://assets/brinquedos/workshop/bear_model.gd")
const RoomModels: GDScript = preload("res://assets/brinquedos/workshop/room_models.gd")
const StageModels: GDScript = preload("res://assets/brinquedos/workshop/stage_models.gd")
const AltarToys: GDScript = preload("res://assets/brinquedos/workshop/altar_toys.gd")
const RoomPlan: GDScript = preload("res://assets/brinquedos/workshop/room_plan.gd")
const RoomShadows: GDScript = preload("res://assets/brinquedos/workshop/room_shadows.gd")
const SmallThings: GDScript = preload("res://assets/brinquedos/workshop/small_things.gd")
const PatchworkToys: GDScript = preload("res://assets/brinquedos/workshop/patchwork_toys.gd")
const FindToys: GDScript = preload("res://assets/brinquedos/workshop/find_toys.gd")
const WeaponToys: GDScript = preload("res://assets/brinquedos/workshop/weapon_toys.gd")
const PowerToys: GDScript = preload("res://assets/brinquedos/workshop/power_toys.gd")
## The teddy bear was modelled 7 m tall; the boss of the game is a little over 4 m.
const BEAR_SIZE: float = 0.6
const FOLDER: String = "res://assets/brinquedos/"
## Priority of the Guardian of the game: over the horde and the marks on the ground.
const FRONT_PRIORITY: int = 8
## Everywhere a camera of the game can be (the title is the lowest one). It looks to the north.
const EYES_FROM: Vector3 = Vector3(-34.0, 1.0, -32.0)
const EYES_TO: Vector3 = Vector3(34.0, 48.0, 68.0)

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
		rig.tuft_is_hat = version == &"general"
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
	_bosses(bear)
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
	for name_of: StringName in PowerToys.ids():
		var toy: ToyKit = PowerToys.build(name_of)
		_save(toy.finish(true), "models/poder_%s.res" % name_of)
		print("%-22s %5d triangles" % ["poder_%s" % name_of, toy.triangle_count()])
	_patchworks()
	_weapons()
	for name_of: StringName in FindToys.ids():
		_weapon(FindToys.build(name_of), "achado_%s" % name_of)
	_save(RoomShadows.paint(), "models/quarto_sombras.res")
	return not _failed


## The weapons around the sock, what they throw and what is sewn on them.
func _weapons() -> void:
	for id: StringName in WeaponToys.ids():
		_weapon(WeaponToys.build(id), "arma_%s" % id)
	for id: StringName in WeaponToys.thrown_ids():
		_weapon(WeaponToys.build_thrown(id), "tiro_%s" % id)
	for id: StringName in WeaponToys.piece_ids():
		_weapon(WeaponToys.build_piece(id), "peca_%s" % id)


func _weapon(kit: ToyKit, file: String) -> void:
	_save(kit.finish(true), "models/%s.res" % file)
	print("%-22s %5d triangles" % [file, kit.triangle_count()])


## The Remendados: one mesh and one rig each, and one material for all of them.
func _patchworks() -> void:
	var sewn: ShaderMaterial = _character(false, null, Color(1.0, 0.82, 0.38), 0.04)
	sewn.set_shader_parameter(&"shade_height", 0.5)
	sewn.set_shader_parameter(&"rim_strength", 0.35)
	sewn.set_shader_parameter(&"glow_strength", 1.1)
	sewn.set_shader_parameter(&"night_brightness", 1.15)
	_save(sewn, "materials/remendado.tres")
	for id: StringName in PatchworkToys.ids():
		var toy: PatchworkToys = PatchworkToys.new()
		toy.build(id)
		_save(toy.kit.finish(true), "models/remendado_%s.res" % id)
		_save(toy.rig, "models/remendado_%s_rig.tres" % id)
		print("%-22s %5d triangles, %d joints" % ["remendado_%s" % id, toy.triangles(), toy.rig.joints.size()])


## The bosses, the boxes and the altars keep the files of the game (assets/models/).
func _bosses(bear: BearModel) -> void:
	_keep(bear.build_for_the_game(BEAR_SIZE), "bosses/lobisomem", 3.0 * BEAR_SIZE, 0.7)
	var rig: RigData = load("res://assets/models/bosses/lobisomem_rig.tres") as RigData
	rig.joints = bear.game_joints(BEAR_SIZE)
	if ResourceSaver.save(rig) != OK:
		_failed = true
	for one: Array in [[StageModels.engine(), "bosses/boitata_head", 0.6], [StageModels.wagon(), "bosses/boitata_segment", 0.6], [StageModels.marionetista(), "bosses/cuca", 1.6], [StageModels.surprise_box(), "bosses/cauldron_pot", 0.8],
			[StageModels.jester(), "bosses/cauldron_brew", 0.8], [AltarToys.night_light(), "altars/altar_luz", 0.8], [AltarToys.drum(), "altars/altar_desafio", 0.8],
			[AltarToys.present(), "altars/bau", 0.8], [AltarToys.cursed_spool(), "altars/altar_corrompido", 0.8]]:
		var kit: ToyKit = one[0]
		print("%-22s %5d triangles" % [one[1], kit.triangle_count()])
		_keep(kit.finish(true), one[1] as String, one[2] as float, 0.35)


## [param path] inside assets/models; the bosses get a material each (the wagons share the one of
## the engine, the altars the one of the boxes).
func _keep(mesh: ArrayMesh, path: String, shade_height: float, rim: float) -> void:
	if ResourceSaver.save(mesh, "res://assets/models/%s.res" % path, ResourceSaver.FLAG_COMPRESS) != OK:
		_failed = true
	var materials: Dictionary[String, String] = {"bosses/lobisomem": "lobisomem", "bosses/boitata_head": "boitata", "bosses/cuca": "cuca", "bosses/cauldron_pot": "cauldron"}
	if not materials.has(path):
		return
	var paint: ShaderMaterial = _character(false, null, Color(0.62, 0.3, 0.95), 0.05 if path == "bosses/lobisomem" or path == "bosses/boitata_head" else 0.034)
	# ModelLook turns the bones on for whoever has a rig.
	for pass_material: ShaderMaterial in [paint, paint.next_pass]:
		pass_material.set_shader_parameter(&"rigged", 0.0)
	paint.set_shader_parameter(&"shade_height", shade_height)
	paint.set_shader_parameter(&"rim_strength", rim)
	paint.set_shader_parameter(&"glow_strength", 1.2)
	# The dark dress of the Marionetista must read over the blue rug.
	paint.set_shader_parameter(&"night_brightness", 1.55 if path == "bosses/cuca" else 1.25)
	if ResourceSaver.save(paint, "res://assets/models/bosses/%s_material.tres" % materials[path]) != OK:
		_failed = true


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
		for k: int in range(0, one._indices.size(), 3):
			if _can_be_seen(at * one._positions[one._indices[k]], at * one._positions[one._indices[k + 1]], at * one._positions[one._indices[k + 2]]):
				for id: int in one._indices.slice(k, k + 3):
					joined._indices.append(first + id)
	print("%-22s %5d triangles" % ["quarto_%s" % side, joined.triangle_count()])
	return joined.finish(true)


## The furniture never moves: what turns its back on every place of the camera is left out.
static func _can_be_seen(a: Vector3, b: Vector3, c: Vector3) -> bool:
	var normal: Vector3 = (c - a).cross(b - a)
	for x: float in [EYES_FROM.x, EYES_TO.x]:
		for y: float in [EYES_FROM.y, EYES_TO.y]:
			for z: float in [maxf(EYES_FROM.z, a.z), EYES_TO.z]:
				if normal.dot(Vector3(x, y, z) - a) > 0.0:
					return true
	return false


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
