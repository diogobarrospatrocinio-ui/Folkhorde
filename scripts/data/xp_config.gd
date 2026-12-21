class_name XpConfig
extends Resource
## Experience and Guardian level (design section 8.5).

## XP for a common enemy (UnitData.xp_value overrides it per unit type when above 0).
@export_range(0, 1000, 1) var xp_common: int = 1
## Elites (Etapa 5) and bosses (Etapas 5–6).
@export_range(0, 1000, 1) var xp_elite: int = 10
@export_range(0, 1000, 1) var xp_boss: int = 50
## XP to go from level L to L + 1 = base + per_level × (L − 1).
@export_range(1, 1000, 1) var xp_base: int = 10
@export_range(0, 1000, 1) var xp_per_level: int = 6


func xp_to_next(level: int) -> int:
	return xp_base + xp_per_level * (maxi(level, 1) - 1)
