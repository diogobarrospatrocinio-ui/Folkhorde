class_name ChargeAbility
extends AbilityData
## Mula sem Cabeça "Galope em chamas": a straight charge THROUGH the enemies (it does not
## stop at the first one), hitting everyone on the way and leaving a trail of fire.

@export_range(1.0, 60.0, 0.5, "suffix:m") var distance: float = 9.0
@export_range(1.0, 60.0, 0.5, "suffix:m/s") var speed: float = 14.0
## Damage of the charge = the unit's damage times this.
@export_range(0.0, 20.0, 0.05) var damage_multiplier: float = 1.0
## Units closer than this to the path are hit; also the gap between two hit checks / 2.
@export_range(0.2, 5.0, 0.05, "suffix:m") var hit_radius: float = 0.9
## Left on the ground along the way (null = none).
@export var trail: GroundEffectData


func activate(crowd: CrowdManager, unit: int, target_position: Vector3) -> bool:
	var p: Vector3 = crowd.get_unit_position(unit)
	return crowd.start_charge(unit, Vector2(target_position.x - p.x, target_position.z - p.z), self)
