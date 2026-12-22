class_name ReplayModel
extends Resource
## A unique model that the replay can show (bosses, segments of the Boitatá, cauldrons).

@export var id: StringName = &""
@export var mesh: Mesh
@export var material: ShaderMaterial
## A broken cauldron lies on its side.
@export_range(-180.0, 180.0, 1.0, "suffix:°") var tilt_degrees: float = 0.0
