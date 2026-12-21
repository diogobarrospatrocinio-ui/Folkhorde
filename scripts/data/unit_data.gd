class_name UnitData
extends Resource
## Numbers and look of one common unit type (ally or enemy). Units are data in the
## CrowdManager, never nodes; this resource is shared by every unit of the type.

enum Role { MELEE, RANGED, TANK, SUPPORT }
enum MeshShape { BOX, CAPSULE, CYLINDER }

@export_group("Identity")
@export var id: StringName = &""
## Translation key for the name shown to the player.
@export var display_name_key: StringName = &""
@export var role: Role = Role.MELEE
## First wave in which this unit can appear as an enemy.
@export_range(1, 15, 1) var first_wave: int = 1

@export_group("Combat")
@export_range(1.0, 1000.0, 0.5) var max_hp: float = 20.0
@export_range(0.0, 200.0, 0.5) var damage: float = 4.0
## Distance between body edges at which the unit can hit its target.
@export_range(0.1, 20.0, 0.05, "suffix:m") var attack_range: float = 0.6
@export_range(0.05, 10.0, 0.05, "suffix:s") var attack_interval: float = 1.0
## Ability resource (reusable ability kinds arrive in Etapa 4). Empty for now.
@export var ability: Resource = null

@export_group("Movement")
@export_range(0.1, 30.0, 0.1, "suffix:m/s") var move_speed: float = 3.5
## Flying units hover at fly_height and ignore rocks and logs.
@export var flies: bool = false
@export_range(0.0, 5.0, 0.05, "suffix:m") var fly_height: float = 0.0
## Units closer than the sum of their separation radii push each other apart.
@export_range(0.05, 3.0, 0.05, "suffix:m") var separation_radius: float = 0.5

@export_group("Body and look")
@export_range(0.05, 3.0, 0.05, "suffix:m") var body_radius: float = 0.4
@export_range(0.05, 5.0, 0.05, "suffix:m") var body_height: float = 0.6
@export var mesh_shape: MeshShape = MeshShape.BOX
## Colour as an enemy. Allies use CrowdConfig.ally_color.
@export var base_color: Color = Color(0.55, 0.2, 0.75)

@export_group("Rewards")
@export_range(0, 100, 1) var xp_value: int = 1
@export_range(0, 100, 1) var luz_drop_min: int = 1
@export_range(0, 100, 1) var luz_drop_max: int = 3
