class_name Arena
extends Node3D
## Builds the arena from an ArenaData resource: ground, invisible border walls and
## circular obstacles (rocks and logs). Lighting and environment live in the scene.

const WALL_THICKNESS: float = 2.0
const WALL_HEIGHT: float = 4.0
const WORLD_COLLISION_LAYER: int = 1

@export var data: ArenaData
@export var lighting: LightingConfig

@onready var _generated: Node3D = $Generated
@onready var crowd: CrowdManager = $CrowdManager
@onready var _light: DirectionalLight3D = $MoonLight
@onready var _environment: Environment = ($WorldEnvironment as WorldEnvironment).environment


func _ready() -> void:
	if data == null:
		push_error("Arena: no ArenaData assigned")
		return
	_build_ground()
	_build_walls()
	_build_obstacles()


## Victory: the sun comes up over the arena (it keeps playing while the game is paused).
func sunrise() -> void:
	if lighting == null:
		return
	var tween: Tween = create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ignore_time_scale(true)
	var seconds: float = lighting.sunrise_seconds
	tween.tween_property(_light, "light_color", lighting.sunrise_light_color, seconds)
	tween.tween_property(_light, "light_energy", lighting.sunrise_light_energy, seconds)
	tween.tween_property(_environment, "ambient_light_color", lighting.sunrise_ambient_color, seconds)
	tween.tween_property(_environment, "ambient_light_energy", lighting.sunrise_ambient_energy, seconds)
	tween.tween_property(_environment, "background_color", lighting.sunrise_sky_color, seconds)


func half_size() -> float:
	return data.half_size() if data != null else 0.0


func _build_ground() -> void:
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = Vector2(data.size, data.size)
	mesh.material = _make_material(data.ground_color)
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.name = "Ground"
	ground.mesh = mesh
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_generated.add_child(ground)


func _build_walls() -> void:
	var half: float = data.half_size()
	var span: float = data.size + WALL_THICKNESS * 2.0
	var offset: float = half + WALL_THICKNESS * 0.5
	var walls: StaticBody3D = StaticBody3D.new()
	walls.name = "BorderWalls"
	walls.collision_layer = WORLD_COLLISION_LAYER
	walls.collision_mask = 0
	_generated.add_child(walls)
	# North, south (along X) and west, east (along Z).
	_add_wall(walls, Vector3(0.0, 0.0, -offset), Vector3(span, WALL_HEIGHT, WALL_THICKNESS))
	_add_wall(walls, Vector3(0.0, 0.0, offset), Vector3(span, WALL_HEIGHT, WALL_THICKNESS))
	_add_wall(walls, Vector3(-offset, 0.0, 0.0), Vector3(WALL_THICKNESS, WALL_HEIGHT, span))
	_add_wall(walls, Vector3(offset, 0.0, 0.0), Vector3(WALL_THICKNESS, WALL_HEIGHT, span))
	_build_border_curb(half)


## Visual only: a low curb just outside the playable square.
func _build_border_curb(half: float) -> void:
	if data.border_height <= 0.0:
		return
	var width: float = 0.4
	var material: StandardMaterial3D = _make_material(data.border_color)
	var length: float = data.size + width * 2.0
	var offset: float = half + width * 0.5
	var pieces: Array[Array] = [
		[Vector3(0.0, 0.0, -offset), Vector3(length, data.border_height, width)],
		[Vector3(0.0, 0.0, offset), Vector3(length, data.border_height, width)],
		[Vector3(-offset, 0.0, 0.0), Vector3(width, data.border_height, length)],
		[Vector3(offset, 0.0, 0.0), Vector3(width, data.border_height, length)],
	]
	var curb: Node3D = Node3D.new()
	curb.name = "BorderCurb"
	_generated.add_child(curb)
	for piece: Array in pieces:
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = piece[1]
		mesh.material = material
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = mesh
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.position = (piece[0] as Vector3) + Vector3(0.0, data.border_height * 0.5, 0.0)
		curb.add_child(instance)


func _add_wall(body: StaticBody3D, center: Vector3, extents: Vector3) -> void:
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = extents
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = shape
	collision.position = center + Vector3(0.0, extents.y * 0.5, 0.0)
	body.add_child(collision)


func _build_obstacles() -> void:
	var root: Node3D = Node3D.new()
	root.name = "Obstacles"
	_generated.add_child(root)
	var rock_material: StandardMaterial3D = _make_material(data.rock_color)
	var log_material: StandardMaterial3D = _make_material(data.log_color)
	for i: int in data.obstacles.size():
		var obstacle: ArenaObstacle = data.obstacles[i]
		if obstacle == null:
			continue
		var body: StaticBody3D = StaticBody3D.new()
		body.name = "Obstacle%d" % i
		body.collision_layer = WORLD_COLLISION_LAYER
		body.collision_mask = 0
		body.position = Vector3(obstacle.center.x, 0.0, obstacle.center.y)
		root.add_child(body)
		# Collision is always the circle from the data.
		var shape: CylinderShape3D = CylinderShape3D.new()
		shape.radius = obstacle.radius
		shape.height = maxf(obstacle.height, 1.0)
		var collision: CollisionShape3D = CollisionShape3D.new()
		collision.shape = shape
		collision.position.y = shape.height * 0.5
		body.add_child(collision)
		var visual: MeshInstance3D = MeshInstance3D.new()
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visual.rotation.y = deg_to_rad(obstacle.yaw_degrees)
		if obstacle.kind == ArenaObstacle.Kind.LOG:
			visual.mesh = _make_log_mesh(obstacle, log_material)
			visual.position.y = obstacle.height * 0.5
		else:
			visual.mesh = _make_rock_mesh(obstacle, rock_material)
			visual.position.y = obstacle.height * 0.5
		body.add_child(visual)


func _make_rock_mesh(obstacle: ArenaObstacle, material: StandardMaterial3D) -> Mesh:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.bottom_radius = obstacle.radius
	mesh.top_radius = obstacle.radius * 0.6
	mesh.height = obstacle.height
	mesh.radial_segments = 7
	mesh.rings = 1
	mesh.material = material
	return mesh


## A log lying on the ground: a long box whose length is the collision circle's diameter.
func _make_log_mesh(obstacle: ArenaObstacle, material: StandardMaterial3D) -> Mesh:
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(obstacle.radius * 2.0, obstacle.height, obstacle.height)
	mesh.material = material
	return mesh


func _make_material(color: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
