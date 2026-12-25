class_name DartWeaponRuntime
extends WeaponRuntime
## Runs a DartWeaponData: every interval, one shot flies to each of the N nearest enemies within
## range (extra shots with fewer targets go to the nearest). The slingshot throws buttons, that at
## the last level jump on to other enemies; the pincushion bursts into pins that stay stuck, and
## whoever has too many of them bursts too.

## Shots that jump: how many of them are remembered, and who each one has already hit.
const CHAINS: int = 24
const CHAIN_LENGTH: int = 8
## Pins stay on an enemy this long.
const PIN_SECONDS: float = 4.0
const PIN_SHOWN: float = 1.0
## The bounce of a button that has done its work.
const FALL_SPEED: float = 3.4

var _dart: DartWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _best: PackedInt32Array = PackedInt32Array()
var _best_d2: PackedFloat32Array = PackedFloat32Array()
## Enemies around the last hit.
var _near: PackedInt32Array = PackedInt32Array()
var _chain_next: int = 0
var _chain_hit: PackedInt32Array = PackedInt32Array()
var _chain_count: PackedInt32Array = PackedInt32Array()
## Pins on each unit and until when they count.
var _pins: PackedByteArray = PackedByteArray()
var _pins_until: PackedFloat32Array = PackedFloat32Array()
## Jumps, and enemies that burst, so far (tests).
var jumps: int = 0
var bursts: int = 0


func _init(weapon_data: DartWeaponData) -> void:
	super(weapon_data)
	_dart = weapon_data
	_chain_hit.resize(CHAINS * CHAIN_LENGTH)
	_chain_count.resize(CHAINS)


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
		_near.resize(crowd.unit_capacity())
		_pins.resize(crowd.unit_capacity())
		_pins_until.resize(crowd.unit_capacity())
	var shot_range: float = WeaponData.at_level(_dart.shot_range, level) * reach_factor()
	var count: int = crowd.get_units_in_radius(from, shot_range, CrowdManager.TEAM_ENEMY, _found)
	var boss: Boss = weapons.boss_in_reach(from, shot_range)
	if count == 0 and boss == null:
		return
	rest(WeaponData.at_level(_dart.interval, level), weapons)
	weapons.show_blow(data)
	var darts: int = maxi(roundi(WeaponData.at_level(_dart.darts, level)), 1)
	var damage: float = damage_of(_dart.damage, weapons)
	var hold: Vector3 = weapons.hold_point(self)
	if boss != null:
		# The first one always goes to the boss.
		darts -= 1
		var spot: Vector3 = boss.parts[boss.nearest_part(from)]
		goes_off(spot)
		_throw(weapons, hold, WeaponShots.BOSS, spot, damage)
	if count == 0 or darts <= 0:
		return
	_pick_nearest(crowd, from, count, darts)
	var targets: int = mini(darts, count)
	for d: int in darts:
		var target: int = _best[d % targets]
		# One aimed at an escort goes to its elite (the swarm shields it).
		var leader: int = crowd.get_leader(target)
		if leader >= 0 and crowd.is_elite(leader) and crowd.get_team(leader) == CrowdManager.TEAM_ENEMY:
			target = leader
		if not crowd.is_alive(target):
			continue
		var at: Vector3 = crowd.get_unit_position(target)
		if d == 0 and boss == null:
			goes_off(at)
		_throw(weapons, hold, target, at, damage)


func _throw(weapons: WeaponSystem, from: Vector3, target: int, at: Vector3, damage: float) -> void:
	var row: int = weapons.shots.throw_after(self, from, target, at, damage)
	var jumping: int = roundi(WeaponData.at_level(_dart.ricochets, level))
	if row < 0:
		return
	weapons.shots.chain[row] = -1
	if jumping > 0:
		weapons.shots.left[row] = jumping
		weapons.shots.chain[row] = _chain_next
		_chain_count[_chain_next] = 0
		_chain_next = (_chain_next + 1) % CHAINS


func shot_arrived(weapons: WeaponSystem) -> void:
	var shots: WeaponShots = weapons.shots
	var crowd: CrowdManager = weapons.crowd
	var target: int = shots.end_target
	var at: Vector3 = shots.end_at
	var way: Vector3 = shots.end_heading
	var power: float = shots.end_power
	var color: Color = shots.end_color
	var left: int = shots.end_left
	var chain: int = shots.end_chain
	if target == WeaponShots.BOSS and crowd.boss != null:
		at = weapons.hit_boss(crowd.boss, power)
		weapons.leave_mark(at, Vector2(way.x, way.z), 1.4)
	elif target >= 0:
		weapons.leave_mark(at, Vector2(way.x, way.z))
		var pins: int = _stick(weapons, target, way, color, chain)
		weapons.hit_enemy(target, power)
		if pins > 0 and pins >= roundi(WeaponData.at_level(_dart.burst_pins, level)):
			_burst(weapons, target, at, power, color)
		elif not crowd.is_alive(target):
			_pins[target] = 0
	if left > 0 and chain >= 0 and target != WeaponShots.NOBODY and _jump_on(weapons, target, at, power, color, left - 1, chain):
		return
	if weapons.props != null and _dart.burst_pins.is_empty():
		# The button jumps off and falls.
		weapons.props.toss(data.look.shot, at + Vector3(0.0, 1.0, 0.0), -way * FALL_SPEED * 0.5 + Vector3(0.0, FALL_SPEED, 0.0), 0.5, color, data.look.shot_size * 0.85)


