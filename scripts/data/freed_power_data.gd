class_name FreedPowerData
extends Resource
## The rule of the holey sock: no allies. A toy whose thread is cut goes home and leaves its
## strength in the weapons until the wave ends (FreedPower).

## Weapon damage of the first toys (0.01 = +1% each). It grows less and less up to `most`.
@export_range(0.0, 0.2, 0.001) var per_toy: float = 0.012
@export_range(0.1, 10.0, 0.05) var most: float = 1.5
## An elite is worth this many toys.
@export_range(1, 50, 1) var elite_worth: int = 6
## Each freed toy sews a stitch of hers (hp): she has nobody to take the blows for her.
@export_range(0.0, 5.0, 0.05) var heal_per_toy: float = 0.4
## Scraps that each freed toy gives her (0.5 = one for every two): she has six hands to fill.
@export_range(0.0, 5.0, 0.05) var luz_per_toy: float = 0.5
## Most hp and most scraps that the toys give in one wave: they carry her through the first waves,
## and from then on she lives on what she buys.
@export_range(0.0, 500.0, 1.0) var heal_most: float = 20.0
@export_range(0, 500, 1) var luz_most: int = 30
## Weapon damage for the rest of the run for each boss set free.
@export_range(0.0, 2.0, 0.01) var per_boss: float = 0.15

## Weapon damage she starts the run with, on top of her own (she fights the first waves alone and
## with one weapon). It fades to nothing in `early_waves` waves: from then on only purchases count.
@export_range(0.0, 10.0, 0.05) var early_bonus: float = 0.0
## Damage she does not take in the first wave (0.25 = 25% less); it fades with the same waves.
@export_range(0.0, 0.9, 0.01) var early_guard: float = 0.0
@export_range(1, 15, 1) var early_waves: int = 8

@export_group("Big Show")
## Her own Big Show: it spends this many of the freed toys of the wave.
@export var show: OfferingData
@export_range(1, 200, 1) var show_cost: int = 15

@export_group("Look")
## Distance of the camera and fullness of the music, as if the horde had this Force.
@export_range(0, 500, 1) var like_force: int = 60
