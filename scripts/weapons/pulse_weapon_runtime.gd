class_name PulseWeaponRuntime
extends WeaponRuntime
## Runs a PulseWeaponData: stun on the enemies, timed bonuses on the allies.

const SOURCE_PREFIX: String = "pulse:"
## Radius that covers the whole arena, and seconds between two looks at the stunned enemies.
const WHOLE_ARENA: float = 100.0
const WATCH_INTERVAL: float = 0.2

## Flash of the allies on every beat that reaches the whole horde.
const HOWL_FLASH_SECONDS: float = 0.35

var _pulse: PulseWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _buff_left: float = 0.0
## Seconds left of watching the stunned enemies (convert_below_hp) and to the next look.
var _watch_left: float = 0.0
var _watch_tick: float = 0.0
## Waves and conversions so far (tests).
var pulses: int = 0
var converted: int = 0
var strong: int = 0
var landings: int = 0
## The allies that are in the air now, until they land.
const MOST_JUMPING: int = 28
const JUMP_SECONDS: float = 0.3
const JUMP_HEIGHT: float = 1.5
const JUMP_LENGTH: float = 0.9
const LANDING_RADIUS: float = 1.3
var _jumping: PackedInt32Array = PackedInt32Array()
var _jumping_count: int = 0
var _landing_left: float = -1.0
var _landed_on: PackedByteArray = PackedByteArray()
var _blow: float = 0.0
var _echo_radius: float = 0.0


func _init(weapon_data: PulseWeaponData) -> void:
	super(weapon_data)
	_pulse = weapon_data
	_jumping.resize(MOST_JUMPING)


func tick(delta: float, weapons: WeaponSystem) -> void:
	if _buff_left > 0.0:
		_buff_left -= delta
		if _buff_left <= 0.0:
			GameState.stats.remove_source(_source())
	if _watch_left > 0.0:
		_watch_left -= delta
		_watch_tick -= delta
		if _watch_tick <= 0.0:
			_watch_tick = WATCH_INTERVAL
			_convert_weak(weapons)
	if _landing_left >= 0.0:
		_landing_left -= delta
		if _landing_left < 0.0:
			_land(weapons)
	cooldown -= delta
	if cooldown > 0.0:
		return
	rest(WeaponData.at_level(_pulse.interval, level), weapons)
	pulses += 1
	weapons.show_blow(data)
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	goes_off(aim)
	var radius: float = WeaponData.at_level(_pulse.radius, level) * reach_factor()
	weapons.show_pulse(data, from, radius)
	if weapons.props != null and data.look.act == WeaponLookData.Act.SHAKE:
		weapons.props.scatter(WeaponProps.Shape.NOTE, weapons.hold_point(self) + Vector3(0.0, 1.2, 0.0), 3, 2.6, 0.7, data.look.mark_color, 0.8, 0.4)
	var seconds: float = WeaponData.at_level(_pulse.buff_seconds, level)
	var stun: float = WeaponData.at_level(_pulse.stun_seconds, level)
	var every: int = roundi(WeaponData.at_level(_pulse.strong_every, level))
	if every > 0 and pulses % every == 0:
		strong += 1
		stun *= 2.0
		weapons.show_pulse(data, from, radius * 0.6)
	if _found.size() != crowd.unit_capacity():
		_found.resize(crowd.unit_capacity())
	var blow: float = damage_of(_pulse.damage, weapons)
	if stun > 0.0 or blow > 0.0:
		var count: int = crowd.get_units_in_radius(from, radius, CrowdManager.TEAM_ENEMY, _found)
		for k: int in count:
			if stun > 0.0:
				crowd.apply_status(_found[k], CrowdManager.Status.STUN, stun)
			if blow <= 0.0:
				continue
			# Who would fall to this blow joins instead (Canto do Uirapuru).
			if _pulse.convert_below_hp > 0.0 and not crowd.is_elite(_found[k]) and crowd.get_hp(_found[k]) <= blow and crowd.charm_unit(_found[k], &"evolution"):
				converted += 1
				continue
			weapons.leave_mark(crowd.get_unit_position(_found[k]))
			weapons.hit_enemy(_found[k], blow)
		var boss: Boss = weapons.boss_in_reach(from, radius) if blow > 0.0 else null
		if boss != null:
			weapons.leave_mark(weapons.hit_boss(boss, blow), Vector2.ZERO, 1.6)
		if _pulse.convert_below_hp > 0.0 and stun > 0.0:
			_watch_left = stun
			_watch_tick = WATCH_INTERVAL
			_convert_weak(weapons)
	var haste: float = WeaponData.at_level(_pulse.ally_attack_speed, level)
	if haste > 0.0:
		_buff_left = seconds
		GameState.stats.set_source(_source(), [StatModifierData.make(StatModifierData.Stat.ALLY_ATTACK_SPEED, haste)] as Array[StatModifierData], 1.0, true)
	var damage: float = WeaponData.at_level(_pulse.ally_damage, level)
	if damage > 0.0:
		crowd.buff_allies(from, WHOLE_ARENA if _pulse.whole_horde else radius, damage, seconds)
	var steal: float = WeaponData.at_level(_pulse.ally_lifesteal, level)
	if steal > 0.0:
		crowd.set_horde_lifesteal(steal, seconds)
	if WeaponData.at_level(_pulse.crew_jump, level) > 0.0:
		_blow = blow
		if crowd.no_allies:
			# Nobody to jump: the floor beats back, on everyone in reach.
			_jumping_count = 0
			_echo_radius = radius
			_landing_left = JUMP_SECONDS
		else:
			_jump(weapons, from, radius)
	if _pulse.whole_horde:
		crowd.flash_allies(HOWL_FLASH_SECONDS)
	if weapons.ground_effects != null and _pulse.visual != null:
		weapons.ground_effects.spawn(_pulse.visual, from, CrowdManager.TEAM_ALLY, 1.0, radius / maxf(_pulse.visual.radius, 0.01))


