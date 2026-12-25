class_name ArrowWeaponRuntime
extends WeaponRuntime
## Agulha e Linha: needles that fly straight through several enemies, towards the nearest one (the
## boss first), leaving red thread behind. The first needle is the weapon itself: its place stays
## empty until it comes back. At the last level the thread tightens and hurts everybody it went
## through once more.

const MOST_ARROWS: int = 6
const MOST_PIERCED: int = 16
const HOME_SPEED: float = 34.0
const THREAD_SECONDS: float = 0.35
## Half width of the search around the way (the exact body of each enemy is checked after).
const WIDEST_BODY: float = 1.2

## Enemies hit by the last volley (tests), and those hurt by a thread.
var last_hits: int = 0
var tightened: int = 0

var _arrow: ArrowWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## The first needle of the volley, or -1.
var _own: int = -1
var _boss_hit: bool = false
# --- Per needle of the volley ---
var _serials: PackedInt32Array = PackedInt32Array()
var _passed: PackedInt32Array = PackedInt32Array()
var _passed_count: PackedInt32Array = PackedInt32Array()
var _starts: PackedVector3Array = PackedVector3Array()
var _ends: PackedVector3Array = PackedVector3Array()
var _threads: Array[Vector2i] = []
## Seconds until the threads of the last volley tighten (below 0 = no).
var _tighten: float = -1.0
var _tighten_damage: float = 0.0


func _init(weapon_data: ArrowWeaponData) -> void:
	super(weapon_data)
	_arrow = weapon_data
	_serials.resize(MOST_ARROWS)
	_passed.resize(MOST_ARROWS * MOST_PIERCED)
	_passed_count.resize(MOST_ARROWS)
	_starts.resize(MOST_ARROWS)
	_ends.resize(MOST_ARROWS)
	_threads.resize(MOST_ARROWS)
	_threads.fill(Vector2i(-1, 0))


