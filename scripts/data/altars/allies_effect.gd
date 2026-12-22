class_name AlliesEffect
extends AltarEffectData
## A few purified creatures jump out and join the horde (as many as fit).

@export_range(1, 50, 1) var count: int = 6


func run(system: AltarSystem, altar: Altar) -> bool:
	system.spawn_allies(altar, count)
	return true