## The crew jumps with the drum...
func _jump(weapons: WeaponSystem, from: Vector3, radius: float) -> void:
	var crowd: CrowdManager = weapons.crowd
	var count: int = crowd.get_units_in_radius(from, radius, CrowdManager.TEAM_ALLY, _found)
	_jumping_count = 0
	for k: int in mini(count, MOST_JUMPING):
		var j: int = _found[k]
		var p: Vector3 = crowd.get_unit_position(j)
		var out: Vector3 = Vector3(p.x - from.x, 0.0, p.z - from.z).normalized()
		if out != Vector3.ZERO and crowd.start_lunge(j, p + out * JUMP_LENGTH, JUMP_LENGTH / JUMP_SECONDS, 1.0, JUMP_HEIGHT):
			_jumping[_jumping_count] = j
			_jumping_count += 1
	_landing_left = JUMP_SECONDS


## ...and hurts whoever is where it lands, each enemy once.
func _land(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var damage: float = _blow * WeaponData.at_level(_pulse.crew_jump, level)
	if _landed_on.size() != crowd.unit_capacity():
		_landed_on.resize(crowd.unit_capacity())
	_landed_on.fill(0)
	if crowd.no_allies:
		_beat_back(weapons, damage)
		return
	for n: int in _jumping_count:
		var ally: int = _jumping[n]
		if not crowd.is_alive(ally) or crowd.get_team(ally) != CrowdManager.TEAM_ALLY:
			continue
		var at: Vector3 = crowd.get_unit_position(ally)
		weapons.leave_mark(at, Vector2.ZERO, 0.8)
		var count: int = crowd.get_units_in_radius(at, LANDING_RADIUS, CrowdManager.TEAM_ENEMY, _found)
		for k: int in count:
			var j: int = _found[k]
			if _landed_on[j] == 0 and crowd.is_alive(j):
				_landed_on[j] = 1
				landings += 1
				weapons.hit_enemy(j, damage)


func _beat_back(weapons: WeaponSystem, damage: float) -> void:
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	weapons.show_pulse(data, from, _echo_radius * 0.7)
	var count: int = crowd.get_units_in_radius(from, _echo_radius, CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		if crowd.is_alive(_found[k]):
			landings += 1
			weapons.hit_enemy(_found[k], damage)


func stop(weapons: WeaponSystem) -> void:
	super(weapons)
	_landing_left = -1.0
	GameState.stats.remove_source(_source())


## Canto do Uirapuru: the stunned enemies that are nearly down change sides. An elite does
## not (it has to fall, and then it sets off its wave).
func _convert_weak(weapons: WeaponSystem) -> void:
	var crowd: CrowdManager = weapons.crowd
	var count: int = crowd.get_units_in_radius(weapons.guardian_position(), WeaponData.at_level(_pulse.radius, level), CrowdManager.TEAM_ENEMY, _found)
	for k: int in count:
		var j: int = _found[k]
		if not crowd.is_alive(j) or crowd.is_elite(j) or crowd.status_left(j, CrowdManager.Status.STUN) <= 0.0:
			continue
		if crowd.get_hp(j) < crowd.get_max_hp(j) * _pulse.convert_below_hp and crowd.charm_unit(j, &"evolution"):
			converted += 1


func _source() -> StringName:
	return StringName("%s%s:%d" % [SOURCE_PREFIX, data.id, copy])
