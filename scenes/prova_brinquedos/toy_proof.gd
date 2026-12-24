extends Node3D
## Visual proof of the toy theme: the five pictures. It never touches the game.
##   res://scenes/prova_brinquedos/toy_proof.tscn -- --photo=meias|comeco|horda|urso|antes|durante|depois [--shot=file.png] [--threads=full]
## Without --shot the scene stays open and moves.

const SockModels: GDScript = preload("res://assets/brinquedos/workshop/sock_models.gd")
const SockPuppet: GDScript = preload("res://assets/brinquedos/puppets/sock_puppet.gd")
const BearPuppet: GDScript = preload("res://assets/brinquedos/puppets/bear_puppet.gd")
const BearModel: GDScript = preload("res://assets/brinquedos/workshop/bear_model.gd")
const RoomPlan: GDScript = preload("res://assets/brinquedos/workshop/room_plan.gd")
const RoomShadows: GDScript = preload("res://assets/brinquedos/workshop/room_shadows.gd")
const Crowd: GDScript = preload("res://scenes/prova_brinquedos/toy_crowd.gd")
const FOLDER: String = "res://assets/brinquedos/"
const FRAMES_BEFORE_SHOT: int = 14
## The camera of the game: 50 degrees wide, tilted 55, 15 m away at the start and 34 with a horde.
const GAME_FOV: float = 50.0
const GAME_TILT: float = 55.0
const NEAR: float = 15.0
const FAR: float = 34.0
## Height of the two books of the first picture.
const STAGE: float = 3.44

## A sock on the stage.
class Actor:
	var node: MeshInstance3D
	var material: ShaderMaterial
	var puppet: SockPuppet
	var clip: StringName
	var time: float
	var mood: float
	var shadow: MeshInstance3D

var crowd: Crowd
var actors: Array[Actor] = []
var bear: MeshInstance3D
var bear_puppet: BearPuppet
var bear_material: ShaderMaterial
var bear_share: float = 0.94

var _photo: String = "comeco"
var _shot: String = ""
var _frames: int = 0
var _camera: Camera3D
var _rug: ShaderMaterial
var _room: ShaderMaterial
var _sparks: Array[Array] = []
var _bear_threads: Array[Array] = []


func _ready() -> void:
	var rule: String = "auto"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--photo="):
			_photo = arg.trim_prefix("--photo=")
		elif arg.begins_with("--shot="):
			_shot = arg.trim_prefix("--shot=")
		elif arg.begins_with("--threads="):
			rule = arg.trim_prefix("--threads=")
	get_viewport().msaa_3d = Viewport.MSAA_4X
	RenderingServer.set_default_clear_color(Color(0.02, 0.03, 0.06))
	_camera = Camera3D.new()
	_camera.far = 300.0
	add_child(_camera)
	_build_room()
	crowd = Crowd.new()
	crowd.thread_rule = rule
	add_child(crowd)
	match _photo:
		"meias":
			_photo_socks()
		"horda":
			_photo_horde()
		"urso":
			_photo_bear()
		"antes", "durante", "depois":
			_photo_cut(_photo)
		_:
			_photo_start()
	crowd.write(_bear_threads)
	if not _sparks.is_empty():
		_add_sparks()


func _process(delta: float) -> void:
	_frames += 1
	for actor: Actor in actors:
		if _shot == "":
			actor.time += delta
		_pose(actor)
	if _shot != "" and _frames == FRAMES_BEFORE_SHOT:
		print("[prova] %s: %d triangulos, %d chamadas de desenho, %d aliados, %d inimigos" % [_photo, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) as int,
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME) as int, crowd.toys.size() - crowd.enemies(), crowd.enemies()])
		get_viewport().get_texture().get_image().save_png(_shot)
		get_tree().quit()


# --- The room ---------------------------------------------------------------------------------

