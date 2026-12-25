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

var _guardian: Guardian
## Toys since the last life given back.
var _to_heal: int = 0
var _timer: float = 0.0
var _shown: float = -1.0


func setup(guardian: Guardian) -> void:
	_guardian = guardian
	data = guardian.data.freed_power
	set_physics_process(data != null)
	if data == null:
		return
	EventBus.unit_converted.connect(_on_freed)
	EventBus.wave_ended.connect(_on_wave_ended)
	EventBus.wave_started.connect(_on_wave_started)


func _on_freed(_unit_type: StringName, _at: Vector3, _source: StringName) -> void:
	_count_one()


func _count_one() -> void:
	total += 1
	count += each_counts
	if _guardian != null and _guardian.crowd != null:
		_guardian.crowd.toys_freed += each_counts
	_to_heal += 1
	if _to_heal >= data.toys_per_heal:
		_to_heal = 0
		_guardian.heal(data.heal)


## Weapon damage given by the toys of this wave (0.5 = +50%).
func bonus() -> float:
	return minf(kept + float(count) * each(), most()) if data != null else 0.0


func each() -> float:
	return data.per_toy * GameState.stats.multiplier(StatModifierData.Stat.FREED_POWER)


func most() -> float:
	return data.most * GameState.stats.multiplier(StatModifierData.Stat.FREED_POWER)


func _physics_process(delta: float) -> void:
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
	if now > 0.0:
		GameState.stats.set_source(SOURCE, [StatModifierData.make(StatModifierData.Stat.WEAPON_DAMAGE, now)] as Array[StatModifierData], 1.0, true)
	else:
		GameState.stats.remove_source(SOURCE)


## A boss without its thread is one more toy.
func free_boss() -> void:
	_count_one()


## The noise weapons count the toys of this wave, and the shop still shows them after it.
func _on_wave_started(_wave: int) -> void:
	if _guardian != null and _guardian.crowd != null:
		_guardian.crowd.toys_freed = 0


## The next wave counts from zero, on top of the part of the bonus that stays (a find keeps more).
func _on_wave_ended(_wave: int) -> void:
	kept = bonus() * clampf(data.keep + GameState.stats.value(StatModifierData.Stat.FREED_KEEP), 0.0, 1.0)
	count = 0
	refresh()
