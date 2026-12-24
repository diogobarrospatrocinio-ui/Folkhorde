class_name SockRigData
extends RigData
## How a heroine moves: she is a sock puppet, so she has her own bones (assets/brinquedos/
## workshop/sock_models.gd) and her movements are clips of SockPose, not poses of a body with
## arms and legs. The file is written by tools/build_models.sh with the joints of the model.

## The loose thing (the hanging eye of the Furada) hangs from this bone.
@export_range(0, 12) var dangle_from: int = 3


func create_pose() -> CharacterPose:
	return SockPose.new(self)


func has_motion(id: StringName) -> bool:
	return SockPose.CLIPS.has(id)
