class_name LuzPickups
extends Node3D
## Retalhos on the ground ("luz" in the code and the data). A toy defeated inside the light becomes
## a friend and leaves one part; outside it comes apart and leaves twice as much. They stay where
## they fell: only the ones near the sock fly to it (or are brought by the allies that fetch). At
## the end of a wave the piggy bank sweeps the rest and hands over only a share of it.
## They jump out of the enemy and bounce once: only looks, the place where they can be picked up is
## the one where they land.
## Pooled: fixed arrays and one MultiMesh for every shape (one draw call), nothing allocated
## during gameplay.

enum Shape { SQUARE, BOW, ROLL }

const FLOATS_PER_INSTANCE: int = 20
const HEIGHT: float = 0.35
## How far a scrap turns to the side: its drawing stays on its feet.
const TURN: float = 0.45
## The jump out of the enemy, then one bounce: when each one ends and how high it goes.
const JUMP_SECONDS: float = 0.42
const LAND_SECONDS: float = 0.68
const JUMP_HEIGHT: float = 1.15
const BOUNCE_HEIGHT: float = 0.34
## Height of a piece carried by an ally.
const CARRY_HEIGHT: float = 1.25
const SHADER: Shader = preload("res://assets/shaders/scrap.gdshader")
const DRAWINGS: String = "res://assets/textures/scraps.png"

@export var config: LuzPickupConfig

var crowd: CrowdManager
var guardian: Guardian
## Allies that fetch (StatModifierData.GATHERERS).
var gatherers: ScrapGatherers = ScrapGatherers.new()
## This run (tests, run log).
var collected_total: int = 0
var dropped_total: int = 0
## Collected since the last sweep, and what the last sweep found, handed over and kept.
var collected_wave: int = 0
var swept_found: int = 0
var swept_given: int = 0

var _active: PackedByteArray
var _flying: PackedByteArray
## Comes to the sock from anywhere (rain of a boss).
var _called: PackedByteArray
## The ally that carries it, or -1.
var _carrier: PackedInt32Array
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
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh
var _material: ShaderMaterial
var _still: bool = false


func _ready() -> void:
	if config == null:
		config = LuzPickupConfig.new()
	var n: int = config.most
	_active = PackedByteArray()
	_active.resize(n)
	_active.fill(0)
	_flying = _active.duplicate()
	_called = _active.duplicate()
	_reset = _active.duplicate()
	_carrier = PackedInt32Array()
	_carrier.resize(n)
	_carrier.fill(-1)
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
	_setup_drawing(n)
	gatherers.setup(self)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.elite_defeated.connect(_on_elite_defeated)


