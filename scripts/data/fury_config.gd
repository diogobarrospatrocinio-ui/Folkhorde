class_name FuryConfig
extends Resource
## Fúria do Último Guardião (design section 6.1): while the horde is small the Guardian
## fights harder. A small hysteresis keeps it from flickering around the threshold.

## Fury is locked at the start of a run: it only becomes available once the horde has
## reached this many allies at least once in the run (coordinator rule, Etapa 3).
@export_range(0, 200, 1) var unlock_at_allies: int = 15
## Once unlocked, Fury turns on when the ally count drops below this value.
@export_range(0, 200, 1) var enter_below_allies: int = 10
## Once on, Fury only turns off when the ally count reaches this value (hysteresis).
@export_range(0, 200, 1) var exit_at_allies: int = 12
## Guardian damage multiplier while furious (+40%).
@export_range(1.0, 5.0, 0.01) var damage_multiplier: float = 1.4
## Guardian speed multiplier while furious (+25%).
@export_range(1.0, 5.0, 0.01) var speed_multiplier: float = 1.25
## Extra Aura de Luz radius while furious.
@export_range(0.0, 10.0, 0.1, "suffix:m") var aura_bonus: float = 1.0
## Guardian hp healed per conversion while furious.
@export_range(0.0, 50.0, 0.5) var heal_per_conversion: float = 1.0
## Seconds the aura takes to blend between gold and red (and to grow or shrink).
@export_range(0.0, 5.0, 0.05, "suffix:s") var blend_seconds: float = 0.5
@export var aura_color: Color = Color(1.0, 0.22, 0.15)
