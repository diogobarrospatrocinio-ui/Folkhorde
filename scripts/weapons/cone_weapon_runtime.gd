class_name ConeWeaponRuntime
extends WeaponRuntime
## Runs a ConeWeaponData: the scissors jump on the nearest enemy and close; the horn unrolls and
## blows a fan. It waits until somebody is within reach. The blow comes strike_delay after the
## start, when the toy is seen closing (or blowing).

var _cone: ConeWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Enemies hit by the last blow, cut at once and shots sent back so far (tests).
var last_hits: int = 0
var executed: int = 0
var sent_back: int = 0
## Seconds until the blow that has started (below 0 = none).
var _fuse: float = -1.0
var _direction: Vector2 = Vector2(0.0, -1.0)


func _init(weapon_data: ConeWeaponData) -> void:
	super(weapon_data)
	_cone = weapon_data


func stop(weapons: WeaponSystem) -> void:
	super(weapons)
	_fuse = -1.0


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if _fuse >= 0.0:
		_fuse -= delta
		if _fuse < 0.0:
			_strike(weapons)
		return
	if cooldown > 0.0:
		return
	var from: Vector3 = weapons.guardian_position()
	var reach: float = WeaponData.at_level(_cone.reach, level) * reach_factor()
	var boss: Boss = weapons.boss_in_reach(from, reach)
	var near: int = weapons.crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, reach)
	if near < 0 and boss == null:
		return
	rest(WeaponData.at_level(_cone.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(boss.parts[boss.nearest_part(from)] if boss != null else weapons.crowd.get_unit_position(near))
	place = Vector3(aim.x, 0.0, aim.z)
	_direction = Vector2(aim.x - from.x, aim.z - from.z).normalized()
	if _direction == Vector2.ZERO:
		_direction = weapons.crowd.guardian_forward
	heading = _direction
	_fuse = _cone.strike_delay


func _strike(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var reach: float = WeaponData.at_level(_cone.reach, level) * reach_factor() + _cone.strike_slack
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var count: int = crowd.get_units_in_radius(from, reach, CrowdManager.TEAM_ENEMY, _found)
	var least: float = cos(deg_to_rad(_cone.angle * 0.5))
	var damage: float = damage_of(_cone.damage, weapons)
	var stun: float = WeaponData.at_level(_cone.stun_seconds, level)
	var push: float = WeaponData.at_level(_cone.knockback, level)
	var cut_below: float = WeaponData.at_level(_cone.cut_below, level)
	last_hits = 0
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		var p: Vector3 = crowd.get_unit_position(j)
		var to: Vector2 = Vector2(p.x - from.x, p.z - from.z)
		# Whoever touches the sock is always inside the cone.
		if to.length_squared() > 0.6 and to.normalized().dot(_direction) < least:
			continue
		if stun > 0.0:
			crowd.apply_status(j, CrowdManager.Status.STUN, stun)
		if push > 0.0:
			crowd.push_unit(j, from, push)
		if cut_below > 0.0 and crowd.get_hp(j) - damage < crowd.get_max_hp(j) * cut_below:
			# So little life left that the scissors finish the job.
			executed += 1 if crowd.get_hp(j) > damage else 0
			weapons.hit_enemy(j, maxf(damage, crowd.get_hp(j)))
		else:
			weapons.hit_enemy(j, damage)
		weapons.leave_mark(p, _direction if _cone.sound_wave else _direction.rotated(0.35 if k % 2 == 0 else -0.35))
		last_hits += 1
	var boss: Boss = weapons.boss_in_reach(from, reach)
	if boss != null:
		weapons.leave_mark(weapons.hit_boss(boss, damage), _direction, 1.8)
	var cheer: float = WeaponData.at_level(_cone.ally_damage, level)
	if cheer > 0.0:
		crowd.buff_allies(from, reach, cheer, WeaponData.at_level(_cone.buff_seconds, level))
	if _cone.sound_wave:
		weapons.show_sound(data, weapons.hold_point(self), _direction, reach)
	if WeaponData.at_level(_cone.returns_shots, level) > 0.0 and crowd.projectiles != null:
		sent_back += crowd.projectiles.send_back(from, _direction, least, reach * WeaponData.at_level(_cone.returns_shots, level), damage)
