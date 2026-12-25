class_name ProjectileSystem
extends Node3D
## Pooled enemy projectiles (Morcego and boss shots), CLAUDE.md section 6: fixed arrays, one
## MultiMesh, nothing allocated during gameplay. A projectile flies straight at the point
## where the Guardian was when it was fired; the first ally it touches blocks it (and takes
## the damage), otherwise it hits the Guardian directly (no absorption: design 6.1).

const FLOATS_PER_INSTANCE: int = 16
const FLIGHT_HEIGHT: float = 1.0
const ALLY_BLOCK_RADIUS: float = 0.45
## Looks: a shot is drawn as a drop, long in the way it flies.
const STRETCH: float = 1.9
const SLIM: float = 0.85
## Shots sent back by the horn fly faster, for this long at least, in the colour of the horn.
const RETURN_SPEED: float = 1.8
const RETURN_SECONDS: float = 1.2
const RETURN_COLOR: Color = Color(1.0, 0.86, 0.25)

## Projectiles alive at most; when full the oldest slot is reused.
@export_range(8, 2048, 1) var pool_size: int = 160
@export_range(0.05, 2.0, 0.05, "suffix:m") var visual_size: float = 0.32

var crowd: CrowdManager
var guardian: Guardian
## Counters for tests and the run log.
## Tempo Parado: the shots hang in the air.
var frozen: bool = false
var fired_total: int = 0
var blocked_total: int = 0
var guardian_hits_total: int = 0
var returned_total: int = 0

var _active: PackedByteArray
var _position: PackedVector3Array
var _velocity: PackedVector3Array
var _damage: PackedFloat32Array
var _radius: PackedFloat32Array
var _time_left: PackedFloat32Array
var _reset: PackedByteArray
## Sent back by the horn, and the row of WeaponLedger it counts for.
var _ours: PackedByteArray
var _ours_ledger: PackedInt32Array
var _color: PackedColorArray
var _scale: PackedFloat32Array
var _next: int = 0
## Place of each projectile in the MultiMesh: the lowest free one, so only the first few
## instances are drawn (the hidden ones cost triangles too).
var _draw_slot: PackedInt32Array
var _slot_used: PackedByteArray
## Instances drawn: the highest used place + 1.
var _drawn: int = 0
var _active_count: int = 0
var _dirty: bool = false
var _buffer: PackedFloat32Array
var _multimesh: MultiMesh


