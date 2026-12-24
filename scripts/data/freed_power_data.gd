class_name FreedPowerData
extends Resource
## The rule of the holey sock: no allies. A toy whose thread is cut goes home and leaves its
## strength in the weapons until the wave ends (FreedPower).

## Weapon damage of each toy set free in the wave (0.03 = +3%), added up to `most`.
@export_range(0.0, 0.2, 0.001) var per_toy: float = 0.03
@export_range(0.0, 10.0, 0.05) var most: float = 0.6

@export_group("Look")
## Distance of the camera and fullness of the music, as if the horde had this Force.
@export_range(0, 500, 1) var like_force: int = 60
