class_name VortexPullAbility
extends AbilityData
## Saci "Redemoinho": pulls opposing units within radius towards the Saci for duration
## seconds (they cannot attack while pulled).

@export_range(0.5, 20.0, 0.1, "suffix:m") var radius: float = 3.0
@export_range(0.1, 10.0, 0.1, "suffix:s") var duration: float = 1.5
@export_range(0.1, 30.0, 0.1, "suffix:m/s") var pull_speed: float = 3.5


func activate(crowd: CrowdManager, unit: int, _target_position: Vector3) -> bool:
	return crowd.pull_around(unit, radius, duration, pull_speed) > 0
