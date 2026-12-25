class_name TrickConfig
extends Resource
## Rules shared by all the Truques.

## The upgrades are chosen between the shop and these waves.
@export_range(2, 15, 1) var first_upgrade_wave: int = 4
@export_range(2, 15, 1) var second_upgrade_wave: int = 8
## Reaching this wave with a sock unlocks her second Truque.
@export_range(2, 15, 1) var unlock_wave: int = 10
## What a Truque or a Badalada hurts grows this much per wave, besides following the life of the
## enemies: the weapons grow with the purchases, and the powers have to keep up.
@export_range(0.0, 0.5, 0.01) var growth_per_wave: float = 0.08


func growth(wave: int) -> float:
	return pow(1.0 + growth_per_wave, float(maxi(wave - 1, 0)))
