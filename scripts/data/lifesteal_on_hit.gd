class_name LifestealOnHit
extends AbilityData
## Morcego-Vampiro: heals hp_per_hit every time it lands a melee hit. Passive.

@export_range(0.0, 100.0, 0.5) var hp_per_hit: float = 1.0


func _init() -> void:
	cooldown = 0.0
	trigger_range = 0.0


func lifesteal_per_hit() -> float:
	return hp_per_hit
