class_name StatModifiers
extends RefCounted
## Run-wide stat layer: every source (a Dom at some level, a relic, later totems and
## trigger relics) registers its StatModifierData list under an id, scaled by a count
## (the Dom level, how many copies). Systems read the totals. Owned by GameState.stats.

signal changed()

const LIMITS: StatLimits = preload("res://data/stat_limits.tres")

var _source_mods: Dictionary[StringName, Array] = {}
var _source_scale: Dictionary[StringName, float] = {}
var _totals: PackedFloat32Array = PackedFloat32Array()
## Sources that last a few seconds (Guardian ability, Lua Cheia, the howl): they count in the
## fight, but the shop does not show them.
var _temporary: Dictionary[StringName, bool] = {}


func _init() -> void:
	_totals.resize(StatModifierData.STAT_COUNT)
	_totals.fill(0.0)


## Removes every source (new run).
func clear() -> void:
	_source_mods.clear()
	_source_scale.clear()
	_temporary.clear()
	_recompute()


## Adds or replaces a source. [param scale] multiplies every value (e.g. the Dom level).
func set_source(source_id: StringName, modifiers: Array[StatModifierData], scale: float = 1.0, temporary: bool = false) -> void:
	if temporary:
		_temporary[source_id] = true
	_source_mods[source_id] = modifiers.duplicate()
	_source_scale[source_id] = scale
	_recompute()


func remove_source(source_id: StringName) -> void:
	if _source_mods.erase(source_id):
		_source_scale.erase(source_id)
		_recompute()


func has_source(source_id: StringName) -> bool:
	return _source_mods.has(source_id)


## Sum of every source for one stat (flat units, or a fraction for percent stats).
func value(stat: StatModifierData.Stat) -> float:
	return _totals[stat]


## The same sum without the sources that end in a few seconds.
func lasting(stat: StatModifierData.Stat) -> float:
	var total: float = _totals[stat]
	for source_id: StringName in _temporary:
		total -= _part_of(source_id, stat)
	return total


## 1 + value: the multiplier for a percent stat, never below its limit (StatLimits).
func multiplier(stat: StatModifierData.Stat) -> float:
	return maxf(1.0 + _totals[stat], LIMITS.floor_of(stat))


## Two stats that push the same thing: their bonuses add up.
func sum_multiplier(stat: StatModifierData.Stat, also: StatModifierData.Stat) -> float:
	return maxf(1.0 + _totals[stat] + _totals[also], LIMITS.floor_of(stat))


## Lasting total of [param stat] if the source [param source_id] had these modifiers instead (the
## effect of a purchase before it is made).
func value_with(stat: StatModifierData.Stat, source_id: StringName, modifiers: Array[StatModifierData], scale: float) -> float:
	var total: float = lasting(stat) - _part_of(source_id, stat)
	for modifier: StatModifierData in modifiers:
		if modifier != null and modifier.stat == stat:
			total += modifier.value * scale
	return total


## What one source gives to a stat now (0 when it is not on).
func _part_of(source_id: StringName, stat: StatModifierData.Stat) -> float:
	var part: float = 0.0
	for item: Variant in _source_mods.get(source_id, []):
		var modifier: StatModifierData = item as StatModifierData
		if modifier != null and modifier.stat == stat:
			part += modifier.value * _source_scale[source_id]
	return part


func _recompute() -> void:
	_totals.fill(0.0)
	for source_id: StringName in _source_mods:
		var scale: float = _source_scale[source_id]
		for item: Variant in _source_mods[source_id]:
			var modifier: StatModifierData = item as StatModifierData
			if modifier != null:
				_totals[modifier.stat] += modifier.value * scale
	changed.emit()
