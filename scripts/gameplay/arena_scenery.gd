class_name ArenaScenery
extends RefCounted
## Looks of the arena, built from ArenaData: the rug over the boards of the bedroom, the furniture
## around it, the blocks and pencils of the obstacles and the little things lost on the floor.
## No collisions here (see Arena), and nothing here changes the game.
## The copies of every DecorLayer are joined in one mesh per sector of the ground: one draw call
## per sector, however many kinds of things there are, and only the sectors in sight are drawn.

## A face whose normal points down at least this much is the bottom of something.
const BOTTOM: float = -0.9
## The camera always looks from the south, a little turned in the replay: a side that looks this
## much to the north is the back of something.
const BACK: float = -0.77
const BLOCK_MESHES: Array[Mesh] = [preload("res://assets/brinquedos/models/arena_bloco_estrela.res"), preload("res://assets/brinquedos/models/arena_bloco_lua.res"), preload("res://assets/brinquedos/models/arena_bloco_coracao.res")]
const PENCILS_MESH: Mesh = preload("res://assets/brinquedos/models/arena_lapis.res")
const OBSTACLE_MATERIAL: ShaderMaterial = preload("res://assets/brinquedos/materials/arena_obstaculos.tres")
const SMALL_THINGS_MATERIAL: ShaderMaterial = preload("res://assets/models/props/foliage_material.tres")
const DUST_MATERIAL: ShaderMaterial = preload("res://assets/models/props/firefly_material.tres")
const BEAM_SHADER: Shader = preload("res://assets/brinquedos/shaders/glow.gdshader")
## Free space around an obstacle.
const OBSTACLE_GAP: float = 0.3
const PLACE_ATTEMPTS: int = 8
## The bits of a format that say what CUSTOM0 and CUSTOM1 are made of.
const CUSTOM_FORMATS: int = (Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
## The pile is a little higher than what the data says of a log: thin pencils do not read.
const PENCILS_HEIGHT: float = 1.35
const PARAM_DETAIL: StringName = &"detail"
const PARAM_NIGHT: StringName = &"night"
## Children of the ground and of the scenery.
const GROUND: NodePath = ^"Ground"
const DUST: NodePath = ^"Dust"
## Panels of light between the window and the floor (glow.gdshader, mode 1).
const BEAM_PANELS: int = 6
const BEAM_STRENGTH: float = 0.035
const WINDOW_LEFT: Vector3 = Vector3(0.5, 31.0, -52.0)
const WINDOW_WIDTH: float = 17.0
const WINDOW_HEIGHT: float = 21.0
const BEAM: Vector3 = Vector3(-11.3, -42.3, 59.6)


## What one sector is made of while it is being joined.
class Sector:
	extends RefCounted
	var points: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var roots: PackedVector2Array = PackedVector2Array()
	var paints: PackedByteArray = PackedByteArray()
	var tints: PackedColorArray = PackedColorArray()
	var indices: PackedInt32Array = PackedInt32Array()


## The floor (one square with its own copy of the material), the furniture and the light that
## comes in through the window.
static func build_floor(data: ArenaData) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Floor"
	var reach: float = data.half_size() + data.outside_margin
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(reach * 2.0, reach * 2.0)
	root.add_child(_picture("Ground", plane, data.ground_material.duplicate() as ShaderMaterial))
	for k: int in data.furniture.size():
		root.add_child(_picture("Furniture%d" % k, data.furniture[k], data.furniture_material))
	var beam: ShaderMaterial = ShaderMaterial.new()
	beam.shader = BEAM_SHADER
	beam.set_shader_parameter(&"mode", 1)
	beam.set_shader_parameter(&"strength", BEAM_STRENGTH)
	root.add_child(_picture("Beam", _beam_panels(), beam))
	return root


## Less detail on the ground of the Low quality.
static func set_floor_quality(floor_root: Node3D, low: bool) -> void:
	((floor_root.get_node(GROUND) as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter(PARAM_DETAIL, 0.0 if low else 1.0)


## The models used by the obstacles; the last one is the pile of pencils.
static func obstacle_meshes() -> Array[Mesh]:
	var meshes: Array[Mesh] = BLOCK_MESHES.duplicate()
	meshes.append(PENCILS_MESH)
	return meshes


## Where the obstacles that use model [param m] stand, exactly over the collision circles:
## the block fills the circle, the pencils are as long as its diameter.
static func obstacle_places(data: ArenaData, m: int) -> Array[Transform3D]:
	var places: Array[Transform3D] = []
	for k: int in data.obstacles.size():
		var obstacle: ArenaObstacle = data.obstacles[k]
		if obstacle == null:
			continue
		var pencils: bool = obstacle.kind == ArenaObstacle.Kind.LOG
		if m != (BLOCK_MESHES.size() if pencils else k % BLOCK_MESHES.size()):
			continue
		var size: Vector3 = Vector3(obstacle.radius, obstacle.height * (PENCILS_HEIGHT if pencils else 1.0), obstacle.radius)
		var yaw: float = deg_to_rad(obstacle.yaw_degrees) if pencils else float(k) * 1.3 + 0.35
		places.append(Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(size), Vector3(obstacle.center.x, 0.0, obstacle.center.y)))
	return places


## All of them joined in one mesh: they never move, so one draw call (two with the outline) is
## enough, however many models there are.
static func build_obstacles(data: ArenaData) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "ObstacleModels"
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var meshes: Array[Mesh] = obstacle_meshes()
	var flags: int = 0
	for m: int in meshes.size():
		flags = (meshes[m] as ArrayMesh).surface_get_format(0)
		for place: Transform3D in obstacle_places(data, m):
			_join(arrays, meshes[m].surface_get_arrays(0), place)
	if arrays[Mesh.ARRAY_VERTEX] == null:
		return root
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags & CUSTOM_FORMATS)
	root.add_child(_picture("Obstacles", mesh, OBSTACLE_MATERIAL))
	return root


## Adds one copy of a mesh, already in its place, to [param into].
static func _join(into: Array, from: Array, place: Transform3D) -> void:
	var first: int = (into[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() if into[Mesh.ARRAY_VERTEX] != null else 0
	var turn: Basis = place.basis.inverse().transposed()
	for kind: int in Mesh.ARRAY_MAX:
		if from[kind] == null:
			continue
		var part: Variant = from[kind]
		match kind:
			Mesh.ARRAY_VERTEX:
				part = place * (part as PackedVector3Array)
			Mesh.ARRAY_NORMAL:
				var normals: PackedVector3Array = part
				for k: int in normals.size():
					normals[k] = (turn * normals[k]).normalized()
				part = normals
			Mesh.ARRAY_INDEX:
				var ids: PackedInt32Array = part
				for k: int in ids.size():
					ids[k] += first
				part = ids
		into[kind] = part if into[kind] == null else into[kind] + part


## Copies of scenery layer [param k]; [param tints] receives one colour per copy. Always the
## same for the same ArenaData.
static func decor_places(data: ArenaData, k: int, tints: Array[Color]) -> Array[Transform3D]:
	var layer: DecorLayer = data.decor[k]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = data.decor_seed + 1000 * (k + 1)
	var places: Array[Transform3D] = []
	var amount: int = layer.places.size() if layer.zone == DecorLayer.Zone.PLACED else layer.count
	var center: Vector3 = Vector3.INF
	for n: int in amount:
		var at: Vector3 = Vector3.INF
		var yaw: float = rng.randf() * TAU
		if layer.zone == DecorLayer.Zone.PLACED:
			at = Vector3(layer.places[n].x, 0.0, layer.places[n].y)
			yaw = deg_to_rad(layer.places[n].z)
		elif n % layer.cluster == 0 or not center.is_finite():
			center = _point(data, layer, rng, n)
			at = center
		else:
			for attempt: int in PLACE_ATTEMPTS:
				var turn: float = rng.randf() * TAU
				var away: float = sqrt(rng.randf()) * layer.cluster_radius
				var near: Vector3 = center + Vector3(cos(turn) * away, 0.0, sin(turn) * away)
				if _allowed(data, layer, near):
					at = near
					break
		var size: float = rng.randf_range(layer.scale_min, layer.scale_max)
		var tall: float = size * rng.randf_range(0.92, 1.12)
		var tint: Color = layer.tint_a.lerp(layer.tint_b, rng.randf())
		if not at.is_finite():
			continue
		places.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(size, tall, size)), at))
		tints.append(tint)
	return places


