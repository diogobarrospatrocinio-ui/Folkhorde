class_name ArenaPath
extends Resource
## A line drawn on the ground of the arena: a trail or the brook. Only looks: it changes neither
## the collisions nor the speed of anything.

## Corners (x, z); the line goes through them as a smooth curve.
@export var points: PackedVector2Array = PackedVector2Array()
@export_range(0.2, 10.0, 0.05, "suffix:m") var width: float = 1.6

const STEPS_PER_CORNER: int = 6

var _curve: PackedVector2Array = PackedVector2Array()


## The smooth line (Catmull-Rom through the corners).
func curve() -> PackedVector2Array:
	if not _curve.is_empty() or points.size() < 2:
		return _curve
	for k: int in points.size() - 1:
		var before: Vector2 = points[maxi(k - 1, 0)]
		var after: Vector2 = points[mini(k + 2, points.size() - 1)]
		for s: int in STEPS_PER_CORNER:
			_curve.append(points[k].cubic_interpolate(points[k + 1], before, after, float(s) / float(STEPS_PER_CORNER)))
	_curve.append(points[points.size() - 1])
	return _curve


## Metres from [param at] to the border of the line (negative = on it).
func distance_to(at: Vector2) -> float:
	var line: PackedVector2Array = curve()
	var best: float = INF
	for k: int in line.size() - 1:
		best = minf(best, at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, line[k], line[k + 1])))
	return sqrt(best) - width * 0.5
