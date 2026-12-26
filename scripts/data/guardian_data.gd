class_name GuardianData
extends Resource
## Numbers for one playable Guardian. The Guardian node reads everything from here.

@export_group("Identity")
@export var id: StringName = &""
## Translation key for the name shown to the player.
@export var display_name_key: StringName = &""
## Its name under the portrait, in one word.
@export var short_name_key: StringName = &""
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

## The ficha: what it has and what it pays, each line with the exact rule (SockLineData).
## The four attributes that help this sock the most: the shop shows them first (StatsPanel).
@export var main_stats: Array[StatModifierData.Stat] = []
@export var card_lines: Array[SockLineData] = []
## Size of the body on the field.
@export_range(0.3, 2.0, 0.01) var body_scale: float = 1.0

@export_group("Survival")
@export_range(1.0, 500.0, 1.0) var max_hp: float = 30.0
## After a hit the Guardian ignores damage for this long (it flashes white, it never blinks).
@export_range(0.0, 5.0, 0.05, "suffix:s") var hit_invulnerability: float = 0.5
## No hit takes more than this part of the max hp (coordinator rule, Etapa 8).
@export_range(0.05, 1.0, 0.01) var max_hit_fraction: float = 0.3
## Fraction of the max hp healed when a wave ends (coordinator rule, Etapa 6; a deviation
## from the design document).
@export_range(0.0, 1.0, 0.01) var wave_end_heal_fraction: float = 0.25

## The max life never passes this, whatever she buys (0 = no limit).
@export_range(0.0, 500.0, 1.0) var max_hp_limit: float = 0.0
## Part that works of every healing between waves.
@export_range(0.0, 2.0, 0.05) var wave_heal_factor: float = 1.0
## Part of the life healed between waves in the end (the ficha writes this one).
var wave_heal: float:
	get:
		return wave_end_heal_fraction * wave_heal_factor

@export_group("Movement")
## Top speed in metres per second.
@export_range(0.5, 30.0, 0.1, "suffix:m/s") var move_speed: float = 6.0
## The same with what she has of her own (the ficha writes this one).
var walk_speed: float:
	get:
		var share: float = 1.0
		for modifier: StatModifierData in passive_modifiers:
			if modifier.stat == StatModifierData.Stat.GUARDIAN_SPEED:
				share += modifier.value
		return move_speed * share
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

## The posts her crew rises to, from the smallest to the largest (the General).
@export var crew_posts: Array[CrewPostData] = []

@export_group("Body patches")
## Set = freed toys sew patches on her that hold a whole blow.
@export var body_patches: BodyPatchData

@export_group("Dodge")
## Set = leaving a mark at the last instant explodes.
@export var dodge_blast: DodgeBlastData

@export_group("Quick start")
## Allies the run starts with, placed around the Guardian (design section 2).
@export var starting_unit: UnitData
@export_range(0, 120, 1) var starting_count: int = 5
@export_range(0.5, 10.0, 0.1, "suffix:m") var starting_radius: float = 2.0

@export_group("Truques")
## The two Truques of this sock (Space / A): the first is free, the second is unlocked by
## reaching TrickConfig.unlock_wave with her.
@export var tricks: Array[TrickData] = []

@export_group("Passive")
## Id of the Guardian's passive (for its name and description in the UI later).
@export var passive_id: StringName = &""
## Stat bonuses of the whole run (Jaci: allies +15% damage).
@export var passive_modifiers: Array[StatModifierData] = []

@export_group("Mesa de Costura")
## Remendados and Linhas Douradas (PatchworkSystem).
@export_range(1, 20, 1) var stitch_force_cost: int = 6
@export_range(0, 10, 1) var golden_threads_start: int = 0
@export_range(0, 20, 1) var patchwork_cap: int = 4
@export var sews_toy_parts: bool = false


## Allies she really starts with: none at all when whoever would join goes home.
var crew_start: int:
	get:
		return 0 if freed_power != null else starting_count


## The lines that can be shown now, filled with the numbers of this resource.
func card_texts(good: bool) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for line: SockLineData in lines_of(good):
		out.append(RuleText.fill(line.key, self))
	return out


## The strips of the ficha: what is good, or what it pays.
func lines_of(good: bool, details: bool = false) -> Array[SockLineData]:
	var out: Array[SockLineData] = []
	for line: SockLineData in card_lines:
		if line.ready and line.good == good and line.details == details:
			out.append(line)
	return out
