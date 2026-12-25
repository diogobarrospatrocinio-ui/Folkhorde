class_name LobWeaponRuntime
extends WeaponRuntime
## Runs a LobWeaponData: each puddle falls where most enemies stand, away from the others.

## Places looked at for each puddle, and how far from the last ones it falls (in radii).
const SAMPLES: int = 10
const APART: float = 1.5

var _lob: LobWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _near: PackedInt32Array = PackedInt32Array()
var _places: PackedVector3Array = PackedVector3Array()
## Puddles thrown so far (tests).
var puddles: int = 0


func _init(weapon_data: LobWeaponData) -> void:
	super(weapon_data)
	_lob = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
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
	var power: float = WeaponData.at_level(_lob.damage_per_second, level) / maxf(_lob.effect.damage_per_second, 0.001) * weapons.damage_multiplier()
	var time: float = WeaponData.at_level(_lob.seconds, level) / maxf(_lob.effect.lifetime, 0.001)
	_places.clear()
	for n: int in maxi(roundi(WeaponData.at_level(_lob.count, level)), 1):
		var at: Vector3 = boss.parts[boss.nearest_part(from)] if n == 0 and boss != null else _fullest(crowd, count, radius)
		if not at.is_finite():
			break
		_places.append(at)
		weapons.show_streak(data, from + Vector3(0.0, 1.2, 0.0), Vector3(at.x, 0.3, at.z), false)
		if weapons.ground_effects.spawn(_lob.effect, Vector3(at.x, 0.0, at.z), CrowdManager.TEAM_ALLY, power, radius / maxf(_lob.effect.radius, 0.01), 1.0, 0.0, time):
			puddles += 1
			weapons.zone_blow(at, radius, WeaponData.at_level(_lob.damage_per_second, level) * weapons.damage_multiplier())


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
	return best