func _setup_drawing(n: int) -> void:
	_buffer = PackedFloat32Array()
	_buffer.resize(n * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter(&"drawings", load(DRAWINGS) as Texture2D)
	# Over the ground, under every effect and every mark of an attack.
	_material.render_priority = 1
	var mesh: ArrayMesh = ScrapCard.build(config.size)
	mesh.surface_set_material(0, _material)
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.use_custom_data = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = n
	_multimesh.visible_instance_count = 0
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 6.0, 80.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Scraps"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## Fewer effects (an option): they lie still.
func _follow_option() -> void:
	if _still != Settings.reduced_shake:
		_still = Settings.reduced_shake
		_material.set_shader_parameter(&"sway", 0.0 if _still else 1.0)


## What a scrap of this value looks like.
func shape_for(value: int) -> Shape:
	if value >= config.roll_from:
		return Shape.ROLL
	return Shape.BOW if value >= config.bow_from else Shape.SQUARE


## A piece that received more than its shape needs is bigger.
func size_for(value: int) -> float:
	var usual: int = config.roll_from if value >= config.roll_from else (config.bow_from if value >= config.bow_from else 1)
	return minf(1.0 + float(value - usual) * config.grow_per_value, config.grow_most)


## Drops one piece worth [param value] near [param at] ([param radius] = how far it may land).
## With the ground full, the nearest piece receives it: no Retalho is ever lost.
func drop(at: Vector3, value: int, radius: float = -1.0, called: bool = false) -> void:
	if value <= 0:
		return
	dropped_total += value
	var angle: float = GameState.rng_pickups.randf() * TAU
	var away: float = GameState.rng_pickups.randf() * (radius if radius >= 0.0 else config.scatter_radius)
	var landing: Vector3 = Vector3(at.x + cos(angle) * away, HEIGHT, at.z + sin(angle) * away)
	if _free_count == 0:
		_add_to_nearest(landing, value)
		return
	_free_count -= 1
	var k: int = _free[_free_count]
	_active[k] = 1
	_flying[k] = 0
	_called[k] = 1 if called else 0
	_carrier[k] = -1
	_reset[k] = 1
	_value[k] = value
	_position[k] = landing
	_from[k] = Vector3(at.x - landing.x, 0.0, at.z - landing.z)
	_age[k] = LAND_SECONDS if Settings.reduced_shake else 0.0
	_write_one(k)
	_active_count += 1
	_high = maxi(_high, k + 1)
	_dirty = true


func _add_to_nearest(at: Vector3, value: int) -> void:
	var best: int = -1
	var best_d2: float = INF
	for k: int in _high:
		if _active[k] == 0:
			continue
		var dx: float = _position[k].x - at.x
		var dz: float = _position[k].z - at.z
		var d2: float = dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best = k
	if best < 0:
		return
	_value[best] += value
	_write_one(best)
	_dirty = true


## A boss fell: its Retalhos jump out and come to the sock by themselves.
func rain(at: Vector3) -> void:
	for k: int in config.boss_pieces:
		drop(at, config.boss_piece_value, config.boss_rain_radius, true)


func active_count() -> int:
	return _active_count


## Worth of everything on the ground.
func value_on_ground() -> int:
	var total: int = 0
	for k: int in _high:
		if _active[k] != 0:
			total += _value[k]
	return total


## Current magnet radius (finds such as the Lupa raise it).
func magnet_radius() -> float:
	return config.magnet_radius * GameState.stats.multiplier(StatModifierData.Stat.MAGNET_RADIUS)


## End of the wave: the piggy bank sweeps the ground, hands over a share and keeps the rest. What
## was already on its way to the sock arrives whole. Returns what the player received.
func sweep() -> int:
	var arriving: int = 0
	swept_found = 0
	for k: int in _high:
		if _active[k] == 0:
			continue
		if _flying[k] != 0 or _called[k] != 0 or _carrier[k] >= 0:
			arriving += _value[k]
		else:
			swept_found += _value[k]
		_release(k)
	gatherers.stop()
	swept_given = floori(float(swept_found) * swept_share())
	_collect(arriving + swept_given)
	_write_buffer()
	return arriving + swept_given


## Share of the ground that is handed over (the find Vassourinha raises it).
func swept_share() -> float:
	return clampf(config.swept_share + GameState.stats.value(StatModifierData.Stat.SWEEP_SHARE), 0.0, 1.0)


## A new wave: what was collected in it starts from zero.
func start_wave() -> void:
	collected_wave = 0
	swept_found = 0
	swept_given = 0


func _physics_process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	step(delta)
	PerfProbe.finish(PerfProbe.Slot.LUZ, tp)


## One tick: allies that fetch, magnet, flight, collection, render buffer. Public so tests can
## drive it.
func step(delta: float) -> void:
	_follow_option()
	if guardian != null:
		gatherers.step(crowd, roundi(GameState.stats.value(StatModifierData.Stat.GATHERERS)))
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
			if _flying[k] == 0 and (d2 <= m2 or (_called[k] != 0 and _age[k] >= LAND_SECONDS)):
				_flying[k] = 1
				_carrier[k] = -1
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


## The nearest piece to [param at] that lies still and that nobody fetches, or -1.
func nearest_free(at: Vector3, taken: PackedInt32Array) -> int:
	var best: int = -1
	var best_d2: float = INF
	for k: int in _high:
		if _active[k] == 0 or _flying[k] != 0 or _carrier[k] >= 0 or _age[k] < LAND_SECONDS or taken.has(k):
			continue
		var d2: float = Vector2(_position[k].x - at.x, _position[k].z - at.z).length_squared()
		if d2 < best_d2:
			best_d2 = d2
			best = k
	return best


func is_waiting(k: int) -> bool:
	return k >= 0 and k < _high and _active[k] != 0 and _flying[k] == 0


## Pieces are numbered below this (see is_waiting).
func slot_count() -> int:
	return _high


func value_of(k: int) -> int:
	return _value[k]


func place_of(k: int) -> Vector3:
	return _position[k]


func carrier_of(k: int) -> int:
	return _carrier[k]


## An ally picks a piece up, walks with it, or lets it fall where it is ([param ally] < 0).
func carry(k: int, ally: int, at: Vector3) -> void:
	_carrier[k] = ally
	_position[k] = Vector3(at.x, CARRY_HEIGHT if ally >= 0 else HEIGHT, at.z)
	_write_one(k)
	_dirty = true


func _collect(amount: int) -> void:
	if amount <= 0:
		return
	collected_total += amount
	collected_wave += amount
	GameState.add_luz(amount)


func _release(k: int) -> void:
	_active[k] = 0
	_flying[k] = 0
	_called[k] = 0
	_carrier[k] = -1
	_active_count -= 1
	_write_one(k)
	_free[_free_count] = k
	_free_count += 1
	_dirty = true


## The scrap [param k] in the buffer (scale 0 = gone).
func _write_one(k: int) -> void:
	var o: int = k * FLOATS_PER_INSTANCE
	var sc: float = size_for(_value[k]) if _active[k] != 0 else 0.0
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
	_buffer[o] = cos(turn) * sc
	_buffer[o + 1] = -sin(turn) * sc
	_buffer[o + 3] = p.x
	_buffer[o + 4] = sin(turn) * sc
	_buffer[o + 5] = cos(turn) * sc
	_buffer[o + 7] = p.y
	_buffer[o + 10] = sc
	_buffer[o + 11] = p.z
	_buffer[o + 12] = cloth.r
	_buffer[o + 13] = cloth.g
	_buffer[o + 14] = cloth.b
	_buffer[o + 15] = 1.0
	_buffer[o + 16] = float(shape_for(_value[k]))
	_buffer[o + 17] = float(k)


static func _arc(t: float) -> float:
	return 4.0 * t * (1.0 - t)


func _write_buffer() -> void:
	_multimesh.buffer = _buffer
	_multimesh.visible_instance_count = _high
	_dirty = false
	if _active_count == 0:
		_high = 0
	for k: int in _high:
		if _reset[k] != 0:
			_reset[k] = 0
			_multimesh.reset_instance_physics_interpolation(k)


func _on_enemy_killed(unit_type: StringName, at: Vector3, inside_aura: bool) -> void:
	if crowd == null or crowd.dying_elite:
		return
	var type_index: int = crowd.type_index_of(unit_type)
	if type_index >= 0:
		drop(at, crowd.unit_types[type_index].scraps * (config.inside_times if inside_aura else config.outside_times))


func _on_elite_defeated(_unit_type: StringName, at: Vector3) -> void:
	drop(at, config.elite_roll)
