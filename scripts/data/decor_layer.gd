class_name DecorLayer
extends Resource
## One kind of scenery of the arena (trees, grass, stones): one MultiMesh, only looks.

enum Zone { INSIDE, RING }

@export var id: StringName = &""
@export var mesh: Mesh
@export var material: ShaderMaterial
@export_range(0, 5000, 1) var count: int = 50
## Share of the copies drawn in the Low quality.
@export_range(0.0, 1.0, 0.05) var low_quality_share: float = 0.5
## INSIDE = anywhere in the clearing, away from the obstacles. RING = outside its border.
@export var zone: Zone = Zone.RING

@export_group("Ring (metres outside the border)")
@export_range(-10.0, 60.0, 0.1, "suffix:m") var ring_near: float = 1.0
@export_range(-10.0, 60.0, 0.1, "suffix:m") var ring_far: float = 8.0
## The camera looks from the south: tall things stay this far from the south border, so they
## never hide the Guardian.
@export_range(-10.0, 60.0, 0.1, "suffix:m") var south_near: float = 1.0

@export_group("Look")
@export_range(0.05, 10.0, 0.05) var scale_min: float = 0.8
@export_range(0.05, 10.0, 0.05) var scale_max: float = 1.3
## Every copy is tinted between these two colours.
@export var tint_a: Color = Color.WHITE
@export var tint_b: Color = Color.WHITE
