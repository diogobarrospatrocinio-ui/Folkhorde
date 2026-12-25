class_name LuzPickups
extends Node3D
## Retalhos on the ground ("luz" in the code and the data; design section 9): small squares of
## cloth, bows for the ones worth more and rolls of cloth for the best (ScrapMeshes). Enemies
## killed outside the Aura de Luz drop luz_drop_min..luz_drop_max pickups; pickups within the
## magnet radius of the Guardian fly to it and are collected. At the end of a wave everything
## left is collected at once. They jump out of the enemy and bounce once: only looks, the place
## where they can be picked up is the one where they land.
## Pooled: fixed arrays and one MultiMesh per shape, nothing allocated during gameplay.

const FLOATS_PER_INSTANCE: int = 16
const HEIGHT: float = 0.35
## How far a scrap turns to the side: its drawing stays on its feet.
const TURN: float = 0.45
## The jump out of the enemy, then one bounce: when each one ends and how high it goes.
const JUMP_SECONDS: float = 0.42
const LAND_SECONDS: float = 0.68
const JUMP_HEIGHT: float = 1.15
const BOUNCE_HEIGHT: float = 0.34
const SHADER: Shader = preload("res://assets/shaders/scrap.gdshader")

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
## Seconds since it fell (LAND_SECONDS = it rests) and from where, seen from where it lands.
var _age: PackedFloat32Array
var _from: PackedVector3Array
## One buffer and one MultiMesh per shape; a scrap keeps its index in all of them.
var _buffers: Array[PackedFloat32Array] = []
var _multimeshes: Array[MultiMesh] = []
var _shape_used: PackedByteArray
var _material: ShaderMaterial
var _still: bool = false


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
	_age = PackedFloat32Array()
	_age.resize(n)
	_age.fill(LAND_SECONDS)
	_from = _position.duplicate()
	_shape_used = PackedByteArray()
	_shape_used.resize(ScrapMeshes.Shape.size())
	_shape_used.fill(0)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	# Over the ground, under every effect and every mark of an attack.
	_material.render_priority = 1
	for shape: int in ScrapMeshes.Shape.size():
		_add_shape(shape as ScrapMeshes.Shape, n)
	EventBus.enemy_killed.connect(_on_enemy_killed)


func _add_shape(shape: ScrapMeshes.Shape, n: int) -> void:
	var buffer: PackedFloat32Array = PackedFloat32Array()
	buffer.resize(n * FLOATS_PER_INSTANCE)
	buffer.fill(0.0)
	_buffers.append(buffer)
	var mesh: ArrayMesh = ScrapMeshes.build(shape, config.size)
	mesh.surface_set_material(0, _material)
	var multimesh: MultiMesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = n
	multimesh.visible_instance_count = 0
	multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 6.0, 80.0))
	multimesh.buffer = buffer
	_multimeshes.append(multimesh)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Scraps%d" % shape
	instance.multimesh = multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## Fewer effects (an option): they lie still.
func _follow_option() -> void:
	if _still != Settings.reduced_shake:
		_still = Settings.reduced_shake
		_material.set_shader_parameter(&"sway", 0.0 if _still else 1.0)


## What a scrap of this value looks like.
func shape_for(value: int) -> ScrapMeshes.Shape:
	if value >= config.roll_from:
		return ScrapMeshes.Shape.ROLL
	return ScrapMeshes.Shape.BOW if value >= config.bow_from else ScrapMeshes.Shape.SQUARE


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
		_from[k] = Vector3(at.x - _position[k].x, 0.0, at.z - _position[k].z)
		_age[k] = LAND_SECONDS if Settings.reduced_shake else 0.0
		_write_one(k)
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
	_follow_option()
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
			if _age[k] < LAND_SECONDS:
				_age[k] = minf(_age[k] + delta, LAND_SECONDS)
				_write_one(k)
				_dirty = true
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
			_write_one(k)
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
	_write_one(k)
	_free[_free_count] = k
	_free_count += 1
	_dirty = true


## The scrap [param k] in the buffer of its shape (scale 0 = gone).
func _write_one(k: int) -> void:
	var shape: int = shape_for(_value[k])
	_shape_used[shape] = 1
	var o: int = k * FLOATS_PER_INSTANCE
	var sc: float = 1.0 if _active[k] != 0 else 0.0
	var age: float = _age[k]
	var p: Vector3 = _position[k]
	if age < LAND_SECONDS:
		p += _from[k] * (1.0 - minf(age / JUMP_SECONDS, 1.0))
		if age < JUMP_SECONDS:
			p.y += JUMP_HEIGHT * _arc(age / JUMP_SECONDS)
		else:
			p.y += BOUNCE_HEIGHT * _arc((age - JUMP_SECONDS) / (LAND_SECONDS - JUMP_SECONDS))
	# Each scrap lies in its own way (the place in the pool decides, nothing is drawn).
	var turn: float = sin(float(k) * 2.4) * TURN
	var cloth: Color = config.cloths[k % config.cloths.size()]
	var buffer: PackedFloat32Array = _buffers[shape]
	_buffers[shape] = PackedFloat32Array()
	buffer[o] = cos(turn) * sc
	buffer[o + 1] = -sin(turn) * sc
	buffer[o + 3] = p.x
	buffer[o + 4] = sin(turn) * sc
	buffer[o + 5] = cos(turn) * sc
	buffer[o + 7] = p.y
	buffer[o + 10] = sc
	buffer[o + 11] = p.z
	buffer[o + 12] = cloth.r
	buffer[o + 13] = cloth.g
	buffer[o + 14] = cloth.b
	buffer[o + 15] = 1.0
	_buffers[shape] = buffer


static func _arc(t: float) -> float:
	return 4.0 * t * (1.0 - t)


func _write_buffer() -> void:
	for shape: int in _multimeshes.size():
		if _shape_used[shape] != 0:
			_multimeshes[shape].buffer = _buffers[shape]
			_multimeshes[shape].visible_instance_count = _high
	_dirty = false
	if _active_count == 0:
		_high = 0
	for k: int in _high:
		if _reset[k] != 0:
			_reset[k] = 0
			_multimeshes[shape_for(_value[k])].reset_instance_physics_interpolation(k)


func _on_enemy_killed(unit_type: StringName, at: Vector3, inside_aura: bool) -> void:
	if inside_aura or crowd == null:
		return
	var type_index: int = crowd.type_index_of(unit_type)
	if type_index < 0:
		return
	var unit: UnitData = crowd.unit_types[type_index]
	drop(at, GameState.rng_combat.randi_range(unit.luz_drop_min, maxi(unit.luz_drop_min, unit.luz_drop_max)))
