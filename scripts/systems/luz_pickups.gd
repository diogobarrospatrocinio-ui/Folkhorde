class_name LuzPickups
extends Node3D
## Retalhos on the ground ("luz" in the code and the data; design section 9): small scraps of golden cloth. Enemies killed outside the Aura de Luz drop
## luz_drop_min..luz_drop_max pickups; pickups within the magnet radius of the Guardian fly
## to it and are collected. At the end of a wave everything left is collected at once.
## Pooled: fixed arrays and one MultiMesh, nothing allocated during gameplay.

const FLOATS_PER_INSTANCE: int = 16
const HEIGHT: float = 0.35
## The cloths they were cut from.
const CLOTHS: Array[Color] = [Color(1.0, 1.0, 1.0), Color(1.0, 0.82, 0.62), Color(1.0, 1.0, 1.35)]
const TURN: float = 2.4

@export var config: LuzPickupConfig

var crowd: CrowdManager
var guardian: Guardian
## Luz collected from pickups this run (tests, run log).
var collected_total: int = 0
var dropped_total: int = 0

var _active: PackedByteArray
var _flying: PackedByteArray
var _reset: PackedByteArray
var _position: PackedVector3Array
var _value: PackedInt32Array
var _free: PackedInt32Array
var _free_count: int = 0
var _active_count: int = 0
var _high: int = 0
var _dirty: bool = false
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh


