class_name MotionData
extends Resource
## A short movement of a character with a rig: it goes through some poses, one after the
## other, and back to what it was doing.

## Names of RigData.poses, in order.
@export var poses: Array[StringName] = []
## Time to reach each pose.
@export var seconds: PackedFloat32Array = PackedFloat32Array()
@export_range(0.0, 3.0, 0.01, "suffix:s") var back_seconds: float = 0.2
## Stays in the last pose until another movement starts (a fall).
@export var stays: bool = false


func total_seconds() -> float:
	var total: float = back_seconds
	for time: float in seconds:
		total += time
	return total
