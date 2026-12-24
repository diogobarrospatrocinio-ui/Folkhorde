extends Node3D
## The horde of the proof: toys of both teams, drawn like CrowdManager does (one MultiMesh per
## type, written in one go) plus one MultiMesh with every thread. It is only a picture of a
## horde: a small push-apart gives natural places, nothing here is gameplay.

const MassToys: GDScript = preload("res://assets/brinquedos/workshop/mass_toys.gd")
const FOLDER: String = "res://assets/brinquedos/"
const FLOATS: int = 20
const THREADS_MAX: int = 280
## Long threads with few enemies; from here on they get shorter, until the full horde.
const FEW: float = 20.0
const MANY: float = 140.0
const LONG: float = 8.5
const SHORT: float = 2.1

class Toy:
	var type: int
	var enemy: bool
	var at: Vector2
	var facing: Vector2 = Vector2(0.0, 0.3)
	var phase: float
	var size: float = 1.0
	## Conversion: 1 = just freed, 0 = over. -1 = nothing.
	var drain: float = -1.0
	## Cut of the thread, 0..1; -1 = no thread.
	var cut: float = -1.0
	var lift: float = 0.0


var toys: Array[Toy] = []
## "auto" = the rule of the proof; "full" = every thread whole, to compare.
var thread_rule: String = "auto"
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _bodies: Array[MultiMesh] = []
var _threads: MultiMesh
var _thread_material: ShaderMaterial
var _materials: Array[ShaderMaterial] = []


func _init() -> void:
	rng.seed = 7
	for id: StringName in MassToys.ids():
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = load(FOLDER + "models/%s.res" % id) as Mesh
		_bodies.append(mm)
		var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
		node.multimesh = mm
		var material: ShaderMaterial = load(FOLDER + "materials/%s.tres" % id) as ShaderMaterial
		node.material_override = material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_materials.append(material)
		add_child(node)
	_threads = MultiMesh.new()
	_threads.transform_format = MultiMesh.TRANSFORM_3D
	_threads.use_colors = true
	_threads.use_custom_data = true
	_threads.mesh = thread_mesh()
	_threads.custom_aabb = AABB(Vector3(-60.0, 0.0, -60.0), Vector3(120.0, 40.0, 120.0))
	_thread_material = ShaderMaterial.new()
	_thread_material.shader = load(FOLDER + "shaders/thread.gdshader") as Shader
	var strings: MultiMeshInstance3D = MultiMeshInstance3D.new()
	strings.multimesh = _threads
	strings.material_override = _thread_material
	strings.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(strings)


