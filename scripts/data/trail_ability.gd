class_name TrailAbility
extends AbilityData
## Curupira "Pegadas invertidas": while it walks the unit leaves a ground effect behind it
## every cooldown seconds. Needs no target.

@export var effect: GroundEffectData
## The unit must move at least this fast to leave a mark.
@export_range(0.0, 20.0, 0.1, "suffix:m/s") var min_speed: float = 1.0


func needs_target() -> bool:
	return false


func activate(crowd: CrowdManager, unit: int, _target_position: Vector3) -> bool:
	return crowd.leave_trail(unit, effect, min_speed)
