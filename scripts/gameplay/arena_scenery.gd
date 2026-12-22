class_name ArenaScenery
extends RefCounted
## Looks of the arena, built once from ArenaData: the low-poly floor, the rocks and logs of
## the obstacles and the forest around the clearing. No collisions here (see Arena).

const ROCK_MESHES: Array[Mesh] = [preload("res://assets/models/props/rock_a.res"), preload("res://assets/models/props/rock_b.res")]
const LOG_MESH: Mesh = preload("res://assets/models/props/log.res")
const KEY_PROP_MATERIAL: ShaderMaterial = preload("res://assets/models/props/key_prop_material.tres")
## Free space around an obstacle.
const OBSTACLE_GAP: float = 0.3
const PLACE_ATTEMPTS: int = 8


## Flat floor of triangles with slightly different colours (vertex colours, no texture).
static func build_floor(data: ArenaData) -> MeshInstance3D:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = data.decor_seed
	var half: float = data.half_size()
	var reach: float = half + data.outside_margin
	var cells: int = maxi(int(ceilf(reach * 2.0 / data.ground_cell)), 1)
	var points: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	# Corners are moved a little, except on the border of the clearing and outside it.
	var corner: Array[PackedVector3Array] = []
	for z: int in cells + 1:
		var row: PackedVector3Array = PackedVector3Array()
		for x: int in cells + 1:
			var p: Vector3 = Vector3(-reach + float(x) * data.ground_cell, 0.0, -reach + float(z) * data.ground_cell)
			var jitter: Vector3 = Vector3(rng.randf_range(-1.0, 1.0), 0.0, rng.randf_range(-1.0, 1.0)) * data.ground_cell * 0.3
			if absf(absf(p.x) - half) > data.ground_cell * 0.6 and absf(absf(p.z) - half) > data.ground_cell * 0.6:
				p += jitter
			row.append(p)
		corner.append(row)
	for z: int in cells:
		for x: int in cells:
			var a: Vector3 = corner[z][x]
			var b: Vector3 = corner[z][x + 1]
			var c: Vector3 = corner[z + 1][x + 1]
			var d: Vector3 = corner[z + 1][x]
			var flip: bool = rng.randf() < 0.5
			for triangle: Array in ([[a, b, c], [a, c, d]] if flip else [[a, b, d], [b, c, d]]):
				var middle: Vector3 = ((triangle[0] as Vector3) + (triangle[1] as Vector3) + (triangle[2] as Vector3)) / 3.0
				var color: Color = data.ground_color.lerp(data.ground_color_b, rng.randf())
				if maxf(absf(middle.x), absf(middle.z)) > half:
					color = data.outside_color * rng.randf_range(0.75, 1.25)
				for p: Vector3 in triangle:
					points.append(p)
					colors.append(Color(color, 1.0))
	# The border line: four strips just above the floor.
	var w: float = data.border_width
	if w > 0.0:
		for side: int in 4:
			var turn: Basis = Basis(Vector3.UP, float(side) * PI * 0.5)
			var quad: Array[Vector3] = [Vector3(-half - w, 0.012, -half - w), Vector3(half + w, 0.012, -half - w), Vector3(half, 0.012, -half), Vector3(-half, 0.012, -half)]
			for k: int in [0, 1, 2, 0, 2, 3]:
				points.append(turn * quad[k])
				colors.append(data.border_color)
	var normals: PackedVector3Array = PackedVector3Array()
	normals.resize(points.size())
	normals.fill(Vector3.UP)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0, material)
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.name = "Ground"
	ground.mesh = mesh
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ground


## The models used by the obstacles; the last one is the log.
static func obstacle_meshes() -> Array[Mesh]:
	var meshes: Array[Mesh] = ROCK_MESHES.duplicate()
	meshes.append(LOG_MESH)
	return meshes


## Where the obstacles that use model [param m] stand, exactly over the collision circles:
## the rock fills the circle, the log is as long as its diameter.
static func obstacle_places(data: ArenaData, m: int) -> Array[Transform3D]:
	var places: Array[Transform3D] = []
	for k: int in data.obstacles.size():
		var obstacle: ArenaObstacle = data.obstacles[k]
		if obstacle == null:
			continue
		var fallen: bool = obstacle.kind == ArenaObstacle.Kind.LOG
		if m != (ROCK_MESHES.size() if fallen else k % ROCK_MESHES.size()):
			continue
		var size: Vector3 = Vector3(obstacle.radius, obstacle.height, obstacle.height if fallen else obstacle.radius)
		var yaw: float = deg_to_rad(obstacle.yaw_degrees) if fallen else float(k) * 1.3
		places.append(Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(size), Vector3(obstacle.center.x, 0.0, obstacle.center.y)))
	return places


static func build_obstacles(data: ArenaData) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "ObstacleModels"
	var meshes: Array[Mesh] = obstacle_meshes()
	for m: int in meshes.size():
		var places: Array[Transform3D] = obstacle_places(data, m)
		if not places.is_empty():
			root.add_child(_multimesh("Obstacles%d" % m, meshes[m], KEY_PROP_MATERIAL, places, PackedColorArray(), data))
	return root


