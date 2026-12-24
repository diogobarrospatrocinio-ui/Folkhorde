class_name BoomerangWeaponRuntime
extends WeaponRuntime
## Runs a BoomerangWeaponData: one hanger in the air at a time per copy.

const HEIGHT: float = 0.8

var _hanger: BoomerangWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _flying: bool = false
var _back: bool = false
var _place: Vector3 = Vector3.ZERO
var _aim: Vector3 = Vector3.ZERO
## Units already hit on this trip, and whether the boss was.
var _hit: Dictionary[int, bool] = {}
var _boss_hit: bool = false
var _drawing: Vector2i = Vector2i(-1, 0)
## Enemies hit so far (tests).
var hits: int = 0


func _init(weapon_data: BoomerangWeaponData) -> void:
	super(weapon_data)
	_hanger = weapon_data


func is_flying() -> bool:
	return _flying


func stop(weapons: WeaponSystem) -> void:
	if _flying:
		weapons.end_flying(_drawing)
	_flying = false


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if _flying:
		_fly(delta, weapons)
		return
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var reach: float = WeaponData.at_level(_hanger.shot_range, level) * reach_multiplier()
	var boss: Boss = weapons.boss_in_reach(from, reach)
	var at: Vector3 = Vector3.INF
	if boss != null:
		at = boss.parts[boss.nearest_part(from)]
	else:
		var near: int = crowd.get_nearest(from, CrowdManager.TEAM_ENEMY, reach)
		if near >= 0:
			at = crowd.get_unit_position(near)
	if not at.is_finite():
		return
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	rest(WeaponData.at_level(_hanger.interval, level), weapons)
	weapons.show_blow(data)
	var direction: Vector3 = Vector3(at.x - from.x, 0.0, at.z - from.z).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3(crowd.guardian_forward.x, 0.0, crowd.guardian_forward.y)
	_place = Vector3(from.x, 0.0, from.z)
	_aim = _place + direction * reach
	_flying = true
	_turn(false)
	_drawing = weapons.show_flying(data, _place + Vector3(0.0, HEIGHT, 0.0), _width(), 2.0 * reach / _hanger.speed + 1.0)


func _width() -> float:
	return WeaponData.at_level(_hanger.width, level)


func _turn(back: bool) -> void:
	_back = back
	_hit.clear()
	_boss_hit = false


func _fly(delta: float, weapons: WeaponSystem) -> void:
	var home: Vector3 = weapons.guardian_position()
	var goal: Vector3 = Vector3(home.x, 0.0, home.z) if _back else _aim
	_place = _place.move_toward(goal, _hanger.speed * delta)
	weapons.move_flying(_drawing, _place + Vector3(0.0, HEIGHT, 0.0))
	var crowd: CrowdManager = weapons.crowd
	var damage: float = damage_of(_hanger.damage, weapons)
	var count: int = crowd.get_units_in_radius(_place, _width(), CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if _hit.has(j) or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		_hit[j] = true
		hits += 1
		weapons.hit_enemy(j, damage)
	var boss: Boss = weapons.boss_in_reach(_place, _width())
	if boss != null and not _boss_hit:
		_boss_hit = true
		weapons.hit_boss(boss, damage)
	if _place.distance_squared_to(goal) > 0.04:
		return
	if _back:
		_flying = false
		weapons.end_flying(_drawing)
	else:
		_turn(true)
