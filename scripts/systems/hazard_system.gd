class_name HazardSystem
extends Node3D
## Attacks marked on the ground (HazardData): fixed arrays and one MultiMesh, like every
## pooled effect. A mark is shown for at least HazardData.MIN_WARNING seconds, then the blow
## lands on whoever stands in it. The horde never blocks it and killing its owner does not
## cancel it: only walking away avoids it. Used by common units, elites, wave events and bosses.

const FLOATS_PER_INSTANCE: int = 20
const SHADER: Shader = preload("res://assets/shaders/hazard.gdshader")
const HEIGHT: float = 0.06
## The mark stays this long after the blow, as a flash.
const FLASH_SECONDS: float = 0.22
## How far around its front the running blow of a line hits.
const SWEEP_REACH: float = 0.9
## The Guardian is only caught when this part of its body is inside (0 = its centre): a graze
## at the border does not count, so a mark is never bigger than it looks.
const BODY_INSIDE: float = 0.35
const GOLDEN: float = 0.6180339887
## A boss shows its circle on every tick: older than this, the Guardian is out of it.
const BOSS_CIRCLE_MEMORY: float = 0.05

@export_range(8, 512, 1) var pool_size: int = 96

## The Guardian left an attack at the last instant (only while dodge_window > 0), with the place
## that it left.
signal perfect_dodge(at: Vector3)

var crowd: CrowdManager
var guardian: Guardian
var ground_effects: GroundEffects
var particles: ParticlePool
## Multiplies the damage to the Guardian (WaveData.mark_power of the running wave).
var wave_power: float = 1.0
## Totals (tests, run log, robots).
var marked_total: int = 0
var guardian_hits_total: int = 0
## Marks that covered the Guardian at some point and did not hit it.
var dodged_total: int = 0

## Leaving a mark in its last moments is a dodge: this long before the blow (0 = off).
var dodge_window: float = 0.0
## The baby sock sees that moment: the mark turns golden and a ring closes on its border.
var shows_gold: bool = false
## The first mark that falls on the Guardian gives this much more time (the first run of the baby
## sock); then it goes back to 0.
var first_mark_extra: float = 0.0
signal first_mark()

var _clock: float = 0.0
## Seconds left to leave each open mark (0 = not open), and the last place inside it.
var _open_left: PackedFloat32Array
var _left_from: PackedVector3Array
var _open_now: float = INF
## The mark of a boss: x, z, radius or half width, length; its direction (zero = a circle).
var _boss_mark: Vector4 = Vector4.ZERO
var _boss_line: Vector2 = Vector2.ZERO
var _boss_left: float = 0.0
var _boss_seen_at: float = -INF
var _boss_from: Vector3 = Vector3.ZERO
var _judged: PackedByteArray
var _boss_inside_at: float = -INF
# --- Pool arrays (index = mark) ---
var _data: Array[HazardData] = []
var _at: PackedVector3Array
var _dir: PackedVector2Array
var _radius: PackedFloat32Array
var _length: PackedFloat32Array
var _born: PackedFloat32Array
var _lands: PackedFloat32Array
var _power: PackedFloat32Array
var _owner: PackedInt32Array
var _serial: PackedInt32Array
var _struck: PackedByteArray
var _covered: PackedByteArray
var _jumped: PackedByteArray
var _active: PackedInt32Array
var _active_count: int = 0
var _free: PackedInt32Array
var _free_count: int = 0

var _found: PackedInt32Array = PackedInt32Array()
var _buffer: PackedFloat32Array
var _dirty: bool = false
var _multimesh: MultiMesh
var _material: ShaderMaterial