func _build_room() -> void:
	_room = load(FOLDER + "materials/quarto.tres") as ShaderMaterial
	for thing: Array in RoomPlan.THINGS:
		_add_thing(thing)
	_rug = ShaderMaterial.new()
	_rug.shader = load(FOLDER + "shaders/rug.gdshader") as Shader
	_rug.set_shader_parameter(&"shadows", load(FOLDER + "models/quarto_sombras.res") as Texture2D)
	var floor_mesh: PlaneMesh = PlaneMesh.new()
	floor_mesh.size = Vector2.ONE * RoomShadows.SIZE
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.mesh = floor_mesh
	ground.material_override = _rug
	add_child(ground)


func _add_thing(thing: Array) -> void:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = load(FOLDER + "models/quarto_%s.res" % thing[0]) as Mesh
	node.material_override = _room
	node.transform = RoomPlan.place(thing)
	add_child(node)


## Panels of light between the window and the floor.
func _moonbeams(strength: float) -> void:
	var moon: Vector3 = RoomShadows.MOON
	for n: int in 7:
		var x: float = lerpf(0.0, 18.0, float(n) / 6.0)
		var panel: QuadMesh = QuadMesh.new()
		panel.size = Vector2.ONE
		var node: MeshInstance3D = MeshInstance3D.new()
		node.mesh = panel
		var along: Vector3 = moon * 74.0
		node.transform = Transform3D(Basis(along, Vector3(0.0, 21.0, 0.0), Vector3.RIGHT), Vector3(x, 31.0, -52.0) + along * 0.5)
		node.material_override = _glow(1, Color.WHITE, strength)
		add_child(node)


func _glow(mode: int, tint: Color, strength: float) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(FOLDER + "shaders/glow.gdshader") as Shader
	material.set_shader_parameter(&"mode", mode)
	material.set_shader_parameter(&"tint", tint)
	material.set_shader_parameter(&"strength", strength)
	return material


func _disc(at: Vector2, size: Vector2, mode: int, tint: Color, strength: float, height: float) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = size * 2.0
	node.mesh = mesh
	node.position = Vector3(at.x, height, at.y)
	node.material_override = _glow(mode, tint, strength)
	add_child(node)
	return node


func _light(at: Vector2, radius: float) -> void:
	var where: Vector3 = Vector3(at.x, 0.0, at.y)
	for material: ShaderMaterial in [_rug, _room]:
		material.set_shader_parameter(&"lamp_position", where)
		material.set_shader_parameter(&"lamp_radius", radius)
	for actor: Actor in actors:
		actor.material.set_shader_parameter(&"lamp_position", where)
		actor.material.set_shader_parameter(&"lamp_radius", radius)
	if bear_material != null:
		bear_material.set_shader_parameter(&"lamp_position", where)
		bear_material.set_shader_parameter(&"lamp_radius", radius)
	crowd.set_lamp(where, radius)


func _game_camera(focus: Vector2, distance: float, tilt: float = GAME_TILT) -> void:
	_camera.fov = GAME_FOV
	_camera.rotation_degrees = Vector3(-tilt, 0.0, 0.0)
	_camera.position = Vector3(focus.x, 0.0, focus.y) + _camera.basis.z * distance


# --- Actors -----------------------------------------------------------------------------------

func _add_sock(version: StringName, clip: StringName, time: float, at: Vector2, yaw: float, size: float, in_front: bool, mood: float = 0.0) -> Actor:
	var actor: Actor = Actor.new()
	actor.node = MeshInstance3D.new()
	actor.node.mesh = load(FOLDER + "models/meia_%s.res" % version) as Mesh
	actor.material = (load(FOLDER + "materials/meia_%s%s.res" % [version, "_jogo" if in_front else ""]) as ShaderMaterial).duplicate() as ShaderMaterial
	actor.material.next_pass = actor.material.next_pass.duplicate() as Material
	actor.node.material_override = actor.material
	actor.node.position = Vector3(at.x, 0.0, at.y)
	actor.node.rotation_degrees.y = yaw
	actor.node.scale = Vector3.ONE * size
	actor.puppet = SockPuppet.new(actor.node.mesh.get_meta(&"joints") as PackedVector3Array, SockModels.UPPER if version == &"furada" else SockModels.NECK)
	actor.clip = clip
	actor.time = time
	actor.mood = mood
	actor.shadow = _disc(at + Vector2(0.0, 0.15) * size, Vector2(0.95, 0.85) * size, 0, Color.BLACK, 0.75, 0.03)
	add_child(actor.node)
	actors.append(actor)
	_pose(actor)
	return actor


