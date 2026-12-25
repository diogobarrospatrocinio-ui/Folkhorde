class_name OfferingSystem
extends Node
## The Oferenda: on the `offering` action (Shift / X), sacrifices OfferingConfig.force_cost
## of Legion Force of the most numerous type (CrowdManager.sacrifice_force documents which
## units go first) and runs that tribe's effect. Unlocked by Main at unlock_wave.

@export var config: OfferingConfig

var crowd: CrowdManager
var guardian: Guardian
var actions: ActionSystem
var effects: Effects
var unlocked: bool = false
var cooldown_left: float = 0.0
## Uses this run.
var uses: int = 0

var _echo: OfferingData
var _echo_power: float = 0.0
## Set for the holey sock: her Big Show spends freed toys instead of allies.
var freed: FreedPower
var _echo_left: float = 0.0
var _places: PackedVector3Array = PackedVector3Array()


func setup(crowd_manager: CrowdManager, guardian_node: Guardian, action_system: ActionSystem, effects_node: Effects) -> void:
	crowd = crowd_manager
	guardian = guardian_node
	actions = action_system
	effects = effects_node


func _physics_process(delta: float) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	_tick_echo(delta)
	if unlocked and Input.is_action_just_pressed(&"offering"):
		use()


func cooldown_total() -> float:
	return config.cooldown * GameState.stats.multiplier(StatModifierData.Stat.ABILITY_COOLDOWN)


## True when the cooldown is over and one tribe has enough Force.
func is_ready() -> bool:
	return unlocked and cooldown_left <= 0.0 and has_enough_force()


## How full it is, 0 to 1: what is still missing of the cooldown or of the Force, whichever is
## further away (the twelve marks of its button).
func charge() -> float:
	var rested: float = 1.0 - cooldown_left / maxf(cooldown_total(), 0.01)
	var type_index: int = crowd.most_numerous_type() if crowd != null else -1
	var force: int = freed.count if freed != null else (crowd.sacrificable_force(type_index) if type_index >= 0 else 0)
	return clampf(minf(rested, float(force) / float(maxi(force_cost(), 1))), 0.0, 1.0)


func has_enough_force() -> bool:
	if freed != null:
		return freed.count >= force_cost()
	var type_index: int = crowd.most_numerous_type() if crowd != null else -1
	return type_index >= 0 and crowd.sacrificable_force(type_index) >= force_cost()


## Force of each Oferenda in this run (Dons and relics change it).
func force_cost() -> int:
	if freed != null:
		return freed.show_cost()
	return maxi(config.force_cost + roundi(GameState.stats.value(StatModifierData.Stat.OFFERING_COST)), config.min_force_cost)


func offering_for(unit_id: StringName) -> OfferingData:
	for offering: OfferingData in config.offerings:
		if offering.unit != null and offering.unit.id == unit_id:
			return offering
	return null


## Sacrifices and runs the effect. Returns false if it is locked, recharging or the horde
## has no tribe with enough Force (nothing is spent then).
func use() -> bool:
	if not is_ready() or guardian == null or guardian.is_dead():
		return false
	if freed != null:
		return _use_freed()
	var type_index: int = crowd.most_numerous_type()
	var unit: UnitData = crowd.unit_types[type_index]
	var offering: OfferingData = offering_for(unit.id)
	if offering == null or offering.action == null:
		return false
	var cost: int = force_cost()
	if crowd.sacrifice_force(type_index, cost, _places) <= 0:
		return false
	print("[offering] %s: %d of Force from %d units" % [unit.id, cost, _places.size()])
	_perform(offering, unit.id, cost)
	return true


## The holey sock: the toys set free in this wave give the show.
func _use_freed() -> bool:
	var cost: int = force_cost()
	if not freed.spend(cost):
		return false
	_places.clear()
	print("[offering] freed: %d toys" % cost)
	_perform(freed.data.show, &"", cost)
	return true


func _perform(offering: OfferingData, unit_id: StringName, cost: int) -> void:
	cooldown_left = cooldown_total()
	uses += 1
	_run(offering, unit_id, 1.0)
	EventBus.offering_used.emit(unit_id, cost)
	var echo: float = GameState.stats.value(StatModifierData.Stat.OFFERING_ECHO)
	if echo > 0.0:
		_echo = offering
		_echo_power = echo
		_echo_left = config.echo_seconds
	_show(offering)


func _run(offering: OfferingData, unit_id: StringName, power: float) -> void:
	actions.offering_power = power * GameState.stats.multiplier(StatModifierData.Stat.OFFERING_POWER)
	offering.action.run(actions, guardian.global_position, unit_id)
	actions.offering_power = 1.0


## The Oferenda comes back once, weaker (StatModifierData.Stat.OFFERING_ECHO).
func _tick_echo(delta: float) -> void:
	if _echo == null:
		return
	_echo_left -= delta
	if _echo_left > 0.0:
		return
	var offering: OfferingData = _echo
	_echo = null
	if guardian.is_dead():
		return
	_run(offering, offering.unit.id if offering.unit != null else &"", _echo_power)
	AudioManager.play_sfx(offering.sfx, 1.15)


func _show(offering: OfferingData) -> void:
	if effects == null:
		return
	var juice: JuiceConfig = effects.juice.config
	for at: Vector3 in _places:
		effects.particles.burst(at, juice.leaf_color, juice.particles_per_death, 4.0, 1.4, ParticlePool.Shape.SCRAP)
		effects.strikes.flower(at, juice.flower_radius, juice.flower_color, juice.flower_seconds)
	var center: Vector3 = guardian.global_position
	effects.light.play(center, juice.conversion_particle_color, juice.light_burst_radius, juice.light_burst_seconds)
	effects.strikes.draw(Strikes.Kind.WAVE, Vector3(center.x, Strikes.GROUND_HEIGHT, center.z), juice.light_burst_radius, juice.wave_color, juice.wave_seconds)
	effects.overlay.big_text(tr(offering.name_key), config.text_seconds, config.text_color, config.text_font_size)
	if effects.juice.camera != null:
		effects.juice.camera.add_trauma(config.trauma)
	AudioManager.play_sfx(offering.sfx)
