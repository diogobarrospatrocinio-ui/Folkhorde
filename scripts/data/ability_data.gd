class_name AbilityData
extends Resource
## Base of the reusable unit ability kinds (CLAUDE.md section 6): leap, dash, charge, vortex
## pull, trail, lifesteal... A UnitData lists its abilities; the same kind with other numbers is just
## another .tres. Abilities work for allies and enemies alike (design section 7).
## All per-unit state lives in CrowdManager arrays; an ability only calls its public
## ability API (start_lunge, pull_around...).

## Seconds between two uses. 0 = passive (never activated, e.g. lifesteal).
@export_range(0.0, 60.0, 0.1, "suffix:s") var cooldown: float = 4.0
## The ability is used when the unit's target is closer than trigger_range...
@export_range(0.0, 30.0, 0.1, "suffix:m") var trigger_range: float = 4.0
## ...and farther than min_range.
@export_range(0.0, 30.0, 0.1, "suffix:m") var min_range: float = 0.0
## How an enemy uses it against the Guardian (Etapa 8): marked on the ground first. Null =
## the ability is never aimed at the Guardian with a mark.
@export var hazard: HazardData


func is_active() -> bool:
	return cooldown > 0.0


## False = used whenever the cooldown is ready, target or not (footprints).
func needs_target() -> bool:
	return true


## Called by CrowdManager when the cooldown is ready and the target is within range.
## Returns true if the ability was used (the cooldown then restarts).
func activate(_crowd: CrowdManager, _unit: int, _target_position: Vector3) -> bool:
	return false


## Passive part: hp the unit heals per melee hit it lands.
func lifesteal_per_hit() -> float:
	return 0.0
