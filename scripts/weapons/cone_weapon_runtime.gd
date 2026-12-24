class_name ConeWeaponRuntime
extends WeaponRuntime
## Runs a ConeWeaponData. It waits until somebody is within reach.

var _cone: ConeWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Enemies hit by the last blow (tests).
var last_hits: int = 0


func _init(weapon_data: ConeWeaponData) -> void:
	super(weapon_data)
	_cone = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var reach: float = WeaponData.at_level(_cone.reach, level) * reach_multiplier()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var count: int = crowd.get_units_in_radius(from, reach, CrowdManager.TEAM_ENEMY, _found)
	var boss: Boss = weapons.boss_in_reach(from, reach)
	if count == 0 and boss == null:
		return
	rest(WeaponData.at_level(_cone.interval, level), weapons)
	weapons.show_blow(data)
	var direction: Vector2 = _aim(crowd, from, count, boss)
	var least: float = cos(deg_to_rad(_cone.angle * 0.5))
	var damage: float = damage_of(_cone.damage, weapons)
	var stun: float = WeaponData.at_level(_cone.stun_seconds, level)
	var push: float = WeaponData.at_level(_cone.knockback, level)
	last_hits = 0
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		var to: Vector2 = Vector2(p.x - from.x, p.z - from.z)
		# Whoever touches the sock is always inside the cone.
		if to.length_squared() > 0.6 and to.normalized().dot(direction) < least:
			continue
		if stun > 0.0:
			crowd.apply_status(j, CrowdManager.Status.STUN, stun)
		if push > 0.0:
			crowd.push_unit(j, from, push)
		weapons.hit_enemy(j, damage)
		last_hits += 1
	if boss != null:
		weapons.hit_boss(boss, damage)
	var cheer: float = WeaponData.at_level(_cone.ally_damage, level)
	if cheer > 0.0:
		crowd.buff_allies(from, reach, cheer, WeaponData.at_level(_cone.buff_seconds, level))
	weapons.show_cone(data, from, direction, reach, _cone.sound_wave)


## Towards the boss, or the nearest enemy.
func _aim(crowd: CrowdManager, from: Vector3, count: int, boss: Boss) -> Vector2:
	var at: Vector3 = from
	if boss != null:
		at = boss.parts[boss.nearest_part(from)]
	else:
		var best: float = INF
		for k: int in count:
			var p: Vector3 = crowd.get_unit_position(_found[k])
			if from.distance_squared_to(p) < best:
				best = from.distance_squared_to(p)
				at = p
	var direction: Vector2 = Vector2(at.x - from.x, at.z - from.z).normalized()
	return direction if direction != Vector2.ZERO else crowd.guardian_forward