## Copies of scenery layer [param k]; [param tints] receives one colour per copy. Always the
## same for the same ArenaData.
static func decor_places(data: ArenaData, k: int, tints: Array[Color]) -> Array[Transform3D]:
	var layer: DecorLayer = data.decor[k]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = data.decor_seed + 1000 * (k + 1)
	var places: Array[Transform3D] = []
	for n: int in layer.count:
		var at: Vector3 = _inside_point(data, rng) if layer.zone == DecorLayer.Zone.INSIDE else _ring_point(data, layer, rng, n)
		if not at.is_finite():
			continue
		var size: float = rng.randf_range(layer.scale_min, layer.scale_max)
		places.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.9, 1.15), size)), at))
		tints.append(layer.tint_a.lerp(layer.tint_b, rng.randf()))
	return places


static func build_decor(data: ArenaData) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Decor"
	for k: int in data.decor.size():
		var layer: DecorLayer = data.decor[k]
		if layer == null or layer.mesh == null or layer.count <= 0:
			continue
		var tints: Array[Color] = []
		var places: Array[Transform3D] = decor_places(data, k, tints)
		_mix_order(places, tints, data.decor_seed + k)
		root.add_child(_multimesh(String(layer.id), layer.mesh, layer.material, places, PackedColorArray(tints), data))
	return root


## The Low quality draws only the first copies of each layer.
static func apply_quality(root: Node3D, data: ArenaData, low: bool) -> void:
	for layer: DecorLayer in data.decor:
		if layer == null or not root.has_node(NodePath(String(layer.id))):
			continue
		var mm: MultiMesh = (root.get_node(NodePath(String(layer.id))) as MultiMeshInstance3D).multimesh
		mm.visible_instance_count = roundi(float(mm.instance_count) * layer.low_quality_share) if low else -1


## Same places, another order: any first part of the list is spread over the whole arena.
static func _mix_order(places: Array[Transform3D], tints: Array[Color], seed_number: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_number
	for k: int in range(places.size() - 1, 0, -1):
		var other: int = rng.randi_range(0, k)
		var place: Transform3D = places[k]
		places[k] = places[other]
		places[other] = place
		var tint: Color = tints[k]
		tints[k] = tints[other]
		tints[other] = tint


static func _inside_point(data: ArenaData, rng: RandomNumberGenerator) -> Vector3:
	var limit: float = data.half_size() - 0.5
	for attempt: int in PLACE_ATTEMPTS:
		var p: Vector2 = Vector2(rng.randf_range(-limit, limit), rng.randf_range(-limit, limit))
		var free: bool = true
		for obstacle: ArenaObstacle in data.obstacles:
			if obstacle != null and p.distance_to(obstacle.center) < obstacle.radius + OBSTACLE_GAP:
				free = false
				break
		if free:
			return Vector3(p.x, 0.0, p.y)
	return Vector3.INF


## Copy [param n] of a ring layer: evenly spread along the square border, with some disorder.
static func _ring_point(data: ArenaData, layer: DecorLayer, rng: RandomNumberGenerator, n: int) -> Vector3:
	var far: float = data.half_size() + layer.ring_far
	var u: float = (float(n) + rng.randf_range(-0.4, 0.4)) / float(layer.count) * 4.0
	var side: int = posmod(int(floorf(u)), 4)
	var along: float = (fposmod(u, 1.0) * 2.0 - 1.0) * far
	# 0 = north, 1 = east, 2 = south (towards the camera), 3 = west.
	var near: float = layer.south_near if side == 2 else layer.ring_near
	var out: float = data.half_size() + rng.randf_range(near, maxf(near, layer.ring_far))
	var p: Vector3 = Vector3(along, 0.0, -out)
	match side:
		1:
			p = Vector3(out, 0.0, along)
		2:
			p = Vector3(-along, 0.0, out)
		3:
			p = Vector3(-out, 0.0, -along)
	# The ends of the east and west sides also reach the south.
	if p.z > data.half_size() - 2.0 and p.z < data.half_size() + layer.south_near and absf(p.x) < data.half_size() + layer.south_near:
		return Vector3.INF
	return p


static func _multimesh(node_name: String, mesh: Mesh, material: ShaderMaterial, places: Array[Transform3D], tints: PackedColorArray, data: ArenaData) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not tints.is_empty()
	mm.mesh = mesh
	mm.instance_count = places.size()
	for k: int in places.size():
		mm.set_instance_transform(k, places[k])
		if not tints.is_empty():
			mm.set_instance_color(k, tints[k])
	var reach: float = data.half_size() + data.outside_margin
	mm.custom_aabb = AABB(Vector3(-reach, -1.0, -reach), Vector3(reach * 2.0, 14.0, reach * 2.0))
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return node
