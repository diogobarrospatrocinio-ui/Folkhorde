class_name SpawnMinionAction
extends EffectActionData
## The unit that caused the trigger comes back as a small ally (girino). Minions never set
## off on-ally-death triggers, so they do not come back again.

@export_range(0.1, 2.0, 0.05) var size_multiplier: float = 0.6
@export_range(0.05, 2.0, 0.05) var stats_multiplier: float = 0.5


func run(actions: ActionSystem, at: Vector3, unit_type: StringName) -> bool:
	var crowd: CrowdManager = actions.crowd
	var type_index: int = crowd.type_index_of(unit_type)
	return type_index >= 0 and crowd.spawn_minion(type_index, at, size_multiplier, stats_multiplier) >= 0
