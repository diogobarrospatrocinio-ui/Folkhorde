class_name GuardianAbility
extends Node
## Runs the Guardian's active ability (GuardianData.ability): input, cooldown and the timed
## modifiers in GameState.stats. Child of the game scene, set up by Main.

const SOURCE: StringName = &"guardian_ability"

var guardian: Guardian
var crowd: CrowdManager
var ground_effects: GroundEffects
## Runs the damage of the abilities that have some (Main sets it).
var actions: ActionSystem
## Place chosen by the ability in use (Chamado) and how many enemies it hit last time.
var target: Vector3 = Vector3.ZERO
var last_hits: int = 0
var cooldown_left: float = 0.0
var active_left: float = 0.0
var uses: int = 0
## A menu just closed: the same button (A, Space) chose in it, so it must be released first.
var _wait_for_release: bool = false


func setup(guardian_node: Guardian, crowd_manager: CrowdManager, ground: GroundEffects) -> void:
	guardian = guardian_node
	crowd = crowd_manager
	ground_effects = ground


func data() -> GuardianAbilityData:
	return guardian.data.ability if guardian != null and guardian.data != null else null


func _physics_process(delta: float) -> void:
	step(delta)
	if _wait_for_release:
		_wait_for_release = Input.is_action_pressed(&"ability")
	elif Input.is_action_just_pressed(&"ability"):
		use()


## Main calls it when the game goes on after a menu.
func hold_input() -> void:
	_wait_for_release = true


## Timers. Public so tests can drive it.
func step(delta: float) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	if active_left > 0.0:
		active_left -= delta
		if active_left <= 0.0:
			GameState.stats.remove_source(SOURCE)
			if not guardian.is_dead():
				data().finish(self)


## A place [param distance] metres ahead of the Guardian, inside the arena.
func place_ahead(distance: float) -> Vector3:
	var forward: Vector2 = crowd.guardian_forward
	var p: Vector3 = guardian.global_position + Vector3(forward.x, 0.0, forward.y) * distance
	var limit: float = crowd.arena_half_size() - 1.0
	return Vector3(clampf(p.x, -limit, limit), 0.0, clampf(p.z, -limit, limit))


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
	GameState.stats.set_source(SOURCE, ability.modifiers, 1.0, true)
	crowd.flash_allies(0.3)
	ability.begin(self)
	AudioManager.play_sfx(ability.sfx, 1.2)
	EventBus.guardian_ability_used.emit(ability.id)
	return true