func _pose(actor: Actor) -> void:
	actor.puppet.pose(actor.clip, actor.time, actor.mood)
	actor.puppet.wear(actor.material)
	actor.material.set_shader_parameter(&"flash", actor.puppet.flash)


func _add_bear(at: Vector2, yaw: float, from: StringName, to: StringName, share: float) -> void:
	bear = MeshInstance3D.new()
	bear.mesh = load(FOLDER + "models/urso.res") as Mesh
	bear_material = (load(FOLDER + "materials/urso.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	bear_material.next_pass = bear_material.next_pass.duplicate() as Material
	bear.material_override = bear_material
	bear.position = Vector3(at.x, 0.0, at.y)
	bear.rotation_degrees.y = yaw
	add_child(bear)
	bear_puppet = BearPuppet.new(bear.mesh.get_meta(&"joints") as PackedVector3Array)
	bear_puppet.pose(from, to, share, 0.6)
	bear_puppet.wear(bear_material)
	_disc(at + Vector2(-0.3, 0.6), Vector2(4.2, 3.6), 0, Color.BLACK, 0.85, 0.03)
	# The Marionetista holds it by the wrists and the head.
	for knot: Array in [[BearModel.HAND_RIGHT, Vector3(2.55, 2.5, -0.3)], [BearModel.HAND_LEFT, Vector3(-2.55, 2.5, -0.3)], [BearModel.HEAD, Vector3(0.25, 6.6, 0.0)]]:
		var place: Vector3 = bear.transform * bear_puppet.place(knot[0] as int, knot[1] as Vector3)
		_bear_threads.append([Vector3(place.x, 0.0, place.z), place.y, 17.0, 3.0, 1.0])


func _add_sparks() -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	mm.mesh = quad
	mm.instance_count = _sparks.size()
	for n: int in _sparks.size():
		var spark: Array = _sparks[n]
		mm.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (spark[1] as float)), spark[0] as Vector3))
		mm.set_instance_color(n, spark[2] as Color)
		mm.set_instance_custom_data(n, Color(spark[3] as float, spark[4] as float, 0.0, 0.0))
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = mm
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(FOLDER + "shaders/spark.gdshader") as Shader
	material.render_priority = 9
	node.material_override = material
	add_child(node)


func _burst(at: Vector3, count: int, reach: float, size: float, color: Color, shape: float, up: float) -> void:
	var rng: RandomNumberGenerator = crowd.rng
	for n: int in count:
		var way: Vector3 = Vector3(rng.randfn(), rng.randfn() + up, rng.randfn()).normalized() * reach * sqrt(rng.randf())
		_sparks.append([at + way, size * rng.randf_range(0.45, 1.3), Color(color, rng.randf_range(0.55, 1.0)), rng.randf() * TAU if shape > 0.5 else rng.randf_range(-0.3, 0.3), shape])


func _obstacles() -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for thing: Array in RoomPlan.THINGS:
		var id: String = String(thing[0] as StringName)
		if id.begins_with("bloco"):
			out.append(Vector3(thing[1] as float, thing[3] as float, 2.4))
		elif id.begins_with("livro"):
			out.append(Vector3(thing[1] as float, thing[3] as float, 5.2 if id != "livro_aberto" else 6.6))
		elif id.begins_with("lapis"):
			var along: Vector3 = RoomPlan.place(thing).basis.x
			for n: int in 7:
				out.append(Vector3((thing[1] as float) + along.x * (float(n) - 3.0) * 1.9, (thing[3] as float) + along.z * (float(n) - 3.0) * 1.9, 0.9))
	return out


# --- Pictures ---------------------------------------------------------------------------------