## Two strips: what stays on the toy when the thread is cut, and what goes up. 24 triangles.
static func thread_mesh() -> ArrayMesh:
	var points: PackedVector3Array = PackedVector3Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var uv2: PackedVector2Array = PackedVector2Array()
	var index: PackedInt32Array = PackedInt32Array()
	for piece: Array in [[0.0, 0.2, 3, 0.0], [0.2, 1.0, 9, 1.0]]:
		for n: int in (piece[2] as int) + 1:
			var v: float = lerpf(piece[0] as float, piece[1] as float, float(n) / float(piece[2] as int))
			for side: float in [-1.0, 1.0]:
				points.append(Vector3(side * 0.1, v, 0.0))
				uv.append(Vector2(side, v))
				uv2.append(Vector2(piece[3] as float, 0.0))
			if n > 0:
				var k: int = points.size() - 4
				index.append_array(PackedInt32Array([k, k + 1, k + 2, k + 1, k + 3, k + 2]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func add_toy(type: int, enemy: bool, at: Vector2, size: float = 1.0) -> Toy:
	var toy: Toy = Toy.new()
	toy.type = type
	toy.enemy = enemy
	toy.at = at
	toy.size = size
	toy.phase = rng.randf()
	toy.cut = 0.0 if enemy else -1.0
	toys.append(toy)
	return toy


## Pushes the toys apart and out of the obstacles (x, y, radius); enemies face [param target].
func settle(target: Vector2, steps: int, obstacles: PackedVector3Array, pull: float = 0.05) -> void:
	for step: int in steps:
		for a: int in toys.size():
			var toy: Toy = toys[a]
			var push: Vector2 = (target - toy.at).normalized() * pull * (1.0 if toy.at.distance_to(target) > 1.6 else -1.0)
			for b: int in toys.size():
				if a == b:
					continue
				var way: Vector2 = toy.at - toys[b].at
				var room: float = 0.52 * (toy.size + toys[b].size) * (1.25 if toy.enemy != toys[b].enemy else 1.0)
				if absf(way.x) < room and absf(way.y) < room and way.length_squared() < room * room:
					push += way.normalized() * (room - way.length()) * 0.5
			for rock: Vector3 in obstacles:
				var away: Vector2 = toy.at - Vector2(rock.x, rock.y)
				if away.length() < rock.z + 0.5:
					push += away.normalized() * (rock.z + 0.5 - away.length())
			toy.at += push.limit_length(0.5)
	for toy: Toy in toys:
		var look: Vector2 = (target - toy.at) if toy.enemy else (toy.at - target)
		toy.facing = look.normalized().rotated(rng.randf_range(-0.45, 0.45)) * (2.4 if toy.enemy else 1.8)


func set_lamp(at: Vector3, radius: float) -> void:
	RenderingServer.global_shader_parameter_set(&"night_lamp", at)
	RenderingServer.global_shader_parameter_set(&"night_lamp_radius", radius)
	for material: ShaderMaterial in _materials:
		var next: ShaderMaterial = material
		while next != null:
			next.set_shader_parameter(&"guardian_position", at)
			next.set_shader_parameter(&"aura_radius", radius)
			next.set_shader_parameter(&"lamp_position", at)
			next.set_shader_parameter(&"lamp_radius", radius)
			next = next.next_pass as ShaderMaterial


func enemies() -> int:
	var many: int = 0
	for toy: Toy in toys:
		many += 1 if toy.enemy else 0
	return many


## Length of a thread. With few enemies every thread climbs out of the picture. In a horde they
## end just over the toy and only one in eight stays long and faint: the hand is still up there.
func _thread_length(index: int, crowd: float) -> Vector2:
	if thread_rule == "full":
		return Vector2(LONG, 1.0)
	if index % 8 == 0:
		return Vector2(LONG, lerpf(1.0, 0.7, crowd))
	return Vector2(lerpf(LONG, SHORT, crowd), lerpf(1.0, 0.8, crowd))


## Sends everything to the MultiMeshes. [param extra]: threads that are not of the horde (the
## bear), as [position, height of the knot, length, size, brightness].
func write(extra: Array[Array] = []) -> void:
	var crowd: float = smoothstep(FEW, MANY, float(enemies()))
	for t: int in _bodies.size():
		var buffer: PackedFloat32Array = PackedFloat32Array()
		var half: float = MassToys.height(MassToys.ids()[t]) * 0.5
		var count: int = 0
		for toy: Toy in toys:
			if toy.type != t:
				continue
			count += 1
			var s: float = toy.size
			var code: float = 1.0 if toy.enemy else maxf(toy.drain, 0.0) * 0.98
			buffer.append_array(PackedFloat32Array([s, 0.0, 0.0, toy.at.x, 0.0, s, 0.0, half * s + toy.lift, 0.0, 0.0, s, toy.at.y,
				1.0, 1.0, 1.0, 0.0, toy.phase, code, toy.facing.x, toy.facing.y]))
		_bodies[t].instance_count = count
		if count > 0:
			_bodies[t].buffer = buffer
	var lines: PackedFloat32Array = PackedFloat32Array()
	var many: int = 0
	for n: int in toys.size():
		var toy: Toy = toys[n]
		if toy.cut < 0.0:
			continue
		var rule: Vector2 = _thread_length(n, crowd)
		many += 1
		lines.append_array(_line(Vector3(toy.at.x, toy.lift, toy.at.y), 1.0, rule.y, toy.phase, toy.cut, MassToys.height(MassToys.ids()[toy.type]) * toy.size * 1.02, rule.x))
	for line: Array in extra:
		many += 1
		lines.append_array(_line(line[0] as Vector3, line[3] as float, line[4] as float, float(many) * 0.37, 0.0, line[1] as float, line[2] as float))
	_threads.instance_count = many
	if many > 0:
		_threads.buffer = lines


static func _line(at: Vector3, size: float, light: float, phase: float, cut: float, knot: float, length: float) -> PackedFloat32Array:
	return PackedFloat32Array([size, 0.0, 0.0, at.x, 0.0, size, 0.0, at.y, 0.0, 0.0, size, at.z, 1.0, 1.0, 1.0, light, phase, cut, knot, length])
