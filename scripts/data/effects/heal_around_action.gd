class_name HealAroundAction
extends EffectActionData
## Heals the allies near the Guardian a little (Fogueira dos Ancestrais, every second).

@export_range(0.1, 60.0, 0.1, "suffix:m") var radius: float = 6.0
@export_range(0.0, 1000.0, 0.1) var amount: float = 1.0
## Shown on the ground each time, or null.
@export var visual: GroundEffectData


func run(actions: ActionSystem, at: Vector3, _unit_type: StringName) -> bool:
	actions.crowd.heal_allies(at, radius, amount)
	actions.show_zone(visual, at)
	return true
