class_name GroundZoneAction
extends EffectActionData
## Leaves a zone of the player's side on the ground (acid pool, fire, roots...).

@export var effect: GroundEffectData
@export var follows_enemy_hp: bool = true


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	return actions.zone(effect, at, actions.scaled(1.0, follows_enemy_hp))
