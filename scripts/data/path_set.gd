class_name PathSet
extends Resource
## The paths of the game and how much the offers lean towards the one being followed.

@export var paths: Array[PathData] = []
## An item of the path that holds everything the player has is this much likelier (1 = twice).
@export_range(0.0, 5.0, 0.05) var lean: float = 0.9
## Points of a build before the lean is complete (PathSet.lean_for).
@export_range(1.0, 50.0, 0.5) var full_at_points: float = 6.0


func find(path_id: StringName) -> PathData:
	for path: PathData in paths:
		if path != null and path.id == path_id:
			return path
	return null


## The path that holds most of what the player has, or null at the very beginning.
func leading(build: RunBuild) -> PathData:
	var best: PathData = null
	var most: float = 0.0
	for path: PathData in paths:
		var points: float = build.path_points(path.id) if build != null else 0.0
		if points > most:
			most = points
			best = path
	return best


## Weight multiplier of an item with these paths: 1 for a new build, up to 1 + lean.
func lean_for(item_paths: Array[StringName], build: RunBuild) -> float:
	if build == null or item_paths.is_empty():
		return 1.0
	var total: float = 0.0
	var best: float = 0.0
	for path: PathData in paths:
		var points: float = build.path_points(path.id)
		total += points
		if item_paths.has(path.id):
			best = maxf(best, points)
	return 1.0 + lean * best / maxf(total, full_at_points)
