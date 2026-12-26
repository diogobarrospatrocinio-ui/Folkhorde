class_name FreedPowerData
extends Resource
## The rule of the holey sock: no allies. A toy whose thread is cut goes home and leaves its
## strength in the weapons until the wave ends; a part of it stays for the next wave (FreedPower).

## Weapon damage of each toy set free in the wave (0.03 = +3%), added up to `most`.
@export_range(0.0, 0.2, 0.001) var per_toy: float = 0.03
@export_range(0.0, 10.0, 0.05) var most: float = 0.6
## Part of the bonus of a wave that is still there when the next one starts (0.5 = half).
@export_range(0.0, 1.0, 0.05) var keep: float = 0.5

## Life that comes back with every `toys_per_heal` toys set free in the run (0 = never).
@export_range(0.0, 20.0, 0.5) var heal: float = 1.0
@export_range(1, 100, 1) var toys_per_heal: int = 8

@export_group("Look")
## How much bigger the weapons and what they shoot are with the whole bonus (0.5 = 1.5 times).
@export_range(0.0, 2.0, 0.05) var weapon_growth: float = 0.5
## Distance of the camera and fullness of the music, as if the horde had this Force.
@export_range(0, 500, 1) var like_force: int = 60
