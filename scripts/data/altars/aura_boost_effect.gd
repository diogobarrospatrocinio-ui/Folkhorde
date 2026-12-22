class_name AuraBoostEffect
extends AltarEffectData
## Altar de Luz: the Aura de Luz grows for a while.

@export_range(1.0, 5.0, 0.05) var multiplier: float = 2.0
@export_range(0.5, 120.0, 0.5, "suffix:s") var seconds: float = 10.0


func run(system: AltarSystem, _altar: Altar) -> bool:
	system.guardian.boost_aura(multiplier, seconds)
	return true
