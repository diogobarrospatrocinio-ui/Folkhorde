class_name GuardianAbility
extends Node
## Runs the Guardian's active ability (GuardianData.ability): input, cooldown and the timed
## modifiers in GameState.stats. Child of the game scene, set up by Main.

const SOURCE: StringName = &"guardian_ability"

var guardian: Guardian
var crowd: CrowdManager
var ground_effects: GroundEffects
var cooldown_left: float = 0.0
var active_left: float = 0.0
var uses: int = 0


func setup(guardian_node: Guardian, crowd_manager: CrowdManager, ground: GroundEffects) -> void:
	guardian = guardian_node
	crowd = crowd_manager
	ground_effects = ground


func data() -> GuardianAbilityData:
	return guardian.data.ability if guardian != null and guardian.data != null else null


func _physics_process(delta: float) -> void:
	step(delta)
	if Input.is_action_just_pressed(&"ability"):
		use()


## Timers. Public so tests can drive it.
func step(delta: float) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	if active_left > 0.0:
		active_left -= delta
		if active_left <= 0.0:
			GameState.stats.remove_source(SOURCE)


func cooldown_total() -> float:
	return data().cooldown * GameState.stats.multiplier(StatModifierData.Stat.ABILITY_COOLDOWN)


func is_ready() -> bool:
	return data() != null and cooldown_left <= 0.0


func use() -> bool:
	if not is_ready() or guardian.is_dead():
		return false
	var ability: GuardianAbilityData = data()
	cooldown_left = cooldown_total()
	active_left = ability.duration
	uses += 1
	GameState.stats.set_source(SOURCE, ability.modifiers)
	crowd.flash_allies(0.3)
	if ground_effects != null:
		ground_effects.spawn(ability.visual, guardian.global_position, CrowdManager.TEAM_ALLY)
	AudioManager.play_sfx(ability.sfx, 1.2)
	EventBus.guardian_ability_used.emit(ability.id)
	return true
