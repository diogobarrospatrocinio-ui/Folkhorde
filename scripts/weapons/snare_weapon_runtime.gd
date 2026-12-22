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
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var wanted: int = roundi(WeaponData.at_level(_snare.targets, level))
	var seconds: float = WeaponData.at_level(_snare.root_seconds, level)
	# Inside the aura first, then the rest of the reach.
	var done: int = _tie(weapons, from, minf(weapons.aura_radius(), _snare.reach), wanted, seconds)
	if done < wanted:
		done += _tie(weapons, from, _snare.reach, wanted - done, seconds)
	# Nobody in reach: try again soon instead of wasting the throw.
	cooldown = WeaponData.at_level(_snare.interval, level) if done > 0 else 0.25
	tied += done


## Roots up to [param wanted] enemies within [param radius], nearest first, skipping the
## ones that are already held.
func _tie(weapons: WeaponSystem, from: Vector3, radius: float, wanted: int, seconds: float) -> int:
	var crowd: CrowdManager = weapons.crowd
	var count: int = crowd.get_units_in_radius(from, radius, CrowdManager.TEAM_ENEMY, _found)
	var done: int = 0
	while done < wanted:
		var best: int = -1
		var best_d2: float = INF
		for k: int in count:
			var j: int = _found[k]
			if crowd.status_left(j, CrowdManager.Status.ROOT) > 0.0:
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
		weapons.show_tracer(from + Vector3(0.0, 0.8, 0.0), at)
		if weapons.ground_effects != null:
			weapons.ground_effects.spawn(_snare.visual, at, CrowdManager.TEAM_ALLY, 1.0, 1.0, 1.0, 0.0, seconds / maxf(_snare.visual.lifetime, 0.01) if _snare.visual != null else 1.0)
		done += 1
	return done
