class_name RigData
extends Resource
## How a unique character (Guardian, boss) moves: the joints of its model, its walk, its
## poses and its movements. No skeleton node: CharacterPose turns the parts and the prop
## shader draws them (each vertex knows its part, see MeshKit.bone). Only looks.

## Parts of the body. The number is written in the models: never change the order.
enum Bone { HIPS, TRUNK, HEAD, JAW, ARM_RIGHT, FOREARM_RIGHT, ARM_LEFT, FOREARM_LEFT, LEG_RIGHT, SHIN_RIGHT, LEG_LEFT, SHIN_LEFT, TAIL }
const BONE_COUNT: int = 13
## What each part hangs from (-1 = the ground).
const PARENTS: PackedInt32Array = [-1, 0, 1, 2, 1, 4, 1, 6, 0, 8, 0, 10, 0]

## Where each part turns, in the space of the model (one per Bone).
@export var joints: PackedVector3Array = PackedVector3Array()

@export_group("Walk")
@export_range(0.0, 90.0, 0.5, "suffix:°") var leg_swing: float = 30.0
@export_range(0.0, 120.0, 0.5, "suffix:°") var knee_bend: float = 45.0
@export_range(0.0, 90.0, 0.5, "suffix:°") var arm_swing: float = 25.0
## How much of the swing the right arm keeps (it may carry something).
@export_range(0.0, 1.0, 0.01) var right_arm_share: float = 1.0
@export_range(0.0, 90.0, 0.5, "suffix:°") var elbow_bend: float = 20.0
@export_range(0.0, 1.0, 0.005, "suffix:m") var bounce: float = 0.05
@export_range(0.0, 45.0, 0.5, "suffix:°") var lean: float = 8.0
@export_range(0.0, 45.0, 0.5, "suffix:°") var twist: float = 8.0
@export_range(0.0, 45.0, 0.5, "suffix:°") var roll: float = 3.0

@export_group("Rest")
@export_range(0.0, 20.0, 0.1, "suffix:°") var breathe: float = 2.0
@export_range(0.1, 10.0, 0.1) var breathe_speed: float = 2.0
## Time between two movements at rest (a look around, a laugh); 0 = none.
@export_range(0.0, 60.0, 0.5, "suffix:s") var rest_every: float = 0.0
@export var rest_motion: StringName = &""

@export_group("Movements")
@export var poses: Dictionary[StringName, PoseData] = {}
@export var motions: Dictionary[StringName, MotionData] = {}


## Who turns the parts of this character.
func create_pose() -> CharacterPose:
	return CharacterPose.new(self)


func has_motion(id: StringName) -> bool:
	return motions.has(id)
