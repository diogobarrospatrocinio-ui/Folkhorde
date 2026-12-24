class_name SockPreviewData
extends Resource
## A sock that cannot be played yet: only its looks, for the "coming soon" cards of the choice
## of the sock. Becomes a GuardianData when it gets rules.

@export var name_key: StringName = &""
@export var mesh: ArrayMesh
@export var rig: RigData
@export var material: ShaderMaterial
