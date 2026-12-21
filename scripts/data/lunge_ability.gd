class_name LungeAbility
extends AbilityData
## Shared base of LeapAbility and DashAbility: the unit rushes at its target with a fixed
## speed and its next melee hit is multiplied.

@export_range(0.5, 60.0, 0.5, "suffix:m/s") var speed: float = 10.0
## Damage multiplier of the hit that ends the lunge.
@export_range(0.1, 10.0, 0.05) var damage_multiplier: float = 1.0
## Height of the jump arc (0 = runs on the ground).
@export_range(0.0, 5.0, 0.05, "suffix:m") var arc_height: float = 0.0


func activate(crowd: CrowdManager, unit: int, target_position: Vector3) -> bool:
	return crowd.start_lunge(unit, target_position, speed, damage_multiplier, arc_height)
