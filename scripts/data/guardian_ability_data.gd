class_name GuardianAbilityData
extends Resource
## Active ability of a Guardian (`ability` action). For a while it adds stat modifiers to the
## whole horde (Iberê's Grito da Mata: +50% speed and damage for 5 s). Other kinds of ability
## override begin and finish (RallyAbilityData).

@export var id: StringName = &""
@export var name_key: StringName = &""
## Picture on its button.
@export var icon: Texture2D
@export_range(0.0, 600.0, 0.5, "suffix:s") var cooldown: float = 15.0
@export_range(0.1, 120.0, 0.1, "suffix:s") var duration: float = 5.0
@export var modifiers: Array[StatModifierData] = []
## Wave shown on the ground around the Guardian (a zone without damage), or null.
@export var visual: GroundEffectData
@export var sfx: StringName = &"boss_howl"


## Runs when the ability is used, after the modifiers are on.
func begin(runner: GuardianAbility) -> void:
	if runner.ground_effects != null:
		runner.ground_effects.spawn(visual, runner.guardian.global_position, CrowdManager.TEAM_ALLY)


## Runs when `duration` is over.
func finish(_runner: GuardianAbility) -> void:
	pass