## 1. The four socks, side by side, up close, on two books; bed, window and moon behind.
func _photo_socks() -> void:
	for book: Array in [[&"livro_vermelho", 0.3, 0.0, -8.0, 3.0, 0.0], [&"livro_verde", 0.0, STAGE * 0.5, -7.9, -2.0, 0.0]]:
		_add_thing(book)
	var places: PackedVector2Array = PackedVector2Array([Vector2(-2.8, -6.3), Vector2(-0.95, -6.4), Vector2(0.98, -6.35), Vector2(2.8, -6.2)])
	var clips: Array[StringName] = [&"win", &"idle", &"idle", &"walk"]
	var times: PackedFloat32Array = PackedFloat32Array([0.92, 0.9, 1.9, 0.02])
	var yaws: PackedFloat32Array = PackedFloat32Array([200.0, 188.0, 172.0, 156.0])
	for k: int in 4:
		var actor: Actor = _add_sock(SockModels.versions()[k], clips[k], times[k], places[k], yaws[k], 0.88 if k == 3 else 1.08, false)
		actor.node.position.y = STAGE
		actor.shadow.position.y = STAGE + 0.03
		actor.node.rotation_degrees.x = -10.0
		(actor.material.next_pass as ShaderMaterial).set_shader_parameter(&"outline_width", 0.02)
	_light(Vector2(0.0, -5.0), 5.0)
	_moonbeams(0.05)
	_camera.fov = 48.0
	_camera.position = Vector3(0.0, 5.5, -0.75)
	_camera.rotation_degrees.x = -1.6


## 2. The start of a run: the light is small, the first toys come from the dark.
func _photo_start() -> void:
	var at: Vector2 = Vector2(0.0, -17.5)
	_add_sock(&"comum", &"walk", 0.24, at, 200.0, 1.0, true)
	for spot: Array in [[0, -1.5, 1.3], [1, 1.7, 1.0], [2, 0.4, 2.3]]:
		crowd.add_toy(spot[0] as int, false, at + Vector2(spot[1] as float, spot[2] as float)).facing = Vector2(0.4, -1.8)
	for spot: Array in [[0, -2.9, -1.9], [0, -6.6, -2.2], [1, -5.0, -5.0], [0, -8.6, 1.7], [2, 3.2, -4.6], [0, 6.1, -2.4], [1, 7.7, 0.6], [2, -3.6, -7.6], [0, 0.6, -7.2], [1, 3.6, 4.1], [0, -6.1, 4.2], [2, 9.0, -4.4], [0, -10.4, -4.3], [1, 1.9, -9.0]]:
		var toy: Crowd.Toy = crowd.add_toy(spot[0] as int, true, at + Vector2(spot[1] as float, spot[2] as float))
		toy.facing = (at - toy.at).normalized() * 2.4
	_light(at, 4.0)
	_moonbeams(0.03)
	_game_camera(at + Vector2(0.0, -0.6), NEAR + 2.0)


## 3. Everything at once: 120 allies and 250 enemies, the camera at its furthest.
func _photo_horde() -> void:
	var at: Vector2 = Vector2(0.0, -3.0)
	_add_sock(&"comum", &"attack", 0.31, at, 215.0, 1.0, true, 1.0)
	for n: int in 120:
		var a: float = float(n) * 2.39996
		crowd.add_toy(n % 3, false, at + Vector2.from_angle(a) * (1.7 + 0.72 * sqrt(float(n))), 1.0 + (0.25 if n % 7 == 0 else 0.0))
	for n: int in 250:
		var a: float = float(n) * 2.39996 + 0.4
		var r: float = 8.2 + 14.0 * pow(crowd.rng.randf(), 0.85)
		crowd.add_toy((n * 7 + 1) % 3, true, at + Vector2(cos(a) * 1.35, sin(a) * 0.95) * r)
	var rocks: PackedVector3Array = _obstacles()
	rocks.append(Vector3(at.x, at.y, 1.9))
	rocks.append(Vector3(at.x, at.y + 1.2, 1.7))
	crowd.settle(at, 26, rocks, 0.05)
	_light(at, 7.0)
	_game_camera(at, FAR)


