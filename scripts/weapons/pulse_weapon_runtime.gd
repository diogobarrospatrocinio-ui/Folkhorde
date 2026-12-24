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


func _init(weapon_data: PulseWeaponData) -> void:
	super(weapon_data)
	_pulse = weapon_data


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
	cooldown -= delta
	if cooldown > 0.0:
		return
	rest(WeaponData.at_level(_pulse.interval, level), weapons)
	pulses += 1
	weapons.show_blow(data)
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var radius: float = WeaponData.at_level(_pulse.radius, level) * reach_multiplier()
	weapons.show_pulse(data, from, radius)
	var seconds: float = WeaponData.at_level(_pulse.buff_seconds, level)
	var stun: float = WeaponData.at_level(_pulse.stun_seconds, level)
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
			weapons.hit_enemy(_found[k], blow)
		var boss: Boss = weapons.boss_in_reach(from, radius) if blow > 0.0 else null
		if boss != null:
			weapons.hit_boss(boss, blow)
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
	if _pulse.whole_horde:
		crowd.flash_allies(HOWL_FLASH_SECONDS)
	if weapons.ground_effects != null and _pulse.visual != null:
		weapons.ground_effects.spawn(_pulse.visual, from, CrowdManager.TEAM_ALLY, 1.0, radius / maxf(_pulse.visual.radius, 0.01))


func stop(_weapons: WeaponSystem) -> void:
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
