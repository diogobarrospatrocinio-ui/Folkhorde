class_name UnitData
extends Resource
## Numbers and look of one common unit type (ally or enemy). Units are data in the
## CrowdManager, never nodes; this resource is shared by every unit of the type.

enum Role { MELEE, RANGED, TANK, SUPPORT }

@export_group("Identity")
@export var id: StringName = &""
## Translation key for the name shown to the player.
@export var display_name_key: StringName = &""
## One word, for small places ("Sapo").
@export var short_name_key: StringName = &""
## Who it is, in a few words ("the one-legged trickster"): the message of the first one that
## joins the horde and the Card da Partida.
@export var tag_key: StringName = &""
## Its face on the patch of the crew (panel of the run).
@export var hud_icon: Texture2D
@export var role: Role = Role.MELEE
## First wave in which this unit can appear as an enemy.
@export_range(1, 15, 1) var first_wave: int = 1

@export_group("Combat")
@export_range(1.0, 1000.0, 0.5) var max_hp: float = 20.0
@export_range(0.0, 200.0, 0.5) var damage: float = 4.0
## Distance between body edges at which the unit can hit its target.
@export_range(0.1, 20.0, 0.05, "suffix:m") var attack_range: float = 0.6
@export_range(0.05, 10.0, 0.05, "suffix:s") var attack_interval: float = 1.0
## Reusable abilities (LeapAbility, DashAbility, VortexPullAbility, LifestealOnHit...).
## The first one with a cooldown is the unit's active ability; passives add up.
@export var abilities: Array[AbilityData] = []
## Ranged attack used only while the unit is an enemy (Morcego). Empty = melee.
@export var enemy_projectile: ProjectileAttackData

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
## Model of the type (tools/build_models.sh), centred on the middle of the body.
@export var mesh: Mesh
## The same model with far fewer triangles, for the Low quality.
@export var mesh_simple: Mesh
## unit.gdshader with the outline as next pass; the animation of the type (hop, sway, legs,
## wings) is tuned in its shader parameters.
@export var material: ShaderMaterial
## Colour as an enemy. Allies use CrowdConfig.ally_color.
@export var base_color: Color = Color(0.55, 0.2, 0.75)

@export_group("Rewards")
@export_range(0, 100, 1) var xp_value: int = 1
## Parts of Retalhos it leaves (LuzPickupConfig: once inside the light, twice outside).
@export_range(0, 100, 1) var scraps: int = 1
