class_name TapeWeaponRuntime
extends WeaponRuntime
## Runs a TapeWeaponData: the tape shoots out in a straight line, hurts everybody on it and rolls
## itself up again. At the last level its hook brings the farthest one along.

const SHOWN_SECONDS: float = 0.42
## The way starts a little before the weapon, so that whoever touches the sock is on it too.
const BEHIND: float = 1.2
const WIDEST_BODY: float = 1.2

var _tape: TapeWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _fuse: float = -1.0
var _direction: Vector2 = Vector2(0.0, -1.0)
## Enemies hit by the last blow, and pulled so far (tests).
var last_hits: int = 0
var pulled: int = 0


func _init(weapon_data: TapeWeaponData) -> void:
	super(weapon_data)
	_tape = weapon_data


func stop(weapons: WeaponSystem) -> void:
	super(weapons)
	_fuse = -1.0


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if _fuse >= 0.0:
		_fuse -= delta
		if _fuse < 0.0:
			_strike(weapons)
		return
	if cooldown > 0.0:
		return
	var from: Vector3 = weapons.guardian_position()
	var hold: Vector3 = weapons.hold_point(self)
	var reach: float = WeaponData.at_level(_tape.reach, level) * reach_factor()
	var boss: Boss = weapons.boss_in_reach(from, reach)
	var near: int = weapons.crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, reach)
	if near < 0 and boss == null:
		return
	rest(WeaponData.at_level(_tape.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(boss.parts[boss.nearest_part(from)] if boss != null else weapons.crowd.get_unit_position(near))
	_direction = Vector2(aim.x - hold.x, aim.z - hold.z).normalized()
	if _direction == Vector2.ZERO:
		_direction = weapons.crowd.guardian_forward
	heading = _direction
	weapons.pull_line(Vector2i(-1, 0), Strikes.Kind.TAPE, hold, hold + Vector3(_direction.x, 0.0, _direction.y) * reach, data.strike_color, data.strike_width, SHOWN_SECONDS)
	_fuse = _tape.strike_delay


func _strike(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var hold: Vector3 = weapons.hold_point(self)
	var way: Vector3 = Vector3(_direction.x, 0.0, _direction.y)
	var reach: float = WeaponData.at_level(_tape.reach, level) * reach_factor()
	var damage: float = damage_of(_tape.damage, weapons)
	var middle: Vector3 = hold + way * (reach - BEHIND) * 0.5
	var count: int = crowd.get_units_in_band(middle, _direction, _tape.half_width + WIDEST_BODY, (reach + BEHIND) * 0.5, CrowdManager.TEAM_ENEMY, _found)
	var farthest: int = -1
	var far: float = 0.0
	last_hits = 0
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		var to: Vector2 = Vector2(p.x - hold.x, p.z - hold.z)
		if absf(to.cross(_direction)) > _tape.half_width + crowd.get_body_radius(j):
			continue
		last_hits += 1
		weapons.leave_mark(p, _direction)
		weapons.hit_enemy(j, damage)
		if to.length() > far and crowd.is_alive(j) and crowd.get_team(j) == CrowdManager.TEAM_ENEMY and not crowd.is_elite(j):
			far = to.length()
			farthest = j
	var boss: Boss = crowd.boss
	if boss != null and boss.is_hostile():
		# Whichever part of the boss the tape passes over.
		for step: int in 5:
			var at: Vector3 = hold + way * reach * float(step + 1) / 5.0
			if boss.edge_distance(at) <= _tape.half_width:
				weapons.leave_mark(weapons.hit_boss(boss, damage), _direction, 1.8)
				break
	var here: Vector3 = weapons.guardian_position()
	var pull: float = WeaponData.at_level(_tape.pulls_to, level)
	if pull > 0.0 and farthest >= 0:
		var p: Vector3 = crowd.get_unit_position(farthest)
		var left: float = Vector2(p.x - here.x, p.z - here.z).length() - pull
		if left > 0.0:
			pulled += 1
			crowd.pull_unit(farthest, here, left / _tape.pull_speed, _tape.pull_speed)
