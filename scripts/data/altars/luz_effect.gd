class_name LuzEffect
extends AltarEffectData
## Luz at once, and optionally more enemies for a while (Altar Corrompido).

@export_range(0, 1000, 1) var luz: int = 20
## Extra enemies come from the edges for this long...
@export_range(0.0, 60.0, 0.5, "suffix:s") var burst_seconds: float = 0.0
## ...this many per second.
@export_range(0.0, 50.0, 0.5) var burst_per_second: float = 4.0


func run(system: AltarSystem, _altar: Altar) -> bool:
	GameState.add_luz(luz)
	if burst_seconds > 0.0:
		system.waves.start_extra_burst(burst_seconds, burst_per_second)
	return true
