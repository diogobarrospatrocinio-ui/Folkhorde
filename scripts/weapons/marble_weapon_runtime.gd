class_name MarbleWeaponRuntime
extends WeaponRuntime
## Runs a MarbleWeaponData: the bag throws marbles that roll through everybody and bounce on the
## blocks and on the edges. At the last level every bounce makes them bigger.

const MOST_ROLLING: int = 20
const MOST_HIT: int = 24
const WIDEST_BODY: float = 1.2
const EDGE: float = 0.4
## Ways looked at before a throw: the bag rolls them where most toys stand in a row.
const WAYS: int = 16

var _marble: MarbleWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Per marble: its number in WeaponShots and who it hit since its last bounce.
var _serials: PackedInt32Array = PackedInt32Array()
var _hit: PackedInt32Array = PackedInt32Array()
var _hit_count: PackedInt32Array = PackedInt32Array()
var _boss_hit: PackedByteArray = PackedByteArray()
var _next: int = 0
## Hits, bounces and growths so far (tests).
var hits: int = 0
var bounces: int = 0
var grown: int = 0


func _init(weapon_data: MarbleWeaponData) -> void:
	super(weapon_data)
	_marble = weapon_data
	_serials.resize(MOST_ROLLING)
	_serials.fill(-1)
	_hit.resize(MOST_ROLLING * MOST_HIT)
	_hit_count.resize(MOST_ROLLING)
	_boss_hit.resize(MOST_ROLLING)


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var length: float = WeaponData.at_level(_marble.roll, level) * reach_factor()
	# It is worth throwing when somebody is on the first half of the way.
	var boss: Boss = weapons.boss_in_reach(from, length * 0.5)
	var near: int = crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, length * 0.5)
	if near < 0 and boss == null:
		return
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	rest(WeaponData.at_level(_marble.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(boss.parts[boss.nearest_part(from)] if boss != null else from + _fullest_way(crowd, from, crowd.get_unit_position(near), length) * length * 0.5)
	# They roll from the feet of the sock: whoever is on top of her is on their way too.
	var way: Vector3 = Vector3(aim.x - from.x, 0.0, aim.z - from.z).normalized()
	if way == Vector3.ZERO:
		way = Vector3(crowd.guardian_forward.x, 0.0, crowd.guardian_forward.y)
	var damage: float = damage_of(_marble.damage, weapons)
	var many: int = maxi(roundi(WeaponData.at_level(_marble.marbles, level)), 1)
	for n: int in many:
		var side: float = float(n) - float(many - 1) * 0.5
		var row: int = weapons.shots.throw_straight(self, from, way.rotated(Vector3.UP, deg_to_rad(_marble.spread_degrees) * side), length, damage)
		if row < 0:
			return
		_serials[_next] = weapons.shots.serial[row]
		_hit_count[_next] = 0
		_boss_hit[_next] = 0
		_next = (_next + 1) % MOST_ROLLING


## The way with most enemies on it; the one of the nearest when no other has more.
func _fullest_way(crowd: CrowdManager, from: Vector3, nearest: Vector3, length: float) -> Vector3:
	var best: Vector3 = Vector3(nearest.x - from.x, 0.0, nearest.z - from.z).normalized()
	if best == Vector3.ZERO:
		best = Vector3(crowd.guardian_forward.x, 0.0, crowd.guardian_forward.y)
	var most: int = _on_the_way(crowd, from, best, length)
	for k: int in WAYS:
		var way: Vector3 = Vector3.RIGHT.rotated(Vector3.UP, TAU * float(k) / float(WAYS))
		var here: int = _on_the_way(crowd, from, way, length)
		if here > most:
			most = here
			best = way
	return best


func _on_the_way(crowd: CrowdManager, from: Vector3, way: Vector3, length: float) -> int:
	return crowd.get_units_in_band(from + way * length * 0.5, Vector2(way.x, way.z), _marble.half_width + WIDEST_BODY, length * 0.5, CrowdManager.TEAM_ENEMY, _found)


func shot_moved(row: int, from: Vector3, to: Vector3, weapons: WeaponSystem) -> bool:
	var n: int = _serials.find(weapons.shots.serial[row])
	if n < 0:
		return true
	_touch(row, n, from, to, weapons)
	_bounce(row, n, to, weapons)
	return false


func _touch(row: int, n: int, from: Vector3, to: Vector3, weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var way: Vector3 = weapons.shots.heading[row]
	var direction: Vector2 = Vector2(way.x, way.z)
	var bigger: float = weapons.shots.size[row] / maxf(data.look.shot_size, 0.01)
	var wide: float = _marble.half_width * bigger
	var count: int = crowd.get_units_in_band((from + to) * 0.5, direction, wide + WIDEST_BODY, from.distance_to(to) * 0.5 + wide, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or _hit_count[n] >= MOST_HIT or _was_hit(n, j):
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		if absf(Vector2(p.x - to.x, p.z - to.z).cross(direction)) > wide + crowd.get_body_radius(j):
			continue
		_hit[n * MOST_HIT + _hit_count[n]] = j
		_hit_count[n] += 1
		hits += 1
		weapons.leave_mark(p, direction, bigger)
		weapons.hit_enemy(j, weapons.shots.power[row])
	if _boss_hit[n] == 0:
		var boss: Boss = weapons.boss_in_reach(to, wide)
		if boss != null:
			_boss_hit[n] = 1
			weapons.leave_mark(weapons.hit_boss(boss, weapons.shots.power[row]), direction, bigger * 1.5)


## Turns back from the edges of the arena and from the blocks.
func _bounce(row: int, n: int, to: Vector3, weapons: WeaponSystem) -> void:
	var shots: WeaponShots = weapons.shots
	var way: Vector3 = shots.heading[row]
	var limit: float = weapons.crowd.arena_half_size() - EDGE
	var turned: bool = false
	if absf(to.x) > limit and way.x * to.x > 0.0:
		way.x = -way.x
		turned = true
	if absf(to.z) > limit and way.z * to.z > 0.0:
		way.z = -way.z
		turned = true
	if not turned and weapons.crowd.arena_data != null:
		for obstacle: ArenaObstacle in weapons.crowd.arena_data.obstacles:
			var out: Vector3 = Vector3(to.x - obstacle.center.x, 0.0, to.z - obstacle.center.y)
			if out.length_squared() > (obstacle.radius + 0.2) * (obstacle.radius + 0.2):
				continue
			out = out.normalized() if out.length_squared() > 0.001 else -way
			if way.dot(out) < 0.0:
				way = way.bounce(out)
				turned = true
			break
	if not turned:
		return
	shots.heading[row] = way.normalized()
	bounces += 1
	_hit_count[n] = 0
	_boss_hit[n] = 0
	weapons.leave_mark(to, Vector2.ZERO, 1.3)
	if shots.left[row] < roundi(WeaponData.at_level(_marble.growths, level)):
		shots.left[row] += 1
		shots.size[row] *= _marble.growth
		shots.power[row] *= _marble.growth
		grown += 1


func _was_hit(n: int, index: int) -> bool:
	for k: int in _hit_count[n]:
		if _hit[n * MOST_HIT + k] == index:
			return true
	return false
