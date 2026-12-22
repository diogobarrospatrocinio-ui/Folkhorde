class_name SerpentBoss
extends Boss
## Boitatá (design section 8): the head (this node) leaves a path and the segments follow it,
## drawn by one MultiMesh. Every segment is a part that can be hit, and closes while it is
## under the ground (dive). As an ally it orbits the horde and burns what comes close.

const FLOATS_PER_INSTANCE: int = 16
const PATH_STEP: float = 0.2
## Parts deeper than this cannot be hit and do not burn.
const HIDDEN_DEPTH: float = -0.7

var serpent: SerpentBossData
## Direction of the circle around the Guardian (1 or -1).
var spin: float = 1.0
## Totals (tests, run log).
var burned_total: int = 0

var _heading: Vector2 = Vector2(0.0, 1.0)
var _path: PackedVector3Array = PackedVector3Array()
var _path_head: int = 0
var _buffer: PackedFloat32Array = PackedFloat32Array()
var _multimesh: MultiMesh
var _segment_material: StandardMaterial3D
var _burn_timer: float = 0.0
var _needs_reset: bool = true


func _ready() -> void:
	serpent = data as SerpentBossData
	super()
	if serpent == null:
		push_error("SerpentBoss: its data must be a SerpentBossData")
		set_physics_process(false)
		return
	var n: int = serpent.segment_count + 1
	parts.resize(n)
	part_radius.resize(n)
	part_open.resize(n)
	part_open.fill(1)
	for k: int in range(1, n):
		part_radius[k] = serpent.segment_radius * segment_scale(k)
	_path.resize(int(ceilf(float(n) * serpent.segment_spacing / PATH_STEP)) + 4)
	_build_segments()
	_paint(serpent.enemy_color)


## Size of segment [param k] (1 = next to the head): thinner towards the tail.
func segment_scale(k: int) -> float:
	return lerpf(1.0, serpent.tail_scale, float(k - 1) / float(maxi(serpent.segment_count - 1, 1)))


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, half_size: float, numbers: DamageNumbers) -> void:
	super(crowd_manager, guardian_node, half_size, numbers)
	lay_out()


## Stretches the body in a straight line behind the head (when it appears).
func lay_out() -> void:
	var p: Vector3 = global_position
	var g: Vector3 = guardian_ground_position() if guardian != null else Vector3.ZERO
	var to: Vector2 = Vector2(g.x - p.x, g.z - p.z)
	_heading = to.normalized() if to.length() > 0.1 else Vector2(0.0, 1.0)
	_path_head = 0
	for k: int in _path.size():
		var back: float = PATH_STEP * float(k)
		_path[_path_slot(k)] = p - Vector3(_heading.x, 0.0, _heading.y) * back
	_needs_reset = true
	_follow_path()


func _physics_process(delta: float) -> void:
	# The entrance is a teleport: lay the body out again behind the new place.
	if state == State.ENTERING and global_position.distance_to(_path[_path_head]) > 3.0:
		lay_out()
	super(delta)
	if state != State.GONE:
		_record_path()
		_follow_path()


func sync_parts() -> void:
	parts[0] = global_position
	part_open[0] = 1 if global_position.y > HIDDEN_DEPTH else 0


## Moves the head [param distance] metres along its heading, turned towards [param wanted].
func steer(wanted: Vector2, speed: float, delta: float) -> void:
	if wanted.length_squared() > 0.0001:
		var turn: float = clampf(_heading.angle_to(wanted), -serpent.turn_speed * delta, serpent.turn_speed * delta)
		_heading = _heading.rotated(turn).normalized()
	var y: float = global_position.y
	var p: Vector3 = global_position + Vector3(_heading.x, 0.0, _heading.y) * speed * delta
	p.y = y
	global_position = clamp_to_arena(p)
	face(Vector3(_heading.x, 0.0, _heading.y))


## One tick of a circle of [param radius] around [param center].
func circle(center: Vector3, radius: float, speed: float, delta: float) -> void:
	var out: Vector2 = Vector2(global_position.x - center.x, global_position.z - center.z)
	var dist: float = out.length()
	out = out / dist if dist > 0.01 else Vector2(1.0, 0.0)
	var tangent: Vector2 = Vector2(-out.y, out.x) * spin
	steer(tangent + out * clampf((radius - dist) * 0.6, -1.5, 1.5), speed, delta)


## Fraction of the circle of [param radius] around the Guardian closed by the body (tests).
func encircled_fraction(center: Vector3, radius: float) -> float:
	var sectors: PackedByteArray = PackedByteArray()
	sectors.resize(16)
	for q: Vector3 in parts:
		var d: Vector2 = Vector2(q.x - center.x, q.z - center.z)
		if absf(d.length() - radius) <= 2.0:
			sectors[posmod(int(floorf((d.angle() + PI) / TAU * 16.0)), 16)] = 1
	return float(sectors.count(1)) / 16.0


func _fight_move(delta: float) -> void:
	circle(guardian_ground_position(), serpent.circle_radius, move_speed_now(), delta)


## The body burns: allies touching any segment (up to contact_max_targets) and the Guardian.
func _claw() -> void:
	burn_with_body()


func burn_with_body() -> void:
	var hit: int = 0
	var g: Vector3 = guardian.global_position
	var touches_guardian: bool = false
	for k: int in parts.size():
		if part_open[k] == 0:
			continue
		var at: Vector3 = parts[k]
		var reach: float = part_radius[k] + data.contact_reach
		if Vector2(g.x - at.x, g.z - at.z).length() <= reach + guardian.data.body_radius:
			touches_guardian = true
		if hit >= data.contact_max_targets:
			continue
		var count: int = crowd.get_units_in_radius(at, reach, CrowdManager.TEAM_ALLY, _found)
		for n: int in count:
			if hit >= data.contact_max_targets:
				break
			var j: int = _found[n]
			if crowd.is_alive(j) and crowd.get_team(j) == CrowdManager.TEAM_ALLY:
				crowd.damage_unit(j, data.contact_damage, CrowdManager.TEAM_ENEMY)
				hit += 1
	burned_total += hit
	if touches_guardian:
		crowd.hit_guardian(data.guardian_contact_damage)


