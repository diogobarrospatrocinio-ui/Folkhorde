class_name SnareWeaponRuntime
extends WeaponRuntime
## Runs a SnareWeaponData: the yo-yo itself goes down its string from enemy to enemy, ties each one
## and comes back up. At the last level it brings the last one along.

const OUT_SPEED: float = 38.0
const HOME_SPEED: float = 30.0
const STRING_SECONDS: float = 0.12
const TOUCHED: float = 0.5
const MOST_TIED: int = 24
## The net of the evolution: the yo-yo goes once around the sock.
const TURN_SECONDS: float = 0.5
const BRING_SPEED: float = 15.0
const BRING_TO: float = 1.8

var _snare: SnareWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Enemies tied, and brought back, so far (tests).
var tied: int = 0
var brought: int = 0
var _wanted: int = 0
var _damage: float = 0.0
var _target: int = -1
var _to_boss: bool = false
var _last: int = -1
var _string: Vector2i = Vector2i(-1, 0)
## Who was tied in this throw.
var _done: PackedInt32Array = PackedInt32Array()
var _done_count: int = 0
var _turn: float = -1.0


func _init(weapon_data: SnareWeaponData) -> void:
	super(weapon_data)
	_snare = weapon_data
	_done.resize(MOST_TIED)


func stop(weapons: WeaponSystem) -> void:
	super(weapons)
	_turn = -1.0


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if away:
		_travel(delta, weapons)
		return
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	if _snare.everyone:
		var tied_now: int = _tie_everyone(weapons, from)
		if _goes(tied_now > 0, weapons):
			tied += tied_now
			_turn = 0.0
		return
	var reach: float = _snare.reach * reach_factor()
	_damage = damage_of(_snare.damage, weapons)
	_wanted = mini(roundi(WeaponData.at_level(_snare.targets, level)), MOST_TIED)
	_done_count = 0
	_last = -1
	place = weapons.hold_point(self)
	_to_boss = _damage > 0.0 and weapons.boss_in_reach(from, reach) != null
	_target = -1 if _to_boss else _next(weapons)
	if _goes(_to_boss or _target >= 0, weapons) and _target >= 0:
		goes_off(crowd.get_unit_position(_target))


