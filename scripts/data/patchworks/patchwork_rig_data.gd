class_name PatchworkRigData
extends RigData
## How the parts of a Remendado move. No walk of a body with arms and legs: each part has one
## simple movement (a wing flaps, a wheel turns, a mouth opens), written by the workshop that
## builds the model (assets/brinquedos/workshop/patchwork_toys.gd).

enum Drive { STILL, WALK, FLAP, SPIN, SWAY, MOUTH, WHEEL, EYE }
const MOST: int = 16

## What each part hangs from (-1 = the ground); one per joint, parents first.
@export var hangs_from: PackedInt32Array = PackedInt32Array()
@export var drives: PackedInt32Array = PackedInt32Array()
@export var axes: PackedVector3Array = PackedVector3Array()
## Radians, or turns per metre for a wheel.
@export var amounts: PackedFloat32Array = PackedFloat32Array()
@export var speeds: PackedFloat32Array = PackedFloat32Array()
@export var phases: PackedFloat32Array = PackedFloat32Array()
## Height of a hop at full speed.
@export_range(0.0, 2.0, 0.01, "suffix:m") var hop: float = 0.18


func create_pose() -> CharacterPose:
	return PatchworkPose.new(self)


func has_motion(id: StringName) -> bool:
	return PatchworkPose.CLIPS.has(id)
