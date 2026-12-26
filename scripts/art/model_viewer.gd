extends Node3D
## Model sheet: every unit type as ally (levels 1, 2, 3) and as enemy (outside the aura,
## convertible, elite) in one picture. Open the scene and press play, or run it with
##   -- --shot=/path/file.png [--view=units|purify|low|guardian|bosses|props]
##   -- --view=rig:bosses/lobisomem   (the movements of a character, one picture of each)
##   -- --view=finds:all   (each piece of the finds on the common sock; finds:sets = the four socks
##      with five of them; finds:ID = the four socks with that piece, from three sides)
##   -- --view=patchworks   (the seven Remendados; patchwork:sapo_bomba = one of them, big)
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
	RoomLight.set_lamp(Vector3(0.0, 0.0, -1.0), 9.0)
	match _view:
		"guardian":
			_show_guardians()
		"bosses":
			_show_models([["bosses/lobisomem", "bosses/lobisomem"], ["bosses/boitata_head", "bosses/boitata"], ["bosses/boitata_segment", "bosses/boitata"],
				["bosses/cuca", "bosses/cuca"], ["bosses/cauldron_pot", "bosses/cauldron"]], 5.0, 2.0)
		"altars":
			_show_models([["altars/altar_luz", "bosses/cauldron"], ["altars/altar_desafio", "bosses/cauldron"], ["altars/bau", "bosses/cauldron"], ["altars/altar_corrompido", "bosses/cauldron"], ["bosses/cauldron_brew", "bosses/cauldron"]], 3.4, 1.0)
		"patchworks":
			_show_patchworks()
		"legends":
			_show_legends()
		_ when _view.begins_with("finds:"):
			_show_finds(_view.trim_prefix("finds:"))
		_ when _view.begins_with("patchwork:"):
			_show_patchworks(_view.trim_prefix("patchwork:"))
		_ when _view.begins_with("rig:"):
			_show_rig(_view.trim_prefix("rig:"))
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


## Each boss as an enemy and, beside it, as a recruited legend.
func _show_legends() -> void:
	var at: float = -9.5
	for id: String in ["lobisomem", "boitata", "cuca"]:
		var boss: BossData = load("res://data/bosses/%s.tres" % id) as BossData
		var mesh: Mesh = load("res://assets/models/bosses/%s.res" % ("boitata_head" if id == "boitata" else id)) as Mesh
		var base: ShaderMaterial = load("res://assets/models/bosses/%s_material.tres" % id) as ShaderMaterial
		for purified: bool in [false, true]:
			var body: MeshInstance3D = MeshInstance3D.new()
			body.mesh = mesh
			var look: ModelLook = ModelLook.new(base, boss.rig)
			look.wear([body] as Array[GeometryInstance3D])
			look.step(0.1)
			if purified:
				Boss.wear_gold(look, boss.ally_color)
			body.position.x = at
			body.rotation_degrees.y = 200.0
			add_child(body)
			at += 3.8
	_camera.position = Vector3(0.0, 9.0, 13.0)
	_camera.look_at(Vector3(0.0, 1.2, 0.0))


## The walk (four moments) and the peak of every movement of a rig, seen like in the game.
## The seven Remendados: from the front, from the side with their power, and asleep. With
## --view=patchwork:ID a single one, big.
func _show_patchworks(only: String = "") -> void:
	var ids: PackedStringArray = PackedStringArray(["sapo_bomba", "pterodatilo", "helicoptero", "discoteca", "rei_do_barulho", "sapomovel", "dino_turbo"])
	if only != "":
		ids = PackedStringArray([only])
	var material: ShaderMaterial = load("res://assets/brinquedos/materials/remendado.tres") as ShaderMaterial
	for k: int in ids.size():
		for row: int in 3:
			var body: MeshInstance3D = MeshInstance3D.new()
			body.mesh = load("res://assets/brinquedos/models/remendado_%s.res" % ids[k]) as Mesh
			var look: ModelLook = ModelLook.new(material, load("res://assets/brinquedos/models/remendado_%s_rig.tres" % ids[k]) as RigData)
			look.wear([body] as Array[GeometryInstance3D])
			if row > 0:
				look.hold(&"power" if row == 1 else &"asleep", 1.0)
			look.pose.step(1.0, 0.0, 0.0)
			body.position = Vector3((float(k) - float(ids.size() - 1) * 0.5) * 3.3, 0.0, (float(row) - 1.0) * 3.4)
			if only != "":
				body.position = Vector3((float(row) - 1.0) * 3.0, 0.0, 0.0)
			body.rotation_degrees.y = ([180.0, 145.0, 215.0] as Array[float])[row]
			add_child(body)
	_camera.position = Vector3(0.0, 11.0, 15.5) if only == "" else Vector3(0.0, 3.2, 6.2)
	_camera.look_at(Vector3(0.0, 0.8 if only != "" else 0.0, 0.0))


