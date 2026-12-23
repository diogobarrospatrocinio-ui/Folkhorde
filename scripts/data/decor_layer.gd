class_name DecorLayer
extends Resource
## One kind of scenery of the arena (trees, flowers, ruins): copies of one mesh, only looks.
## ArenaScenery joins the copies of every layer into one mesh per sector of the ground.

## INSIDE = anywhere in the clearing, away from the obstacles. RING = outside its border.
## BANK = along the brook. PLACED = exactly at [member places].
enum Zone { INSIDE, RING, BANK, PLACED }

@export var id: StringName = &""
@export var mesh: Mesh
@export_range(0, 5000, 1) var count: int = 50
## Share of the copies drawn in the Low quality.
@export_range(0.0, 1.0, 0.05) var low_quality_share: float = 0.5
@export var zone: Zone = Zone.RING
## Copies grow in groups of this many (flowers, mushrooms).
@export_range(1, 40, 1) var cluster: int = 1
@export_range(0.0, 10.0, 0.05, "suffix:m") var cluster_radius: float = 1.0
## Distance to the brook and to the trails (negative = they may touch them).
@export_range(-5.0, 10.0, 0.05, "suffix:m") var clearance: float = 0.1

@export_group("Ring (metres outside the border)")
@export_range(-10.0, 60.0, 0.1, "suffix:m") var ring_near: float = 1.0
@export_range(-10.0, 60.0, 0.1, "suffix:m") var ring_far: float = 8.0
## The camera looks from the south: tall things stay this far from the south border, so they
## never hide the Guardian.
@export_range(-10.0, 60.0, 0.1, "suffix:m") var south_near: float = 1.0

@export_group("Placed")
## x, z and turn in degrees of each copy.
@export var places: PackedVector3Array = PackedVector3Array()
## Nothing of the RING grows this close to a placed copy.
@export_range(0.0, 10.0, 0.1, "suffix:m") var footprint: float = 0.0

@export_group("Look")
@export_range(0.05, 10.0, 0.05) var scale_min: float = 0.8
@export_range(0.05, 10.0, 0.05) var scale_max: float = 1.3
## Every copy is tinted between these two colours.
@export var tint_a: Color = Color.WHITE
@export var tint_b: Color = Color.WHITE
## Darker near the ground, up to this height.
@export_range(0.2, 20.0, 0.1, "suffix:m") var shade_height: float = 1.0