## The scenery: one node per sector, plus the dust in the air.
static func build_decor(data: ArenaData) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Decor"
	var side: int = _sectors_per_side(data)
	for k: int in side * side:
		var node: MeshInstance3D = _picture("Sector%d" % k, null, SMALL_THINGS_MATERIAL)
		node.extra_cull_margin = 1.0
		root.add_child(node)
	root.add_child(_dust(data))
	apply_quality(root, data, false)
	return root


## The Low quality draws only a part of the copies of each layer, spread over the whole arena.
static func apply_quality(root: Node3D, data: ArenaData, low: bool) -> void:
	var meshes: Array = sector_meshes(data, low)
	for k: int in meshes.size():
		(root.get_node("Sector%d" % k) as MeshInstance3D).mesh = meshes[k] as Mesh
	var flies: MultiMesh = (root.get_node(DUST) as MultiMeshInstance3D).multimesh
	flies.visible_instance_count = int(float(flies.instance_count) * 0.5) if low else -1


## How bright the dust in the air is.
static func set_night(root: Node3D, night: float) -> void:
	((root.get_node(DUST) as MultiMeshInstance3D).material_override as ShaderMaterial).set_shader_parameter(PARAM_NIGHT, night)


## One mesh per sector (null = empty). Built once per quality and kept in the ArenaData.
static func sector_meshes(data: ArenaData, low: bool) -> Array:
	if data.scenery_cache.has(low):
		return data.scenery_cache[low]
	var side: int = _sectors_per_side(data)
	var reach: float = data.half_size() + data.outside_margin
	var sectors: Array[Sector] = []
	for k: int in side * side:
		sectors.append(Sector.new())
	for k: int in data.decor.size():
		var layer: DecorLayer = data.decor[k]
		if layer == null or layer.mesh == null:
			continue
		var tints: Array[Color] = []
		var places: Array[Transform3D] = decor_places(data, k, tints)
		_mix_order(places, tints, data.decor_seed + k)
		var arrays: Array = layer.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ids: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var roots: PackedVector2Array = PackedVector2Array()
		roots.resize(points.size())
		var colors: PackedColorArray = PackedColorArray()
		colors.resize(points.size())
		for n: int in (roundi(float(places.size()) * layer.low_quality_share) if low else places.size()):
			var at: Vector3 = places[n].origin
			var column: int = clampi(int((at.x + reach) / data.sector_size), 0, side - 1)
			var row: int = clampi(int((at.z + reach) / data.sector_size), 0, side - 1)
			var sector: Sector = sectors[row * side + column]
			var first: int = sector.points.size()
			sector.points.append_array(places[n] * points)
			sector.uvs.append_array(arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
			sector.paints.append_array(arrays[Mesh.ARRAY_CUSTOM0] as PackedByteArray)
			roots.fill(Vector2(at.x, at.z))
			sector.roots.append_array(roots)
			# See foliage.gdshader: half the tint, and how fast the shade of the foot ends.
			colors.fill(Color(tints[n].r * 0.5, tints[n].g * 0.5, tints[n].b * 0.5, 0.1 / layer.shade_height))
			sector.tints.append_array(colors)
			for id: int in ids:
				sector.indices.append(first + id)
	var meshes: Array = []
	for sector: Sector in sectors:
		meshes.append(_joined(sector))
	data.scenery_cache[low] = meshes
	return meshes


static func _joined(sector: Sector) -> Mesh:
	if sector.indices.is_empty():
		return null
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = sector.points
	arrays[Mesh.ARRAY_TEX_UV] = sector.uvs
	arrays[Mesh.ARRAY_TEX_UV2] = sector.roots
	arrays[Mesh.ARRAY_COLOR] = sector.tints
	arrays[Mesh.ARRAY_CUSTOM0] = sector.paints
	arrays[Mesh.ARRAY_INDEX] = _without_hidden(sector.points, sector.indices)
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return mesh


## Nothing here ever moves and the camera is always above it, to the south: a face that lies on
## the floor, looking down, and the back of each thing are never seen.
static func _without_hidden(points: PackedVector3Array, indices: PackedInt32Array) -> PackedInt32Array:
	var kept: PackedInt32Array = PackedInt32Array()
	for k: int in range(0, indices.size(), 3):
		if not is_hidden(points[indices[k]], points[indices[k + 1]], points[indices[k + 2]]):
			kept.append_array(indices.slice(k, k + 3))
	return kept


static func is_hidden(a: Vector3, b: Vector3, c: Vector3) -> bool:
	var face: Vector3 = (c - a).cross(b - a).normalized()
	return face.y <= BOTTOM or (face.z < BACK and face.y < 0.3)


static func _sectors_per_side(data: ArenaData) -> int:
	return maxi(ceili((data.half_size() + data.outside_margin) * 2.0 / data.sector_size), 1)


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


static func _point(data: ArenaData, layer: DecorLayer, rng: RandomNumberGenerator, n: int) -> Vector3:
	for attempt: int in PLACE_ATTEMPTS:
		var at: Vector3 = Vector3.INF
		match layer.zone:
			DecorLayer.Zone.INSIDE:
				var limit: float = data.half_size() - 0.5
				at = Vector3(rng.randf_range(-limit, limit), 0.0, rng.randf_range(-limit, limit))
			DecorLayer.Zone.RING:
				at = _ring_point(data, layer, rng, n)
			DecorLayer.Zone.BANK:
				at = _bank_point(data, layer, rng)
		if at.is_finite() and _allowed(data, layer, at):
			return at
	return Vector3.INF


## Is this place free for a copy of [param layer]?
static func _allowed(data: ArenaData, layer: DecorLayer, at: Vector3) -> bool:
	var p: Vector2 = Vector2(at.x, at.z)
	var half: float = data.half_size()
	var outside: float = maxf(absf(p.x), absf(p.y)) - half
	if layer.zone == DecorLayer.Zone.RING:
		# Nothing between the camera (south) and the clearing.
		if outside < minf(layer.ring_near, layer.south_near) or (p.y > half - 2.0 and p.y < half + layer.south_near and absf(p.x) < half + layer.south_near):
			return false
		for other: DecorLayer in data.decor:
			if other != null and other.zone == DecorLayer.Zone.PLACED and other.footprint > 0.0:
				for spot: Vector3 in other.places:
					if p.distance_squared_to(Vector2(spot.x, spot.y)) < other.footprint * other.footprint:
						return false
	else:
		if layer.zone == DecorLayer.Zone.INSIDE and outside > -0.3:
			return false
		for obstacle: ArenaObstacle in data.obstacles:
			if obstacle != null and p.distance_to(obstacle.center) < obstacle.radius + OBSTACLE_GAP:
				return false
	if layer.zone == DecorLayer.Zone.BANK:
		for trail: ArenaPath in data.trails:
			if trail.distance_to(p) < layer.clearance:
				return false
		return true
	return layer.clearance <= -5.0 or data.distance_to_lines(p) > layer.clearance


## A point on the ring around the clearing: evenly spread along its square border, with some
## disorder.
static func _ring_point(data: ArenaData, layer: DecorLayer, rng: RandomNumberGenerator, n: int) -> Vector3:
	var far: float = data.half_size() + layer.ring_far
	var u: float = (float(n) + rng.randf_range(-0.6, 0.6) * float(layer.cluster)) / float(layer.count) * 4.0
	var side: int = posmod(int(floorf(u)), 4)
	var along: float = (fposmod(u, 1.0) * 2.0 - 1.0) * far
	# 0 = north, 1 = east, 2 = south (towards the camera), 3 = west.
	var near: float = layer.south_near if side == 2 else layer.ring_near
	var out: float = data.half_size() + rng.randf_range(near, maxf(near, layer.ring_far))
	match side:
		1:
			return Vector3(out, 0.0, along)
		2:
			return Vector3(-along, 0.0, out)
		3:
			return Vector3(-out, 0.0, -along)
	return Vector3(along, 0.0, -out)


## A point along the brook: ring_near / ring_far = distance from its shore (negative = on it).
static func _bank_point(data: ArenaData, layer: DecorLayer, rng: RandomNumberGenerator) -> Vector3:
	if data.brook == null:
		return Vector3.INF
	var line: PackedVector2Array = data.brook.curve()
	var k: int = rng.randi_range(0, line.size() - 2)
	var along: Vector2 = line[k + 1] - line[k]
	var out: float = data.brook.width * 0.5 + rng.randf_range(layer.ring_near, layer.ring_far)
	var p: Vector2 = line[k] + along * rng.randf() + along.normalized().orthogonal() * out * (1.0 if rng.randf() < 0.5 else -1.0)
	return Vector3(p.x, 0.0, p.y)


## The light of the window in the air: panels from the glass to the rug.
static func _beam_panels() -> Mesh:
	var points: PackedVector3Array = PackedVector3Array()
	var uvs: PackedVector2Array = PackedVector2Array()
	var indices: PackedInt32Array = PackedInt32Array()
	for n: int in BEAM_PANELS:
		var top: Vector3 = WINDOW_LEFT + Vector3(WINDOW_WIDTH * float(n) / float(BEAM_PANELS - 1), 0.0, 0.0)
		var first: int = points.size()
		for corner: Vector2 in [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)] as Array[Vector2]:
			points.append(top + BEAM * corner.x + Vector3(0.0, (0.5 - corner.y) * WINDOW_HEIGHT, 0.0))
			uvs.append(corner)
		indices.append_array(PackedInt32Array([first, first + 1, first + 2, first, first + 2, first + 3]))
	return _flat_mesh(points, uvs, indices)


