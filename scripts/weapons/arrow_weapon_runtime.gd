class_name ArrowWeaponRuntime
extends WeaponRuntime
## Arco da Lua: every interval, arrows towards the nearest enemy (the boss first), each one
## hitting the first enemies of its line. Instant hit, shown as a long streak of light.

const SHOT_HEIGHT: float = 1.2

## Enemies hit by the last arrow (tests).
var last_hits: int = 0

var _arrow: ArrowWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## The first enemies of the line, nearest first.
var _line: PackedInt32Array = PackedInt32Array()
var _along: PackedFloat32Array = PackedFloat32Array()


func _init(weapon_data: ArrowWeaponData) -> void:
	super(weapon_data)
	_arrow = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var shot_range: float = _arrow.shot_range * reach_multiplier()
	var count: int = crowd.get_units_in_radius(from, shot_range, CrowdManager.TEAM_ENEMY, _found)
	var boss: Boss = weapons.boss_in_reach(from, shot_range)
	var aim: Vector3 = boss.parts[boss.nearest_part(from)] if boss != null else _nearest(crowd, from, count)
	if not aim.is_finite():
		return
	rest(WeaponData.at_level(_arrow.interval, level), weapons)
	weapons.show_blow(data)
	var direction: Vector2 = Vector2(aim.x - from.x, aim.z - from.z).normalized()
	if direction == Vector2.ZERO:
		direction = crowd.guardian_forward
	var arrows: int = maxi(roundi(WeaponData.at_level(_arrow.arrows, level)), 1)
	var damage: float = damage_of(_arrow.damage, weapons)
	for n: int in arrows:
		var turn: float = deg_to_rad(_arrow.spread_degrees) * (float(n) - float(arrows - 1) * 0.5)
		_shoot(weapons, from, direction.rotated(turn), count, damage)
	if boss != null:
		weapons.hit_boss(boss, damage)


## The nearest enemy; for an escort, its elite (the swarm is worth more alive).
func _nearest(crowd: CrowdManager, from: Vector3, count: int) -> Vector3:
	var best: int = -1
	var best_d2: float = INF
	for k: int in count:
		var d2: float = from.distance_squared_to(crowd.get_unit_position(_found[k]))
		if d2 < best_d2:
			best_d2 = d2
			best = _found[k]
	if best < 0:
		return Vector3.INF
	return crowd.get_unit_position(_elite_of(crowd, best) if _elite_of(crowd, best) >= 0 else best)


func _elite_of(crowd: CrowdManager, index: int) -> int:
	var leader: int = crowd.get_leader(index)
	return leader if leader >= 0 and crowd.is_elite(leader) and crowd.get_team(leader) == CrowdManager.TEAM_ENEMY else -1


func _shoot(weapons: WeaponSystem, from: Vector3, direction: Vector2, count: int, damage: float) -> void:
	var crowd: CrowdManager = weapons.crowd
	var pierce: int = maxi(roundi(WeaponData.at_level(_arrow.pierce, level)), 1)
	_line.clear()
	_along.clear()
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or _elite_of(crowd, j) >= 0:
			continue
		var q: Vector3 = crowd.get_unit_position(j)
		var to: Vector2 = Vector2(q.x - from.x, q.z - from.z)
		var along: float = to.dot(direction)
		if along < 0.0 or absf(to.cross(direction)) > _arrow.half_width + crowd.get_body_radius(j):
			continue
		var at: int = _along.bsearch(along)
		if at >= pierce:
			continue
		_along.insert(at, along)
		_line.insert(at, j)
		if _line.size() > pierce:
			_line.resize(pierce)
			_along.resize(pierce)
	last_hits = _line.size()
	var reach: float = _arrow.shot_range * reach_multiplier() if last_hits < pierce else _along[last_hits - 1]
	for j: int in _line:
		weapons.hit_enemy(j, damage)
	var start: Vector3 = Vector3(from.x, SHOT_HEIGHT, from.z)
	weapons.show_streak(data, start, start + Vector3(direction.x, 0.0, direction.y) * reach, false)
