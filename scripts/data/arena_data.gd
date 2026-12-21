class_name ArenaData
extends Resource
## Layout of an arena: size and circular obstacles.

## Side of the square arena in metres (centred on the origin).
@export_range(10.0, 200.0, 1.0, "suffix:m") var size: float = 60.0
@export var ground_color: Color = Color(0.1, 0.27, 0.2)
## Low visible curb along the border, so the player can see where the arena ends.
@export var border_color: Color = Color(0.2, 0.36, 0.3)
@export_range(0.0, 2.0, 0.05, "suffix:m") var border_height: float = 0.25
@export var rock_color: Color = Color(0.36, 0.38, 0.42)
@export var log_color: Color = Color(0.33, 0.22, 0.13)
@export var obstacles: Array[ArenaObstacle] = []


func half_size() -> float:
	return size * 0.5
