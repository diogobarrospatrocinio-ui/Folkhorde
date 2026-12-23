class_name SpinWeaponRuntime
extends WeaponRuntime
## Borduna: every interval a spinning blow hits every enemy within the radius around the
## Guardian and (from level 3) knocks them back.

var _spin: SpinWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Blows so far (tests).
var spins: int = 0


func _init(weapon_data: SpinWeaponData) -> void:
	super(weapon_data)
	_spin = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	cooldown = WeaponData.at_level(_spin.interval, level)
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var radius: float = WeaponData.at_level(_spin.radius, level)
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var count: int = crowd.get_units_in_radius(from, radius, CrowdManager.TEAM_ENEMY, _found)
	var damage: float = WeaponData.at_level(_spin.damage, level) * weapons.damage_multiplier()
	var knockback: float = WeaponData.at_level(_spin.knockback, level)
	for k: int in count:
		var j: int = _found[k]
		if knockback > 0.0:
			crowd.push_unit(j, from, knockback)
		weapons.hit_enemy(j, damage)
	var boss: Boss = weapons.boss_in_reach(from, radius)
	if boss != null:
		weapons.hit_boss(boss, damage)
	spins += 1
	weapons.show_spin(data, radius)
	weapons.show_motion(data)
