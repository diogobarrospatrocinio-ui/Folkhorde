class_name SnareWeaponRuntime
extends WeaponRuntime
## Runs a SnareWeaponData (Boleadeira).

var _snare: SnareWeaponData
var _found: PackedInt32Array = PackedInt32Array()
## Enemies tied so far (tests).
var tied: int = 0


func _init(weapon_data: SnareWeaponData) -> void:
	super(weapon_data)
	_snare = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	cooldown -= delta
	if cooldown > 0.0:
		return
	var tied_now: int = 0
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	if _snare.everyone:
		tied_now = _tie_everyone(weapons, from)
		_finish(tied_now, weapons)
		return
	var wanted: int = roundi(WeaponData.at_level(_snare.targets, level))
	var seconds: float = WeaponData.at_level(_snare.root_seconds, level)
	# Inside the aura first, then the rest of the reach.
	var reach: float = _snare.reach * reach_multiplier()
	var damage: float = damage_of(_snare.damage, weapons)
	var boss: Boss = weapons.boss_in_reach(from, reach) if damage > 0.0 else null
	if boss != null:
		var place: Vector3 = weapons.hit_boss(boss, damage)
		weapons.show_streak(data, from + Vector3(0.0, 0.8, 0.0), Vector3(place.x, 0.8, place.z))
		wanted -= 1
	var done: int = _tie(weapons, from, minf(weapons.aura_radius(), reach), wanted, seconds, damage)
	if done < wanted:
		done += _tie(weapons, from, reach, wanted - done, seconds, damage)
	if boss != null:
		done += 1
	_finish(done, weapons)


## Nobody in reach: try again soon instead of wasting the throw.
func _finish(done: int, weapons: WeaponSystem) -> void:
	tied += done
	if done > 0:
		rest(WeaponData.at_level(_snare.interval, level), weapons)
		weapons.show_blow(data)
	else:
		cooldown = 0.25


## Rede da Iara: one net over the whole reach. Everybody is tied and dragged into the aura,
## so they convert when they fall.
func _tie_everyone(weapons: WeaponSystem, from: Vector3) -> int:
	var crowd: CrowdManager = weapons.crowd
	var reach: float = _snare.reach * reach_multiplier()
	var count: int = crowd.get_units_in_radius(from, reach, CrowdManager.TEAM_ENEMY, _found)
	var damage: float = damage_of(_snare.damage, weapons)
	var boss: Boss = weapons.boss_in_reach(from, reach) if damage > 0.0 else null
	if boss != null:
		weapons.hit_boss(boss, damage)
	var seconds: float = WeaponData.at_level(_snare.root_seconds, level)
	var edge: float = weapons.aura_radius() * _snare.pull_to
	for k: int in count:
		var j: int = _found[k]
		crowd.apply_status(j, CrowdManager.Status.ROOT, seconds)
		var p: Vector3 = crowd.get_unit_position(j)
		var far: float = Vector2(p.x - from.x, p.z - from.z).length() - edge
		if _snare.pull_speed > 0.0 and far > 0.0:
			crowd.pull_unit(j, from, far / _snare.pull_speed, _snare.pull_speed)
		if damage > 0.0:
			weapons.hit_enemy(j, damage)
	if count > 0 and _snare.net_visual != null and weapons.ground_effects != null:
		weapons.ground_effects.spawn(_snare.net_visual, from, CrowdManager.TEAM_ALLY, 1.0, reach / maxf(_snare.net_visual.radius, 0.01))
	return count + (1 if boss != null else 0)


## Roots up to [param wanted] enemies within [param radius], nearest first, skipping the
## ones that are already held.
func _tie(weapons: WeaponSystem, from: Vector3, radius: float, wanted: int, seconds: float, damage: float) -> int:
	var crowd: CrowdManager = weapons.crowd
	var count: int = crowd.get_units_in_radius(from, radius, CrowdManager.TEAM_ENEMY, _found)
	var done: int = 0
	while done < wanted:
		var best: int = -1
		var best_d2: float = INF
		for k: int in count:
			var j: int = _found[k]
			if not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY or crowd.status_left(j, CrowdManager.Status.ROOT) > 0.0:
				continue
			var p: Vector3 = crowd.get_unit_position(j)
			var d2: float = (p.x - from.x) * (p.x - from.x) + (p.z - from.z) * (p.z - from.z)
			if d2 < best_d2:
				best_d2 = d2
				best = j
		if best < 0:
			break
		crowd.apply_status(best, CrowdManager.Status.ROOT, seconds)
		var at: Vector3 = crowd.get_unit_position(best)
		weapons.show_streak(data, from + Vector3(0.0, 0.8, 0.0), at)
		if weapons.ground_effects != null:
			weapons.ground_effects.spawn(_snare.visual, at, CrowdManager.TEAM_ALLY, 1.0, 1.0, 1.0, 0.0, seconds / maxf(_snare.visual.lifetime, 0.01) if _snare.visual != null else 1.0)
		if damage > 0.0:
			weapons.hit_enemy(best, damage)
		done += 1
	return done
