class_name DifficultyConfig
extends Resource
## Enemy scaling per wave (design section 8): hp and damage are multiplied by
## growth^(wave - 1). Allies never inherit it; converted units go back to base stats.

## Enemy hp multiplier per wave (multiplicative).
@export_range(1.0, 2.0, 0.005) var hp_growth_per_wave: float = 1.08
## Enemy damage multiplier per wave (multiplicative).
@export_range(1.0, 2.0, 0.005) var damage_growth_per_wave: float = 1.08


func hp_multiplier(wave: int) -> float:
	return pow(hp_growth_per_wave, float(maxi(wave, 1) - 1))


func damage_multiplier(wave: int) -> float:
	return pow(damage_growth_per_wave, float(maxi(wave, 1) - 1))
