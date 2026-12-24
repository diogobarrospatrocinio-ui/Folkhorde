class_name Arena
extends Node3D
## Builds the arena from an ArenaData resource: scenery (ArenaScenery), invisible border walls
## and circular obstacles (blocks and pencils). It also moves the light from the midnight of
## wave 1 to the orange dawn of wave 15 (LightingConfig, RoomLight).

const WALL_THICKNESS: float = 2.0
const WALL_HEIGHT: float = 4.0
const WORLD_COLLISION_LAYER: int = 1

@export var data: ArenaData
@export var lighting: LightingConfig

var _light_tween: Tween
var _floor: Node3D
var _decor: Node3D
## What the room shows now: dust in the air, how close the morning is, sun in the window.
var _dust: float = 1.0
var _dawn: float = 0.0
var _sun: float = 0.0
var _moon_basis: Basis = Basis.IDENTITY

@onready var _generated: Node3D = $Generated
@onready var crowd: CrowdManager = $CrowdManager
@onready var _light: DirectionalLight3D = $MoonLight
@onready var _environment: Environment = ($WorldEnvironment as WorldEnvironment).environment


func _ready() -> void:
	if data == null:
		push_error("Arena: no ArenaData assigned")
		return
	_floor = ArenaScenery.build_floor(data)
	_generated.add_child(_floor)
	_build_walls()
	_build_obstacles()
	_generated.add_child(ArenaScenery.build_obstacles(data))
	_decor = ArenaScenery.build_decor(data)
	_generated.add_child(_decor)
	apply_quality(Settings.quality)
	Settings.quality_changed.connect(apply_quality)
	if lighting != null:
		_moon_basis = _light.basis
		light_wave(1, 0.0)
		EventBus.wave_started.connect(_on_wave_started)


## Low: only part of the scenery is drawn, over a simpler ground.
func apply_quality(quality: Settings.Quality) -> void:
	ArenaScenery.apply_quality(_decor, data, quality == Settings.Quality.LOW)
	ArenaScenery.set_floor_quality(_floor, quality == Settings.Quality.LOW)


## Light of wave [param wave] (from the moonlit night to the orange dawn), reached smoothly.
func light_wave(wave: int, seconds: float) -> void:
	var u: float = lighting.progress(wave)
	_change_light(lighting.light_color.sample(u), lighting.light_energy.sample(u), lighting.ambient_color.sample(u),
		lighting.ambient_energy.sample(u), lighting.sky_color.sample(u), u, seconds, false)
	_change_hour(lerpf(1.0, lighting.dust_at_dawn, u), u, 0.0, seconds)


## Victory: the sun comes up over the arena (it keeps playing while the game is paused).
func sunrise() -> void:
	if lighting == null:
		return
	_change_light(lighting.sunrise_light_color, lighting.sunrise_light_energy, lighting.sunrise_ambient_color,
		lighting.sunrise_ambient_energy, lighting.sunrise_sky_color, 1.0, lighting.sunrise_seconds, true)
	_change_hour(1.0, 1.0, 1.0, lighting.sunrise_seconds)


## A Badalada rings: the light of the room takes [param color]. ring_over() brings the hour back.
func ring(color: Color, energy: float, seconds: float) -> void:
	if lighting == null:
		return
	var u: float = lighting.progress(GameState.wave)
	var ambient: Color = lighting.ambient_color.sample(u).lerp(color, 0.65)
	_change_light(lighting.light_color.sample(u).lerp(color, 0.8), lighting.light_energy.sample(u) * energy, ambient,
		lighting.ambient_energy.sample(u) * energy, lighting.sky_color.sample(u).lerp(color, 0.25), u, seconds, false)


func ring_over(seconds: float) -> void:
	if lighting != null:
		light_wave(GameState.wave, seconds)


func _on_wave_started(wave: int) -> void:
	light_wave(wave, lighting.transition_seconds)


func _change_light(color: Color, energy: float, ambient: Color, ambient_energy: float, sky: Color, sun: float, seconds: float, always: bool) -> void:
	if _light_tween != null:
		_light_tween.kill()
	var turn: Basis = _light_basis(sun)
	if seconds <= 0.0:
		_light.light_color = color
		_light.light_energy = energy
		_light.basis = turn
		_dress_environment(_environment, ambient, ambient_energy, sky)
		return
	_light_tween = create_tween().set_parallel(true)
	if always:
		_light_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_light_tween.set_ignore_time_scale(true)
	_light_tween.tween_property(_light, "light_color", color, seconds)
	_light_tween.tween_property(_light, "light_energy", energy, seconds)
	_light_tween.tween_property(_light, "quaternion", turn.get_rotation_quaternion(), seconds)
	_light_tween.tween_property(_environment, "ambient_light_color", ambient, seconds)
	_light_tween.tween_property(_environment, "ambient_light_energy", ambient_energy, seconds)
	_light_tween.tween_property(_environment, "background_color", sky, seconds)
	_light_tween.tween_property(_environment, "fog_light_color", sky, seconds)


func _change_hour(dust: float, dawn: float, sun: float, seconds: float) -> void:
	if seconds <= 0.0 or _light_tween == null:
		_show_hour(1.0, dust, dawn, sun, dust, dawn, sun)
		return
	_light_tween.tween_method(_show_hour.bind(_dust, _dawn, _sun, dust, dawn, sun), 0.0, 1.0, seconds)


func _show_hour(t: float, from_dust: float, from_dawn: float, from_sun: float, dust: float, dawn: float, sun: float) -> void:
	_dust = lerpf(from_dust, dust, t)
	_dawn = lerpf(from_dawn, dawn, t)
	_sun = lerpf(from_sun, sun, t)
	RoomLight.set_hour(_dawn, _sun)
	ArenaScenery.set_night(_decor, _dust)


## The light comes from lower and more from the side as the sun gets closer.
func _light_basis(sun: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(lighting.sun_yaw_degrees) * sun) * _moon_basis * Basis(Vector3.RIGHT, deg_to_rad(lighting.sun_drop_degrees) * sun)


static func _dress_environment(environment: Environment, ambient: Color, ambient_energy: float, sky: Color) -> void:
	environment.ambient_light_color = ambient
	environment.ambient_light_energy = ambient_energy
	environment.background_color = sky
	environment.fog_light_color = sky


## A copy of the arena for another 3D world (replay, Card da Partida): floor, obstacles, the
## light version of the scenery and the light of wave [param wave].
func copy_for_picture(wave: int) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "ArenaCopy"
	var ground: Node3D = ArenaScenery.build_floor(data)
	ArenaScenery.set_floor_quality(ground, true)
	root.add_child(ground)
	root.add_child(ArenaScenery.build_obstacles(data))
	var decor: Node3D = ArenaScenery.build_decor(data)
	ArenaScenery.apply_quality(decor, data, true)
	root.add_child(decor)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.shadow_enabled = false
	root.add_child(light)
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = _environment.duplicate() as Environment
	root.add_child(world)
	if lighting != null:
		var u: float = lighting.progress(wave)
		light.light_color = lighting.light_color.sample(u)
		light.light_energy = lighting.light_energy.sample(u)
		light.basis = _light_basis(u)
		RoomLight.set_hour(u, 0.0)
		ArenaScenery.set_night(decor, lerpf(1.0, lighting.dust_at_dawn, u))
		_dress_environment(world.environment, lighting.ambient_color.sample(u), lighting.ambient_energy.sample(u), lighting.sky_color.sample(u))
	return root


func half_size() -> float:
	return data.half_size() if data != null else 0.0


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