## 4. The bear lifts its arm; its mark is on the rug and the sock is leaving it.
func _photo_bear() -> void:
	var at: Vector2 = Vector2(-5.6, -10.4)
	var den: Vector2 = Vector2(4.0, -11.2)
	var target: Vector2 = Vector2(-1.9, -7.6)
	_add_bear(den, 180.0 - 50.0, &"stand", &"slam_up", 0.96)
	_add_sock(&"comum", &"attack", 0.33, at, 248.0, 1.0, true, 1.0)
	var mark: MeshInstance3D = _disc(target, Vector2(3.3, 3.3), 2, Color(0.62, 0.16, 0.95), 0.9, 0.05)
	(mark.material_override as ShaderMaterial).set_shader_parameter(&"loaded", 0.62)
	# Half of the allies bite its feet, the others follow the sock.
	for n: int in 40:
		var a: float = float(n) * 2.39996
		var place: Vector2 = den + Vector2(-0.5, 0.9) + Vector2.from_angle(a) * (2.7 + 0.1 * float(n % 5)) if n % 2 == 0 else at + Vector2(-0.9, 0.6) + Vector2.from_angle(a) * (1.1 + 0.46 * sqrt(float(n)))
		crowd.add_toy((n >> 1) % 3, false, place, 1.25 if n % 11 == 0 else 1.0)
	for spot: Array in [[0, 9.8, -15.8], [1, 11.0, -9.6], [2, -8.5, -15.2], [0, -12.0, -12.0], [1, -4.4, -17.2], [2, 9.2, -5.6], [0, 6.2, -3.8], [1, -12.0, -6.4], [2, -0.8, -16.4], [1, 0.6, -2.6]]:
		crowd.add_toy(spot[0] as int, true, Vector2(spot[1] as float, spot[2] as float))
	var rocks: PackedVector3Array = _obstacles()
	rocks.append(Vector3(den.x, den.y, 1.9))
	rocks.append(Vector3(at.x, at.y, 0.9))
	crowd.settle(at, 18, rocks, 0.0)
	for toy: Crowd.Toy in crowd.toys:
		if not toy.enemy:
			toy.facing = (den - toy.at).normalized() * 2.0
	_light(at, 5.0)
	_moonbeams(0.035)
	# Stuffing in the air, where the horde bites.
	_burst(Vector3(den.x - 1.2, 1.6, den.y + 1.7), 15, 1.9, 0.42, Color(0.96, 0.93, 0.88), 2.0, 0.7)
	_game_camera(Vector2(-0.3, -10.7), 20.0)


## 5. A thread is cut: before, during, after. Same camera, same toy.
func _photo_cut(moment: String) -> void:
	var at: Vector2 = Vector2(-1.15, -12.0)
	var toy_at: Vector2 = Vector2(1.25, -12.1)
	var step: int = ["antes", "durante", "depois"].find(moment)
	var sock: Actor = _add_sock(&"comum", [&"idle", &"attack", &"win"][step] as StringName, [0.9, 0.34, 0.86][step] as float, at + [Vector2.ZERO, Vector2(0.35, 0.0), Vector2(0.0, 0.0)][step], [240.0, 258.0, 206.0][step] as float, 1.0, false, [0.6, 1.0, 0.0][step] as float)
	sock.puppet.write()
	var toy: Crowd.Toy = crowd.add_toy(0, true, toy_at, 1.35)
	toy.facing = Vector2(-1.0, 0.75) * 0.3
	toy.phase = 0.2
	if step == 1:
		toy.enemy = false
		toy.drain = 0.55
		toy.cut = 0.36
		toy.lift = 0.12
		_burst(Vector3(toy_at.x, 1.9, toy_at.y), 34, 1.0, 0.34, Color(1.0, 0.8, 0.35), 0.0, 0.2)
		_burst(Vector3(toy_at.x, 1.7, toy_at.y), 9, 0.8, 0.3, Color(0.8, 0.45, 1.0), 1.0, -0.3)
	elif step == 2:
		toy.enemy = false
		toy.cut = -1.0
		toy.facing = Vector2(-0.35, 1.0) * 0.3
		_burst(Vector3(toy_at.x, 1.1, toy_at.y), 12, 1.1, 0.2, Color(1.0, 0.85, 0.45), 0.0, 0.5)
	_light(at, 4.0)
	_moonbeams(0.03)
	_camera.fov = 34.0
	_camera.position = Vector3(0.1, 5.3, -4.6)
	_camera.look_at(Vector3(0.1, 1.45, -12.0))
