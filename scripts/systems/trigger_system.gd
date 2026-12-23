class_name TriggerSystem
extends Node
## Runs the TriggerEffectData of every active source (relics, tribe bonuses). It listens to
## EventBus once; sources only register their list. Never a callback per unit.


class Entry:
	extends RefCounted
	var source: StringName
	var trigger: TriggerEffectData
	var unit_id: StringName
	var events: int = 0
	var time_left: float = 0.0


var actions: ActionSystem
## Times each source fired (tests, stats).
var fired: Dictionary[StringName, int] = {}

var _entries: Array[Entry] = []
## How many entries wait for each When (weapon hits are many: nobody listening costs nothing).
var _listeners: PackedInt32Array = PackedInt32Array()


func _ready() -> void:
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.ally_died.connect(_on_ally_died)
	EventBus.unit_converted.connect(_on_unit_converted)
	EventBus.vortices_merged.connect(_on_vortices_merged)
	EventBus.offering_used.connect(_on_offering_used)


func setup(action_system: ActionSystem) -> void:
	actions = action_system


## Replaces the triggers of [param source] (empty list = none).
func set_source(source: StringName, triggers: Array[TriggerEffectData]) -> void:
	remove_source(source)
	for trigger: TriggerEffectData in triggers:
		if trigger == null or trigger.action == null:
			continue
		var entry: Entry = Entry.new()
		entry.source = source
		entry.trigger = trigger
		entry.unit_id = trigger.unit.id if trigger.unit != null else &""
		entry.time_left = trigger.interval
		_entries.append(entry)
	_count_listeners()


func remove_source(source: StringName) -> void:
	var k: int = _entries.size() - 1
	while k >= 0:
		if _entries[k].source == source:
			_entries.remove_at(k)
		k -= 1
	_count_listeners()


func _count_listeners() -> void:
	_listeners.resize(TriggerEffectData.When.size())
	_listeners.fill(0)
	for entry: Entry in _entries:
		_listeners[entry.trigger.when] += 1


func is_heard(when: TriggerEffectData.When) -> bool:
	return _listeners.size() > 0 and _listeners[when] > 0


## A weapon of the Guardian hit somebody at [param at].
func notify_weapon_hit(unit_type: StringName, at: Vector3) -> void:
	if is_heard(TriggerEffectData.When.WEAPON_HIT):
		_notify(TriggerEffectData.When.WEAPON_HIT, unit_type, at)


func has_source(source: StringName) -> bool:
	for entry: Entry in _entries:
		if entry.source == source:
			return true
	return false


func _physics_process(delta: float) -> void:
	step(delta)


## Timed triggers. Public so tests can drive it.
func step(delta: float) -> void:
	for entry: Entry in _entries:
		if entry.trigger.when != TriggerEffectData.When.EVERY_SECONDS:
			continue
		entry.time_left -= delta
		if entry.time_left <= 0.0:
			# If it cannot run yet (no enemy near) it tries again next tick.
			if _fire(entry, _center(), entry.unit_id):
				entry.time_left = entry.trigger.interval


func _notify(when: TriggerEffectData.When, unit_type: StringName, at: Vector3) -> void:
	# Indexed loop: an action may convert or kill and come back here.
	for k: int in _entries.size():
		if k >= _entries.size():
			return
		var entry: Entry = _entries[k]
		if entry.trigger.when != when or (entry.unit_id != &"" and entry.unit_id != unit_type):
			continue
		entry.events += 1
		if entry.events >= entry.trigger.every_nth:
			entry.events = 0
			_fire(entry, at, unit_type)


func _fire(entry: Entry, at: Vector3, unit_type: StringName) -> bool:
	var trigger: TriggerEffectData = entry.trigger
	if actions == null or actions.crowd == null:
		return false
	if trigger.min_force > 0 and actions.crowd.legion_force < trigger.min_force:
		return false
	if trigger.chance < 1.0 and GameState.rng_combat.randf() >= trigger.chance:
		return false
	var source_before: CrowdManager.Source = actions.crowd.damage_source
	actions.crowd.damage_source = CrowdManager.Source.EFFECT
	var done: bool = trigger.action.run(actions, at, unit_type)
	actions.crowd.damage_source = source_before
	if not done:
		return false
	fired[entry.source] = fired.get(entry.source, 0) + 1
	return true


func _center() -> Vector3:
	return actions.guardian.global_position if actions != null and actions.guardian != null else Vector3.ZERO


func _on_enemy_killed(unit_type: StringName, position: Vector3, inside_aura: bool) -> void:
	_notify(TriggerEffectData.When.ENEMY_KILLED, unit_type, position)
	if actions != null and actions.crowd != null:
		# Read first: a trigger may set off other deaths.
		var burned: bool = actions.crowd.dying_burned
		var controlled: bool = actions.crowd.dying_controlled
		if burned:
			_notify(TriggerEffectData.When.ENEMY_BURNED, unit_type, position)
		if controlled:
			_notify(TriggerEffectData.When.ENEMY_KILLED_CONTROLLED, unit_type, position)
	if not inside_aura:
		_notify(TriggerEffectData.When.ENEMY_KILLED_OUTSIDE_AURA, unit_type, position)


func _on_ally_died(unit_type: StringName, position: Vector3) -> void:
	# Minions (girinos) do not set off death effects again.
	if actions != null and actions.crowd != null and actions.crowd.dying_is_minion:
		return
	_notify(TriggerEffectData.When.ALLY_DIED, unit_type, position)


func _on_unit_converted(unit_type: StringName, position: Vector3, _source: StringName) -> void:
	_notify(TriggerEffectData.When.UNIT_CONVERTED, unit_type, position)


func _on_vortices_merged(position: Vector3) -> void:
	_notify(TriggerEffectData.When.VORTICES_MERGED, &"", position)


func _on_offering_used(unit_type: StringName, _force: int) -> void:
	_notify(TriggerEffectData.When.OFFERING_USED, unit_type, _center())
