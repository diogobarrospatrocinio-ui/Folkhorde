class_name FreedPowerData
extends Resource
## The rule of the holey sock: no allies. A toy whose thread is cut goes home and leaves its
## strength in the weapons until the wave ends (FreedPower).

## Weapon damage of the first toys (0.01 = +1% each). It grows less and less up to `most`.
@export_range(0.0, 0.2, 0.001) var per_toy: float = 0.012
@export_range(0.1, 10.0, 0.05) var most: float = 1.5
## An elite is worth this many toys.
@export_range(1, 50, 1) var elite_worth: int = 6
## Weapon damage for the rest of the run for each boss set free.
@export_range(0.0, 2.0, 0.01) var per_boss: float = 0.15

@export_group("Big Show")
## Her own Big Show: it spends this many of the freed toys of the wave.
@export var show: OfferingData
@export_range(1, 200, 1) var show_cost: int = 15

@export_group("Look")
## Distance of the camera and fullness of the music, as if the horde had this Force.
@export_range(0, 500, 1) var like_force: int = 60
