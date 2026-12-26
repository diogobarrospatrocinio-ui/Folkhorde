class_name DodgeBlast
extends Node
## Runs DodgeBlastData: while the mark the baby sock stands in is golden (HazardSystem.open_for)
## she can leave it, and a bubblegum balloon swells and bursts where she was. For the other socks
## the same dodge only gleams a little and goes "tic" (it still winds the clock).

const SOURCE: StringName = &"last_instant"
const SMALL_GLEAM: Color = Color(1.0, 0.93, 0.7)
const SMALL_GLEAM_SECONDS: float = 0.26
const CONFETTI: Array[Color] = [Color(1.0, 0.82, 0.25), Color(0.4, 0.85, 0.95), Color(0.55, 0.9, 0.45), Color(1.0, 0.5, 0.35)]
const WORD_SIZE: int = 58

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
## Balloons that burst, and toys they hit (tests).
var bursts: int = 0

## The window every sock has (ChimeConfig.dodge_window).
var least_window: float = 0.0

var _wait: float = 0.0
var _slow_wait: float = 0.0
var _warned: bool = false
# Balloons that are swelling: where, how long, won by the Truque.
var _balloon_at: PackedVector3Array = PackedVector3Array()
var _balloon_left: PackedFloat32Array = PackedFloat32Array()
var _balloon_trick: PackedByteArray = PackedByteArray()
var _found: PackedInt32Array = PackedInt32Array()


func setup(guardian_node: Guardian, hazard_system: HazardSystem, action_system: ActionSystem, effects_node: Effects) -> void:
	guardian = guardian_node
	hazards = hazard_system
	actions = action_system
	effects = effects_node
	data = guardian.data.dodge_blast
	set_physics_process(data != null)
	hazards.shows_gold = data != null
	if data != null:
		hazards.perfect_dodge.connect(blast)
		EventBus.wave_ended.connect(_on_wave_ended)
	else:
		hazards.perfect_dodge.connect(_small_dodge)


func _physics_process(delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	_slow_wait = maxf(_slow_wait - delta, 0.0)
	hazards.dodge_window = window()
	_warn(hazards.open_for() < INF and not guardian.is_dead())
	for k: int in range(_balloon_at.size() - 1, -1, -1):
		_balloon_left[k] -= delta
		if _balloon_left[k] <= 0.0:
			var at: Vector3 = _balloon_at[k]
			var by_trick: bool = _balloon_trick[k] != 0
			_balloon_at.remove_at(k)
			_balloon_left.remove_at(k)
			_balloon_trick.remove_at(k)
			_burst(at, by_trick)


func window() -> float:
	return maxf(data.window, least_window) + GameState.stats.value(StatModifierData.Stat.DODGE_WINDOW)


## The "!" over her head and the rattle, once for each golden moment.
func _warn(now: bool) -> void:
	if now == _warned:
		return
	_warned = now
	if now:
		AudioManager.play_sfx(data.warning_sfx)
	if effects != null:
		effects.words.alert(now)


func damage() -> float:
	var stats: StatModifiers = GameState.stats
	return actions.scaled(data.damage, data.follows_enemy_hp) * stats.multiplier(StatModifierData.Stat.DODGE_BLAST) * stats.multiplier(StatModifierData.Stat.WEAPON_DAMAGE)


func radius() -> float:
	return data.radius * GameState.stats.multiplier(StatModifierData.Stat.WEAPON_RANGE)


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
	_balloon_at.clear()
	_balloon_left.clear()
	_balloon_trick.clear()
	_warn(false)
	_refresh()


## She left a golden mark: the balloon stays at [param at], the place she was.
func blast(at: Vector3) -> void:
	if _wait > 0.0 or guardian.is_dead():
		return
	_wait = data.pause
	blasts += 1
	dodges += 1
	_refresh()
	guardian.heal(GameState.stats.value(StatModifierData.Stat.DODGE_HEAL))
	guardian.play_motion(&"spin")
	_balloon_at.append(at)
	_balloon_left.append(data.swell_seconds)
	_balloon_trick.append(1 if ability != null and ability.rolled_lately() else 0)
	if effects == null:
		return
	effects.bits.balloon(at, data.swell_seconds, radius(), data.gum)
	effects.words.say(tr(&"POWER_PHEW") if dodges == 1 else tr(&"POWER_PHEW_AGAIN") % dodges, SockBits.GOLD, WORD_SIZE)
	if not Settings.reduced_shake and _slow_wait <= 0.0:
		_slow_wait = data.slow_pause
		effects.time_scale.slow_motion(data.slow_seconds, data.slow_scale)


func _burst(at: Vector3, by_trick: bool) -> void:
	bursts += 1
	var reach: float = radius()
	var crowd: CrowdManager = actions.crowd
	_found.resize(maxi(_found.size(), crowd.unit_capacity()))
	var near: PackedInt32Array = _found.slice(0, crowd.get_units_in_radius(at, reach, CrowdManager.TEAM_ENEMY, _found))
	var amount: float = damage()
	for unit: int in near:
		if effects != null:
			var p: Vector3 = crowd.get_unit_position(unit)
			effects.damage_numbers.show_number(Vector3(p.x, crowd.get_unit_top(unit), p.z), amount)
	if by_trick:
		actions.source = CrowdManager.Source.TRICK
	var hits: int = actions.area_damage(at, reach, amount, data.stun_seconds)
	actions.source = CrowdManager.Source.EFFECT
	for unit: int in near:
		if crowd.is_alive(unit) and crowd.get_team(unit) == CrowdManager.TEAM_ENEMY:
			crowd.push_unit(unit, at, data.push)
	print("[dodge] blast %d hit %d" % [bursts, hits])
	EventBus.dodge_blast.emit(at, hits)
	AudioManager.play_sfx(data.sfx)
	if effects == null:
		return
	for color: Color in CONFETTI:
		effects.particles.burst(at + Vector3(0.0, 1.0, 0.0), color, 5, 4.0, 1.5, ParticlePool.Shape.SCRAP)
	effects.strikes.draw(Strikes.Kind.WAVE, Vector3(at.x, Strikes.GROUND_HEIGHT, at.z), reach, data.color, effects.juice.config.wave_seconds)
	EventBus.strong_hit.emit(at, 1.0)


func _small_dodge(_at: Vector3) -> void:
	AudioManager.play_sfx(&"dodge_tic")
	if effects != null:
		var here: Vector3 = guardian.global_position
		effects.strikes.draw(Strikes.Kind.STAR, Vector3(here.x, 1.2, here.z), 0.9, SMALL_GLEAM, SMALL_GLEAM_SECONDS)
