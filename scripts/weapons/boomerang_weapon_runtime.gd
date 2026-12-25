class_name BoomerangWeaponRuntime
extends WeaponRuntime
## Runs a BoomerangWeaponData: the hanger itself leaves its place around the sock and flies a loop,
## spinning. At the last level it goes around once more, to the other side.

const MOST_HIT: int = 64
const HOME_SPEED: float = 22.0

var _hanger: BoomerangWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Way of the loop: 0 = leaving, 0.5 = the farthest point, 1 = back.
var _way: float = 0.0
var _loops_left: int = 0
var _side: float = 1.0
var _start: Vector3 = Vector3.ZERO
var _goal: Vector3 = Vector3.ZERO
## Units already hit in this half of the loop, and whether the boss was.
var _hit: PackedInt32Array = PackedInt32Array()
var _hit_count: int = 0
var _boss_hit: bool = false
## Enemies hit, and loops flown, so far (tests).
var hits: int = 0
var loops_flown: int = 0


func _init(weapon_data: BoomerangWeaponData) -> void:
	super(weapon_data)
	_hanger = weapon_data
	_hit.resize(MOST_HIT)


func is_flying() -> bool:
	return away


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if away:
		if returning:
			fly_home(HOME_SPEED, delta, weapons)
		else:
			_fly(delta, weapons)
		return
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var reach: float = WeaponData.at_level(_hanger.shot_range, level) * reach_factor()
	var boss: Boss = weapons.boss_in_reach(from, reach)
	var at: Vector3 = Vector3.INF
	if boss != null:
		at = boss.parts[boss.nearest_part(from)]
	else:
		var near: int = crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, reach)
		if near >= 0:
			at = crowd.get_unit_position(near)
	if not at.is_finite():
		return
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	rest(WeaponData.at_level(_hanger.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(at)
	_start = weapons.hold_point(self)
	var direction: Vector3 = Vector3(at.x - _start.x, 0.0, at.z - _start.z).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3(crowd.guardian_forward.x, 0.0, crowd.guardian_forward.y)
	_goal = _start + direction * reach
	place = _start
	away = true
	returning = false
	_side = 1.0 if (blows + copy) % 2 == 0 else -1.0
	_loops_left = maxi(roundi(WeaponData.at_level(_hanger.loops, level)), 1)
	_begin_half(0.0)


func _width() -> float:
	return WeaponData.at_level(_hanger.width, level)


func _begin_half(way: float) -> void:
	_way = way
	_hit_count = 0
	_boss_hit = false


## Point of the loop: a long drop, narrow beside the sock (who is near is hit going and coming
## back) and wide at its far end.
func _point(way: float) -> Vector3:
	var axis: Vector3 = _goal - _start
	var across: Vector3 = Vector3(-axis.z, 0.0, axis.x).normalized() * _hanger.loop_width * _side
	var far: float = 0.5 - 0.5 * cos(way * TAU)
	return _start + axis * far + across * sin(way * TAU) * far


func _fly(delta: float, weapons: WeaponSystem) -> void:
	var half_before: bool = _way >= 0.5
	# The oval is about 2.1 times as long as its axis.
	_way += _hanger.speed * delta / maxf(_start.distance_to(_goal) * 2.1, 0.5)
	if _way >= 0.5 and not half_before:
		_begin_half(_way)
	place = _point(minf(_way, 1.0))
	_hit_around(weapons)
	if _way < 1.0:
		return
	loops_flown += 1
	_loops_left -= 1
	if _loops_left > 0:
		_side = -_side
		_begin_half(0.0)
	else:
		returning = true


func _hit_around(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var damage: float = damage_of(_hanger.damage, weapons)
	var count: int = crowd.get_units_in_radius(place, _width(), CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or _was_hit(j) or _hit_count >= MOST_HIT:
			continue
		_hit[_hit_count] = j
		_hit_count += 1
		hits += 1
		weapons.leave_mark(crowd.get_unit_position(j))
		weapons.hit_enemy(j, damage)
	var boss: Boss = weapons.boss_in_reach(place, _width())
	if boss != null and not _boss_hit:
		_boss_hit = true
		weapons.leave_mark(weapons.hit_boss(boss, damage), Vector2.ZERO, 1.6)


func _was_hit(index: int) -> bool:
	for k: int in _hit_count:
		if _hit[k] == index:
			return true
	return false
