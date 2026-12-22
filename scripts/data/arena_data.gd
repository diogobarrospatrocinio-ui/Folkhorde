class_name ArenaData
extends Resource
## Layout of an arena: size and circular obstacles.

## Side of the square arena in metres (centred on the origin).
@export_range(10.0, 200.0, 1.0, "suffix:m") var size: float = 60.0
@export var ground_color: Color = Color(0.1, 0.27, 0.2)
@export var obstacles: Array[ArenaObstacle] = []

@export_group("Look")
## Second colour of the ground: every triangle of the floor takes a mix of the two.
@export var ground_color_b: Color = Color(0.07, 0.22, 0.2)
## Forest floor outside the clearing: darker, so the player sees where the arena ends.
@export var outside_color: Color = Color(0.03, 0.1, 0.11)
## Line of light moss along the border.
@export var border_color: Color = Color(0.2, 0.42, 0.34)
@export_range(0.0, 3.0, 0.05, "suffix:m") var border_width: float = 0.5
## How far the floor goes on outside the clearing.
@export_range(0.0, 100.0, 0.5, "suffix:m") var outside_margin: float = 30.0
## Side of the triangles of the floor.
@export_range(0.5, 10.0, 0.1, "suffix:m") var ground_cell: float = 2.5
@export var decor: Array[DecorLayer] = []
## The scenery is always the same, whatever the run seed.
@export var decor_seed: int = 7


func half_size() -> float:
	return size * 0.5


## A random point near the border of the arena (on the ground plane), [param inset]
## metres inside. Uses the given RNG stream so spawns follow the run seed.
func random_edge_point(rng: RandomNumberGenerator, inset: float) -> Vector3:
	var limit: float = half_size() - inset
	var along: float = rng.randf_range(-limit, limit)
	match rng.randi_range(0, 3):
		0:
			return Vector3(along, 0.0, -limit)
		1:
			return Vector3(along, 0.0, limit)
		2:
			return Vector3(-limit, 0.0, along)
	return Vector3(limit, 0.0, along)
