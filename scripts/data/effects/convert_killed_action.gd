class_name ConvertKilledAction
extends EffectActionData
## The enemy that has just been killed joins the legion instead of disappearing (Gorro do
## Saci). Only works on the enemy_killed triggers.

## unit_converted.source of these conversions.
@export var source: StringName = &"relic"


func run(actions: ActionSystem, _at: Vector3, _unit_type: StringName) -> bool:
	return actions.crowd.convert_dying(source)
