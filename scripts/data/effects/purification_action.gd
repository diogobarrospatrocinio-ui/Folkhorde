class_name PurificationAction
extends EffectActionData
## A free Onda de Purificação where the trigger happened (Coração da Mata). It waits if there
## is no enemy to purify, so the wave is never wasted.

@export_range(1, 100, 1) var min_enemies: int = 5


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	return actions.free_purification(at, min_enemies)