func _flee(delta: float) -> void:
	super(delta)
	var to: Vector3 = _flee_target - global_position
	if Vector2(to.x, to.z).length() > 0.1:
		_heading = Vector2(to.x, to.z).normalized()


func become_ally() -> void:
	super()
	_paint(serpent.ally_color)


## Legendary ally: a ring of fire around the horde.
func _ally(delta: float) -> void:
	var g: Vector3 = guardian_ground_position()
	var radius: float = maxf(guardian.aura_radius() * serpent.ally_orbit_aura, serpent.ally_orbit_min)
	circle(g, radius, data.ally_speed, delta)
	_burn_timer -= delta
	if _burn_timer <= 0.0:
		_burn_timer = serpent.ally_burn_interval
		for k: int in parts.size():
			var count: int = crowd.get_units_in_radius(parts[k], part_radius[k] + serpent.ally_burn_reach, CrowdManager.TEAM_ENEMY, _found)
			for n: int in count:
				var j: int = _found[n]
				if crowd.is_alive(j) and crowd.get_team(j) == CrowdManager.TEAM_ENEMY:
					crowd.damage_unit(j, serpent.ally_burn_damage, CrowdManager.TEAM_ALLY)
					burned_total += 1
	_tick_howl(delta)


# ---------------------------------------------------------------------------
# Body
# ---------------------------------------------------------------------------

## Slot of the path [param back] steps behind the newest point.
func _path_slot(back: int) -> int:
	return posmod(_path_head - back, _path.size())


func _record_path() -> void:
	var p: Vector3 = global_position
	var last: Vector3 = _path[_path_head]
	var dist: float = last.distance_to(p)
	while dist >= PATH_STEP:
		last = last.move_toward(p, PATH_STEP)
		_path_head = (_path_head + 1) % _path.size()
		_path[_path_head] = last
		dist -= PATH_STEP


func _follow_path() -> void:
	var p: Vector3 = global_position
	sync_parts()
	var lead: float = _path[_path_head].distance_to(p)
	for k: int in range(1, parts.size()):
		var back: float = maxf(serpent.segment_spacing * float(k) - lead, 0.0) / PATH_STEP
		var whole: int = mini(int(back), _path.size() - 2)
		var q: Vector3 = _path[_path_slot(whole)].lerp(_path[_path_slot(whole + 1)], back - float(whole))
		parts[k] = q
		part_open[k] = 1 if q.y > HIDDEN_DEPTH else 0
	_write_segments()


func _write_segments() -> void:
	for k: int in range(1, parts.size()):
		var o: int = (k - 1) * FLOATS_PER_INSTANCE
		var q: Vector3 = parts[k]
		var r: float = part_radius[k]
		# Gentle wave of the body while it moves.
		var lift: float = r * (0.9 + 0.18 * sin(crowd.sim_time * 5.0 - float(k) * 0.7)) if crowd != null else r
		var next: Vector3 = parts[k - 1]
		var d: Vector2 = Vector2(next.x - q.x, next.z - q.z)
		d = d.normalized() if d.length_squared() > 0.0001 else Vector2(0.0, 1.0)
		# Basis columns: X = right, Y = up, Z = back (looks along -Z).
		_buffer[o + 0] = -d.y * r
		_buffer[o + 1] = 0.0
		_buffer[o + 2] = -d.x * r
		_buffer[o + 3] = q.x
		_buffer[o + 4] = 0.0
		_buffer[o + 5] = r
		_buffer[o + 6] = 0.0
		_buffer[o + 7] = q.y + lift
		_buffer[o + 8] = d.x * r
		_buffer[o + 9] = 0.0
		_buffer[o + 10] = -d.y * r
		_buffer[o + 11] = q.z
		_buffer[o + 12] = 1.0
		_buffer[o + 13] = 1.0
		_buffer[o + 14] = 1.0
		_buffer[o + 15] = 1.0
	_multimesh.buffer = _buffer
	if _needs_reset:
		_needs_reset = false
		for k: int in serpent.segment_count:
			_multimesh.reset_instance_physics_interpolation(k)


func _process(delta: float) -> void:
	super(delta)
	if _segment_material != null and _body_material != null:
		_segment_material.emission_energy_multiplier = _body_material.emission_energy_multiplier


func _paint(color: Color) -> void:
	_body_material.albedo_color = color
	_body_material.emission = color * 0.7
	_segment_material.albedo_color = color
	_segment_material.emission = color * 0.7


func _build_segments() -> void:
	_segment_material = StandardMaterial3D.new()
	_segment_material.emission_enabled = true
	_segment_material.roughness = 0.6
	var mesh: Mesh = _segment_mesh()
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.mesh = mesh
	_multimesh.instance_count = serpent.segment_count
	_multimesh.custom_aabb = AABB(Vector3(-45.0, -6.0, -45.0), Vector3(90.0, 16.0, 90.0))
	_buffer.resize(serpent.segment_count * FLOATS_PER_INSTANCE)
	_buffer.fill(0.0)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Segments"
	instance.multimesh = _multimesh
	instance.material_override = _segment_material
	instance.top_level = true
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## Mesh of one segment with radius 1, looking along -Z.
func _segment_mesh() -> Mesh:
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 12
	sphere.rings = 6
	return sphere
