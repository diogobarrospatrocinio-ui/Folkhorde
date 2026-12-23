class_name StatLimits
extends Resource
## How far the stats of a run can go when many copies add up (relics that stack, attributes).

## Smallest multipliers: damage the Guardian takes, recharges, prices, hp of the horde.
@export_range(0.05, 1.0, 0.01) var min_damage_taken: float = 0.4
@export_range(0.05, 1.0, 0.01) var min_cooldown: float = 0.45
@export_range(0.05, 1.0, 0.01) var min_price: float = 0.6
@export_range(0.05, 1.0, 0.01) var min_other: float = 0.25
## Largest chances of a critical blow and of a second strike.
@export_range(0.0, 1.0, 0.01) var max_crit: float = 0.75
@export_range(0.0, 1.0, 0.01) var max_repeat: float = 0.75
## Largest multiplier of the blows per second.
@export_range(1.0, 10.0, 0.05) var max_weapon_speed: float = 2.5


## Smallest multiplier (1 + value) of a percent stat.
func floor_of(stat: StatModifierData.Stat) -> float:
	match stat:
		StatModifierData.Stat.GUARDIAN_DAMAGE_TAKEN:
			return min_damage_taken
		StatModifierData.Stat.ABILITY_COOLDOWN:
			return min_cooldown
		StatModifierData.Stat.SHOP_PRICE:
			return min_price
	return min_other
