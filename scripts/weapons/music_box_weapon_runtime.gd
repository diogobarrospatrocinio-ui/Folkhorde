class_name MusicBoxWeaponRuntime
extends WeaponRuntime
## Runs a MusicBoxWeaponData: the box goes to the floor among the enemies, opens and the ballerina
## hurts whoever is around her until it closes. At the last level they dance: they turn their
## backs and slow down.

const HOME_SPEED: float = 20.0
const NOTE_EVERY: int = 2

var _box: MusicBoxWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _near: PackedInt32Array = PackedInt32Array()
var _left: float = 0.0
var _tick_left: float = 0.0
var _beats: int = 0
## Openings, and enemies that danced, so far (tests).
var openings: int = 0
var danced: int = 0


func _init(weapon_data: MusicBoxWeaponData) -> void:
	super(weapon_data)
	_box = weapon_data


func is_open() -> bool:
	return away and not returning


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if away:
		if returning:
			fly_home(HOME_SPEED, delta, weapons)
			return
		_left -= delta
		_tick_left -= delta
		if _tick_left <= 0.0:
			_tick_left += _box.tick_seconds
			_dance(weapons)
		if _left <= 0.0:
			returning = true
		return
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
		_near.resize(crowd.unit_capacity())
	var at: Vector3 = _fullest(weapons)
	if not at.is_finite():
		return
	rest(WeaponData.at_level(_box.interval, level), weapons)
	weapons.show_blow(data)
	goes_off(at)
	openings += 1
	place = at
	away = true
	returning = false
	_left = WeaponData.at_level(_box.seconds, level)
	_tick_left = 0.0
	_beats = 0


## Where most enemies are near each other, within reach (the boss first).
func _fullest(weapons: WeaponSystem) -> Vector3:
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var reach: float = _box.reach * reach_factor()
	var boss: Boss = weapons.boss_in_reach(from, reach)
	if boss != null:
		var piece: Vector3 = boss.parts[boss.nearest_part(from)]
		return Vector3(piece.x, 0.0, piece.z)
	var count: int = crowd.get_units_in_radius(from, reach, CrowdManager.TEAM_ENEMY, _found)
	var radius: float = WeaponData.at_level(_box.radius, level) * reach_factor()
	var best: Vector3 = Vector3.INF
	var most: int = 0
	for n: int in mini(count, 8):
		@warning_ignore("integer_division") # Eight of them, spread over the list.
		var p: Vector3 = crowd.get_unit_position(_found[n * count / mini(count, 8)])
		var around: int = crowd.get_units_in_radius(p, radius, CrowdManager.TEAM_ENEMY, _near)
		if around > most:
			most = around
			best = Vector3(p.x, 0.0, p.z)
	return best


func _dance(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var radius: float = WeaponData.at_level(_box.radius, level) * reach_factor()
	var damage: float = damage_of(_box.damage_per_second, weapons) * _box.tick_seconds * attack_speed()
	var dance: float = WeaponData.at_level(_box.dance_seconds, level)
	var count: int = crowd.get_units_in_radius(place, radius, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			continue
		if dance > 0.0:
			danced += 1
			crowd.apply_status(j, CrowdManager.Status.CONFUSION, dance)
			crowd.apply_status(j, CrowdManager.Status.SLOW, dance)
		weapons.leave_mark(crowd.get_unit_position(j))
		weapons.hit_enemy(j, damage, true)
	var boss: Boss = weapons.boss_in_reach(place, radius)
	if boss != null:
		weapons.hit_boss(boss, damage)
	weapons.zone_blow(place, radius, damage)
	if _beats % NOTE_EVERY == 0:
		weapons.show_pulse(data, place, radius)
		if weapons.props != null:
			weapons.props.scatter(WeaponProps.Shape.NOTE, place + Vector3(0.0, 1.6, 0.0), 2, 2.4, 0.8, data.look.shot_colors[_beats % data.look.shot_colors.size()], data.look.shot_size, 0.3)
	_beats += 1