func stop(weapons: WeaponSystem) -> void:
	super(weapons)
	_tighten = -1.0
	_own = -1


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if _tighten >= 0.0:
		_tighten -= delta
		if _tighten < 0.0:
			_pull_tight(weapons)
	if returning:
		fly_home(HOME_SPEED, delta, weapons)
	if cooldown > 0.0 or away:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var shot_range: float = _arrow.shot_range * reach_factor()
	var boss: Boss = weapons.boss_in_reach(from, shot_range)
	var goal: Vector3 = boss.parts[boss.nearest_part(from)] if boss != null else _nearest(crowd, from, shot_range)
	if not goal.is_finite():
		return
	rest(WeaponData.at_level(_arrow.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(goal)
	var hold: Vector3 = weapons.hold_point(self)
	var direction: Vector3 = Vector3(goal.x - hold.x, 0.0, goal.z - hold.z).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3(crowd.guardian_forward.x, 0.0, crowd.guardian_forward.y)
	var arrows: int = clampi(roundi(WeaponData.at_level(_arrow.arrows, level)), 1, MOST_ARROWS)
	var damage: float = damage_of(_arrow.damage, weapons)
	last_hits = 0
	_boss_hit = false
	_tighten = -1.0
	_passed_count.fill(0)
	_serials.fill(-1)
	for n: int in arrows:
		# The first one goes to who it aimed at, the others to its sides.
		var side: float = ceilf(float(n) * 0.5) * (1.0 if n % 2 == 1 else -1.0)
		var way: Vector3 = direction.rotated(Vector3.UP, deg_to_rad(_arrow.spread_degrees) * side)
		var row: int = weapons.shots.throw_straight(self, hold, way, shot_range, damage)
		if row < 0:
			continue
		_serials[n] = weapons.shots.serial[row]
		_starts[n] = hold
		_ends[n] = hold
		_threads[n] = Vector2i(-1, 0)
		if n == 0:
			# WeaponRing draws this one: it is the weapon.
			weapons.shots.shape[row] = WeaponProps.Shape.NONE
			_own = _serials[n]
			away = true
			returning = false
			place = hold
			heading = Vector2(way.x, way.z)


func shot_moved(row: int, from: Vector3, to: Vector3, weapons: WeaponSystem) -> bool:
	var n: int = _serials.find(weapons.shots.serial[row])
	if n < 0:
		return true
	var crowd: CrowdManager = weapons.crowd
	var way: Vector3 = weapons.shots.heading[row]
	var direction: Vector2 = Vector2(way.x, way.z)
	if n == 0:
		place = to
		heading = direction
	_ends[n] = to
	_threads[n] = weapons.pull_line(_threads[n], Strikes.Kind.THREAD, _starts[n], to, data.strike_color, data.strike_width * weapons.strike_scale, THREAD_SECONDS)
	var power: float = weapons.shots.power[row]
	var pierce: int = clampi(roundi(WeaponData.at_level(_arrow.pierce, level)), 1, MOST_PIERCED)
	var body: float = WIDEST_BODY
	var count: int = crowd.get_units_in_band((from + to) * 0.5, direction, _arrow.half_width + body, from.distance_to(to) * 0.5 + 0.3, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or _elite_of(crowd, j) >= 0 or _has_passed(n, j):
			continue
		var q: Vector3 = crowd.get_unit_position(j)
		if absf(Vector2(q.x - from.x, q.z - from.z).cross(direction)) > _arrow.half_width + crowd.get_body_radius(j):
			continue
		_passed[n * MOST_PIERCED + _passed_count[n]] = j
		_passed_count[n] += 1
		last_hits += 1
		weapons.leave_mark(q, direction)
		weapons.hit_enemy(j, power)
		if _passed_count[n] >= pierce:
			return true
	if n == 0 and not _boss_hit:
		var boss: Boss = weapons.boss_in_reach(to, _arrow.half_width + 0.3)
		if boss != null:
			_boss_hit = true
			weapons.leave_mark(weapons.hit_boss(boss, power), direction, 1.6)
	return false


func shot_arrived(weapons: WeaponSystem) -> void:
	if weapons.shots.end_serial != _own:
		return
	_own = -1
	returning = true
	var share: float = WeaponData.at_level(_arrow.thread_damage, level)
	if share > 0.0:
		_tighten = _arrow.thread_delay
		_tighten_damage = weapons.shots.end_power * share


## The red thread closes on everybody it went through.
func _pull_tight(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	for n: int in MOST_ARROWS:
		if _serials[n] < 0:
			continue
		weapons.end_line(_threads[n])
		weapons.pull_line(Vector2i(-1, 0), Strikes.Kind.THREAD, _starts[n], _ends[n], data.strike_color.lightened(0.5), data.strike_width * 2.2, 0.16)
		for k: int in _passed_count[n]:
			var j: int = _passed[n * MOST_PIERCED + k]
			if crowd.is_alive(j) and crowd.get_team(j) == CrowdManager.TEAM_ENEMY:
				tightened += 1
				weapons.leave_mark(crowd.get_unit_position(j), Vector2.ZERO, 1.3)
				weapons.hit_enemy(j, _tighten_damage)
	if _boss_hit and crowd.boss != null and crowd.boss.is_hostile():
		weapons.hit_boss(crowd.boss, _tighten_damage)


func _has_passed(n: int, index: int) -> bool:
	for k: int in _passed_count[n]:
		if _passed[n * MOST_PIERCED + k] == index:
			return true
	return false


## The nearest enemy; for an escort, its elite (the swarm is worth more alive).
func _nearest(crowd: CrowdManager, from: Vector3, reach: float) -> Vector3:
	var best: int = crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, reach)
	if best < 0:
		return Vector3.INF
	return crowd.get_unit_position(_elite_of(crowd, best) if _elite_of(crowd, best) >= 0 else best)


func _elite_of(crowd: CrowdManager, index: int) -> int:
	var leader: int = crowd.get_leader(index)
	return leader if leader >= 0 and crowd.is_elite(leader) and crowd.get_team(leader) == CrowdManager.TEAM_ENEMY else -1
