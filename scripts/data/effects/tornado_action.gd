class_name TornadoAction
extends EffectActionData
## A tornado that drags the enemies around it to its centre, hurts them and drifts towards
## the nearest ones.

@export_range(0.5, 30.0, 0.1, "suffix:m") var radius: float = 6.0
@export_range(0.1, 30.0, 0.1, "suffix:s") var seconds: float = 4.0
@export_range(0.5, 40.0, 0.5, "suffix:m/s") var pull_speed: float = 7.0
@export_range(0.0, 1000.0, 0.5) var damage_per_second: float = 12.0
@export var follows_enemy_hp: bool = true
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var drift_speed: float = 2.5
@export_range(0.05, 2.0, 0.05, "suffix:s") var tick_interval: float = 0.2


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	return actions.start_tornado(self, at)