func _ready() -> void:
	_active = PackedByteArray()
	_active.resize(pool_size)
	_draw_slot = PackedInt32Array()
	_draw_slot.resize(pool_size)
	_slot_used = PackedByteArray()
	_slot_used.resize(pool_size)
	_active.fill(0)
	_reset = _active.duplicate()
	_ours = _active.duplicate()
	_ours_ledger = PackedInt32Array()
	_ours_ledger.resize(pool_size)
	_position = PackedVector3Array()
	_position.resize(pool_size)
	_velocity = PackedVector3Array()
	_velocity.resize(pool_size)
	_damage = PackedFloat32Array()
	_damage.resize(pool_size)
	_radius = _damage.duplicate()
	_time_left = _damage.duplicate()
	_scale = _damage.duplicate()
	_color = PackedColorArray()
	_color.resize(pool_size)
	_buffer = PackedFloat32Array()
	_buffer.resize(pool_size * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mesh: ArrayMesh = _button_mesh(visual_size * 0.62)
	mesh.surface_set_material(0, material)
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = pool_size
	_multimesh.visible_instance_count = 0
	_multimesh.custom_aabb = AABB(Vector3(-40.0, -2.0, -40.0), Vector3(80.0, 8.0, 80.0))
	_multimesh.buffer = _buffer
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Projectiles"
	instance.multimesh = _multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## Fires one projectile from [param from] towards [param at].
func fire(from: Vector3, at: Vector3, attack: ProjectileAttackData, amount: float) -> void:
	if _active.is_empty():
		return
	var dir: Vector3 = Vector3(at.x - from.x, 0.0, at.z - from.z)
	if dir.length_squared() < 0.0001:
		return
	var k: int = _next
	_next = (_next + 1) % pool_size
	if _active[k] == 0:
		_active_count += 1
		var slot: int = _slot_used.find(0)
		_draw_slot[k] = slot
		_slot_used[slot] = 1
		_drawn = maxi(_drawn, slot + 1)
	_active[k] = 1
	_ours[k] = 0
	_reset[k] = 1
	_position[k] = Vector3(from.x, FLIGHT_HEIGHT, from.z)
	_velocity[k] = dir.normalized() * attack.speed
	_damage[k] = amount
	_radius[k] = attack.hit_radius
	_time_left[k] = attack.lifetime
	_color[k] = attack.color
	_scale[k] = attack.visual_scale
	_dirty = true
	fired_total += 1


func active_count() -> int:
	return _active_count


## Removes every projectile (end of a wave).
func clear() -> void:
	_active.fill(0)
	_active_count = 0
	_slot_used.fill(0)
	_dirty = true


## The shots within [param radius] of [param at] are gone (Puxão). Returns how many.
func clear_around(at: Vector3, radius: float) -> int:
	var gone: int = 0
	for i: int in _active.size():
		if _active[i] != 0 and Vector2(_position[i].x - at.x, _position[i].z - at.z).length() <= radius:
			_time_left[i] = 0.0
			gone += 1
	return gone


## The horn blows the shots of the enemies back: those within [param reach] of [param from] and
## inside the fan around [param direction] ([param least] = cosine of half its angle) turn around and
## hurt the enemies they touch for [param amount]. Returns how many.
func send_back(from: Vector3, direction: Vector2, least: float, reach: float, amount: float) -> int:
	var turned: int = 0
	for k: int in _active.size():
		if _active[k] == 0 or _ours[k] != 0:
			continue
		var to: Vector2 = Vector2(_position[k].x - from.x, _position[k].z - from.z)
		if to.length() > reach or (to.length_squared() > 0.6 and to.normalized().dot(direction) < least):
			continue
		var speed: float = _velocity[k].length() * RETURN_SPEED
		var back: Vector2 = to.normalized() if to.length_squared() > 0.01 else direction
		_velocity[k] = Vector3(back.x * speed, 0.0, back.y * speed)
		_ours[k] = 1
		_ours_ledger[k] = crowd.dealt_to if crowd != null else -1
		_damage[k] = amount
		_time_left[k] = maxf(_time_left[k], RETURN_SECONDS)
		_color[k] = RETURN_COLOR
		turned += 1
	returned_total += turned
	return turned


## A shot that was sent back hits the first enemy it touches. True = it ends here.
func _hit_enemy(k: int, p: Vector3) -> bool:
	var before: CrowdManager.Source = crowd.damage_source
	var ledger: int = crowd.dealt_to
	crowd.damage_source = CrowdManager.Source.WEAPON
	crowd.dealt_to = _ours_ledger[k]
	var hit: bool = false
	var enemy: int = crowd.get_nearest(p, CrowdManager.TEAM_ENEMY, _radius[k] + ALLY_BLOCK_RADIUS)
	if enemy >= 0:
		crowd.damage_unit(enemy, _damage[k], CrowdManager.TEAM_ALLY)
		hit = true
	elif crowd.damage_boss_at(p, _radius[k], _damage[k]):
		hit = true
	crowd.damage_source = before
	crowd.dealt_to = ledger
	return hit


func _physics_process(delta: float) -> void:
	var tp: int = PerfProbe.begin()
	if not frozen:
		step(delta)
	PerfProbe.finish(PerfProbe.Slot.PROJECTILES, tp)


## One tick: move, collide, write the render buffer. Public so tests can drive it.
func step(delta: float) -> void:
	if _active.is_empty() or (_active_count == 0 and not _dirty):
		return
	var g_pos: Vector3 = guardian.global_position if guardian != null else Vector3(INF, 0.0, INF)
	var g_body: float = guardian.data.body_radius if guardian != null and guardian.data != null else 0.45
	for k: int in pool_size:
		if _active[k] == 0:
			continue
		var p: Vector3 = _position[k] + _velocity[k] * delta
		_position[k] = p
		_time_left[k] -= delta
		var done: bool = _time_left[k] <= 0.0
		if not done and _ours[k] != 0:
			if crowd != null and _hit_enemy(k, p):
				done = true
		elif not done and crowd != null:
			var ally: int = crowd.get_nearest(p, CrowdManager.TEAM_ALLY, _radius[k] + ALLY_BLOCK_RADIUS)
			if ally >= 0:
				crowd.damage_unit(ally, _damage[k], CrowdManager.TEAM_ENEMY)
				blocked_total += 1
				done = true
		if not done and guardian != null and _ours[k] == 0:
			var dx: float = p.x - g_pos.x
			var dz: float = p.z - g_pos.z
			var rr: float = _radius[k] + g_body
			if dx * dx + dz * dz <= rr * rr:
				guardian.take_damage(_damage[k], &"projectile")
				guardian_hits_total += 1
				done = true
		if done:
			_active[k] = 0
			_active_count -= 1
			_slot_used[_draw_slot[k]] = 0
	_write_buffer()


## What everybody throws in a bedroom: a button. A flat disc, darker in the middle, with a light
## rim and two holes; the vertex colours multiply the colour of the shot.
static func _button_mesh(radius: float) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_button_ring(tool, Vector3.ZERO, 0.0, radius * 0.68, Color(0.78, 0.78, 0.78), 9)
	_button_ring(tool, Vector3.ZERO, radius * 0.68, radius, Color.WHITE, 9)
	for side: float in [-1.0, 1.0]:
		_button_ring(tool, Vector3(radius * 0.26 * side, 0.02, 0.0), 0.0, radius * 0.17, Color(0.16, 0.1, 0.14), 4)
	return tool.commit()


static func _button_ring(tool: SurfaceTool, at: Vector3, inside: float, outside: float, color: Color, sides: int) -> void:
	tool.set_color(color)
	tool.set_normal(Vector3.UP)
	for k: int in sides:
		var a: float = TAU * float(k) / float(sides)
		var b: float = TAU * float(k + 1) / float(sides)
		var from: Vector3 = Vector3(sin(a), 0.0, cos(a))
		var to: Vector3 = Vector3(sin(b), 0.0, cos(b))
		for corner: Vector3 in [from * inside, from * outside, to * outside] as Array[Vector3]:
			tool.add_vertex(at + corner)
		if inside > 0.0:
			for corner: Vector3 in [from * inside, to * outside, to * inside] as Array[Vector3]:
				tool.add_vertex(at + corner)


func _write_buffer() -> void:
	var buf: PackedFloat32Array = _buffer
	_buffer = PackedFloat32Array()
	for slot: int in _drawn:
		if _slot_used[slot] == 0:
			var hidden: int = slot * FLOATS_PER_INSTANCE
			buf[hidden] = 0.0
			buf[hidden + 2] = 0.0
			buf[hidden + 8] = 0.0
			buf[hidden + 5] = 0.0
			buf[hidden + 10] = 0.0
	for k: int in pool_size:
		if _active[k] == 0:
			continue
		var o: int = _draw_slot[k] * FLOATS_PER_INSTANCE
		var sc: float = _scale[k]
		var color: Color = _color[k]
		var p: Vector3 = _position[k]
		var v: Vector3 = _velocity[k]
		var speed: float = maxf(sqrt(v.x * v.x + v.z * v.z), 0.001)
		var fx: float = v.x / speed
		var fz: float = v.z / speed
		buf[o] = fz * sc * SLIM
		buf[o + 2] = fx * sc * STRETCH
		buf[o + 5] = sc * SLIM
		buf[o + 8] = -fx * sc * SLIM
		buf[o + 10] = fz * sc * STRETCH
		buf[o + 3] = p.x
		buf[o + 7] = p.y
		buf[o + 11] = p.z
		buf[o + 12] = color.r
		buf[o + 13] = color.g
		buf[o + 14] = color.b
		buf[o + 15] = 1.0
	_buffer = buf
	_multimesh.buffer = buf
	_multimesh.visible_instance_count = _drawn
	var shown: int = _drawn
	# The places at the end that are free now stay drawn (empty) this once.
	while _drawn > 0 and _slot_used[_drawn - 1] == 0:
		_drawn -= 1
	# One more write after the last projectile is gone hides it; then idle ticks are free.
	_dirty = _active_count > 0 or _drawn < shown
	for k: int in pool_size:
		if _reset[k] != 0:
			_reset[k] = 0
			if _active[k] != 0:
				_multimesh.reset_instance_physics_interpolation(_draw_slot[k])
