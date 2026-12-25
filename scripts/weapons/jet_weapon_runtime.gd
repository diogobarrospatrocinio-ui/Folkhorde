class_name JetWeaponRuntime
extends WeaponRuntime
## Runs a JetWeaponData: the water gun squirts for a while, sweeping from side to side, and pushes
## everybody in the jet. At the last level who gets wet slips and knocks down whoever is behind.

const WIDEST_BODY: float = 1.2
const BEHIND: float = 1.0
const TURN_SPEED: float = 4.0

var _jet: JetWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _near: PackedInt32Array = PackedInt32Array()
## How long each unit has been in this jet (below 0 = it has already slipped).
var _wet: PackedFloat32Array = PackedFloat32Array()
var _left: float = 0.0
var _tick_left: float = 0.0
var _time: float = 0.0
var _middle: float = 0.0
var _reach: float = 0.0
var _line: Vector2i = Vector2i(-1, 0)
## Jets, and enemies that slipped or were knocked down, so far (tests).
var jets: int = 0
var slipped: int = 0


func _init(weapon_data: JetWeaponData) -> void:
	super(weapon_data)
	_jet = weapon_data
	_near.resize(10)


func busy() -> bool:
	return _left > 0.0


func stop(weapons: WeaponSystem) -> void:
	super(weapons)
	_left = 0.0


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if _left > 0.0:
		_squirt(delta, weapons)
		return
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	_reach = WeaponData.at_level(_jet.reach, level) * reach_factor()
	var goal: Vector3 = _goal(weapons, from)
	if not goal.is_finite():
		return
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
		_wet.resize(crowd.unit_capacity())
	rest(WeaponData.at_level(_jet.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(goal)
	jets += 1
	_wet.fill(0.0)
	_left = WeaponData.at_level(_jet.seconds, level)
	_tick_left = 0.0
	_time = 0.0
	_line = Vector2i(-1, 0)
	var hold: Vector3 = weapons.hold_point(self)
	_middle = Vector2(goal.x - hold.x, goal.z - hold.z).angle()


func _goal(weapons: WeaponSystem, from: Vector3) -> Vector3:
	var boss: Boss = weapons.boss_in_reach(from, _reach)
	if boss != null:
		return boss.parts[boss.nearest_part(from)]
	var near: int = weapons.crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, _reach)
	return weapons.crowd.get_unit_position(near) if near >= 0 else Vector3.INF


func _squirt(delta: float, weapons: WeaponSystem) -> void:
	_left -= delta
	_time += delta
	var hold: Vector3 = weapons.hold_point(self)
	var goal: Vector3 = _goal(weapons, weapons.guardian_position())
	if goal.is_finite():
		_middle = rotate_toward(_middle, Vector2(goal.x - hold.x, goal.z - hold.z).angle(), TURN_SPEED * delta)
	heading = Vector2.from_angle(_middle + deg_to_rad(_jet.sweep_degrees) * sin(_time / _jet.sweep_seconds * TAU))
	var way: Vector3 = Vector3(heading.x, 0.0, heading.y)
	_line = weapons.pull_line(_line, Strikes.Kind.JET, hold + way * 0.7, hold + way * _reach, data.strike_color, data.strike_width, 0.1)
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left += _jet.tick_seconds
		_soak(weapons, hold, way)


func _soak(weapons: WeaponSystem, hold: Vector3, way: Vector3) -> void:
	var crowd: CrowdManager = weapons.crowd
	var damage: float = damage_of(_jet.damage_per_second, weapons) * _jet.tick_seconds * attack_speed()
	var push: float = WeaponData.at_level(_jet.push, level)
	var slip: float = WeaponData.at_level(_jet.slip_seconds, level)
	var count: int = crowd.get_units_in_band(hold + way * (_reach - BEHIND) * 0.5, heading, _jet.half_width + WIDEST_BODY, (_reach + BEHIND) * 0.5, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		if absf(Vector2(p.x - hold.x, p.z - hold.z).cross(heading)) > _jet.half_width + crowd.get_body_radius(j):
			continue
		var first: bool = _wet[j] == 0.0
		crowd.push_unit(j, p - way, push)
		if _wet[j] >= 0.0:
			_wet[j] += _jet.tick_seconds
		if first:
			weapons.leave_mark(p, heading)
		if slip > 0.0 and _wet[j] >= _jet.wet_seconds:
			_wet[j] = -1.0
			_slip(weapons, j, p, way, slip)
		# The first drop is a blow like any other; the rest of the jet only goes on hurting.
		weapons.hit_enemy(j, damage, not first)
	var boss: Boss = crowd.boss
	if boss != null and boss.is_hostile():
		for step: int in 4:
			if boss.edge_distance(hold + way * _reach * float(step + 1) / 4.0) <= _jet.half_width:
				weapons.hit_boss(boss, damage)
				break


func _slip(weapons: WeaponSystem, index: int, at: Vector3, way: Vector3, seconds: float) -> void:
	var crowd: CrowdManager = weapons.crowd
	slipped += 1
	crowd.apply_status(index, CrowdManager.Status.STUN, seconds)
	weapons.leave_mark(at, heading, 1.6)
	var count: int = crowd.get_units_in_radius(at + way * _jet.knock_distance * 0.7, _jet.knock_distance, CrowdManager.TEAM_ENEMY, _near)
	for k: int in count:
		if _near[k] != index and crowd.is_alive(_near[k]) and _wet[_near[k]] >= 0.0:
			_wet[_near[k]] = -1.0
			slipped += 1
			crowd.apply_status(_near[k], CrowdManager.Status.STUN, seconds)
