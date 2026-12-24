class_name ArenaData
extends Resource
## Layout of an arena: size and circular obstacles.

## Side of the square arena in metres (centred on the origin).
@export_range(10.0, 200.0, 1.0, "suffix:m") var size: float = 60.0
@export var obstacles: Array[ArenaObstacle] = []

@export_group("Look")
## How far the floor goes on outside the clearing.
@export_range(0.0, 100.0, 0.5, "suffix:m") var outside_margin: float = 30.0
## The rug and the boards: see this material.
@export var ground_material: ShaderMaterial
## What stands around the arena, already in its place (one mesh per side of the room).
@export var furniture: Array[Mesh] = []
@export var furniture_material: ShaderMaterial
@export var water_material: ShaderMaterial
## Trails of bare earth.
@export var trails: Array[ArenaPath] = []
## A shallow brook: everybody walks through it as if it were not there.
@export var brook: ArenaPath
## Old paving at the level of the ground: x, z and radius. After changing trails, brook, paving
## or obstacles, run tools/build_models.sh: it paints them on the map of the ground.
@export var paving: PackedVector3Array = PackedVector3Array()
@export var decor: Array[DecorLayer] = []
## Side of the sectors in which the scenery is joined: only the sectors in sight are drawn.
@export_range(5.0, 120.0, 1.0, "suffix:m") var sector_size: float = 30.0
@export_range(0, 400, 1) var dust: int = 72
## How far over the rug the specks of dust come.
@export_range(0.0, 30.0, 0.5, "suffix:m") var dust_inside: float = 5.0
## The scenery is always the same, whatever the run seed.
@export var decor_seed: int = 7

## Sectors already built (ArenaScenery): the menu, each run and the replay use the same ones.
var scenery_cache: Dictionary[bool, Array] = {}


func half_size() -> float:
	return size * 0.5


## Metres from [param at] to the brook or to the nearest trail (negative = on it).
func distance_to_lines(at: Vector2) -> float:
	var best: float = brook.distance_to(at) if brook != null else INF
	for trail: ArenaPath in trails:
		best = minf(best, trail.distance_to(at))
	return best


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
