class_name HealEffect
extends AltarEffectData
## The Guardian gets part of the max life back.

@export_range(0.0, 1.0, 0.05) var fraction: float = 0.4


func run(system: AltarSystem, _altar: Altar) -> bool:
	system.guardian.heal(system.guardian.max_hp() * fraction)
	return true
