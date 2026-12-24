extends Node3D
## Inspection table of the proof: the models up close, from the front and from above.
##   res://scenes/prova_brinquedos/toy_table.tscn -- --view=meias|walk|attack|hurt|win|toys|urso [--version=comum] [--shot=file.png]
## Without --shot it stays open and moves.

const SockModels: GDScript = preload("res://assets/brinquedos/workshop/sock_models.gd")
const SockPuppet: GDScript = preload("res://assets/brinquedos/puppets/sock_puppet.gd")
const BearPuppet: GDScript = preload("res://assets/brinquedos/puppets/bear_puppet.gd")
const MassToys: GDScript = preload("res://assets/brinquedos/workshop/mass_toys.gd")
const FOLDER: String = "res://assets/brinquedos/"
const FRAMES_BEFORE_SHOT: int = 12

var _view: String = "meias"
var _version: StringName = &"comum"
var _shot: String = ""
var _height: float = 0.5
var _frames: int = 0
var _camera: Camera3D


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--view="):
			_view = arg.trim_prefix("--view=")
		elif arg.begins_with("--version="):
			_version = StringName(arg.trim_prefix("--version="))
		elif arg.begins_with("--shot="):
			_shot = arg.trim_prefix("--shot=")
		elif arg.begins_with("--height="):
			_height = arg.trim_prefix("--height=").to_float()
	get_viewport().msaa_3d = Viewport.MSAA_4X
	RenderingServer.set_default_clear_color(Color(0.12, 0.16, 0.24))
	_camera = Camera3D.new()
	_camera.fov = 40.0
	add_child(_camera)
	match _view:
		"meias":
			for k: int in SockModels.versions().size():
				for row: int in 2:
					_sock(SockModels.versions()[k], &"idle", 0.4 + 0.3 * float(k), Vector3((float(k) - 1.5) * 1.9, 0.0, float(row) * 3.0 - 1.5), 180.0 + (25.0 if row == 0 else 115.0))
			_look(Vector3(0.0, 0.6, 0.0), 11.0)
		"perto":
			_sock(_version, &"idle", 0.4, Vector3(-0.8, 0.0, 0.0), 205.0)
			_sock(_version, &"win", 0.4, Vector3(0.9, 0.0, 0.0), 215.0)
			_look(Vector3(0.0, 1.35, 0.0), 6.2)
		"toys":
			_toys()
			_look(Vector3(0.0, 0.3, 0.0), 7.5)
		"urso":
			var poses: Array[StringName] = [&"stand", &"slam_up", &"roar", &"slam_down"]
			for k: int in 4:
				_bear(poses[k], Vector3((float(k) - 1.5) * 8.0, 0.0, 0.0), 180.0 + (15.0 if k % 2 == 0 else -20.0))
			_look(Vector3(0.0, 3.0, 0.0), 40.0)
		_:
			var length: float = SockPuppet.CLIPS[StringName(_view)]["length"]
			for k: int in 8:
				_sock(_version, StringName(_view), length * float(k) / (8.0 if SockPuppet.CLIPS[StringName(_view)]["loop"] else 7.0), Vector3((float(k % 4) - 1.5) * 2.3, 0.0, (floorf(float(k) / 4.0) - 0.5) * 3.6), 180.0 + 50.0)
			_look(Vector3(0.0, 0.6, 0.0), 12.0)


func _look(at: Vector3, away: float) -> void:
	var tilt: float = _height * PI * 0.5
	_camera.position = at + Vector3(0.0, sin(tilt), cos(tilt)) * away
	_camera.look_at(at)


func _process(_delta: float) -> void:
	_frames += 1
	if _shot != "" and _frames == FRAMES_BEFORE_SHOT:
		get_viewport().get_texture().get_image().save_png(_shot)
		get_tree().quit()


func _sock(version: StringName, clip: StringName, time: float, at: Vector3, yaw: float) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = load(FOLDER + "models/meia_%s.res" % version) as Mesh
	var material: ShaderMaterial = (load(FOLDER + "materials/meia_%s.res" % version) as ShaderMaterial).duplicate() as ShaderMaterial
	material.next_pass = material.next_pass.duplicate() as Material
	body.material_override = material
	var puppet: SockPuppet = SockPuppet.new(body.mesh.get_meta(&"joints") as PackedVector3Array, SockModels.UPPER if version == &"furada" else SockModels.NECK)
	puppet.pose(clip, time)
	puppet.wear(material)
	RenderingServer.global_shader_parameter_set(&"night_lamp", at)
	body.position = at
	body.rotation_degrees.y = yaw
	add_child(body)


func _bear(pose: StringName, at: Vector3, yaw: float) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = load(FOLDER + "models/urso.res") as Mesh
	var material: ShaderMaterial = (load(FOLDER + "materials/urso.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	material.next_pass = material.next_pass.duplicate() as Material
	body.material_override = material
	var puppet: BearPuppet = BearPuppet.new(body.mesh.get_meta(&"joints") as PackedVector3Array)
	puppet.pose(&"stand", pose, 1.0, 0.5)
	puppet.wear(material)
	body.position = at
	body.rotation_degrees.y = yaw
	add_child(body)


## Columns: enemy, ally; front and side.
func _toys() -> void:
	for t: int in MassToys.ids().size():
		var id: StringName = MassToys.ids()[t]
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = load(FOLDER + "models/%s.res" % id) as Mesh
		mm.instance_count = 6
		for n: int in 6:
			var enemy: bool = n < 3
			var at: Vector3 = Vector3((float(n) - 2.5) * 1.35 + (0.3 if n > 2 else -0.3), MassToys.height(id) * 0.5, (float(t) - 1.0) * 1.7)
			mm.set_instance_transform(n, Transform3D(Basis.IDENTITY, at))
			mm.set_instance_color(n, Color(1.0, 1.0, 1.0, 0.0))
			var facing: Vector2 = [Vector2(0.2, 1.0), Vector2(1.0, 0.3), Vector2(-0.5, -0.6)][n % 3] * 0.3
			mm.set_instance_custom_data(n, Color(float(n * 7 + t) * 0.13, 1.0 if enemy else 0.0, facing.x, facing.y))
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = load(FOLDER + "materials/%s.tres" % id) as Material
		add_child(node)
