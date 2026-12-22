class_name PulseWeaponRuntime
extends WeaponRuntime
## Runs a PulseWeaponData: stun on the enemies, timed bonuses on the allies.

const SOURCE_PREFIX: String = "pulse:"

var _pulse: PulseWeaponData
var _found: PackedInt32Array = PackedInt32Array()
var _buff_left: float = 0.0
## Waves so far (tests).
var pulses: int = 0


func _init(weapon_data: PulseWeaponData) -> void:
	super(weapon_data)
	_pulse = weapon_data


func tick(delta: float, weapons: WeaponSystem) -> void:
	if _buff_left > 0.0:
		_buff_left -= delta
		if _buff_left <= 0.0:
			GameState.stats.remove_source(_source())
	cooldown -= delta
	if cooldown > 0.0:
		return
	cooldown = WeaponData.at_level(_pulse.interval, level)
	pulses += 1
	var crowd: CrowdManager = weapons.crowd
	var from: Vector3 = weapons.guardian_position()
	var radius: float = WeaponData.at_level(_pulse.radius, level)
	var seconds: float = WeaponData.at_level(_pulse.buff_seconds, level)
	var stun: float = WeaponData.at_level(_pulse.stun_seconds, level)
	if stun > 0.0:
		if _found.size() != crowd.unit_capacity():
			_found.resize(crowd.unit_capacity())
		var count: int = crowd.get_units_in_radius(from, radius, CrowdManager.TEAM_ENEMY, _found)
		for k: int in count:
			crowd.apply_status(_found[k], CrowdManager.Status.STUN, stun)
	var haste: float = WeaponData.at_level(_pulse.ally_attack_speed, level)
	if haste > 0.0:
		_buff_left = seconds
		GameState.stats.set_source(_source(), [StatModifierData.make(StatModifierData.Stat.ALLY_ATTACK_SPEED, haste)] as Array[StatModifierData])
	var damage: float = WeaponData.at_level(_pulse.ally_damage, level)
	if damage > 0.0:
		crowd.buff_allies(from, radius, damage, seconds)
	if weapons.ground_effects != null and _pulse.visual != null:
		weapons.ground_effects.spawn(_pulse.visual, from, CrowdManager.TEAM_ALLY, 1.0, radius / maxf(_pulse.visual.radius, 0.01))
	if _pulse.sfx != &"":
		AudioManager.play_sfx(_pulse.sfx, 1.4)


func _source() -> StringName:
	return StringName(SOURCE_PREFIX + String(data.id))
