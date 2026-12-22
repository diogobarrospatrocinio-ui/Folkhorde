class_name AltarEffectData
extends Resource
## Base of what an altar (or a chest prize) does. AltarSystem runs it; new content is just
## another .tres.


## Runs once, at [param altar]. Returns false if it cannot run now (the altar waits).
func run(_system: AltarSystem, _altar: Altar) -> bool:
	return true
