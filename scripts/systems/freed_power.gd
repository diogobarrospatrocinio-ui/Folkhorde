class_name FreedPower
extends Node
## Runs FreedPowerData: counts the toys set free in this wave and keeps the bonus of the
## weapons in GameState.stats. Quiet for the socks that have allies.

const SOURCE: StringName = &"freed_toys"
const BOSS_SOURCE: StringName = &"freed_bosses"
const EARLY_SOURCE: StringName = &"early_waves"
## The bonus follows the count at most this often (a great wave frees dozens in one tick).
const REFRESH_SECONDS: float = 0.1

var data: FreedPowerData
var _guardian: Guardian
## Worth of the toys of this wave, and how many of the run.
var count: int = 0
var total: int = 0
var bosses: int = 0

var _timer: float = 0.0
## Part of a scrap still owed.
var _scraps: float = 0.0
var _shown: float = -1.0
var _early_shown: float = 0.0
## Hp and scraps given in this wave.
var _healed: float = 0.0
var _paid: int = 0


func setup(guardian: Guardian) -> void:
	data = guardian.data.freed_power
	_guardian = guardian
	set_physics_process(data != null)
	if data == null:
		return
	EventBus.unit_converted.connect(_on_freed)
	EventBus.wave_ended.connect(_on_wave_ended)


func _on_freed(_unit_type: StringName, _at: Vector3, source: StringName) -> void:
	total += 1
	count += data.elite_worth if source == &"elite" else 1
	if _healed < data.heal_most:
		_healed += data.heal_per_toy
		_guardian.heal(data.heal_per_toy)
	if _paid >= data.luz_most:
		return
	_scraps += data.luz_per_toy
	if _scraps >= 1.0:
		var whole: int = floori(_scraps)
		_scraps -= float(whole)
		_paid += whole
		GameState.add_luz(whole)


## Weapon damage given by the toys of this wave (0.5 = +50%).
func bonus() -> float:
	if data == null or count <= 0:
		return 0.0
	var each: float = data.per_toy * GameState.stats.multiplier(StatModifierData.Stat.FREED_POWER)
	var most: float = data.most * GameState.stats.multiplier(StatModifierData.Stat.FREED_POWER)
	return most * (1.0 - exp(-float(count) * each / most))


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = REFRESH_SECONDS
		refresh()


## Help of the first waves: 1 in wave 1, less in each wave, 0 after early_waves.
func early_share(wave: int) -> float:
	if data == null:
		return 0.0
	return clampf(1.0 - float(maxi(wave, 1) - 1) / float(data.early_waves), 0.0, 1.0)


## Public so tests can drive it.
func refresh() -> void:
	var early: float = early_share(GameState.wave)
	if not is_equal_approx(early, _early_shown):
		_early_shown = early
		GameState.stats.set_source(EARLY_SOURCE, [
			StatModifierData.make(StatModifierData.Stat.WEAPON_DAMAGE, data.early_bonus),
			StatModifierData.make(StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN, -data.early_guard),
		] as Array[StatModifierData], early, true)
	var now: float = bonus()
	if is_equal_approx(now, _shown):
		return
	_shown = now
	if now > 0.0:
		GameState.stats.set_source(SOURCE, [StatModifierData.make(StatModifierData.Stat.WEAPON_DAMAGE, now)] as Array[StatModifierData], 1.0, true)
	else:
		GameState.stats.remove_source(SOURCE)


## A boss set free helps for the rest of the run.
func free_boss() -> void:
	bosses += 1
	GameState.stats.set_source(BOSS_SOURCE, [StatModifierData.make(StatModifierData.Stat.WEAPON_DAMAGE, data.per_boss * float(bosses))] as Array[StatModifierData])


## Cost of her Big Show in toys of this wave.
func show_cost() -> int:
	return maxi(data.show_cost + roundi(GameState.stats.value(StatModifierData.Stat.OFFERING_COST)), 5)


func spend(amount: int) -> bool:
	if count < amount:
		return false
	count -= amount
	refresh()
	return true


## A new wave starts from zero (or from the part a find keeps).
func _on_wave_ended(_wave: int) -> void:
	count = floori(float(count) * clampf(GameState.stats.value(StatModifierData.Stat.FREED_KEEP), 0.0, 1.0))
	_healed = 0.0
	_paid = 0
	refresh()
