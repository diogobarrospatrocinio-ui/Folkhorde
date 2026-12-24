class_name GuardianAbility
extends PowerRunner
## Runs the Truque of the sock (TrickData): the button, the recharge, and what the kinds of Truque
## need from the game (who was already hit, blows, drawings). It plays with a copy of the
## resource, which the upgrades of waves 4 and 8 change (learn). Child of the game scene, set up
## by Main.

const SOURCE: StringName = &"trick"

## A dodge this long after the roll still counts as its work.
const ROLL_MARGIN: float = 0.4

var cooldown_left: float = 0.0
var since_use: float = INF
var learned: Array[TrickUpgradeData] = []

var _trick: TrickData
## The resource the copy came from.
var _original: TrickData
## Uses ready.
var _stock: int = 1
## A menu just closed: the same button (A, Space) chose in it, so it must be released first.
var _wait_for_release: bool = false


func setup(guardian_node: Guardian, crowd_manager: CrowdManager, action_system: ActionSystem) -> void:
	super(guardian_node, crowd_manager, action_system)
	var wanted: TrickData = GameState.chosen_trick
	if guardian.data != null and not guardian.data.tricks.is_empty():
		wear(wanted if guardian.data.tricks.has(wanted) else guardian.data.tricks[0])


## Takes [param trick] to the run, without upgrades.
func wear(trick: TrickData) -> void:
	_original = trick
	_trick = trick.duplicate() as TrickData
	learned.clear()
	cooldown_left = 0.0
	active_left = 0.0
	_stock = _trick.stock()


func power_data() -> PowerData:
	return _trick


func trick_source() -> StringName:
	return SOURCE


## The Truque with its upgrades, or null.
func data() -> TrickData:
	return _trick


func original() -> TrickData:
	return _original


## An upgrade chosen by the player: from now on the Truque has its values.
func learn(upgrade: TrickUpgradeData) -> void:
	learned.append(upgrade)
	for property: StringName in upgrade.changes:
		_trick.set(property, upgrade.changes[property])
	_stock = maxi(_stock, _trick.stock() if cooldown_left <= 0.0 else _stock)


## The pair offered before [param wave] (4 and 8 of TrickConfig), or nothing.
func upgrades_for(wave: int) -> Array[TrickUpgradeData]:
	var config: TrickConfig = GameState.TRICKS
	var none: Array[TrickUpgradeData] = []
	if _original == null or off:
		return none
	if wave == config.first_upgrade_wave and learned.is_empty():
		return _original.first_upgrades
	if wave == config.second_upgrade_wave and learned.size() < 2:
		return _original.second_upgrades
	return none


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
	if _trick == null:
		return
	since_use += delta
	if cooldown_left > 0.0:
		cooldown_left -= delta
		if cooldown_left <= 0.0:
			_refill()
	if active_left > 0.0:
		var before: CrowdManager.Source = _take_credit()
		active_left -= delta
		if guardian.is_dead():
			active_left = 0.0
			_trick.cancel(self)
		else:
			_trick.step(self, delta)
			if active_left <= 0.0:
				_finish()
		_give_credit(before)


func cooldown_total() -> float:
	return _trick.cooldown * GameState.stats.multiplier(StatModifierData.Stat.ABILITY_COOLDOWN)


## Part of the recharge still to wait, 0 to 1 (0 while there is a use in the pocket).
func part_left() -> float:
	return clampf(cooldown_left / maxf(cooldown_total(), 0.01), 0.0, 1.0) if _stock <= 0 else 0.0


func seconds_left() -> int:
	return ceili(cooldown_left) if _stock <= 0 else 0


func is_ready() -> bool:
	return _trick != null and not off and _stock > 0 and active_left <= 0.0


## Uses in the pocket (the slot of the HUD shows them when there can be more than one).
func stock() -> int:
	return _stock


func use() -> bool:
	if not is_ready() or guardian.is_dead():
		return false
	_stock -= 1
	if cooldown_left <= 0.0:
		cooldown_left = cooldown_total()
	_begin_use(_trick.duration)
	since_use = 0.0
	guardian.play_motion(_trick.motion)
	AudioManager.play_sfx(_trick.sfx)
	EventBus.guardian_ability_used.emit(_trick.id)
	var before: CrowdManager.Source = _take_credit()
	_trick.begin(self)
	_give_credit(before)
	return true


## She is rolling, or just did.
func rolled_lately() -> bool:
	return _trick is TumbleTrick and since_use <= _trick.duration + ROLL_MARGIN


## The Truque ends itself before its time.
func end() -> void:
	if active_left > 0.0:
		active_left = 0.0


## The wave is over: whatever was going on stops.
func cancel() -> void:
	if active_left > 0.0:
		active_left = 0.0
		_trick.cancel(self)


## Gives back [param share] of the recharge (1 = ready at once).
func recharge(share: float) -> void:
	if cooldown_left <= 0.0:
		return
	cooldown_left -= cooldown_total() * share
	if cooldown_left <= 0.0:
		_refill()


func _finish() -> void:
	active_left = 0.0
	_trick.finish(self)
	EventBus.trick_landed.emit(_trick.id, last_hits)


func _refill() -> void:
	cooldown_left = 0.0
	_stock += 1
	if _stock < _trick.stock():
		cooldown_left = cooldown_total()
	elif effects != null:
		AudioManager.play_sfx(&"trick_ready")
