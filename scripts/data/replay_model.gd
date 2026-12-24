class_name ReplayModel
extends Resource
## A unique model that the replay can show (bosses, segments of the Boitatá, cauldrons).

@export var id: StringName = &""
@export var mesh: Mesh
@export var material: ShaderMaterial
@export var rig: RigData
## Natural colour of the purified boss (BossData.ally_color).
@export var ally_color: Color = Color(1.0, 0.82, 0.35)
## Paint of the copies, one after the other (wagons of the train).
@export var copy_colors: PackedColorArray = PackedColorArray()
## A broken cauldron lies on its side.
@export_range(-180.0, 180.0, 1.0, "suffix:°") var tilt_degrees: float = 0.0
