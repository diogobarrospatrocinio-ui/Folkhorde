class_name TribeSystem
extends Node
## Tribe bonuses (design section 7): every tribe with 3, 9 or 27 of Force gets its stats
## (into CrowdManager, per type) and its triggers (TriggerSystem). The Force that counts for
## the thresholds = the tribe's Legion Force + 3 per level of Treinar + Elo da Tribo. A tribe
## with no unit on the field has no bonus, whatever was trained.

const SOURCE_PREFIX: String = "tribe_"

@export var config: TribeConfig

var crowd: CrowdManager
var triggers: TriggerSystem
## Holds the levels of Treinar (null = none, tests).
var build: RunBuild
## Tier reached per bonus (index in config.bonuses), 0..3.
var tiers: PackedInt32Array = PackedInt32Array()

var _timer: float = 0.0
## The bonus shown as just reached (kept as data: the language may change meanwhile).
var _reached_bonus: TribeBonusData
var _reached_tier: TribeTierData
var _reached_left: float = 0.0
var _values: PackedFloat32Array = PackedFloat32Array()


func setup(crowd_manager: CrowdManager, trigger_system: TriggerSystem, run_build: RunBuild = null) -> void:
	crowd = crowd_manager
	build = run_build
	triggers = trigger_system
	tiers.resize(config.bonuses.size())
	tiers.fill(0)
	_values.resize(UnitStatModifierData.STAT_COUNT)


func _physics_process(delta: float) -> void:
	_reached_left = maxf(_reached_left - delta, 0.0)
	_timer -= delta
	if _timer <= 0.0 and crowd != null:
		_timer = config.check_interval
		var tp: int = PerfProbe.begin()
		update()
		PerfProbe.finish(PerfProbe.Slot.TRIBES, tp)


func training_level(unit_id: StringName) -> int:
	return build.training_level(unit_id) if build != null else 0


## Force that counts for the thresholds of [param unit_id].
func effective_force(unit_id: StringName) -> int:
	var raw: int = crowd.legion_force_of_type(crowd.type_index_of(unit_id))
	if raw <= 0:
		return 0
	return raw + training_level(unit_id) * config.training.force_per_level + roundi(GameState.stats.value(StatModifierData.Stat.TRIBE_FORCE))


## Effective Force of the strongest tribe right now.
func strongest_force() -> int:
	var best: int = 0
	if config != null:
		for bonus: TribeBonusData in config.bonuses:
			if bonus != null and bonus.unit != null:
				best = maxi(best, effective_force(bonus.unit.id))
	return best


func bonus_of(unit_id: StringName) -> TribeBonusData:
	for bonus: TribeBonusData in config.bonuses:
		if bonus.unit != null and bonus.unit.id == unit_id:
			return bonus
	return null


func tier_of(unit_id: StringName) -> int:
	for k: int in config.bonuses.size():
		if config.bonuses[k].unit != null and config.bonuses[k].unit.id == unit_id:
			return tiers[k]
	return 0


## Re-checks every threshold. Public so tests can drive it.
func update() -> void:
	for k: int in config.bonuses.size():
		var bonus: TribeBonusData = config.bonuses[k]
		if bonus.unit == null or crowd.type_index_of(bonus.unit.id) < 0:
			continue
		var tier: int = bonus.tier_for(effective_force(bonus.unit.id))
		if tier == tiers[k]:
			continue
		if tier > tiers[k]:
			var reached: TribeTierData = bonus.tiers[tier - 1]
			_reached_bonus = bonus
			_reached_tier = reached
			_reached_left = config.reached_seconds
			print("[tribe] %s reached %d" % [bonus.unit.id, reached.threshold])
		tiers[k] = tier
		_apply(bonus, tier)


func _apply(bonus: TribeBonusData, tier: int) -> void:
	_values.fill(0.0)
	var active: Array[TriggerEffectData] = []
	for t: int in tier:
		for modifier: UnitStatModifierData in bonus.tiers[t].modifiers:
			_values[modifier.stat] += modifier.value
		active.append_array(bonus.tiers[t].triggers)
	crowd.set_type_stats(crowd.type_index_of(bonus.unit.id), _values)
	triggers.set_source(StringName(SOURCE_PREFIX + bonus.unit.id), active)


## Lines for the HUD: the bonus just reached, then the tribes close to their next
## threshold, the closest first (design section 2: only then). Empty = show nothing.
func hud_lines() -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	if crowd == null or GameState.wave < config.first_wave:
		return lines
	if _reached_left > 0.0:
		lines.append(tr(&"HUD_TRIBE_REACHED") % [tr(_reached_bonus.name_key), _reached_tier.threshold, tr(_reached_tier.description_key)])
	var used: PackedInt32Array = PackedInt32Array()
	while lines.size() < config.max_lines:
		var best: int = -1
		var best_missing: int = 1000000
		for k: int in config.bonuses.size():
			var bonus: TribeBonusData = config.bonuses[k]
			if bonus.unit == null or used.has(k) or tiers[k] >= bonus.tiers.size():
				continue
			var next: int = bonus.tiers[tiers[k]].threshold
			var force: int = effective_force(bonus.unit.id)
			if float(force) < float(next) * config.near_fraction or force >= next:
				continue
			if next - force < best_missing:
				best_missing = next - force
				best = k
		if best < 0:
			break
		used.append(best)
		var near: TribeBonusData = config.bonuses[best]
		var tier: TribeTierData = near.tiers[tiers[best]]
		lines.append(tr(&"HUD_TRIBE_NEAR") % [tr(near.name_key), effective_force(near.unit.id), tier.threshold, tr(tier.description_key)])
	return lines
