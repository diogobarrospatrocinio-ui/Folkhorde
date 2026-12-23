class_name RelicSystem
extends Node
## Effects of the relics owned this run (design section 10). A relic is data: stat modifiers
## (GameState.stats), an optional condition for them ("while Force >= N") and triggers
## (TriggerSystem: on kill, on ally death, on conversion, every X seconds...). It never runs
## code per unit; content is just another RelicData.

const SOURCE_PREFIX: String = "relic:"
## Seconds between two checks of the conditions.
const CONDITION_INTERVAL: float = 0.25

var crowd: CrowdManager
var triggers: TriggerSystem
var build: RunBuild

var _timer: float = 0.0


static func source_of(relic: RelicData) -> StringName:
	return StringName(SOURCE_PREFIX + String(relic.id))


func setup(crowd_manager: CrowdManager, trigger_system: TriggerSystem, run_build: RunBuild) -> void:
	crowd = crowd_manager
	triggers = trigger_system
	build = run_build
	if not build.relic_changed.is_connected(_on_relic_changed):
		build.relic_changed.connect(_on_relic_changed)
	for relic: RelicData in build.relics:
		_on_relic_changed(relic, build.relic_count(relic.id))


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		_timer = CONDITION_INTERVAL
		update_conditions()


## Turns conditional modifiers on or off. Public so tests can drive it.
func update_conditions() -> void:
	if build == null or crowd == null:
		return
	for relic: RelicData in build.relics:
		if relic.while_force_at_least <= 0:
			continue
		var wanted: bool = crowd.legion_force >= relic.while_force_at_least
		if wanted != GameState.stats.has_source(source_of(relic)):
			if wanted:
				GameState.stats.set_source(source_of(relic), relic.modifiers)
			else:
				GameState.stats.remove_source(source_of(relic))


## The modifiers of a relic count once per copy; its triggers only once.
func _on_relic_changed(relic: RelicData, copies: int) -> void:
	if copies <= 0:
		GameState.stats.remove_source(source_of(relic))
	elif relic.while_force_at_least <= 0 and not relic.modifiers.is_empty():
		GameState.stats.set_source(source_of(relic), relic.modifiers, float(copies))
	if triggers == null:
		return
	if copies <= 0:
		triggers.remove_source(source_of(relic))
	elif not triggers.has_source(source_of(relic)):
		triggers.set_source(source_of(relic), relic.triggers)