static func _flat_mesh(points: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array) -> Mesh:
	var normals: PackedVector3Array = PackedVector3Array()
	normals.resize(points.size())
	normals.fill(Vector3.UP)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Specks of dust: a few over the rug, most of them around it.
static func _dust(data: ArenaData) -> MultiMeshInstance3D:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = data.decor_seed + 99
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = data.dust
	for n: int in data.dust:
		var out: float = data.half_size() + rng.randf_range(-data.dust_inside, 12.0)
		var along: float = rng.randf_range(-1.0, 1.0) * out
		var p: Vector3 = Basis(Vector3.UP, float(n % 4) * PI * 0.5) * Vector3(along, 0.0, -out)
		mm.set_instance_transform(n, Transform3D(Basis.IDENTITY, p + Vector3(0.0, rng.randf_range(0.7, 2.6), 0.0)))
		mm.set_instance_custom_data(n, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var reach: float = data.half_size() + data.outside_margin
	mm.custom_aabb = AABB(Vector3(-reach, -1.0, -reach), Vector3(reach * 2.0, 8.0, reach * 2.0))
	return _still("Dust", mm, DUST_MATERIAL.duplicate() as ShaderMaterial)


static func _picture(node_name: String, mesh: Mesh, material: Material) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return node


static func _still(node_name: String, mm: MultiMesh, material: ShaderMaterial) -> MultiMeshInstance3D:
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return node
