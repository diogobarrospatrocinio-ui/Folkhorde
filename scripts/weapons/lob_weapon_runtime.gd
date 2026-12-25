class_name LobWeaponRuntime
extends WeaponRuntime
## Runs a LobWeaponData: the pot turns over and throws a bubble; each puddle falls where most enemies
## stand, away from the others. At the last level who walks out of a puddle takes the slime along.

## Places looked at for each puddle, and how far from the last ones it falls (in radii).
const SAMPLES: int = 10
const APART: float = 1.5
## Metres the bubble goes up on its way.
const BUBBLE_HEIGHT: float = 1.7

var _lob: LobWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _near: PackedInt32Array = PackedInt32Array()
var _places: PackedVector3Array = PackedVector3Array()
## Puddles thrown so far (tests).
var puddles: int = 0
## Enemies slowed by the slime that another one carried, so far (tests).
var stuck: int = 0
const PUDDLES: int = 12
const CARRY_EVERY: float = 0.2
const CARRY_RADIUS: float = 1.15
const MOST_CARRIERS: int = 32
const STICK_SECONDS: float = 0.5
var _puddle_at: PackedVector3Array = PackedVector3Array()
var _puddle_radius: PackedFloat32Array = PackedFloat32Array()
var _puddle_end: PackedFloat32Array = PackedFloat32Array()
var _puddle_next: int = 0
var _carry_left: float = 0.0
## Until when each unit carries slime.
var _slimed: PackedFloat32Array = PackedFloat32Array()
var _carriers: PackedInt32Array = PackedInt32Array()
var _carrier_count: int = 0
var _carry_beats: int = 0
var _aimed: int = 0


func _init(weapon_data: LobWeaponData) -> void:
	super(weapon_data)
	_lob = weapon_data
	_puddle_at.resize(PUDDLES)
	_puddle_radius.resize(PUDDLES)
	_puddle_end.resize(PUDDLES)
	_carriers.resize(MOST_CARRIERS)


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if puddles > 0 and WeaponData.at_level(_lob.carry_seconds, level) > 0.0:
		_carry_left -= delta
		if _carry_left <= 0.0:
			_carry_left = CARRY_EVERY
			_carry(weapons)
	if cooldown > 0.0 or weapons.ground_effects == null or _lob.effect == null:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
		_near.resize(crowd.unit_capacity())
	var reach: float = _lob.reach * reach_factor()
	var count: int = crowd.get_units_in_radius(from, reach, CrowdManager.TEAM_ENEMY, _found)
	var boss: Boss = weapons.boss_in_reach(from, reach)
	if count == 0 and boss == null:
		return
	rest(WeaponData.at_level(_lob.interval, level), weapons)
	weapons.show_blow(data)
	var radius: float = WeaponData.at_level(_lob.radius, level) * reach_factor()
	var damage: float = damage_of(_lob.damage_per_second, weapons)
	_places.clear()
	for n: int in maxi(roundi(WeaponData.at_level(_lob.count, level)), 1):
		var at: Vector3 = boss.parts[boss.nearest_part(from)] if n == 0 and boss != null else _fullest(crowd, count, radius)
		if not at.is_finite():
			break
		_places.append(at)
		if n == 0:
			goes_off(at)
		if n > 0 or boss == null:
			at = _ahead(crowd, at, weapons.hold_point(self))
		weapons.shots.throw_to(self, weapons.hold_point(self), at, damage, BUBBLE_HEIGHT)


## The bubble bursts and becomes a puddle.
func shot_arrived(weapons: WeaponSystem) -> void:
	var at: Vector3 = weapons.shots.end_at
	var radius: float = WeaponData.at_level(_lob.radius, level) * reach_factor()
	var damage: float = weapons.shots.end_power
	var time: float = WeaponData.at_level(_lob.seconds, level) / maxf(_lob.effect.lifetime, 0.001)
	if weapons.props != null:
		weapons.props.scatter(WeaponProps.Shape.BUBBLE, at + Vector3(0.0, 0.3, 0.0), 5, 3.2, 0.45, Color.WHITE, 0.42)
	weapons.leave_mark(at, Vector2.ZERO)
	if weapons.ground_effects.spawn(_lob.effect, at, CrowdManager.TEAM_ALLY, damage / maxf(_lob.effect.damage_per_second, 0.001), radius / maxf(_lob.effect.radius, 0.01), 1.0, 0.0, time):
		puddles += 1
		_puddle_at[_puddle_next] = at
		_puddle_radius[_puddle_next] = radius
		_puddle_end[_puddle_next] = weapons.crowd.sim_time + WeaponData.at_level(_lob.seconds, level)
		_puddle_next = (_puddle_next + 1) % PUDDLES
		weapons.zone_blow(at, radius, damage)


## Whoever stands in a puddle is full of slime for a while; once outside, it sticks to whoever is
## near and slows them down.
func _carry(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var now: float = crowd.sim_time
	if _slimed.size() != crowd.unit_capacity():
		_slimed.resize(crowd.unit_capacity())
	_carry_beats += 1
	var seconds: float = WeaponData.at_level(_lob.carry_seconds, level)
	for n: int in range(_carrier_count - 1, -1, -1):
		var j: int = _carriers[n]
		if _slimed[j] <= now or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			_slimed[j] = 0.0
			_carrier_count -= 1
			_carriers[n] = _carriers[_carrier_count]
			continue
		if _slimed[j] - now > seconds - CARRY_EVERY * 0.5:
			# Still in the puddle a moment ago.
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		crowd.apply_status(j, CrowdManager.Status.SLOW, STICK_SECONDS)
		if (_carry_beats + j) % 3 == 0:
			weapons.leave_mark(p, Vector2.ZERO, 0.55)
		var count: int = crowd.get_units_in_radius(p, CARRY_RADIUS, CrowdManager.TEAM_ENEMY, _near)
		for k: int in mini(count, 6):
			if _near[k] != j and crowd.apply_status(_near[k], CrowdManager.Status.SLOW, STICK_SECONDS):
				stuck += 1
	for n: int in PUDDLES:
		if _puddle_end[n] <= now:
			continue
		var count: int = crowd.get_units_in_radius(_puddle_at[n], _puddle_radius[n], CrowdManager.TEAM_ENEMY, _near)
		for k: int in count:
			var j: int = _near[k]
			if _slimed[j] <= now:
				if _carrier_count >= MOST_CARRIERS or crowd.is_flying(j):
					continue
				_carriers[_carrier_count] = j
				_carrier_count += 1
			_slimed[j] = now + seconds


## Where they will be when the bubble comes down.
func _ahead(crowd: CrowdManager, at: Vector3, from: Vector3) -> Vector3:
	var flight: float = Vector2(at.x - from.x, at.z - from.z).length() / maxf(data.look.shot_speed, 1.0)
	var moved: Vector3 = crowd.get_unit_velocity(_aimed) * flight
	return at + Vector3(moved.x, 0.0, moved.z)


func _fullest(crowd: CrowdManager, count: int, radius: float) -> Vector3:
	var best: Vector3 = Vector3.INF
	var most: int = 0
	var step: int = maxi(ceili(float(count) / float(SAMPLES)), 1)
	for k: int in range(0, count, step):
		var at: Vector3 = crowd.get_unit_position(_found[k])
		var free: bool = true
		for other: Vector3 in _places:
			free = free and Vector2(at.x - other.x, at.z - other.z).length() > radius * APART
		if not free:
			continue
		var around: int = crowd.get_units_in_radius(at, radius, CrowdManager.TEAM_ENEMY, _near)
		if around > most:
			most = around
			best = at
			_aimed = _found[k]
	return best
