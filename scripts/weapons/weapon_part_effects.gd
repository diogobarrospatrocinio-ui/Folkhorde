class_name WeaponPartEffects
extends RefCounted
## What a piece of toy sewn onto a weapon does with each blow (WeaponPartData): the jump to
## another enemy, the wound, the pull, the stun, the fire. Owned by WeaponSystem; everything
## counts as damage of the weapons.

const MOST_WOUNDS: int = 48
const WOUND_EVERY: float = 0.25
const JUMP_HEIGHT: float = 0.8
## Drawings of a piece closer in time than this are skipped.
const SHOW_REST: float = 0.12

## Blows that did something, wounds opened (tests, report).
var applied_total: int = 0
var wounds_total: int = 0
var jumps_total: int = 0

var _clock: float = 0.0
var _found: PackedInt32Array = PackedInt32Array()
var _next_show: float = 0.0
## Per piece (unit id): when its fire, or its blow through a zone, is ready again.
var _ready_at: Dictionary[StringName, float] = {}
# --- Open wounds ---
var _wounded: PackedInt32Array = PackedInt32Array()
var _wound_dps: PackedFloat32Array = PackedFloat32Array()
var _wound_ends: PackedFloat32Array = PackedFloat32Array()
var _wound_color: PackedColorArray = PackedColorArray()
## The weapon that opened each one (WeaponLedger).
var _wound_ledger: PackedInt32Array = PackedInt32Array()
var _wound_timer: float = 0.0


## Weapons that work through zones would hit too often: one blow at a time.
func is_ready(part: WeaponPartData) -> bool:
	return _clock >= _ready_at.get(part.unit.id, 0.0)


func apply(part: WeaponPartData, weapons: WeaponSystem, target: int, at: Vector3, amount: float, critical: bool) -> void:
	var crowd: CrowdManager = weapons.crowd
	applied_total += 1
	_show(part, weapons, at)
	if part.jumps > 0:
		_jump(part, weapons, target, at, amount * part.jump_damage)
	if part.fire != null and is_ready(part) and weapons.ground_effects != null:
		_ready_at[part.unit.id] = _clock + part.fire_rest
		weapons.ground_effects.spawn(part.fire, Vector3(at.x, 0.0, at.z), CrowdManager.TEAM_ALLY, weapons.damage_multiplier())
	elif part.fire == null:
		_ready_at[part.unit.id] = _clock + part.fire_rest
	if not crowd.is_alive(target) or crowd.get_team(target) != CrowdManager.TEAM_ENEMY:
		return
	if part.wound_seconds > 0.0 and critical:
		_wound(part, target, amount, crowd.dealt_to)
	if part.stun_chance > 0.0 and GameState.rng_combat.randf() < part.stun_chance:
		crowd.apply_status(target, CrowdManager.Status.STUN, part.stun_seconds)
	if part.pull_speed > 0.0 and not crowd.is_elite(target):
		crowd.pull_unit(target, weapons.guardian_position(), part.pull_seconds, part.pull_speed)


func step(delta: float, weapons: WeaponSystem) -> void:
	_clock += delta
	_wound_timer -= delta
	if _wound_timer > 0.0 or _wounded.is_empty():
		return
	_wound_timer = WOUND_EVERY
	var crowd: CrowdManager = weapons.crowd
	for k: int in range(_wounded.size() - 1, -1, -1):
		var j: int = _wounded[k]
		if _clock > _wound_ends[k] or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
			_wounded.remove_at(k)
			_wound_dps.remove_at(k)
			_wound_ends.remove_at(k)
			_wound_color.remove_at(k)
			_wound_ledger.remove_at(k)
			continue
		if weapons.particles != null:
			weapons.particles.burst(crowd.get_unit_position(j) + Vector3(0.0, 0.5, 0.0), _wound_color[k], 1, 2.0, 1.0)
		crowd.dealt_to = _wound_ledger[k]
		crowd.damage_unit(j, _wound_dps[k] * WOUND_EVERY, CrowdManager.TEAM_ALLY)
	crowd.dealt_to = -1


func _jump(part: WeaponPartData, weapons: WeaponSystem, target: int, at: Vector3, amount: float) -> void:
	var crowd: CrowdManager = weapons.crowd
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var count: int = crowd.get_units_in_radius(at, part.jump_reach, CrowdManager.TEAM_ENEMY, _found)
	for n: int in part.jumps:
		var best: int = -1
		var best_d: float = INF
		for k: int in count:
			var j: int = _found[k]
			if j == target or j < 0 or not crowd.is_alive(j) or crowd.get_team(j) != CrowdManager.TEAM_ENEMY:
				continue
			var d: float = at.distance_squared_to(crowd.get_unit_position(j))
			if d < best_d:
				best_d = d
				best = k
		if best < 0:
			return
		var next: int = _found[best]
		_found[best] = -1
		var to: Vector3 = crowd.get_unit_position(next)
		jumps_total += 1
		if weapons.strikes != null:
			weapons.strikes.streak(Vector3(at.x, JUMP_HEIGHT, at.z), Vector3(to.x, JUMP_HEIGHT, to.z), part.color, 0.22, 0.22)
		if weapons.damage_numbers != null:
			weapons.damage_numbers.show_number(Vector3(to.x, crowd.get_unit_top(next) + 0.3, to.z), amount, part.color)
		crowd.damage_unit(next, amount, CrowdManager.TEAM_ALLY)


func _wound(part: WeaponPartData, target: int, amount: float, ledger: int) -> void:
	var dps: float = amount * part.wound_damage / part.wound_seconds
	var k: int = _wounded.find(target)
	if k < 0:
		if _wounded.size() >= MOST_WOUNDS:
			return
		_wounded.append(target)
		_wound_dps.append(dps)
		_wound_ends.append(_clock + part.wound_seconds)
		_wound_color.append(part.color)
		_wound_ledger.append(ledger)
	else:
		_wound_dps[k] = maxf(_wound_dps[k], dps)
		_wound_ends[k] = _clock + part.wound_seconds
	wounds_total += 1


func _show(part: WeaponPartData, weapons: WeaponSystem, at: Vector3) -> void:
	if _clock < _next_show:
		return
	_next_show = _clock + SHOW_REST
	if weapons.particles != null:
		weapons.particles.burst(at + Vector3(0.0, 0.7, 0.0), part.color, 3, 3.5, 1.3, ParticlePool.Shape.SCRAP)
