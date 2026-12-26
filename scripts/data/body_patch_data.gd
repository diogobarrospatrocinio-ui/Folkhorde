class_name BodyPatchData
extends Resource
## The Common sock sews colourful patches on her own body with the toys she sets free; each one
## holds a whole blow (GuardianData.body_patches, run by BodyPatches).

## Toys set free for a patch.
@export_range(1, 500, 1) var per_patch: int = 25
## Patches at once (the paint of the sock has room for two).
@export_range(1, 2, 1) var most: int = 2
@export_range(0, 2, 1) var start: int = 1
@export_group("When it holds a blow")
## Whoever is this near is pushed away.
@export_range(0.0, 15.0, 0.1, "suffix:m") var push_radius: float = 4.0
@export_range(0.0, 40.0, 0.5) var push: float = 13.0
@export_group("Look")
@export var colors: PackedColorArray = PackedColorArray([Color(1.0, 0.76, 0.18), Color(0.2, 0.72, 0.4)])
