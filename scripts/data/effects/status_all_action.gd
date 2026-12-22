class_name StatusAllAction
extends EffectActionData
## A status on every living enemy (Mata Viva: roots all of them), plus optional damage.

@export var status: CrowdManager.Status = CrowdManager.Status.ROOT
@export_range(0.1, 20.0, 0.1, "suffix:s") var seconds: float = 3.0
@export_range(0.0, 1000.0, 0.5) var damage: float = 0.0
@export var follows_enemy_hp: bool = true
@export var visual: GroundEffectData


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	actions.status_all(status, seconds, actions.scaled(damage, follows_enemy_hp))
	actions.show_zone(visual, at)
	return true
