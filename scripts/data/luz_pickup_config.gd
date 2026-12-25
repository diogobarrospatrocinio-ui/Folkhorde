class_name LuzPickupConfig
extends Resource
## Luz dropped on the ground by enemies killed outside the aura (design section 9).

## Pickups alive at most (pooled). When full, new Luz goes straight to the counter.
@export_range(16, 2000, 1) var pool_size: int = 400
## Pickups within this distance of the Guardian fly to it (relics raise it).
@export_range(0.0, 20.0, 0.1, "suffix:m") var magnet_radius: float = 2.0
@export_range(0.5, 60.0, 0.5, "suffix:m/s") var fly_speed: float = 14.0
@export_range(0.05, 3.0, 0.05, "suffix:m") var collect_radius: float = 0.5
## Luz per pickup.
@export_range(1, 100, 1) var value: int = 1
## Pickups of one kill land this far apart.
@export_range(0.0, 3.0, 0.05, "suffix:m") var scatter_radius: float = 0.7
## Half the width of a square of cloth.
@export_range(0.05, 2.0, 0.01, "suffix:m") var size: float = 0.26
## Pickups worth this much or more are bows, and rolls of cloth (only looks).
@export_range(2, 100, 1) var bow_from: int = 3
@export_range(2, 100, 1) var roll_from: int = 10
## The cloths they were cut from (never purple: that is the colour of the enemies).
@export var cloths: Array[Color] = [Color(0.95, 0.27, 0.3), Color(0.18, 0.78, 0.76), Color(1.0, 0.78, 0.2)]
