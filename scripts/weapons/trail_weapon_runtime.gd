class_name TrailWeaponRuntime
extends WeaponRuntime
## Drops a ground zone every TrailWeaponData.spacing metres walked.

var _trail: TrailWeaponData
var _last: Vector3 = Vector3.INF
## Zones left so far (tests).
var zones: int = 0


func _init(weapon_data: TrailWeaponData) -> void:
	super(weapon_data)
	_trail = weapon_data


func tick(_delta: float, weapons: WeaponSystem) -> void:
	if weapons.ground_effects == null or _trail.effect == null:
		return
	var p: Vector3 = weapons.guardian_position()
	if _last.is_finite() and Vector2(p.x - _last.x, p.z - _last.z).length() < _trail.spacing:
		return
	_last = p
	var power: float = WeaponData.at_level(_trail.damage_per_second, level) / maxf(_trail.effect.damage_per_second, 0.001)
	power *= weapons.damage_multiplier()
	var size: float = WeaponData.at_level(_trail.radius, level) / maxf(_trail.effect.radius, 0.001)
	var time: float = WeaponData.at_level(_trail.seconds, level) / maxf(_trail.effect.lifetime, 0.001)
	if weapons.ground_effects.spawn(_trail.effect, p, CrowdManager.TEAM_ALLY, power, size, 1.0, 0.0, time):
		zones += 1