func _ready() -> void:
	# After the crowd (10) and the ground zones (11).
	process_physics_priority = 12
	var n: int = pool_size
	_data.resize(n)
	_at.resize(n)
	_dir.resize(n)
	_radius.resize(n)
	_length.resize(n)
	_born.resize(n)
	_lands.resize(n)
	_power.resize(n)
	_owner.resize(n)
	_serial.resize(n)
	_struck.resize(n)
	_covered.resize(n)
	_open_left.resize(n)
	_left_from.resize(n)
	_judged.resize(n)
	_jumped.resize(n)
	_active.resize(n)
	_free.resize(n)
	for k: int in n:
		_free[k] = n - 1 - k
	_free_count = n
	_buffer.resize((n + 1) * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	# Over the units: a mark under a big horde must still be read.
	_material.render_priority = 5
	var mesh: PlaneMesh = PlaneMesh.new()
	mesh.size = Vector2(2.0, 2.0)
	mesh.material = _material
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.use_custom_data = true
	_multimesh.mesh = mesh
	# One more place: the golden border of the mark of a boss.
	_multimesh.instance_count = n + 1
	_multimesh.custom_aabb = AABB(Vector3(-60.0, -2.0, -60.0), Vector3(120.0, 8.0, 120.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Marks"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(instance)


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, zones: GroundEffects = null, dust: ParticlePool = null) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	ground_effects = zones
	particles = dust
	if crowd != null:
		crowd.hazards = self
		if _found.size() != crowd.unit_capacity():
			_found.resize(crowd.unit_capacity())


## Part of a line that is inside the arena: distances (start, end) from [param from] along
## [param direction]; start > end when the line misses it.
static func clip_line(from: Vector2, direction: Vector2, length: float, limit: float) -> Vector2:
	var start: float = 0.0
	var end: float = length
	for axis: int in 2:
		if absf(direction[axis]) < 0.0001:
			if absf(from[axis]) > limit:
				return Vector2(1.0, 0.0)
			continue
		var a: float = (-limit - from[axis]) / direction[axis]
		var b: float = (limit - from[axis]) / direction[axis]
		start = maxf(start, minf(a, b))
		end = minf(end, maxf(a, b))
	return Vector2(start, end)


## Marks an attack. CIRCLE: around [param at]. LINE: from [param at] along [param direction].
## [param owner] is the unit that makes it (it aims, then rushes or jumps) or -1.
## [param delay] is added to the warning time (volleys), [param power] multiplies the damage,
## [param size] the radius, and [param length] replaces the line's length when above 0.
## Returns the mark, or -1 with the pool full.
func mark(data: HazardData, at: Vector3, direction: Vector2 = Vector2.ZERO, owner_unit: int = -1, delay: float = 0.0, power: float = 1.0, size: float = 1.0, length: float = 0.0) -> int:
	if data == null or _free_count == 0:
		return -1
	_free_count -= 1
	var z: int = _free[_free_count]
	_active[_active_count] = z
	_active_count += 1
	_data[z] = data
	_at[z] = Vector3(at.x, 0.0, at.z)
	_dir[z] = direction.normalized() if direction.length_squared() > 0.0001 else Vector2(0.0, 1.0)
	_radius[z] = data.radius * size
	_length[z] = length if length > 0.0 else data.length
	_born[z] = _clock
	_lands[z] = _clock + data.warning() + maxf(delay, 0.0)
	if first_mark_extra > 0.0 and guardian != null and data.guardian_damage > 0.0 and _covers(z, guardian.global_position, 0.0):
		_lands[z] += first_mark_extra
		first_mark_extra = 0.0
		first_mark.emit()
	_power[z] = power
	_owner[z] = owner_unit
	_struck[z] = 0
	_covered[z] = 0
	_open_left[z] = 0.0
	_judged[z] = 0
	_jumped[z] = 0
	marked_total += 1
	_serial[z] = marked_total
	if owner_unit >= 0 and crowd != null:
		crowd.begin_aim(owner_unit, _lands[z] - _clock, _dir[z] if data.shape == HazardData.Shape.LINE else Vector2(at.x, at.z) - _ground(crowd.get_unit_position(owner_unit)))
	_write(z)
	AudioManager.play_sfx(data.warning_sfx)
	return z


func active_count() -> int:
	return _active_count


## Removes every mark (end of a wave, sunrise).
func clear() -> void:
	while _active_count > 0:
		_remove(_active_count - 1)


## Removes the marks of one attack (its boss was defeated).
func clear_of(data: HazardData) -> void:
	for k: int in range(_active_count - 1, -1, -1):
		if _data[_active[k]] == data:
			_remove(k)


## True while [param at] is inside a mark whose blow is still to come (a boss circle counts for
## the Guardian).
func is_marked(at: Vector3) -> bool:
	for k: int in _active_count:
		var z: int = _active[k]
		if _struck[z] == 0 and _clock < _ends(z, _data[z]) and _covers(z, at, 0.0):
			return true
	return _clock - _boss_inside_at <= BOSS_CIRCLE_MEMORY


## Seconds until the first blow that covers [param at] (with [param margin] metres to spare)
## lands; INF when the place is safe. Marks younger than [param seen_for] seconds are ignored
## (reaction time of the test robot), and the share [param missed] of the
## marks is never seen. For the robot and for tests.
func danger_at(at: Vector3, margin: float = 0.0, seen_for: float = 0.0, missed: float = 0.0) -> float:
	var soonest: float = INF
	for k: int in _active_count:
		var z: int = _active[k]
		if _struck[z] == 0 and _clock - _born[z] >= seen_for and (missed <= 0.0 or fposmod(float(_serial[z]) * GOLDEN, 1.0) >= missed) and _covers(z, at, margin):
			var left: float = _lands[z] - _clock
			if _data[z].shape == HazardData.Shape.LINE and _data[z].sweep_speed > 0.0:
				left += maxf(_along(z, at), 0.0) / _data[z].sweep_speed
			if left > -0.1:
				soonest = minf(soonest, maxf(left, 0.0))
	return soonest


## Tempo Parado: the marks stay where they are, still to be seen, and no blow lands.
var frozen: bool = false


func _physics_process(delta: float) -> void:
	if not frozen:
		step(delta)


## One tick. Public so tests can drive it.
func step(delta: float) -> void:
	_clock += delta
	_open_now = INF
	if _boss_left > 0.0:
		if _clock - _boss_seen_at > BOSS_CIRCLE_MEMORY:
			_boss_left = 0.0
		_notice(_boss_left)
	var k: int = _active_count - 1
	while k >= 0:
		var z: int = _active[k]
		var data: HazardData = _data[z]
		if guardian != null and _covered[z] == 0 and _clock < _lands[z] and _covers(z, guardian.global_position, 0.0):
			_covered[z] = 1
		_move_owner(z, data)
		if dodge_window > 0.0 and guardian != null:
			_watch(z, data)
		if _clock >= _lands[z] and _tick_blow(z, data, delta):
			if _clock >= _ends(z, data) + FLASH_SECONDS:
				_remove(k)
		k = mini(k, _active_count) - 1


## The last-instant dodge. The dodge window and the gold are one thing: while the blow is at most
## dodge_window away from the Guardian the mark is open, and whoever walks out of an open mark has
## dodged, always.
func _watch(z: int, data: HazardData) -> void:
	if _judged[z] != 0 or data.guardian_damage <= 0.0:
		return
	var here: Vector3 = guardian.global_position
	if _covers(z, here, 0.0):
		var left: float = _blow_in(z, here)
		_open_left[z] = left if left > 0.0 and left <= dodge_window else 0.0
		_left_from[z] = here
		_notice(_open_left[z])
	elif _open_left[z] > 0.0:
		_open_left[z] = 0.0
		_judged[z] = 1
		perfect_dodge.emit(_left_from[z])


## Seconds until the blow of a mark reaches a place inside it.
func _blow_in(z: int, at: Vector3) -> float:
	var left: float = _lands[z] - _clock
	var speed: float = _data[z].sweep_speed
	if _data[z].shape == HazardData.Shape.LINE and speed > 0.0:
		left += maxf(_along(z, at) - SWEEP_REACH, 0.0) / speed
	return left


func _notice(left: float) -> void:
	if left > 0.0:
		_open_now = minf(_open_now, left)


## Seconds left to leave the open mark that hits first; INF = none is open.
func open_for() -> float:
	return _open_now


## The circle a boss shows before its own blow, on every tick (Boss.update_telegraph), with
## [param left] seconds until the blow.
func watch_boss_circle(at: Vector3, radius: float, left: float) -> void:
	_boss_mark = Vector4(at.x, at.z, radius, 0.0)
	_boss_line = Vector2.ZERO
	_watch_boss(Vector2(guardian.global_position.x - at.x, guardian.global_position.z - at.z).length() <= boss_reach(radius) if guardian != null else false, left)


## The strip of a boss, from [param from] along [param along] (as long as the strip).
func watch_boss_line(from: Vector3, along: Vector2, half_width: float, left: float) -> void:
	_boss_mark = Vector4(from.x, from.z, half_width, along.length())
	_boss_line = along.normalized()
	if guardian == null:
		return
	var d: Vector2 = Vector2(guardian.global_position.x - from.x, guardian.global_position.z - from.z)
	var ahead: float = d.dot(_boss_line)
	_watch_boss(ahead >= 0.0 and ahead <= _boss_mark.w and absf(d.cross(_boss_line)) <= boss_reach(half_width), left)


## How far from the middle of the circle of a boss the Guardian is caught: like in any other
## mark, a graze at the border does not count.
func boss_reach(radius: float) -> float:
	return radius + (guardian.data.body_radius * BODY_INSIDE if guardian != null else 0.0)


func _watch_boss(inside: bool, left: float) -> void:
	if inside:
		_boss_inside_at = _clock
		_boss_from = guardian.global_position
		_boss_left = left if left > 0.0 and left <= dodge_window else 0.0
		_boss_seen_at = _clock
	elif _boss_left > 0.0 and dodge_window > 0.0:
		_boss_left = 0.0
		perfect_dodge.emit(_boss_from)


## The blow of the boss landed (Boss.area_hit).
func boss_blow_landed() -> void:
	_boss_left = 0.0
	_boss_inside_at = -INF


func _process(_delta: float) -> void:
	# The progress is written on every frame (a few marks at most): the custom data are half
	# floats, too coarse to hold a clock late in a run.
	for k: int in _active_count:
		var z: int = _active[k]
		var o: int = z * FLOATS_PER_INSTANCE
		_buffer[o + 16] = clampf((_clock - _born[z]) / maxf(_lands[z] - _born[z], 0.001), 0.0, 1.0)
		# Below zero = golden: the part of the last moment that is still left.
		_buffer[o + 17] = maxf(_clock - _lands[z], 0.0) if _open_left[z] <= 0.0 or not shows_gold else -clampf(_open_left[z] / maxf(dodge_window, 0.01), 0.02, 1.0)
	_write_boss_gold()
	if _dirty or _active_count > 0:
		_dirty = false
		_multimesh.buffer = _buffer


## The mark of a boss turns golden in the same way, drawn over its own circle.
func _write_boss_gold() -> void:
	var o: int = pool_size * FLOATS_PER_INSTANCE
	if _boss_left <= 0.0 or not shows_gold:
		if _buffer[o + 5] != 0.0:
			for n: int in 12:
				_buffer[o + n] = 0.0
			_dirty = true
		return
	var circle: bool = _boss_line == Vector2.ZERO
	var at: Vector3 = Vector3(_boss_mark.x, 0.0, _boss_mark.y)
	_place(o, 15, circle, at, _boss_line, _boss_mark.z, _boss_mark.z if circle else _boss_mark.w * 0.5)
	_buffer[o + 15] = 0.0
	_buffer[o + 16] = 1.0
	_buffer[o + 17] = -clampf(_boss_left / maxf(dodge_window, 0.01), 0.02, 1.0)
	_dirty = true


## Time when the blow is over (a sweep takes a while).
func _ends(z: int, data: HazardData) -> float:
	if data.shape == HazardData.Shape.LINE and data.sweep_speed > 0.0:
		return _lands[z] + _length[z] / data.sweep_speed
	return _lands[z]


## The enemy that made the mark goes with it: runs along the line when the blow starts, or
## jumps so that it lands with it. Nothing happens if it fell or was converted meanwhile.
func _move_owner(z: int, data: HazardData) -> void:
	if _jumped[z] != 0 or _owner[z] < 0 or crowd == null:
		return
	var unit: int = _owner[z]
	if data.owner_move == HazardData.OwnerMove.LEAP:
		if _clock < _lands[z] - data.leap_seconds:
			return
		_jumped[z] = 1
		if crowd.is_aiming(unit):
			var to: Vector2 = _ground(_at[z]) - _ground(crowd.get_unit_position(unit))
			crowd.start_rush(unit, to, to.length(), to.length() / data.leap_seconds, data.leap_height)
	elif _clock >= _lands[z]:
		_jumped[z] = 1
		if data.owner_move == HazardData.OwnerMove.RUSH and crowd.is_aiming(unit):
			crowd.start_rush(unit, _dir[z], _length[z], maxf(data.sweep_speed, 12.0), 0.0)


## Lands the blow; a sweep is checked on every tick until its front reaches the end. Returns
## true once it is over.
func _tick_blow(z: int, data: HazardData, delta: float) -> bool:
	var sweeping: bool = data.shape == HazardData.Shape.LINE and data.sweep_speed > 0.0
	if _clock - delta < _lands[z]:
		_hit_allies(z, data)
		AudioManager.play_sfx(data.impact_sfx)
		if data.shape == HazardData.Shape.CIRCLE and data.aftermath != null and ground_effects != null:
			ground_effects.spawn(data.aftermath, _at[z], CrowdManager.TEAM_ENEMY, 1.0, _radius[z] / maxf(data.aftermath.radius, 0.01))
	var over: bool = not sweeping or _clock >= _ends(z, data)
	if _struck[z] == 0 and guardian != null and _covers(z, guardian.global_position, 0.0):
		var caught: bool = true
		if sweeping:
			var front: float = (_clock - _lands[z]) * data.sweep_speed
			caught = absf(_along(z, guardian.global_position) - front) <= SWEEP_REACH + data.sweep_speed * delta
		elif _clock - delta >= _lands[z]:
			# The blow is instantaneous: walking into the flash is harmless.
			caught = false
		if caught:
			_struck[z] = 1
			_covered[z] = 0
			if data.guardian_damage > 0.0:
				guardian_hits_total += 1
				guardian.take_damage(data.damage_in_wave(GameState.wave) * _power[z] * wave_power, data.id)
				EventBus.strong_hit.emit(guardian.global_position, 0.8)
	if over and _struck[z] == 0:
		_struck[z] = 1
		if _covered[z] != 0:
			_covered[z] = 0
			dodged_total += 1
	return over


func _hit_allies(z: int, data: HazardData) -> void:
	if crowd == null or data.ally_damage <= 0.0 or data.max_allies_hit <= 0:
		return
	var center: Vector3 = _at[z]
	var reach: float = _radius[z]
	if data.shape == HazardData.Shape.LINE:
		var half: float = _length[z] * 0.5
		center += Vector3(_dir[z].x, 0.0, _dir[z].y) * half
		reach = sqrt(half * half + reach * reach)
	var count: int = crowd.get_units_in_radius(center, reach, CrowdManager.TEAM_ALLY, _found)
	var hit: int = 0
	for n: int in count:
		var j: int = _found[n]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ALLY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		if not _covers(z, p, 0.0):
			continue
		if data.knockback > 0.0 and data.shape == HazardData.Shape.CIRCLE:
			crowd.push_unit(j, center, data.knockback)
		crowd.damage_unit(j, data.ally_damage * _power[z], CrowdManager.TEAM_ENEMY)
		hit += 1
		if hit >= data.max_allies_hit:
			return


## True if the point is inside the mark, grown by [param margin] metres.
func _covers(z: int, at: Vector3, margin: float) -> bool:
	var reach: float = _radius[z] + margin
	if margin <= 0.0 and guardian != null:
		reach += guardian.data.body_radius * BODY_INSIDE
	var d: Vector2 = Vector2(at.x - _at[z].x, at.z - _at[z].z)
	if _data[z].shape == HazardData.Shape.CIRCLE:
		return d.length_squared() <= reach * reach
	var along: float = d.dot(_dir[z])
	return along >= -margin and along <= _length[z] + margin and absf(d.cross(_dir[z])) <= reach


func _along(z: int, at: Vector3) -> float:
	return Vector2(at.x - _at[z].x, at.z - _at[z].z).dot(_dir[z])


func _ground(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func _write(z: int) -> void:
	var data: HazardData = _data[z]
	var o: int = z * FLOATS_PER_INSTANCE
	var circle: bool = data.shape == HazardData.Shape.CIRCLE
	var d: Vector2 = _dir[z]
	# The quad goes from -1 to 1: half sizes across (x) and along (z).
	_place(o, z, circle, _at[z], d, _radius[z], _radius[z] if circle else _length[z] * 0.5)
	_buffer[o + 12] = data.color.r
	_buffer[o + 13] = data.color.g
	_buffer[o + 14] = data.color.b
	_buffer[o + 15] = _ends(z, data) - _lands[z]
	_buffer[o + 16] = 0.0
	_buffer[o + 17] = 0.0
	_dirty = true


func _place(o: int, layer: int, circle: bool, at: Vector3, d: Vector2, across: float, along: float) -> void:
	if circle:
		d = Vector2(0.0, 1.0)
	var c: Vector3 = at if circle else at + Vector3(d.x, 0.0, d.y) * along
	_buffer[o + 0] = d.y * across
	_buffer[o + 1] = 0.0
	_buffer[o + 2] = d.x * along
	_buffer[o + 3] = c.x
	_buffer[o + 4] = 0.0
	_buffer[o + 5] = 1.0
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = HEIGHT + float(layer % 16) * 0.001
	_buffer[o + 8] = -d.x * across
	_buffer[o + 9] = 0.0
	_buffer[o + 10] = d.y * along
	_buffer[o + 11] = c.z
	_buffer[o + 18] = 0.0 if circle else 1.0
	_buffer[o + 19] = across if circle else along / maxf(across, 0.01)


func _remove(k: int) -> void:
	var z: int = _active[k]
	_active_count -= 1
	_active[k] = _active[_active_count]
	_free[_free_count] = z
	_free_count += 1
	_owner[z] = -1
	var o: int = z * FLOATS_PER_INSTANCE
	for n: int in 12:
		_buffer[o + n] = 0.0
	_dirty = true
