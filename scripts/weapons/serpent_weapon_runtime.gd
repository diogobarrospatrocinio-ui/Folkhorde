class_name SerpentWeaponRuntime
extends WeaponRuntime
## Runs a SerpentWeaponData (Trilha do Boitatá): a point that chases the nearest enemy and
## leaves fire behind it.

## A target is taken as reached at this distance; then it goes on to the next one.
const REACHED: float = 0.6
## One sound of fire every this many places.
const SOUND_EVERY: int = 8

var _serpent: SerpentWeaponData
var _at: Vector3 = Vector3.INF
var _dir: Vector2 = Vector2(0.0, -1.0)
var _walked: float = 0.0
var _target: int = -1
var _retarget: float = 0.0
## Zones left so far (tests).
var zones: int = 0


func _init(weapon_data: SerpentWeaponData) -> void:
	super(weapon_data)
	_serpent = weapon_data


func head_position() -> Vector3:
	return _at


func tick(delta: float, weapons: WeaponSystem) -> void:
	if weapons.ground_effects == null or _serpent.effect == null:
		return
	var home: Vector3 = weapons.guardian_position()
	if not _at.is_finite():
		_at = home
	var goal: Vector2 = _goal(delta, weapons, home)
	if goal.length() > 0.05:
		var turn: float = deg_to_rad(_serpent.turn_speed) * delta
		_dir = _dir.rotated(clampf(_dir.angle_to(goal), -turn, turn)).normalized()
	var step: float = _serpent.speed * delta
	var limit: float = weapons.crowd.arena_half_size()
	_at = Vector3(clampf(_at.x + _dir.x * step, -limit, limit), 0.0, clampf(_at.z + _dir.y * step, -limit, limit))
	_walked += step
	away = true
	place = _at
	heading = _dir
	if _walked < _serpent.spacing:
		return
	_walked = 0.0
	var power: float = WeaponData.at_level(_serpent.damage_per_second, level) / maxf(_serpent.effect.damage_per_second, 0.001)
	power *= weapons.damage_multiplier() * attack_speed()
	var size: float = WeaponData.at_level(_serpent.radius, level) * reach_factor() / maxf(_serpent.effect.radius, 0.001)
	var time: float = WeaponData.at_level(_serpent.seconds, level) / maxf(_serpent.effect.lifetime, 0.001)
	if zones % SOUND_EVERY == 0:
		weapons.show_blow(data)
	if weapons.ground_effects.spawn(_serpent.effect, _at, CrowdManager.TEAM_ALLY, power, size, 1.0, 0.0, time):
		zones += 1
		weapons.zone_blow(_at, size * _serpent.effect.radius, WeaponData.at_level(_serpent.damage_per_second, level) * weapons.damage_multiplier())


## Where it wants to go: the boss, the nearest enemy near the Guardian, or a circle around
## the Guardian.
func _goal(delta: float, weapons: WeaponSystem, home: Vector3) -> Vector2:
	var crowd: CrowdManager = weapons.crowd
	var boss: Boss = weapons.boss_in_reach(home, _serpent.leash)
	if boss != null:
		var piece: Vector3 = boss.parts[boss.nearest_part(_at)]
		return Vector2(piece.x - _at.x, piece.z - _at.z)
	_retarget -= delta
	var lost: bool = _target < 0 or not crowd.is_alive(_target) or crowd.get_team(_target) != CrowdManager.TEAM_ENEMY
	if lost or _retarget <= 0.0 or _flat(crowd.get_unit_position(_target) - _at).length() < REACHED:
		_retarget = 0.5
		# A little ahead of the head, so it runs through a group instead of turning around.
		var ahead: Vector3 = _at + Vector3(_dir.x, 0.0, _dir.y) * 2.0
		_target = crowd.get_nearest(ahead, CrowdManager.TEAM_ENEMY, _serpent.leash)
	if _target >= 0:
		var p: Vector3 = crowd.get_unit_position(_target)
		if _flat(p - home).length() <= _serpent.leash:
			return _flat(p - _at)
		_target = -1
	var out: Vector2 = _flat(_at - home)
	if out.length() < 0.1:
		out = Vector2(0.0, 1.0)
	var ahead_on_ring: Vector2 = out.normalized().rotated(0.7) * _serpent.circle_radius
	return ahead_on_ring - out


static func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)
