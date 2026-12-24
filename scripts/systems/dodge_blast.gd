class_name DodgeBlast
extends Node
## Runs DodgeBlastData: HazardSystem and the bosses say when the sock left an attack at the
## last instant; here it explodes. Quiet for the other socks.

const SOURCE: StringName = &"last_instant"

var data: DodgeBlastData
var hazards: HazardSystem
var guardian: Guardian
var actions: ActionSystem
## A blast won by rolling is the work of the Truque (Main sets it).
var ability: GuardianAbility
var effects: Effects
## Blasts so far (tests, run log).
var blasts: int = 0
## Dodges at the last instant in this wave.
var dodges: int = 0

## The window every sock has (ChimeConfig.dodge_window).
var least_window: float = 0.0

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
		EventBus.wave_ended.connect(_on_wave_ended)


func _physics_process(delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	hazards.dodge_window = maxf(data.window, least_window) + GameState.stats.value(StatModifierData.Stat.DODGE_WINDOW)


func damage() -> float:
	var stats: StatModifiers = GameState.stats
	return actions.scaled(data.damage, data.follows_enemy_hp) * stats.multiplier(StatModifierData.Stat.DODGE_BLAST) * stats.multiplier(StatModifierData.Stat.WEAPON_DAMAGE)


## Critical chance won in this wave.
func bonus() -> float:
	return minf(float(dodges) * data.crit_per_dodge, data.crit_most) if data != null else 0.0


func _refresh() -> void:
	if dodges > 0:
		GameState.stats.set_source(SOURCE, [StatModifierData.make(StatModifierData.Stat.WEAPON_CRIT, bonus())] as Array[StatModifierData], 1.0, true)
	else:
		GameState.stats.remove_source(SOURCE)


func _on_wave_ended(_wave: int) -> void:
	dodges = 0
	_refresh()


func blast(at: Vector3) -> void:
	if _wait > 0.0 or guardian.is_dead():
		return
	_wait = data.pause
	blasts += 1
	dodges += 1
	_refresh()
	var radius: float = data.radius * GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE)
	if ability != null and ability.rolled_lately():
		actions.source = CrowdManager.Source.TRICK
	var hits: int = actions.area_damage(at, radius, damage(), data.stun_seconds)
	actions.source = CrowdManager.Source.EFFECT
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
