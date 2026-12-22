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
	if not build.relic_added.is_connected(_on_relic_added):
		build.relic_added.connect(_on_relic_added)
	for relic: RelicData in build.relics:
		_on_relic_added(relic)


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


func _on_relic_added(relic: RelicData) -> void:
	if relic.while_force_at_least <= 0 and not relic.modifiers.is_empty():
		GameState.stats.set_source(source_of(relic), relic.modifiers)
	if triggers != null:
		triggers.set_source(source_of(relic), relic.triggers)
