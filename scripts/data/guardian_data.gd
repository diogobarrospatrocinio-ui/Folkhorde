class_name GuardianData
extends Resource
## Numbers for one playable Guardian. The Guardian node reads everything from here.

@export_group("Identity")
@export var id: StringName = &""
## Translation key for the name shown to the player.
@export var display_name_key: StringName = &""
## Translation key for the short description shown to the player.
@export var description_key: StringName = &""

## The model (empty = the one in guardian.tscn).
@export var mesh: Mesh
## The paint of the model: each sock has its own knitting chart.
@export var material: ShaderMaterial
## How the model moves (walk, poses, blows).
@export var rig: RigData
## One sentence about the style of play (choice of the guardian).
@export var style_key: StringName = &""
## Colour of the card in the guardian choice.
@export var color: Color = Color(0.45, 0.95, 1.0)

## What it is best at and what it pays for it (one short line each, on the clothesline).
@export var pro_key: StringName = &""
@export var con_key: StringName = &""
## Size of the body on the field.
@export_range(0.3, 2.0, 0.01) var body_scale: float = 1.0

@export_group("Survival")
@export_range(1.0, 500.0, 1.0) var max_hp: float = 30.0
## After a hit the Guardian ignores damage for this long (and blinks).
@export_range(0.0, 5.0, 0.05, "suffix:s") var hit_invulnerability: float = 0.5
## No hit takes more than this part of the max hp (coordinator rule, Etapa 8).
@export_range(0.05, 1.0, 0.01) var max_hit_fraction: float = 0.3
## Fraction of the max hp healed when a wave ends (coordinator rule, Etapa 6; a deviation
## from the design document).
@export_range(0.0, 1.0, 0.01) var wave_end_heal_fraction: float = 0.25

@export_group("Movement")
## Top speed in metres per second.
@export_range(0.5, 30.0, 0.1, "suffix:m/s") var move_speed: float = 6.0
## How fast the Guardian reaches top speed (m/s²).
@export_range(1.0, 200.0, 0.5, "suffix:m/s²") var acceleration: float = 40.0
## How fast the Guardian stops when there is no input (m/s²).
@export_range(1.0, 200.0, 0.5, "suffix:m/s²") var deceleration: float = 50.0
## How fast the Guardian turns to face its movement direction (radians per second).
@export_range(1.0, 60.0, 0.5, "suffix:rad/s") var turn_speed: float = 14.0
## Radius of the Guardian's body, used to keep it inside the arena.
@export_range(0.1, 2.0, 0.05, "suffix:m") var body_radius: float = 0.45

@export_group("Aura de Luz")
## Radius of the Aura de Luz (conversion area from Etapa 2).
@export_range(0.5, 20.0, 0.1, "suffix:m") var aura_radius: float = 4.0

## Largest radius the aura reaches with upgrades (Dons, relics); Fury adds on top.
@export_range(0.5, 30.0, 0.1, "suffix:m") var aura_radius_max: float = 7.0

@export_group("Weapons")
## Weapon of a run that asks for no other (robots, benchmark): the first of the three.
@export var starting_weapon: WeaponData
## The player chooses one of these before the run.
@export var starting_weapons: Array[WeaponData] = []
## Weapons in hand at once (Jaci carries more than Iberê).
@export_range(1, 8, 1) var weapon_slots: int = 4

@export_group("Horde")
## Limit of the horde before Dons and relics (0 = CrowdConfig.ally_cap_base).
@export_range(0, 200, 1) var ally_cap_base: int = 0

## Highest limit it can reach (0 = CrowdConfig.ally_cap_hard).
@export_range(0, 200, 1) var ally_cap_hard: int = 0
## Set = no allies at all: whoever would join goes home and strengthens the weapons.
@export var freed_power: FreedPowerData

@export_group("Dodge")
## Set = leaving a mark at the last instant explodes.
@export var dodge_blast: DodgeBlastData

@export_group("Quick start")
## Allies the run starts with, placed around the Guardian (design section 2).
@export var starting_unit: UnitData
@export_range(0, 120, 1) var starting_count: int = 5
@export_range(0.5, 10.0, 0.1, "suffix:m") var starting_radius: float = 2.0

@export_group("Ability")
## Active ability (Space / A).
@export var ability: GuardianAbilityData

@export_group("Passive")
## Id of the Guardian's passive (for its name and description in the UI later).
@export var passive_id: StringName = &""
## Stat bonuses of the whole run (Jaci: allies +15% damage).
@export var passive_modifiers: Array[StatModifierData] = []
## Passive stat bonus: extra Aura de Luz radius (Iberê: +1 m, design section 5).
@export_range(0.0, 10.0, 0.1, "suffix:m") var passive_aura_bonus: float = 0.0