## What the finds put on the socks (SockFinds).
func _show_finds(which: String) -> void:
	var finds: Array[RelicData] = []
	var seen: Array[FindPieceData] = []
	for relic: RelicData in (load("res://data/shop_config.tres") as ShopConfig).relics:
		if relic.piece != null and not seen.has(relic.piece):
			seen.append(relic.piece)
			finds.append(relic)
	finds.sort_custom(func(a: RelicData, b: RelicData) -> bool: return a.piece.place * 100 + a.rarity < b.piece.place * 100 + b.rarity)
	var socks: Array[GuardianData] = []
	for id: String in ["ibere", "general", "jaci", "bebe"]:
		socks.append(load("res://data/guardians/%s.tres" % id) as GuardianData)
	if which == "all":
		for n: int in finds.size():
			_sock_with(socks[0], [finds[n]] as Array[RelicData], Vector3((float(n % 8) - 3.5) * 2.0, 0.0, (floorf(float(n) / 8.0) - 1.0) * 2.9), 215.0 if finds[n].piece.place != FindPieceData.Place.BACK else 25.0)
		_camera.position = Vector3(0.0, 8.0, 13.5)
	else:
		for k: int in socks.size():
			var worn: Array[RelicData] = []
			for relic: RelicData in finds:
				if which == String(relic.piece.id) or (which == "sets" and (worn.is_empty() or worn[-1].piece.place != relic.piece.place)) or (which == "sets2" and relic.rarity < RelicData.Rarity.LEGENDARY):
					worn.append(relic)
			for turn: int in 3:
				_sock_with(socks[k], worn, Vector3((float(k) - 1.5) * 2.6, 0.0, (float(turn) - 1.0) * 2.6), ([180.0, 225.0, 20.0] as Array[float])[turn])
		_camera.position = Vector3(0.0, 7.0, 10.5)
	_camera.look_at(Vector3(0.0, 0.5, 0.0))


func _sock_with(sock: GuardianData, worn: Array[RelicData], at: Vector3, degrees: float) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = SockFinds.dress(sock, worn)
	var look: ModelLook = ModelLook.new(sock.material, sock.rig)
	look.wear([body] as Array[GeometryInstance3D])
	RoomLight.studio(look.material)
	look.pose.step(0.5, 0.0, 0.0)
	body.position = at
	body.rotation_degrees.y = degrees
	add_child(body)


func _show_rig(model: String) -> void:
	var rig: RigData = load("res://assets/models/%s_rig.tres" % model) as RigData
	var mesh_path: String = "res://assets/models/%s.res" % model
	if not ResourceLoader.exists(mesh_path):
		mesh_path = "res://assets/models/%s_head.res" % model
	var mesh: Mesh = load(mesh_path) as Mesh
	var material_path: String = "res://assets/models/%s_material.tres" % model
	if not ResourceLoader.exists(material_path):
		material_path = "res://assets/models/bosses/cuca_material.tres"
	var size: float = mesh.get_aabb().size.y
	var moments: Array[Array] = [["", 0.0], ["walk", 0.25], ["walk", 0.5], ["walk", 0.75]]
	for id: StringName in rig.motions:
		var motion: MotionData = rig.motions[id]
		var at: float = 0.0
		for k: int in motion.poses.size():
			at += motion.seconds[k]
			if (k == 0 and motion.poses.size() > 1) or k == motion.poses.size() - 1:
				moments.append([String(id), at - 0.005])
	var columns: int = 6
	for n: int in moments.size():
		var body: MeshInstance3D = MeshInstance3D.new()
		body.mesh = mesh
		var look: ModelLook = ModelLook.new(load(material_path) as ShaderMaterial, rig)
		look.wear([body] as Array[GeometryInstance3D])
		if moments[n][0] == "walk":
			look.pose.step(1.0, TAU * (moments[n][1] as float) + 0.4, 1.0)
		else:
			look.play(StringName(moments[n][0] as String))
			look.pose.step(maxf(moments[n][1] as float, 0.0), 0.0, 0.0)
		look._set_both(ModelLook.PARAM_BONES, look.pose.matrices)
		var row: int = int(float(n) / float(columns))
		body.position = Vector3((float(n % columns) - float(columns - 1) * 0.5) * size * 1.15, 0.0, float(row) * size * 1.5)
		body.rotation_degrees.y = 215.0
		add_child(body)
	var middle: float = size * 0.75 * (ceilf(float(moments.size()) / float(columns)) - 1.0)
	_camera.position = Vector3(0.0, size * 3.5, middle + size * 2.5)
	_camera.look_at(Vector3(0.0, 0.0, middle + size * 0.12))


## Unique models ([mesh, material] without the suffixes), turned to the camera: from the
## front in the back row, from the side in the front row.
func _show_guardians() -> void:
	var at: float = -2.4
	for id: String in ["ibere", "jaci"]:
		var data: GuardianData = load("res://data/guardians/%s.tres" % id) as GuardianData
		for turn: float in [180.0, 235.0]:
			var body: MeshInstance3D = MeshInstance3D.new()
			body.mesh = data.mesh
			var look: ModelLook = ModelLook.new(data.material, data.rig)
			look.wear([body] as Array[GeometryInstance3D])
			body.position.x = at
			body.rotation_degrees.y = turn
			add_child(body)
			at += 1.6
	_camera.position = Vector3(0.0, 3.2, 5.6)
	_camera.look_at(Vector3(0.0, 1.0, 0.0))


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
