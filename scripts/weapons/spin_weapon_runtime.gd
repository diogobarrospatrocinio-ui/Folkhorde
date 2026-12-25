class_name SpinWeaponRuntime
extends WeaponRuntime
## Runs a SpinWeaponData: the ruler leaves its place, goes once around the sock and hits everybody
## it passes over, throwing them away. At the last level whoever is thrown against another enemy
## hurts both.

const TURN_SECONDS: float = 0.3
## How long a thrown enemy can still bump into somebody, and how often that is looked at.
const FLYING_SECONDS: float = 0.45
const LOOK_EVERY: float = 0.05
const MOST_THROWN: int = 40
const BUMP_REACH: float = 0.75

var _spin: SpinWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _near: PackedInt32Array = PackedInt32Array()
## Already hit in this turn.
var _hit: PackedByteArray = PackedByteArray()
var _boss_hit: bool = false
var _turned: float = 0.0
var _start: float = 0.0
var _damage: float = 0.0
var _thrown: PackedInt32Array = PackedInt32Array()
var _thrown_count: int = 0
var _flying_left: float = 0.0
var _look_left: float = 0.0
## Turns, and bumps, so far (tests).
var spins: int = 0
var bumps: int = 0


func _init(weapon_data: SpinWeaponData) -> void:
	super(weapon_data)
	_spin = weapon_data
	_thrown.resize(MOST_THROWN)
	_near.resize(12)


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if _flying_left > 0.0:
		_flying_left -= delta
		_look_left -= delta
		if _look_left <= 0.0:
			_look_left = LOOK_EVERY
			_bump(weapons)
	if away:
		_sweep(delta, weapons)
		return
	if cooldown > 0.0:
		return
	rest(WeaponData.at_level(_spin.interval, level), weapons)
	if _found.size() != weapons.crowd.unit_capacity():
		_found.resize(weapons.crowd.unit_capacity())
		_hit.resize(weapons.crowd.unit_capacity())
	var from: Vector3 = weapons.guardian_position()
	var hold: Vector3 = weapons.hold_point(self)
	goes_off(aim)
	reach_now = WeaponData.at_level(_spin.radius, level) * reach_factor()
	_damage = damage_of(_spin.damage, weapons)
	_hit.fill(0)
	_boss_hit = false
	_thrown_count = 0
	_turned = 0.0
	# It starts and ends at its own place.
	_start = Vector2(hold.x - from.x, hold.z - from.z).angle()
	heading = Vector2.from_angle(_start)
	away = true
	spins += 1
	weapons.show_blow(data)


func _sweep(delta: float, weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	_turned = minf(_turned + TAU * delta / TURN_SECONDS, TAU)
	heading = Vector2.from_angle(_start + _turned)
	var knockback: float = WeaponData.at_level(_spin.knockback, level)
	var count: int = crowd.get_units_in_radius(from, reach_now, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if _hit[j] != 0 or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		if fposmod(Vector2(p.x - from.x, p.z - from.z).angle() - _start, TAU) > _turned + 0.02:
			continue
		_hit[j] = 1
		if knockback > 0.0:
			crowd.push_unit(j, from, knockback)
			if _thrown_count < MOST_THROWN:
				_thrown[_thrown_count] = j
				_thrown_count += 1
		weapons.leave_mark(p, heading.orthogonal())
		weapons.hit_enemy(j, _damage)
	var boss: Boss = weapons.boss_in_reach(from, reach_now)
	if boss != null and not _boss_hit:
		_boss_hit = true
		weapons.leave_mark(weapons.hit_boss(boss, _damage), heading.orthogonal(), 1.6)
	if _turned >= TAU:
		away = false
		if WeaponData.at_level(_spin.bump_damage, level) > 0.0:
			_flying_left = FLYING_SECONDS


## Whoever was thrown and touches another enemy: both are hurt, once.
func _bump(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var damage: float = _damage * WeaponData.at_level(_spin.bump_damage, level)
	for k: int in range(_thrown_count - 1, -1, -1):
		var j: int = _thrown[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		var count: int = crowd.get_units_in_radius(p, BUMP_REACH + crowd.get_body_radius(j), CrowdManager.TEAM_ENEMY, _near)
		for n: int in count:
			var other: int = _near[n]
			if other == j or not crowd.is_alive(other):
				continue
			bumps += 1
			weapons.leave_mark((p + crowd.get_unit_position(other)) * 0.5, Vector2.ZERO, 1.2)
			weapons.hit_enemy(j, damage)
			weapons.hit_enemy(other, damage)
			_thrown_count -= 1
			_thrown[k] = _thrown[_thrown_count]
			break
