class_name DartWeaponRuntime
extends WeaponRuntime
## Zarabatana: every interval, one dart at each of the N nearest enemies within range
## (instant hit, shown as a streak of light). Extra darts with fewer targets go to the nearest.

const SHOT_HEIGHT: float = 1.2

var _dart: DartWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _best: PackedInt32Array = PackedInt32Array()
## Enemies around the last hit, and the ones this dart already hit (ricochet).
var _near: PackedInt32Array = PackedInt32Array()
var _jumped: PackedInt32Array = PackedInt32Array()
## Ricochets so far (tests).
var jumps: int = 0
var _best_d2: PackedFloat32Array = PackedFloat32Array()


func _init(weapon_data: DartWeaponData) -> void:
	super(weapon_data)
	_dart = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
		_near.resize(crowd.unit_capacity())
	var shot_range: float = WeaponData.at_level(_dart.shot_range, level)
	var count: int = crowd.get_units_in_radius(from, shot_range, CrowdManager.TEAM_ENEMY, _found)
	var boss: Boss = weapons.boss_in_reach(from, shot_range)
	if count == 0 and boss == null:
		return
	cooldown = WeaponData.at_level(_dart.interval, level)
	weapons.show_motion(data)
	var darts: int = maxi(roundi(WeaponData.at_level(_dart.darts, level)), 1)
	var damage: float = WeaponData.at_level(_dart.damage, level) * weapons.damage_multiplier()
	if boss != null:
		# The first dart always goes to the boss.
		darts -= 1
		var place: Vector3 = weapons.hit_boss(boss, damage)
		weapons.show_streak(data, from + Vector3(0.0, SHOT_HEIGHT, 0.0), Vector3(place.x, SHOT_HEIGHT, place.z))
	if count == 0 or darts <= 0:
		return
	_pick_nearest(crowd, from, count, darts)
	var targets: int = mini(darts, count)
	for d: int in darts:
		var target: int = _best[d % targets]
		# A dart aimed at an escort goes to its elite (the swarm shields it).
		var leader: int = crowd.get_leader(target)
		if leader >= 0 and crowd.is_elite(leader) and crowd.get_team(leader) == CrowdManager.TEAM_ENEMY:
			target = leader
		if not crowd.is_alive(target):
			continue
		var hit_at: Vector3 = crowd.get_unit_position(target)
		weapons.hit_enemy(target, damage)
		weapons.show_streak(data, from + Vector3(0.0, SHOT_HEIGHT, 0.0), hit_at)
		if _dart.ricochets > 0:
			_ricochet(weapons, target, hit_at, damage)


## The dart jumps from enemy to enemy, always to the nearest one it has not hit yet.
func _ricochet(weapons: WeaponSystem, first: int, at: Vector3, damage: float) -> void:
	var crowd: CrowdManager = weapons.crowd
	_jumped.clear()
	_jumped.append(first)
	for r: int in _dart.ricochets:
		var count: int = crowd.get_units_in_radius(at, _dart.ricochet_range, CrowdManager.TEAM_ENEMY, _near)
		var next: int = -1
		var best_d2: float = INF
		for k: int in count:
			var j: int = _near[k]
			if _jumped.has(j) or not crowd.is_alive(j):
				continue
			var d2: float = at.distance_squared_to(crowd.get_unit_position(j))
			if d2 < best_d2:
				best_d2 = d2
				next = j
		if next < 0:
			return
		_jumped.append(next)
		var hit_at: Vector3 = crowd.get_unit_position(next)
		weapons.hit_enemy(next, damage)
		weapons.show_streak(data, at, hit_at)
		at = hit_at
		jumps += 1


## Keeps the [param n] nearest of the found enemies in _best (insertion into a short list).
func _pick_nearest(crowd: CrowdManager, from: Vector3, count: int, n: int) -> void:
	_best.resize(n)
	_best_d2.resize(n)
	var kept: int = 0
	for k: int in count:
		var j: int = _found[k]
		var q: Vector3 = crowd.get_unit_position(j)
		var d2: float = (q.x - from.x) * (q.x - from.x) + (q.z - from.z) * (q.z - from.z)
		if kept == n and d2 >= _best_d2[n - 1]:
			continue
		var at: int = mini(kept, n - 1)
		while at > 0 and _best_d2[at - 1] > d2:
			_best[at] = _best[at - 1]
			_best_d2[at] = _best_d2[at - 1]
			at -= 1
		_best[at] = j
		_best_d2[at] = d2
		kept = mini(kept + 1, n)
