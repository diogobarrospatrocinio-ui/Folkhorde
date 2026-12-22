class_name ScatterAction
extends EffectActionData
## Runs another action many times at random points around the Guardian for a while
## (Chuva Ácida = acid pools raining). Positions come from the combat RNG stream.

@export var action: EffectActionData
@export_range(1, 200, 1) var count: int = 30
@export_range(0.1, 20.0, 0.1, "suffix:s") var seconds: float = 3.0
@export_range(0.5, 40.0, 0.5, "suffix:m") var radius: float = 9.0


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	return actions.start_scatter(self, at)