## Nobody in reach: try again soon instead of wasting the throw.
func _goes(somebody: bool, weapons: WeaponSystem) -> bool:
	if not somebody:
		cooldown = 0.25
		return false
	rest(WeaponData.at_level(_snare.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(weapons.guardian_position() + Vector3(weapons.crowd.guardian_forward.x, 0.0, weapons.crowd.guardian_forward.y))
	away = true
	returning = false
	return true


func _travel(delta: float, weapons: WeaponSystem) -> void:
	var hold: Vector3 = weapons.hold_point(self)
	if _turn >= 0.0:
		_turn += delta / TURN_SECONDS
		var here: Vector3 = weapons.guardian_position()
		var out: Vector2 = Vector2(hold.x - here.x, hold.z - here.z).rotated(_turn * TAU) * lerpf(1.0, 2.4, sin(clampf(_turn, 0.0, 1.0) * PI))
		place = here + Vector3(out.x, 0.0, out.y)
		if _turn >= 1.0:
			_turn = -1.0
			returning = true
	elif returning:
		if fly_home(HOME_SPEED, delta, weapons):
			weapons.end_line(_string)
			return
	else:
		_visit(delta, weapons)
	_string = weapons.pull_line(_string, Strikes.Kind.THREAD, hold, place, data.strike_color, data.strike_width * 0.45, STRING_SECONDS)


func _visit(delta: float, weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var goal: Vector3 = place
	if _to_boss:
		var boss: Boss = crowd.boss
		if boss == null or not boss.is_hostile():
			_to_boss = false
			_target = _next(weapons)
			return
		goal = boss.parts[boss.nearest_part(place)]
	elif _target >= 0 and crowd.is_alive(_target) and crowd.get_team(_target) == CrowdManager.TEAM_ENEMY:
		goal = crowd.get_unit_position(_target)
	else:
		_target = _next(weapons)
		if _target < 0:
			_turn_back(weapons)
		return
	var d: Vector3 = Vector3(goal.x - place.x, 0.0, goal.z - place.z)
	var pace: float = OUT_SPEED * delta
	if d.length() > pace + TOUCHED:
		heading = Vector2(d.x, d.z).normalized()
		place += d.normalized() * pace
		return
	place = Vector3(goal.x, 0.0, goal.z)
	if _to_boss:
		_to_boss = false
		weapons.leave_mark(weapons.hit_boss(crowd.boss, _damage), Vector2.ZERO, 1.6)
	else:
		_tie(weapons, _target)
	tied += 1
	_wanted -= 1
	_target = _next(weapons) if _wanted > 0 else -1
	if _target < 0:
		_turn_back(weapons)


func _tie(weapons: WeaponSystem, index: int) -> void:
	var crowd: CrowdManager = weapons.crowd
	var seconds: float = WeaponData.at_level(_snare.root_seconds, level)
	var at: Vector3 = crowd.get_unit_position(index)
	crowd.apply_status(index, CrowdManager.Status.ROOT, seconds)
	weapons.leave_mark(at)
	if weapons.ground_effects != null:
		weapons.ground_effects.spawn(_snare.visual, at, CrowdManager.TEAM_ALLY, 1.0, 1.0, 1.0, 0.0, seconds / maxf(_snare.visual.lifetime, 0.01) if _snare.visual != null else 1.0)
	_done[_done_count] = index
	_done_count += 1
	_last = index
	if _damage > 0.0:
		weapons.hit_enemy(index, _damage)


## Goes back up; at the last level with the last one it tied.
func _turn_back(weapons: WeaponSystem) -> void:
	returning = true
	var crowd: CrowdManager = weapons.crowd
	if WeaponData.at_level(_snare.brings_back, level) <= 0.0 or _last < 0 or not crowd.is_alive(_last) or crowd.get_team(_last) != CrowdManager.TEAM_ENEMY or crowd.is_elite(_last):
		return
	var from: Vector3 = weapons.guardian_position()
	var p: Vector3 = crowd.get_unit_position(_last)
	var far: float = Vector2(p.x - from.x, p.z - from.z).length() - BRING_TO
	if far > 0.0:
		brought += 1
		crowd.pull_unit(_last, from, far / BRING_SPEED, BRING_SPEED)


## The next one to tie: in the light first, then the nearest to the yo-yo; whoever is already held
## is skipped.
func _next(weapons: WeaponSystem) -> int:
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var count: int = crowd.get_units_in_radius(from, _snare.reach * reach_factor(), CrowdManager.TEAM_ENEMY, _found)
	var aura: float = weapons.aura_radius()
	var best: int = -1
	var best_score: float = INF
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or crowd.status_left(j, CrowdManager.Status.ROOT) > 0.0 or _was_tied(j):
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		var score: float = Vector2(p.x - place.x, p.z - place.z).length()
		if Vector2(p.x - from.x, p.z - from.z).length() > aura:
			score += 100.0
		if score < best_score:
			best_score = score
			best = j
	return best


func _was_tied(index: int) -> bool:
	for k: int in _done_count:
		if _done[k] == index:
			return true
	return false


## The evolution: one net over the whole reach. Everybody is tied and dragged into the light, so
## they convert when they fall.
func _tie_everyone(weapons: WeaponSystem, from: Vector3) -> int:
	var crowd: CrowdManager = weapons.crowd
	var reach: float = _snare.reach * reach_factor()
	var count: int = crowd.get_units_in_radius(from, reach, CrowdManager.TEAM_ENEMY, _found)
	var damage: float = damage_of(_snare.damage, weapons)
	var boss: Boss = weapons.boss_in_reach(from, reach) if damage > 0.0 else null
	if boss != null:
		weapons.hit_boss(boss, damage)
	var seconds: float = WeaponData.at_level(_snare.root_seconds, level)
	var edge: float = weapons.aura_radius() * _snare.pull_to
	for k: int in count:
		var j: int = _found[k]
		crowd.apply_status(j, CrowdManager.Status.ROOT, seconds)
		var p: Vector3 = crowd.get_unit_position(j)
		var far: float = Vector2(p.x - from.x, p.z - from.z).length() - edge
		if _snare.pull_speed > 0.0 and far > 0.0:
			crowd.pull_unit(j, from, far / _snare.pull_speed, _snare.pull_speed)
		weapons.leave_mark(p)
		if damage > 0.0:
			weapons.hit_enemy(j, damage)
	if count > 0 and _snare.net_visual != null and weapons.ground_effects != null:
		weapons.ground_effects.spawn(_snare.net_visual, from, CrowdManager.TEAM_ALLY, 1.0, reach / maxf(_snare.net_visual.radius, 0.01))
	return count + (1 if boss != null else 0)
