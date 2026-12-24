class_name TrickConfig
extends Resource
## Rules shared by all the Truques.

## The upgrades are chosen between the shop and these waves.
@export_range(2, 15, 1) var first_upgrade_wave: int = 4
@export_range(2, 15, 1) var second_upgrade_wave: int = 8
## Reaching this wave with a sock unlocks her second Truque.
@export_range(2, 15, 1) var unlock_wave: int = 10
