class_name DodgeBlast
extends Node
## Runs DodgeBlastData: HazardSystem and the bosses say when the sock left an attack at the
## last instant; here it explodes. Quiet for the other socks.

var data: DodgeBlastData
var hazards: HazardSystem
var guardian: Guardian
var actions: ActionSystem
var effects: Effects
## Blasts so far (tests, run log).
var blasts: int = 0

var _wait: float = 0.0


func setup(guardian_node: Guardian, hazard_system: HazardSystem, action_system: ActionSystem, effects_node: Effects) -> void:
	guardian = guardian_node
	hazards = hazard_system
	actions = action_system
	effects = effects_node
	data = guardian.data.dodge_blast
	set_physics_process(data != null)
	if data != null:
		hazards.perfect_dodge.connect(blast)


func _physics_process(delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	hazards.dodge_window = data.window + GameState.stats.value(StatModifierData.Stat.DODGE_WINDOW)


func damage() -> float:
	var stats: StatModifiers = GameState.stats
	return actions.scaled(data.damage, data.follows_enemy_hp) * stats.multiplier(StatModifierData.Stat.DODGE_BLAST) * stats.multiplier(StatModifierData.Stat.WEAPON_DAMAGE)


func blast(at: Vector3) -> void:
	if _wait > 0.0 or guardian.is_dead():
		return
	_wait = data.pause
	blasts += 1
	var radius: float = data.radius * GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE)
	var hits: int = actions.area_damage(at, radius, damage(), data.stun_seconds)
	guardian.heal(GameState.stats.value(StatModifierData.Stat.DODGE_HEAL))
	print("[dodge] blast %d hit %d" % [blasts, hits])
	EventBus.dodge_blast.emit(at, hits)
	AudioManager.play_sfx(data.sfx)
	guardian.play_motion(&"spin")
	if effects == null:
		return
	var juice: JuiceConfig = effects.juice.config
	effects.strikes.draw(Strikes.Kind.WAVE, Vector3(at.x, Strikes.GROUND_HEIGHT, at.z), radius, data.color, juice.wave_seconds)
	effects.strikes.draw(Strikes.Kind.STAR, Vector3(at.x, 1.0, at.z), radius * 0.5, data.color, effects.strikes.config.star_seconds)
	effects.light.play(at, data.color, radius, juice.light_burst_seconds)
	EventBus.strong_hit.emit(at, 1.0)
