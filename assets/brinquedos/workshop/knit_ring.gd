extends RefCounted
## One oval ring of a tube of cloth (ToyKit.sweep).

var center: Vector3
var side: Vector3 = Vector3.RIGHT
var up: Vector3
var radii: Vector2
## Row of the knit.
var row: float
## 2.25 = 75% of bone 2 and 25% of bone 3.
var bone: float
## Pushes the middle of the upper half out (the heel of a sock).
var bump: float


## [param tilt] 0 = the tube goes up (its "up" is the back); 90 degrees = it goes forward (its
## "up" is the sky).
func _init(middle: Vector3, tilt: float, size: Vector2, knit_row: float, soft_bone: float, heel: float = 0.0) -> void:
	center = middle
	up = Vector3(0.0, sin(tilt), cos(tilt))
	radii = size
	row = knit_row
	bone = soft_bone
	bump = heel


func point(a: float) -> Vector3:
	var push: float = bump * pow(maxf(sin(a), 0.0), 3.0)
	return center + side * (cos(a) * radii.x) + up * (sin(a) * (radii.y + push))
