class_name ComboAction
extends EffectActionData
## Several actions at once.

@export var actions_list: Array[EffectActionData] = []


func run(actions: ActionSystem, at: Vector3, unit_type: StringName) -> bool:
	var done: bool = false
	for action: EffectActionData in actions_list:
		done = action.run(actions, at, unit_type) or done
	return done
