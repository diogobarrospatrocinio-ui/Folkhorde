class_name FreedPower
extends Node
## Runs FreedPowerData: counts the toys set free in this wave and keeps the bonus of the
## weapons in GameState.stats. Quiet for the socks that have allies.

const SOURCE: StringName = &"freed_toys"
## The bonus follows the count at most this often (a great wave frees dozens in one tick).
const REFRESH_SECONDS: float = 0.1

var data: FreedPowerData
## Toys of this wave (each one may count more than once, see each_counts), and of the run.
var count: int = 0
var total: int = 0
## Bonus brought from the wave before.
var kept: float = 0.0
## What each toy is worth now: more while the Luz Acesa is on.
var each_counts: int = 1

## All sewn up: the bonus is at its limit (until the wave ends).
var is_mended: bool = false
var effects: Effects

var _guardian: Guardian
## Toys since the last life given back.
var _to_heal: int = 0
var _timer: float = 0.0
var _shown: float = -1.0
## What is seen of the bonus (0..1): it follows it at this speed, so the holes that open again when
## a wave begins are seen.
var _seen: float = -1.0
var _threads_now: int = 0

const SEE_SPEED: float = 0.7
## A great wave frees dozens in one tick: only so many threads are drawn.
const THREADS_PER_TICK: int = 5
const WORD_SIZE: int = 62
const HEART_SIZE: int = 40
const GLOW: float = 0.9


func setup(guardian: Guardian, effects_node: Effects = null) -> void:
	_guardian = guardian
	effects = effects_node
	data = guardian.data.freed_power
	set_physics_process(data != null)
	if data == null:
		return
	EventBus.unit_converted.connect(_on_freed)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.wave_started.connect(_on_wave_started)
	if effects != null:
		effects.bits.arrived.connect(_on_arrived)


func _on_freed(_unit_type: StringName, at: Vector3, _source: StringName) -> void:
	_count_one(at)


func _count_one(at: Vector3) -> void:
	if effects != null and _threads_now < THREADS_PER_TICK:
		_threads_now += 1
		effects.bits.thread(at)
	total += 1
	count += each_counts
	if _guardian != null and _guardian.crowd != null:
		_guardian.crowd.toys_freed += each_counts
	_to_heal += 1
	if _to_heal >= data.toys_per_heal:
		_to_heal = 0
		_guardian.heal(data.heal)
		if effects != null:
			effects.bits.heart(at)


func _on_arrived(kind: SockBits.Kind) -> void:
	if kind == SockBits.Kind.HEART:
		AudioManager.play_sfx(&"heart_back")
		effects.words.say(tr(&"POWER_HEART") % roundi(data.heal), SockBits.HEART_RED, HEART_SIZE)
	elif kind == SockBits.Kind.THREAD:
		AudioManager.play_sfx(&"thread_sews")


## Weapon damage given by the toys of this wave (0.5 = +50%).
func bonus() -> float:
	return minf(kept + float(count) * each(), most()) if data != null else 0.0


func each() -> float:
	return data.per_toy * GameState.stats.multiplier(StatModifierData.Stat.FREED_POWER)


func most() -> float:
	return data.most * GameState.stats.multiplier(StatModifierData.Stat.FREED_POWER)


func _physics_process(delta: float) -> void:
	_threads_now = 0
	_see(delta)
	_timer -= delta
	if _timer <= 0.0:
		_timer = REFRESH_SECONDS
		refresh()


## Public so tests can drive it.
func refresh() -> void:
	var now: float = bonus()
	if is_equal_approx(now, _shown):
		return
	_shown = now
	if not is_mended and now >= most() - 0.0001 and most() > 0.0 and now > 0.0:
		is_mended = true
		AudioManager.play_sfx(&"all_sewn")
		if effects != null:
			effects.words.say(tr(&"POWER_MENDED"), SockBits.GOLD, WORD_SIZE)
	if now > 0.0:
		GameState.stats.set_source(SOURCE, [StatModifierData.make(StatModifierData.Stat.WEAPON_DAMAGE, now)] as Array[StatModifierData], 1.0, true)
	else:
		GameState.stats.remove_source(SOURCE)


## Part of the whole bonus she has now (0..1).
func part() -> float:
	return clampf(bonus() / most(), 0.0, 1.0) if data != null and most() > 0.0 else 0.0


## Her body and her weapons follow the bonus.
func _see(delta: float) -> void:
	var now: float = part()
	if _seen < 0.0:
		_seen = now
	elif is_equal_approx(_seen, now) and (effects == null or (effects.bits.glow > 0.0) == is_mended):
		return
	_seen = move_toward(_seen, now, delta * SEE_SPEED)
	_guardian.show_mended(_seen)
	_guardian.weapons.show_growth(1.0 + data.weapon_growth * _seen, _seen)
	if effects != null:
		effects.bits.glow = GLOW if is_mended else 0.0


## A boss without its thread is one more toy.
func free_boss() -> void:
	_count_one(_guardian.global_position)


## The noise weapons count the toys of this wave, and the shop still shows them after it.
func _on_wave_started(_wave: int) -> void:
	if _guardian != null and _guardian.crowd != null:
		_guardian.crowd.toys_freed = 0


## The next wave counts from zero, on top of the part of the bonus that stays (a find keeps more).
func _on_wave_ended(_wave: int) -> void:
	kept = bonus() * clampf(data.keep + GameState.stats.value(StatModifierData.Stat.FREED_KEEP), 0.0, 1.0)
	count = 0
	is_mended = false
	if effects != null:
		effects.bits.glow = 0.0
	refresh()
