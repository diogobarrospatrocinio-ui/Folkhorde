class_name RallyAbilityData
extends GuardianAbilityData
## Jaci's Chamado (design section 5): the whole horde rushes to a place ahead of the Guardian
## and hits everything there when it arrives (at the end of `duration`). The bigger the
## Legion Force, the harder the blow.

@export_group("Rush")
@export_range(1.0, 30.0, 0.1, "suffix:m") var distance: float = 6.5
@export_range(1.0, 6.0, 0.1) var speed_multiplier: float = 2.6
@export_group("Arrival")
@export_range(0.5, 20.0, 0.1, "suffix:m") var radius: float = 5.0
@export_range(0.0, 1000.0, 0.5) var damage: float = 12.0
@export_range(0.0, 10.0, 0.01) var damage_per_force: float = 0.12
@export var follows_enemy_hp: bool = true
@export_range(0.0, 5.0, 0.05, "suffix:s") var stun_seconds: float = 0.4
@export var arrival_visual: GroundEffectData
@export var arrival_sfx: StringName = &"boss_slam"


func begin(runner: GuardianAbility) -> void:
	runner.target = runner.place_ahead(distance)
	runner.crowd.rally(runner.target, duration, speed_multiplier)
	if runner.ground_effects != null:
		runner.ground_effects.spawn(visual, runner.target, CrowdManager.TEAM_ALLY)


func finish(runner: GuardianAbility) -> void:
	if runner.actions == null:
		return
	var amount: float = damage + damage_per_force * float(runner.crowd.legion_force)
	runner.last_hits = runner.actions.area_damage(runner.target, radius, runner.actions.scaled(amount, follows_enemy_hp), stun_seconds)
	runner.actions.show_zone(arrival_visual, runner.target)
	AudioManager.play_sfx(arrival_sfx)
	EventBus.strong_hit.emit(runner.target, 1.0)
