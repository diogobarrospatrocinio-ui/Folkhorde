class_name TrailWeaponRuntime
extends WeaponRuntime
## Drops a ground zone every TrailWeaponData.spacing metres walked.

## One sound of fire every this many places.
const SOUND_EVERY: int = 4

var _trail: TrailWeaponData
var _last: Vector3 = Vector3.INF
## Zones left so far (tests).
var zones: int = 0
## Big flames so far (tests).
var flames: int = 0
## The last drips: where they are, until when, and which one is the next to be forgotten.
const REMEMBERED: int = 24
var _drips: PackedVector3Array = PackedVector3Array()
var _drips_end: PackedFloat32Array = PackedFloat32Array()
var _drips_next: int = 0


func _init(weapon_data: TrailWeaponData) -> void:
	super(weapon_data)
	_trail = weapon_data
	_drips.resize(REMEMBERED)
	_drips_end.resize(REMEMBERED)


func tick(_delta: float, weapons: WeaponSystem) -> void:
	if weapons.ground_effects == null or _trail.effect == null:
		return
	var p: Vector3 = weapons.guardian_position()
	if _last.is_finite() and Vector2(p.x - _last.x, p.z - _last.z).length() < _trail.spacing:
		return
	# Every other copy keeps its own lane, so the fire gets wider.
	var side: Vector3 = Vector3.ZERO
	if copy > 0 and _last.is_finite():
		var walked: Vector3 = Vector3(p.x - _last.x, 0.0, p.z - _last.z).normalized()
		side = Vector3(-walked.z, 0.0, walked.x) * WeaponData.at_level(_trail.radius, level) * 1.3 * ceilf(float(copy) * 0.5) * (1.0 if copy % 2 == 1 else -1.0)
	_last = p
	var power: float = WeaponData.at_level(_trail.damage_per_second, level) / maxf(_trail.effect.damage_per_second, 0.001)
	power *= weapons.damage_multiplier() * attack_speed()
	var size: float = WeaponData.at_level(_trail.radius, level) * reach_factor() / maxf(_trail.effect.radius, 0.001)
	var time: float = WeaponData.at_level(_trail.seconds, level) / maxf(_trail.effect.lifetime, 0.001)
	goes_off(p)
	if zones % SOUND_EVERY == 0:
		weapons.show_blow(data)
	if weapons.ground_effects.spawn(_trail.effect, p + side, CrowdManager.TEAM_ALLY, power, size, 1.0, 0.0, time):
		zones += 1
		weapons.zone_blow(p + side, size * _trail.effect.radius, WeaponData.at_level(_trail.damage_per_second, level) * weapons.damage_multiplier())
		_remember(weapons, p + side, power, size, WeaponData.at_level(_trail.seconds, level))


## Drips close to each other join in one big flame.
func _remember(weapons: WeaponSystem, at: Vector3, power: float, size: float, seconds: float) -> void:
	var now: float = weapons.crowd.sim_time
	var wanted: int = roundi(WeaponData.at_level(_trail.joins, level))
	_drips[_drips_next] = at
	_drips_end[_drips_next] = now + seconds
	var newest: int = _drips_next
	_drips_next = (_drips_next + 1) % REMEMBERED
	if wanted <= 0:
		return
	var near: int = 0
	for k: int in REMEMBERED:
		near += 1 if k != newest and _drips_end[k] > now and _drips[k].distance_to(at) <= _trail.join_distance else 0
	if near < wanted:
		return
	var middle: Vector3 = Vector3.ZERO
	for k: int in REMEMBERED:
		if _drips_end[k] > now and _drips[k].distance_to(at) <= _trail.join_distance:
			middle += _drips[k]
			_drips_end[k] = 0.0
	middle /= float(near + 1)
	if weapons.ground_effects.spawn(_trail.flame, middle, CrowdManager.TEAM_ALLY, power * _trail.effect.damage_per_second / maxf(_trail.flame.damage_per_second, 0.001) * _trail.flame_power, size * _trail.effect.radius / maxf(_trail.flame.radius, 0.01) * _trail.flame_size, 1.0, 0.0, _trail.flame_seconds / maxf(_trail.flame.lifetime, 0.01)):
		flames += 1
		weapons.leave_mark(middle, Vector2.ZERO, 2.4)
