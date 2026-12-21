class_name ArenaObstacle
extends Resource
## One obstacle in the arena. For collision and unit steering it is always a circle
## on the ground plane (centre + radius), whatever its visual shape.

enum Kind { ROCK, LOG }

@export var kind: Kind = Kind.ROCK
## Centre on the ground plane: x = world X, y = world Z (metres).
@export var center: Vector2 = Vector2.ZERO
@export_range(0.1, 10.0, 0.05, "suffix:m") var radius: float = 1.0
## Visual height only.
@export_range(0.1, 5.0, 0.05, "suffix:m") var height: float = 1.0
## Visual rotation around the vertical axis (degrees). Does not change the collision circle.
@export_range(0.0, 360.0, 1.0, "suffix:°") var yaw_degrees: float = 0.0