func _ready() -> void:
	if config == null:
		config = LuzPickupConfig.new()
	var n: int = config.pool_size
	_active = PackedByteArray()
	_active.resize(n)
	_active.fill(0)
	_flying = _active.duplicate()
	_reset = _active.duplicate()
	_position = PackedVector3Array()
	_position.resize(n)
	_value = PackedInt32Array()
	_value.resize(n)
	_free = PackedInt32Array()
	_free.resize(n)
	for k: int in n:
		_free[k] = n - 1 - k
	_free_count = n
	_buffer = PackedFloat32Array()
	_buffer.resize(n * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh: ArrayMesh = _scrap_mesh(config.size)
	mesh.surface_set_material(0, material)
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = n
	_multimesh.visible_instance_count = 0
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 6.0, 80.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "LuzOnGround"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	EventBus.enemy_killed.connect(_on_enemy_killed)


## Drops [param amount] pickups around [param at]. When the pool is full the rest goes
## straight to the counter (no Luz is ever lost).
func drop(at: Vector3, amount: int) -> void:
	for n: int in amount:
		dropped_total += config.value
		if _free_count == 0:
			_collect(config.value)
			continue
		_free_count -= 1
		var k: int = _free[_free_count]
		var angle: float = GameState.rng_pickups.randf() * TAU
		var radius: float = GameState.rng_pickups.randf() * config.scatter_radius
		_active[k] = 1
		_flying[k] = 0
		_reset[k] = 1
		_value[k] = config.value
		_position[k] = Vector3(at.x + cos(angle) * radius, HEIGHT, at.z + sin(angle) * radius)
		_active_count += 1
		_high = maxi(_high, k + 1)
		_dirty = true


func active_count() -> int:
	return _active_count


## Current magnet radius (relics such as Olho da Coruja raise it).
func magnet_radius() -> float:
	return config.magnet_radius * GameState.stats.multiplier(StatModifierData.Stat.MAGNET_RADIUS)


## End of the wave: everything still on the ground is collected. Returns the Luz added.
func collect_all() -> int:
	var total: int = 0
	for k: int in _high:
		if _active[k] != 0:
			total += _value[k]
			_release(k)
	_collect(total)
	_write_buffer()
	return total


func _physics_process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	step(delta)
	PerfProbe.finish(PerfProbe.Slot.LUZ, tp)


## One tick: magnet, flight, collection, render buffer. Public so tests can drive it.
func step(delta: float) -> void:
	if guardian != null and _active_count > 0:
		var g: Vector3 = guardian.global_position
		var magnet: float = magnet_radius()
		var m2: float = magnet * magnet
		var c2: float = config.collect_radius * config.collect_radius
		var move: float = config.fly_speed * delta
		var picked: int = 0
		for k: int in _high:
			if _active[k] == 0:
				continue
			var p: Vector3 = _position[k]
			var dx: float = g.x - p.x
			var dz: float = g.z - p.z
			var d2: float = dx * dx + dz * dz
			if _flying[k] == 0 and d2 <= m2:
				_flying[k] = 1
			if _flying[k] == 0:
				continue
			if d2 <= c2 or d2 <= move * move:
				picked += _value[k]
				_release(k)
				continue
			var d: float = sqrt(d2)
			_position[k] = Vector3(p.x + dx / d * move, HEIGHT, p.z + dz / d * move)
			_dirty = true
		if picked > 0:
			# One event per tick, not per pickup (sound, HUD).
			_collect(picked)
			EventBus.luz_collected.emit(picked, g)
	if _dirty:
		_write_buffer()


func _collect(amount: int) -> void:
	if amount <= 0:
		return
	collected_total += amount
	GameState.add_luz(amount)


func _release(k: int) -> void:
	_active[k] = 0
	_flying[k] = 0
	_active_count -= 1
	_free[_free_count] = k
	_free_count += 1
	_dirty = true


func _write_buffer() -> void:
	var buf: PackedFloat32Array = _buffer
	_buffer = PackedFloat32Array()
	for k: int in _high:
		var o: int = k * FLOATS_PER_INSTANCE
		var sc: float = 1.0 if _active[k] != 0 else 0.0
		var p: Vector3 = _position[k]
		# Each scrap lies in its own way (the place in the pool decides, nothing is drawn).
		var turn: float = float(k) * TURN
		buf[o] = cos(turn) * sc
		buf[o + 2] = sin(turn) * sc
		buf[o + 5] = sc
		buf[o + 8] = -sin(turn) * sc
		buf[o + 10] = cos(turn) * sc
		buf[o + 3] = p.x
		buf[o + 7] = p.y
		buf[o + 11] = p.z
		var cloth: Color = CLOTHS[k % CLOTHS.size()]
		buf[o + 12] = config.color.r * cloth.r
		buf[o + 13] = config.color.g * cloth.g
		buf[o + 14] = config.color.b * cloth.b
		buf[o + 15] = 1.0
	_buffer = buf
	_multimesh.buffer = buf
	_multimesh.visible_instance_count = _high
	_dirty = false
	if _active_count == 0:
		_high = 0
	for k: int in _high:
		if _reset[k] != 0:
			_reset[k] = 0
			_multimesh.reset_instance_physics_interpolation(k)


## A square of cloth with two raised corners, a darker hem and a cross stitch.
static func _scrap_mesh(size: float) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_scrap_quad(tool, Vector2.ZERO, Vector2.ONE * size, 0.0, 0.0, Color(0.62, 0.4, 0.2))
	_scrap_quad(tool, Vector2.ZERO, Vector2.ONE * size * 0.78, 0.0, 0.012, Color.WHITE)
	for turn: float in [PI * 0.25, -PI * 0.25]:
		_scrap_quad(tool, Vector2.ZERO, Vector2(size * 0.09, size * 0.4), turn, 0.024, Color(0.55, 0.25, 0.12))
	return tool.commit()


static func _scrap_quad(tool: SurfaceTool, at: Vector2, half: Vector2, turn: float, lift: float, color: Color) -> void:
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)] as Array[Vector2]:
		var place: Vector2 = at + (corner * half).rotated(turn)
		corners.append(Vector3(place.x, lift + 0.9 * place.x * place.y / 0.22, place.y))
	for k: int in [0, 1, 2, 0, 2, 3] as Array[int]:
		tool.set_color(color)
		tool.set_normal(Vector3.UP)
		tool.add_vertex(corners[k])


func _on_enemy_killed(unit_type: StringName, at: Vector3, inside_aura: bool) -> void:
	if inside_aura or crowd == null:
		return
	var type_index: int = crowd.type_index_of(unit_type)
	if type_index < 0:
		return
	var unit: UnitData = crowd.unit_types[type_index]
	drop(at, GameState.rng_combat.randi_range(unit.luz_drop_min, maxi(unit.luz_drop_min, unit.luz_drop_max)))