## A pin stays on the enemy. Returns how many count now (0 = this weapon does not count them).
func _stick(weapons: WeaponSystem, target: int, way: Vector3, color: Color, chain: int) -> int:
	if _dart.burst_pins.is_empty():
		return 0
	if weapons.props != null:
		weapons.props.stick(target, way, color, data.look.shot_size, PIN_SHOWN)
	if WeaponData.at_level(_dart.burst_pins, level) <= 0.0 or chain == SPREAD:
		return 0
	var now: float = weapons.crowd.sim_time
	_pins[target] = _pins[target] + 1 if _pins_until[target] > now else 1
	_pins_until[target] = now + PIN_SECONDS
	return _pins[target]


## Mark of the pins that come out of an enemy: they stick, but they do not count for another burst.
const SPREAD: int = -2


func _burst(weapons: WeaponSystem, target: int, at: Vector3, power: float, color: Color) -> void:
	var crowd: CrowdManager = weapons.crowd
	var pins: int = _pins[target]
	_pins[target] = 0
	bursts += 1
	if weapons.props != null:
		weapons.props.scatter(data.look.shot, at + Vector3(0.0, 0.9, 0.0), pins, 4.5, 0.45, color, data.look.shot_size)
	weapons.hit_enemy(target, power)
	var count: int = crowd.get_units_in_radius(at, _dart.ricochet_range, CrowdManager.TEAM_ENEMY, _near)
	_found_nearest(crowd, at, count, pins, target)
	for k: int in mini(pins, _best.size()):
		if _best[k] < 0:
			break
		var row: int = weapons.shots.throw_after(self, at, _best[k], crowd.get_unit_position(_best[k]), power * _dart.ricochet_damage)
		if row >= 0:
			weapons.shots.chain[row] = SPREAD


## The [param n] units of _near closest to [param at], without [param but], in _best (-1 = none).
func _found_nearest(crowd: CrowdManager, at: Vector3, count: int, n: int, but: int) -> void:
	_best.resize(n)
	for turn: int in n:
		var best: int = -1
		var best_d2: float = INF
		for k: int in count:
			var j: int = _near[k]
			if j == but or j < 0 or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
				continue
			var d2: float = at.distance_squared_to(crowd.get_unit_position(j))
			if d2 < best_d2:
				best_d2 = d2
				best = k
		_best[turn] = _near[best] if best >= 0 else -1
		if best >= 0:
			_near[best] = -1


## The button jumps to the nearest enemy it has not hit yet.
func _jump_on(weapons: WeaponSystem, last: int, at: Vector3, power: float, color: Color, left: int, chain: int) -> bool:
	var crowd: CrowdManager = weapons.crowd
	if _chain_count[chain] < CHAIN_LENGTH:
		_chain_hit[chain * CHAIN_LENGTH + _chain_count[chain]] = last
		_chain_count[chain] += 1
	var count: int = crowd.get_units_in_radius(at, _dart.ricochet_range, CrowdManager.TEAM_ENEMY, _near)
	var next: int = -1
	var best_d2: float = INF
	for k: int in count:
		var j: int = _near[k]
		if not crowd.is_alive(j) or _was_hit(chain, j):
			continue
		var d2: float = at.distance_squared_to(crowd.get_unit_position(j))
		if d2 < best_d2:
			best_d2 = d2
			next = j
	if next < 0:
		return false
	# The first blow is the whole one; every jump after it is worth the same.
	if left == roundi(WeaponData.at_level(_dart.ricochets, level)) - 1:
		power *= _dart.ricochet_damage
	var row: int = weapons.shots.throw_after(self, at, next, crowd.get_unit_position(next), power)
	if row < 0:
		return false
	weapons.shots.left[row] = left
	weapons.shots.chain[row] = chain
	weapons.shots.color[row] = color
	jumps += 1
	return true


func _was_hit(chain: int, index: int) -> bool:
	for k: int in _chain_count[chain]:
		if _chain_hit[chain * CHAIN_LENGTH + k] == index:
			return true
	return false


## Keeps the [param n] nearest of the found enemies in _best (insertion into a short list).
func _pick_nearest(crowd: CrowdManager, from: Vector3, count: int, n: int) -> void:
	_best.resize(n)
	_best_d2.resize(n)
	var kept: int = 0
	for k: int in count:
		var j: int = _found[k]
		var q: Vector3 = crowd.get_unit_position(j)
		var d2: float = (q.x - from.x) * (q.x - from.x) + (q.z - from.z) * (q.z - from.z)
		if kept == n and d2 >= _best_d2[n - 1]:
			continue
		var at: int = mini(kept, n - 1)
		while at > 0 and _best_d2[at - 1] > d2:
			_best[at] = _best[at - 1]
			_best_d2[at] = _best_d2[at - 1]
			at -= 1
		_best[at] = j
		_best_d2[at] = d2
		kept = mini(kept + 1, n)
