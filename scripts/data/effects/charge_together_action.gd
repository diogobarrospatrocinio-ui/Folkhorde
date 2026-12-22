class_name ChargeTogetherAction
extends EffectActionData
## Every ally of one type charges at once in the same direction, towards the enemies
## nearest to the Guardian (Mulas with 27+ of Force). Uses the unit's own ChargeAbility.

@export var unit: UnitData
## Only when an enemy is within this distance of the Guardian.
@export_range(1.0, 60.0, 0.5, "suffix:m") var enemy_range: float = 12.0


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	return actions.charge_together(unit, at, enemy_range)
