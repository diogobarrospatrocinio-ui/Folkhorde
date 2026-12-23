class_name PoseData
extends Resource
## One pose of a character with a rig (RigData): how much each part turns from the way it was
## modelled, in degrees, and how far the whole body moves. Models look along -Z: a positive X
## swings a leg or an arm forward and bends the trunk or the head back; a positive Y turns to
## the left; Z tilts sideways (a positive Z lifts the right arm). Zero = this pose leaves the
## part alone.

@export var move: Vector3 = Vector3.ZERO
@export_group("Body")
@export var hips: Vector3 = Vector3.ZERO
@export var trunk: Vector3 = Vector3.ZERO
@export var head: Vector3 = Vector3.ZERO
@export var jaw: Vector3 = Vector3.ZERO
@export var tail: Vector3 = Vector3.ZERO
@export_group("Arms")
@export var arm_right: Vector3 = Vector3.ZERO
@export var forearm_right: Vector3 = Vector3.ZERO
@export var arm_left: Vector3 = Vector3.ZERO
@export var forearm_left: Vector3 = Vector3.ZERO
@export_group("Legs")
@export var leg_right: Vector3 = Vector3.ZERO
@export var shin_right: Vector3 = Vector3.ZERO
@export var leg_left: Vector3 = Vector3.ZERO
@export var shin_left: Vector3 = Vector3.ZERO
@export_group("")


## Turns in radians, one per RigData.Bone.
func turns() -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array([hips, trunk, head, jaw, arm_right, forearm_right, arm_left, forearm_left, leg_right, shin_right, leg_left, shin_left, tail])
	for k: int in out.size():
		out[k] = out[k] * (PI / 180.0)
	return out
