class_name CrowdManager
extends Node3D
## Single owner of every common unit (allies and common enemies), CLAUDE.md section 6.
##
## Units are rows in fixed-capacity structure-of-arrays; there are no nodes, physics
## bodies or per-unit processing. One MultiMeshInstance3D per unit type draws them.
## Converting a unit only changes its team and colour at the same index.
##
## Rendering: the MultiMesh buffer is written once per physics tick and Godot's
## MultiMesh physics interpolation smooths it on every rendered frame (the project
## has physics interpolation on). Newly placed instances are reset so they never
## slide in from an old position.
##
## Combat (Etapa 3): allies and enemies hit each other with the damage and interval of
## their UnitData. Enemy hp and damage grow with the wave (DifficultyConfig); allies never
## inherit it. A melee hit aimed at the Guardian is taken by the closest ally within
## CrowdConfig.absorb_radius of the Guardian ("ele se joga na frente"); with no ally there,
## the Guardian takes it after the tick (Guardian.take_damage).
##
## Etapa 4: fusion (3 allies of the same type and level -> 1 veteran of the next level),
## formations (FormationData slot targets and leash), reusable unit abilities (AbilityData:
## leap, dash, vortex pull, lifesteal) whose state lives in the arrays below, ranged enemies
## that fire pooled projectiles (ProjectileSystem), and ally stat multipliers from boons and
## relics (StatModifiers, applied by Main).
##
## Etapa 5: elites (FLAG_ELITE: bigger, tougher, purple aura; they always convert and set off
## the Onda de Purificação, see ConversionSystem), the conversion "drain" timer the unit
## shader reads (purple drains out, then a squash pop), the boss as a target for allies,
## and strong-hit events for the hit-stop.
##
## Etapa 6: statuses (stun, root, confusion, slow) as "ends at" times on the simulation
## clock, piercing charges (Mula), trails (Curupira footprints), per-type ally stats (tribe
## bonuses) and timed per-unit damage buffs (Tambor de Guerra).
##
## Etapa 8: hunters (FLAG_HUNTER: they pass between the allies and only chase the Guardian,
## HunterConfig), units that stop to aim a marked attack and then run or jump along it
## (HazardSystem, begin_aim / start_rush), and at most CrowdConfig.absorb_max_per_second hits
## taken by the horde in the Guardian's place.
##
## Gameplay systems use the public methods only; the arrays are private.

## A Remendado fell: PatchworkSystem brings its toys back. Local, because only that system may
## touch the row (the game hears EventBus.patchwork_fell).
signal sewn_fell(index: int, position: Vector3)

enum Status { STUN, ROOT, CONFUSION, SLOW }

## Levels that StatModifierData.Stat.FUSION_MAX_LEVEL can add.
const EXTRA_LEVELS: int = 1
const TEAM_ALLY: int = 0
const TEAM_ENEMY: int = 1
const TEAM_COUNT: int = 2
const NO_TARGET: int = -1
const TARGET_GUARDIAN: int = -2
## Allies hitting the boss of the wave (CrowdManager.boss).
const TARGET_BOSS: int = -3

const FLAG_ELITE: int = 1
const FLAG_GOLDEN: int = 2
const FLAG_CONVERTIBLE: int = 4
## Arrived with the gold glow (Totem): converts wherever it falls.
const FLAG_BLESSED: int = 8
## Small ally brought back by a tribe bonus (girino): never triggers death effects.
const FLAG_MINION: int = 16
## Enemy of the Cuca's mirror army (a copy of one of the player's units).
const FLAG_MIRROR: int = 32
## Ally taken back by a cauldron of the Cuca.
const FLAG_STOLEN: int = 64
## Ignores the horde and only chases the Guardian (HunterConfig).
const FLAG_HUNTER: int = 128

const FLOATS_PER_INSTANCE: int = 20
const GOLDEN_ANGLE: float = 2.39996323
const MIN_FACING_SPEED_SQ: float = 0.04
## Per tick, for a unit that stopped (see the facing in _move). A power of two on purpose: the
## halving is exact, so the direction read by the confusion keeps every bit and the look of
## the units never changes a fight.
const STOPPED_FACING_DECAY: float = 0.5
const ARRIVE_DISTANCE: float = 0.3
const ARRIVE_SLOWDOWN: float = 1.5
const STAT_SMOOTHING: float = 0.05
## Most allies looked at when choosing who absorbs a hit aimed at the Guardian.
const ABSORB_CANDIDATES: int = 64
## Speed of grow_allies (1.0 → 1.5 in a third of a second).
const GROWTH_PER_SECOND: float = 1.5
## Most units pulled by one vortex.
const PULL_CANDIDATES: int = 64
## Longest lunge (leap or dash), in seconds.
const MAX_LUNGE_SECONDS: float = 1.0
## Longest run of a marked attack (stampede lanes cross the arena).
const MAX_RUSH_SECONDS: float = 3.0
const AIM_MARGIN: float = 0.05
const MIN_LUNGE_SECONDS: float = 0.1
## A pulled unit stops this close to the vortex centre.
const PULL_STOP_DISTANCE: float = 0.6
## The Guardian's movement direction follows its velocity above this speed.
const MIN_FORWARD_SPEED_SQ: float = 0.25
## Most bodyguard seats of a formation (FormationData.guard_count).
const MAX_GUARDS: int = 32
## Radius of the disc of a rally = this * sqrt(allies).
const RALLY_SPACING: float = 0.42
const PARAM_ALLY_LOOK: StringName = &"ally_look"
const PARAM_GUARDIAN_POSITION: StringName = &"guardian_position"
const PARAM_AURA_RADIUS: StringName = &"aura_radius"
const PARAM_FRONT_FADE: StringName = &"front_fade"
const PARAM_MARCH: StringName = &"march"
const PARAM_BODY_HALF_HEIGHT: StringName = &"body_half_height"
const PARAM_ENEMY_COLOR: StringName = &"enemy_color"
const PARAM_ELITE_COLOR: StringName = &"elite_color"
const PARAM_NO_OUTLINE: StringName = &"no_outline"
## Lunges whose next hit is at least this strong count as strong hits (Onça dash: x2).
const STRONG_HIT_MULTIPLIER: float = 1.95
const UNIT_STATS: int = UnitStatModifierData.STAT_COUNT
const VORTEX_MEMORY: int = 8
const LONG_AGO: float = -1000.0
## Average body radius added to the reach of a piercing charge.
const CHARGE_BODY: float = 0.3
## Status bits of one unit during a tick.
## Values of _guest: an ally that leaves with the wave, a Remendado.
const VISITOR: int = 1
const SEWN: int = 2
## A carried enemy stays stunned this long after the last tick of whoever holds it.
const CARRY_SECONDS: float = 0.1
const ST_STUN: int = 1
const ST_AIM: int = 16
## Part of the overlap with the free space around the Guardian undone per tick.
const CLEARANCE_GLIDE: float = 0.35
## Per second: how quickly the free space around the sock and the help to see her come and go.
const SIGHT_EASE: float = 1.6
const ST_ROOT: int = 2
const ST_CONFUSION: int = 4
const ST_SLOW: int = 8

@export var config: CrowdConfig
@export var arena_data: ArenaData
@export var unit_types: Array[UnitData] = []
## Enemy hp and damage growth per wave. Without it enemies keep their base stats.
@export var difficulty: DifficultyConfig
## Elite multipliers. Without it spawn_elite behaves like spawn_unit (tests).
@export var elite_config: EliteConfig
## Conversion drain durations (unit shader). Without it conversions do not animate.
@export var juice_config: JuiceConfig
## Numbers and colour of the hunters (Etapa 8).
@export var hunter_config: HunterConfig

## Set by the scene that owns the Guardian (Main, Benchmark). When null, the
## guardian_* and aura_* fields below are used as they are (tests set them by hand).
var guardian: Guardian
var guardian_active: bool = false
var guardian_position: Vector3 = Vector3.ZERO
var guardian_body_radius: float = 0.45
var aura_center: Vector3 = Vector3.ZERO
var aura_radius: float = 0.0
## The same without the Luz Acesa: whoever is freed beyond it was freed by the Badalada.
var _usual_aura_radius: float = 0.0
## Direction the Guardian is moving in (ground plane, normalised); formations face it.
var guardian_forward: Vector2 = Vector2(0.0, -1.0)
## Guardian ground velocity (x, z): idle allies add it to their slot steering, so the
## formation travels with the Guardian instead of trailing behind it.
var guardian_velocity: Vector2 = Vector2.ZERO
## Active formation (Main sets it). Null = the CrowdConfig fallback ring.
var formation: FormationData
## Ranged enemies fire into it. Null = they hover but do not shoot (tests).
var projectiles: ProjectileSystem
## Footprints and fire trails go into it. Null = no trails (tests).
var ground_effects: GroundEffects
## Attacks marked on the ground (bosses reach it from here).
var hazards: HazardSystem
## Chance that a converted unit joins at level 2 (Bênção da Fusão).
var convert_level2_chance: float = 0.0
## Seconds simulated since setup(): the clock of every status and buff.
var sim_time: float = 0.0
## Ally multipliers from boons and relics (set_ally_stat_multipliers).
var ally_damage_multiplier: float = 1.0
var ally_hp_multiplier: float = 1.0
var ally_attack_speed_multiplier: float = 1.0
var ally_speed_multiplier: float = 1.0
## Fusions since setup() (run stats, tests).
var fusions_total: int = 0
## Etapa de Escolhas (Main sets them from GameState.stats): power of the allies of level 2 or
## more, bond of the crowd (per 10 allies), length of the player's statuses, extra damage taken
## by who is under one, and every fire of the player.
var veteran_power: float = 1.0
var crowd_bond: float = 0.0
## Crew damage of the post it has reached (CrewPosts, the General).
var post_bonus: float = 0.0
## Post of the crew of the General (CrewPosts): above 0 everybody marches in step.
var march_post: int = 0
## Damage of everyone for every CrowdConfig.wealth_step Retalhos kept.
var wealth: float = 0.0
var control_duration: float = 1.0
var controlled_damage: float = 0.0
var fire_damage: float = 1.0
## Fusion rules of this run: at once or with a full horde, how many and up to which level.
var fuse_always: bool = false
var fusion_need: int = 3
var fusion_top: int = 3
## Who is hitting the enemies right now (the caller sets it and puts it back) and how much
## each one has really taken off them (no overkill), bosses included.
## TRICK and CHIME: the Truque and the Badalada of the player. PATCHWORK: the Remendados.
enum Source { HORDE, WEAPON, EFFECT, TRICK, CHIME, PATCHWORK }
var damage_source: Source = Source.HORDE
## Floating numbers of what is not a blow of a weapon (Main sets it; null = none).
var numbers: DamageNumbers
var dealt: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
## Which weapon is hitting (row of WeaponLedger; -1 = none) and what each one has dealt, counted
## like dealt: it adds up to dealt[Source.WEAPON].
var dealt_to: int = -1
## Damage of each Remendado by its row, and the row that is hitting now (-1 = nobody).
var dealt_by_sewn: Dictionary[int, float] = {}
var sewn_now: int = -1
var dealt_by_weapon: PackedFloat64Array = PackedFloat64Array()
## The horde hits this many times harder (Turma Gigante), and so do the weapons (Puxão; Turma
## Gigante without a crew). What they add counts as damage of the power that lent it.
var crew_factor: float = 1.0
var weapon_factor: float = 1.0
var weapon_growth: float = 1.0
## While set, whoever falls is set free wherever it is, and this is the source of the freeing
## (blows of a Truque or of a Badalada).
var frees_as: StringName = &""
## Tempo Parado: enemies stand still and do not attack.
var enemies_frozen: bool = false
## The damage being dealt is fire.
var damage_is_fire: bool = false
## While enemy_killed is emitted: it fell to the player's fire / under a status.
var dying_burned: bool = false
var dying_controlled: bool = false
## Where the last fusion happened (JuiceSystem reads it when units_merged arrives).
var last_fusion_position: Vector3 = Vector3.ZERO
## Damage dealt and enemies defeated by the allies of each type (the MVP of the run).
var damage_by_type: PackedFloat32Array = PackedFloat32Array()
var kills_by_type: PackedInt32Array = PackedInt32Array()
## Melee hits landed by any unit (JuiceSystem plays a rate-limited hit sound when it grows).
var melee_hits_total: int = 0
## Where an ally landed its last blow, and the last vortex of an allied Saci (JuiceSystem).
var ally_hits_total: int = 0
var last_ally_hit: Vector3 = Vector3.ZERO
var vortices_total: int = 0
var last_vortex: Vector3 = Vector3.ZERO
## The boss of the current wave (a normal node, see Boss): allies can target it. Null = none.
var boss: Boss
## Living enemy elites (EliteBars, tests).
var enemy_elite_count: int = 0
## Living hunters.
var hunter_count: int = 0

var ally_count: int = 0
var enemy_count: int = 0
var ally_cap: int = 0
## Highest limit for this sock (GuardianData.ally_cap_hard; 0 = CrowdConfig.ally_cap_hard).
var ally_cap_hard: int = 0
## The holey sock: nobody joins, whoever is set free goes home (FreedPower counts them).
var no_allies: bool = false
## Toys set free since the wave began (FreedPower counts them, for the socks without crew).
var toys_freed: int = 0
var freed_by_type: PackedInt32Array = PackedInt32Array()
## StatModifierData.Stat.TEAMWORK and the weapons in hand it looks at.
var teamwork: float = 0.0
var weapons_in_hand: int = 0
var enemy_cap: int = 0
## Current wave for difficulty scaling (set_wave). Enemies spawned from now on use it.
var wave: int = 1
## Sum of the Legion Force of every ally (level 1 = 1, level 2 = 3, level 3 = 9).
var legion_force: int = 0
## Combat counters since setup(), for the HUD, the run stats and tests.
var guardian_hits_total: int = 0
var absorbed_hits_total: int = 0
## Damage passed to the Guardian at the end of the last tick that had a hit (0 if none yet).
var last_guardian_damage: float = 0.0

## Timing of the last tick, in microseconds: simulation, and buffer writing for rendering.
var last_sim_usec: int = 0
var last_render_usec: int = 0
## Smoothed values in milliseconds (for the F1 overlay).
var avg_sim_ms: float = 0.0
var avg_render_ms: float = 0.0
## Running totals (the benchmark takes differences between two snapshots).
var total_sim_usec: int = 0
var total_render_usec: int = 0
var total_ticks: int = 0

## Growth of the whole horde (grow_allies) and the lifesteal of the Tambor do Lobisomem.
var _growth: float = 1.0
var _growth_target: float = 1.0
var _growth_until: float = 0.0
var _horde_steal: float = 0.0
var _horde_steal_until: float = 0.0
var _is_setup: bool = false
var _stepping: bool = false
var _capacity: int = 0
var _type_count: int = 0

# --- Structure of arrays (index = unit id) ---
var _alive: PackedByteArray
var _dying: PackedByteArray
var _team: PackedByteArray
var _flags: PackedByteArray
var _render_dirty: PackedByteArray
var _type: PackedInt32Array
var _level: PackedInt32Array
var _target: PackedInt32Array
var _render_slot: PackedInt32Array
var _unit_cell: PackedInt32Array
var _position: PackedVector3Array
var _velocity: PackedVector3Array
var _facing: PackedVector2Array
var _hp: PackedFloat32Array
var _max_hp: PackedFloat32Array
var _attack_cd: PackedFloat32Array
var _ability_cd: PackedFloat32Array
## Statuses: sim_time at which each one ends (0 = none), and the latest of the four, so the
## simulation reads a single array for units without statuses.
var _status_until: PackedFloat32Array
## What the shader shows: 0 none, 1 held (stun / root), 2 confused, 3 slowed.
var _status_shown: PackedByteArray
var _stun: PackedFloat32Array
var _root: PackedFloat32Array
var _confusion: PackedFloat32Array
var _slow: PackedFloat32Array
## Timed damage bonus of one ally (fraction) and the sim_time at which it ends.
var _buff_until: PackedFloat32Array
var _buff_damage: PackedFloat32Array
## 1 while the lunge is a piercing charge (ChargeAbility); metres to its next hit check.
var _charging: PackedByteArray
## Aiming a marked attack until then.
var _aim_until: PackedFloat32Array
var _charge_left: PackedFloat32Array
var _phase: PackedFloat32Array
## Per-unit damage per hit (UnitData damage, times the wave multiplier for enemies).
var _damage: PackedFloat32Array
## Seconds left of the absorption flash ("threw itself in front of the Guardian").
var _flash: PackedFloat32Array
## A new Grandão is in the air until this instant (only drawn).
var _jump_until: PackedFloat32Array
# Lunge (leap / dash): seconds left, total seconds, arc height, fixed velocity.
var _lunge_time: PackedFloat32Array
var _lunge_total: PackedFloat32Array
var _lunge_arc: PackedFloat32Array
var _lunge_vel: PackedVector3Array
## Multiplier of the unit's next melee hit (lunges set it, the hit resets it to 1).
var _hit_mult: PackedFloat32Array
## Body size multiplier (1, or EliteConfig.size_multiplier for elites).
var _size_mult: PackedFloat32Array
## Conversion drain: seconds left and total (0 = none). The shader reads time / total.
var _drain_time: PackedFloat32Array
var _drain_total: PackedFloat32Array
## Escort: index of the enemy elite this unit sticks to, or -1.
var _leader: PackedInt32Array
## Bodyguard seat of an ally (FormationData.guard_count), or -1; and seat -> ally index.
var _guard_seat: PackedInt32Array
var _guard_owner: PackedInt32Array
var _guard_timer: float = 0.0
# Vortex pull: seconds left, centre and speed.
var _pull_time: PackedFloat32Array
var _pull_speed: PackedFloat32Array
var _pull_center: PackedVector3Array
var _pull_dps: PackedFloat32Array
var _force_by_type: PackedInt32Array
## Allies per (type, level): index type * _level_slots + level.
var _count_by_type_level: PackedInt32Array
var _level_slots: int = 4
## Multipliers of the Noite being played (RunModeData).
var night_hp: float = 1.0
var night_damage: float = 1.0
var _enemy_hp_mult: float = 1.0
var _enemy_damage_mult: float = 1.0
var _guardian_pending_damage: float = 0.0
## Damage of the allies on each part of the boss, added up during the tick.
var _boss_pending: PackedFloat32Array = PackedFloat32Array([0.0])
var _boss_pending_parts: int = 0
## The same, from the Remendados.
var _boss_sewn: PackedFloat32Array = PackedFloat32Array([0.0])
## Part of the boss each ally attacks (only while its target is TARGET_BOSS).
var _boss_part: PackedInt32Array
## Strongest hit of the tick (EventBus.strong_hit, emitted once after the loop).
var _strong_hit_strength: float = 0.0
var _strong_hit_position: Vector3 = Vector3.ZERO
var _absorb_buffer: PackedInt32Array
## When the horde took its last hits (ring of absorb_max_per_second times).
var _absorb_times: PackedFloat32Array
var _absorb_next: int = 0
var _guardian_pending_source: StringName = &""
var _pull_buffer: PackedInt32Array
var _fusion_buffer: PackedInt32Array
var _default_formation: FormationData
## The Chamado in course: where, until when (sim_time), speed and size of the disc.
var _rally_at: Vector3 = Vector3.ZERO
var _rally_until: float = 0.0
var _rally_speed: float = 1.0
var _rally_spread: float = 1.0
## Wall instead of a disc (Trincheira): half its length along _rally_side, or the radius of a
## closed ring.
var _rally_side: Vector2 = Vector2.ZERO
var _rally_half: float = 0.0
var _rally_ring: float = 0.0
## Allies that only visit (Baú Virado): they leave when the wave ends and take no place in the
## horde, in its Force or in a fusion.
## Allies outside the cap of the horde: 1 = a visitor that leaves with the wave (Baú), 2 = a
## Remendado (PatchworkToy draws it and runs its power).
var _guest: PackedByteArray
var guest_count: int = 0
var sewn_count: int = 0
## Force that the Remendados lend to the tribes of their two toys (lend_force).
var _lent_force: int = 0

# Free list (stack of unused indices) and compact list of alive indices.
var _free: PackedInt32Array
var _free_count: int = 0
var _alive_list: PackedInt32Array
var _alive_list_pos: PackedInt32Array
var _alive_count: int = 0

# Deaths requested while the simulation loop runs are resolved after it.
var _kill_queue: PackedInt32Array
var _kill_queue_team: PackedByteArray
var _kill_queue_count: int = 0

# --- Spatial grid, one per team, rebuilt by counting sort every tick ---
var _grid_cols: int = 0
var _grid_cells: int = 0
var _half_size: float = 30.0
var _inv_cell: float = 0.4
var _cell_count: PackedInt32Array
var _cell_start: PackedInt32Array
var _cell_items: PackedInt32Array
## Per grid slot (same order as _cell_items), written by rebuild_grid: snapshot of the unit's
## x / z, separation radius and flying flag, so the separation scan reads contiguous data
## instead of following index -> type -> type table for every neighbour.
var _slot_x: PackedFloat32Array
var _slot_z: PackedFloat32Array
var _slot_sep: PackedFloat32Array
var _slot_flies: PackedByteArray

# --- Static obstacle circles, bucketed per grid cell ---
var _obstacle_center: PackedVector2Array
var _obstacle_radius: PackedFloat32Array
var _cell_obstacle_start: PackedInt32Array
var _cell_obstacle_items: PackedInt32Array

# --- Per-type values cached from UnitData (index = type index) ---
var _type_speed: PackedFloat32Array
var _type_damage: PackedFloat32Array
var _type_range: PackedFloat32Array
var _type_interval: PackedFloat32Array
var _type_separation: PackedFloat32Array
var _type_body: PackedFloat32Array
var _type_hp: PackedFloat32Array
var _type_half_height: PackedFloat32Array
var _type_fly_height: PackedFloat32Array
var _type_flies: PackedByteArray
var _type_color: PackedColorArray
## First active ability of each type (null = none), and its trigger window.
var _type_ability: Array[AbilityData] = []
var _type_ability_trigger: PackedFloat32Array
var _type_ability_min: PackedFloat32Array
var _type_lifesteal: PackedFloat32Array
## Ranged attack used while the unit is an enemy (null = melee).
var _type_projectile: Array[ProjectileAttackData] = []
## The type's ability needs no target (footprints), and its charge (or null).
var _type_untargeted: PackedByteArray
var _type_charge: Array[ChargeAbility] = []
## Per-type stats of the allies (UnitStatModifierData.Stat), set by TribeSystem:
## index type * STAT_COUNT + stat.
var _type_stat: PackedFloat32Array
## Sum of CONFUSED_DAMAGE_TAKEN over every type.
var _confused_bonus: float = 0.0
## Last ally vortices opened (ring buffer), for the tornado merge.
var _vortex_at: PackedVector3Array
var _vortex_time: PackedFloat32Array
var _vortex_next: int = 0
var _vortex_merged: Vector3 = Vector3.ZERO
var _vortex_merge_pending: bool = false
## True while ally_died is emitted for a minion.
var dying_is_minion: bool = false
## Index of the enemy whose enemy_killed / elite_defeated is being emitted, or -1.
var dying_index: int = -1
## True while enemy_killed is emitted for an elite (it leaves its own roll of Retalhos).
var dying_elite: bool = false
## Allies sent to a place instead of fighting (set_errand): the speed there (0 = none).
var _errand: PackedFloat32Array
var _errand_at: PackedVector3Array
## Set by convert_dying() while enemy_killed is emitted.
var _rescue_source: StringName = &""
var _resolving_enemy: bool = false
var _charge_buffer: PackedInt32Array

# --- Rendering: one MultiMesh per type; each unit owns a fixed slot in its type's buffer ---
var _multimeshes: Array[MultiMesh] = []
var _materials: Array[ShaderMaterial] = []
var _outlines: Array[ShaderMaterial] = []
var _outline_on: bool = true
## The Low quality draws UnitData.mesh_simple.
var _light_models: bool = false
## Unit that is not drawn right now (the Saci's prank), or -1. It stays in the simulation.
var _hidden: int = -1
var _buffers: Array[PackedFloat32Array] = []
var _slot_owner: PackedInt32Array
var _slot_high: PackedInt32Array
## The purple threads of the enemies (one place per unit).
var _threads: ToyThreads
var _pending_reset_type: PackedInt32Array
var _pending_reset_slot: PackedInt32Array
var _pending_reset_count: int = 0
var _slot_reset_pending: PackedByteArray

var _retarget_accum: float = 0.0
var _retarget_next_batch: int = 0


func _ready() -> void:
	add_to_group(&"crowd_manager")
	# Run after the Guardian so this tick uses its new position.
	process_physics_priority = 10
	if not _is_setup and config != null and arena_data != null:
		setup()


## Allocates every array once. Call again only to reset everything (e.g. a new run).
func setup() -> void:
	assert(config != null and arena_data != null, "CrowdManager needs a CrowdConfig and an ArenaData")
	_capacity = config.capacity()
	freed_by_type.resize(unit_types.size())
	freed_by_type.fill(0)
	_type_count = unit_types.size()
	ally_cap = mini(config.ally_cap_base, config.effective_ally_cap_hard())
	enemy_cap = config.effective_enemy_cap()
	ally_count = 0
	enemy_count = 0
	legion_force = 0
	guardian_hits_total = 0
	absorbed_hits_total = 0
	last_guardian_damage = 0.0
	fusions_total = 0
	sim_time = 0.0
	sight = 0.0
	_sight_on = false
	_room = 0.0
	_guardian_pending_damage = 0.0
	_default_formation = _formation_from_config()
	_allocate_units()
	_setup_grid()
	_setup_obstacles()
	_cache_types()
	_setup_rendering()
	_is_setup = true
	set_wave(1)


func _physics_process(delta: float) -> void:
	if _is_setup:
		step(delta)


func _process(_delta: float) -> void:
	if not _is_setup:
		return
	var tp: int = PerfProbe.begin()
	var center: Vector3 = aura_center
	if guardian != null:
		center = guardian.get_global_transform_interpolated().origin
	var fade: float = sight * config.sight_fade
	for material: ShaderMaterial in _materials:
		material.set_shader_parameter(PARAM_GUARDIAN_POSITION, center)
		material.set_shader_parameter(PARAM_AURA_RADIUS, aura_radius)
		material.set_shader_parameter(PARAM_FRONT_FADE, fade)
		material.set_shader_parameter(PARAM_MARCH, float(march_post))
	if _outline_on:
		for outline: ShaderMaterial in _outlines:
			outline.set_shader_parameter(PARAM_GUARDIAN_POSITION, center)
			outline.set_shader_parameter(PARAM_AURA_RADIUS, aura_radius)
			outline.set_shader_parameter(PARAM_FRONT_FADE, fade)
			outline.set_shader_parameter(PARAM_MARCH, float(march_post))
	PerfProbe.finish(PerfProbe.Slot.CROWD_SHADER_PARAMS, tp)


## Turns the outline of the common units on or off (CrowdConfig.unit_outline; the benchmark
## uses it to measure what the outline costs).
func set_outline_enabled(enabled: bool) -> void:
	_outline_on = enabled
	for t: int in _materials.size():
		var unit: UnitData = unit_types[t]
		var model: Mesh = unit.mesh_simple if _light_models and unit.mesh_simple != null else unit.mesh
		_multimeshes[t].mesh = UnitSkin.build(model, _materials[t], _outlines[t] if enabled else null)
		_materials[t].set_shader_parameter(PARAM_NO_OUTLINE, 0.0 if enabled else 1.0)


func has_outline() -> bool:
	return _outline_on


## Look "Horda Encantada" (challenge 10): lines of light run over the golden allies.
## 0 = none, 1 = glitter, 2 = made of patches (the album of the Remendados).
func set_ally_look(look: int) -> void:
	for material: ShaderMaterial in _materials:
		material.set_shader_parameter(PARAM_ALLY_LOOK, float(look))


## High: full models with their outline. Low: light models without it. Nothing else changes.
func apply_quality(quality: Settings.Quality) -> void:
	_light_models = quality == Settings.Quality.LOW
	set_outline_enabled(config.unit_outline and not _light_models)


## Colour of the enemies of type [param type_index].
func type_color(type_index: int) -> Color:
	return _type_color[type_index]


## A copy of the material of a unit type (replay, portrait of the Card da Partida).
func copy_unit_material(type_index: int) -> ShaderMaterial:
	var material: ShaderMaterial = _materials[type_index].duplicate() as ShaderMaterial
	if _outline_on:
		material.next_pass = _outlines[type_index].duplicate() as ShaderMaterial
	return material


## False only for the robot that plays without a screen (--autoplay-blind): the simulation is the
## same, but nothing is written for the video card.
var drawing: bool = true


## 0..1: how much help the sock needs to be seen in the middle of her crew (outline, arrow, allies
## that fade in front of her).
var sight: float = 0.0
var _sight_on: bool = false
var _room: float = 0.0


## Free space around the sock now (metres), and how much of it the crew added.
func clear_space() -> float:
	return config.guardian_clearance + room_made()


func room_made() -> float:
	return maxf(config.sight_clearance - config.guardian_clearance, 0.0) * _room


func _step_sight(delta: float) -> void:
	_sight_on = ally_count > (config.sight_from - config.sight_margin if _sight_on else config.sight_from)
	sight = move_toward(sight, 1.0 if _sight_on else 0.0, SIGHT_EASE * delta)
	var full: float = clampf(float(ally_count - config.sight_from) / float(maxi(config.sight_full - config.sight_from, 1)), 0.0, 1.0)
	_room = move_toward(_room, full, SIGHT_EASE * delta)


## One fixed simulation tick plus the render buffer write. Public so tests can drive it.
func step(delta: float) -> void:
	var t0: int = Time.get_ticks_usec()
	sim_time += delta
	_read_guardian()
	_step_sight(delta)
	if boss != null:
		boss.sync_parts()
	_stepping = true
	rebuild_grid()
	var tg: int = Time.get_ticks_usec()
	_retarget(delta)
	var tt: int = Time.get_ticks_usec()
	_simulate(delta)
	_stepping = false
	var te: int = Time.get_ticks_usec()
	_flush_kills()
	_flush_guardian_damage()
	_flush_boss_damage()
	_flush_strong_hit()
	if _vortex_merge_pending:
		_vortex_merge_pending = false
		EventBus.vortices_merged.emit(_vortex_merged)
	_step_growth(delta)
	var t1: int = Time.get_ticks_usec()
	PerfProbe.add(PerfProbe.Slot.CROWD_SIM, te - t0)
	PerfProbe.add(PerfProbe.Slot.CROWD_GRID, tg - t0)
	PerfProbe.add(PerfProbe.Slot.CROWD_RETARGET, tt - tg)
	PerfProbe.add(PerfProbe.Slot.CROWD_MOVE_FIGHT, te - tt)
	PerfProbe.add(PerfProbe.Slot.CROWD_EVENTS, t1 - te)
	_write_render_buffers()
	var t2: int = Time.get_ticks_usec()
	PerfProbe.add(PerfProbe.Slot.CROWD_RENDER, t2 - t1)
	last_sim_usec = t1 - t0
	last_render_usec = t2 - t1
	total_sim_usec += last_sim_usec
	total_render_usec += last_render_usec
	total_ticks += 1
	avg_sim_ms = lerpf(avg_sim_ms, float(last_sim_usec) * 0.001, STAT_SMOOTHING)
	avg_render_ms = lerpf(avg_render_ms, float(last_render_usec) * 0.001, STAT_SMOOTHING)


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

## Creates a unit and returns its index, or -1 if the team's cap or the capacity is full.
func spawn_unit(type_index: int, team: int, at: Vector3, level: int = 1) -> int:
	if not _is_setup or type_index < 0 or type_index >= _type_count:
		return -1
	if team == TEAM_ALLY and _inviting == 0 and not _over_cap and (ally_count - guest_count >= ally_cap or no_allies):
		return -1
	if team == TEAM_ENEMY and enemy_count >= enemy_cap:
		return -1
	if _free_count == 0:
		return -1
	_free_count -= 1
	var i: int = _free[_free_count]
	_alive[i] = 1
	_dying[i] = 0
	_guest[i] = _inviting if team == TEAM_ALLY else 0
	_team[i] = team
	_type[i] = type_index
	_level[i] = maxi(level, 1)
	_flags[i] = FLAG_CONVERTIBLE if team == TEAM_ENEMY else 0
	var level_hp: float = CrowdConfig.level_multiplier(config.level_hp_multiplier, _level[i])
	var level_damage: float = CrowdConfig.level_multiplier(config.level_damage_multiplier, _level[i])
	if team == TEAM_ENEMY:
		_max_hp[i] = _type_hp[type_index] * level_hp * _enemy_hp_mult
		_damage[i] = _type_damage[type_index] * level_damage * _enemy_damage_mult
	else:
		_max_hp[i] = _type_hp[type_index] * level_hp * _ally_hp_factor(type_index, _level[i])
		_damage[i] = _type_damage[type_index] * level_damage
	_hp[i] = _max_hp[i]
	_flash[i] = 0.0
	_size_mult[i] = 1.0
	_drain_time[i] = 0.0
	_jump_until[i] = 0.0
	_drain_total[i] = 0.0
	_leader[i] = -1
	_guard_seat[i] = -1
	_clear_motion(i)
	_target[i] = NO_TARGET
	_attack_cd[i] = 0.0
	_ability_cd[i] = 0.0
	_clear_status(i)
	_velocity[i] = Vector3.ZERO
	var start: Vector3 = _clamp_to_arena(Vector3(at.x, 0.0, at.z), _type_body[type_index])
	start.y = _unit_height(i)
	_position[i] = start
	var to_center: Vector2 = Vector2(-start.x, -start.z)
	_facing[i] = to_center if to_center.length_squared() > 0.0001 else Vector2(0.0, -1.0)
	_phase[i] = GameState.rng_cosmetic.randf()
	_render_dirty[i] = 1
	_alive_list[_alive_count] = i
	_alive_list_pos[i] = _alive_count
	_alive_count += 1
	_take_render_slot(i)
	if team == TEAM_ALLY:
		ally_count += 1
		_add_force(i, 1)
	else:
		enemy_count += 1
	return i


var _inviting: int = 0
var _over_cap: bool = false


## An ally that fights until the wave ends (dismiss_guests), even with a full horde. Returns its
## index or -1.
func spawn_guest(type_index: int, at: Vector3, level: int) -> int:
	_inviting = VISITOR
	var i: int = spawn_unit(type_index, TEAM_ALLY, at, level)
	_inviting = 0
	if i >= 0:
		guest_count += 1
		_flash[i] = config.absorb_flash_seconds
	return i


func is_guest(index: int) -> bool:
	return is_alive(index) and _guest[index] == VISITOR


## The body of a Remendado: it walks, fights and falls like an ally, but outside the cap, the
## fusions and the abilities of its type, and the crowd does not draw it (PatchworkToy does).
## [param size] multiplies the body of the type. Returns its index or -1.
func spawn_sewn(type_index: int, at: Vector3, hp: float, damage: float, size: float) -> int:
	_inviting = SEWN
	var i: int = spawn_unit(type_index, TEAM_ALLY, at)
	_inviting = 0
	if i >= 0:
		guest_count += 1
		sewn_count += 1
		_release_render_slot(i)
		_ability_cd[i] = INF
		_size_mult[i] = size
		_position[i].y = _unit_height(i)
		set_sewn_strength(i, hp, damage)
	return i


## Life (healed in full) and blow of a Remendado: a new level.
func set_sewn_strength(index: int, hp: float, damage: float) -> void:
	if is_sewn(index):
		_max_hp[index] = hp * ally_hp_multiplier
		_hp[index] = _max_hp[index]
		_damage[index] = damage


func is_sewn(index: int) -> bool:
	return is_alive(index) and _guest[index] == SEWN


## An ally even with the horde full (the toys of a Remendado that came apart).
func spawn_over_cap(type_index: int, at: Vector3, level: int = 1) -> int:
	_over_cap = true
	var i: int = spawn_unit(type_index, TEAM_ALLY, at, level)
	_over_cap = false
	return i


## Force that counts for a tribe without a body behind it (a Remendado counts for two).
func lend_force(type_index: int, amount: int) -> void:
	_lent_force += amount
	legion_force += amount
	_force_by_type[type_index] += amount


## Damage of one blow of an ally with everything that strengthens the horde now.
func ally_blow(index: int, amount: float) -> float:
	return amount * _ally_damage_factor(index)


## Metres above its usual height (a jump, a dive).
func get_lift(index: int) -> float:
	return _position[index].y - _unit_height(index)


## Up to [param out].size() small allies of a type (never elites, visitors or Remendados) of one
## level. Returns how many.
func list_common_allies(type_index: int, level: int, out: PackedInt32Array) -> int:
	var found: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if found < out.size() and _team[i] == TEAM_ALLY and _type[i] == type_index and _level[i] == level and _dying[i] == 0 and _guest[i] == 0 and (_flags[i] & FLAG_ELITE) == 0:
			out[found] = i
			found += 1
	return found


## Holds an enemy in the air (or anywhere) for this instant: the claws of the Pterodátilo, the
## wind of the Helicóptero. Whoever holds it calls this every tick and put_down() at the end.
func carry_unit(index: int, at: Vector3) -> void:
	if not is_alive(index):
		return
	_cancel_lunge(index)
	_aim_until[index] = 0.0
	_stun[index] = maxf(_stun[index], sim_time + CARRY_SECONDS)
	_status_until[index] = maxf(_status_until[index], _stun[index])
	_velocity[index] = Vector3.ZERO
	var p: Vector3 = _clamp_to_arena(at, _type_body[_type[index]])
	p.y = _unit_height(index) + maxf(at.y, 0.0)
	_position[index] = p


## A Remendado goes exactly there (its power moves it), or stays where it is for this instant.
func move_sewn(index: int, at: Vector3) -> void:
	if not is_sewn(index):
		return
	var p: Vector3 = _clamp_to_arena(at, _type_body[_type[index]] * _size_mult[index])
	p.y = _position[index].y
	_position[index] = p
	hold_sewn(index)


func hold_sewn(index: int) -> void:
	if is_sewn(index):
		_velocity[index] = Vector3.ZERO
		_aim_until[index] = sim_time + CARRY_SECONDS
		_status_until[index] = maxf(_status_until[index], _aim_until[index])


func turn_sewn(index: int, direction: Vector2) -> void:
	if is_sewn(index) and direction.length_squared() > 0.0001:
		_facing[index] = direction.normalized() * 0.2


func put_down(index: int) -> void:
	if is_alive(index):
		_position[index].y = _unit_height(index)



## The visitors go home. Returns how many.
func dismiss_guests() -> int:
	var gone: int = 0
	for k: int in range(_alive_count - 1, -1, -1):
		var i: int = _alive_list[k]
		if _guest[i] == VISITOR:
			_free_unit(i)
			gone += 1
	return gone


## Creates an enemy elite (design section 8): EliteConfig size, hp and damage. Returns its
## index or -1. An elite always converts when it falls (source &"elite") and emits
## EventBus.elite_defeated, which sets off the Onda de Purificação (ConversionSystem).
func spawn_elite(type_index: int, at: Vector3) -> int:
	var i: int = spawn_unit(type_index, TEAM_ENEMY, at)
	if i < 0:
		return -1
	_flags[i] = _flags[i] | FLAG_ELITE
	enemy_elite_count += 1
	if elite_config != null:
		_size_mult[i] = elite_config.size_multiplier
		_max_hp[i] *= elite_config.hp_multiplier
		_hp[i] = _max_hp[i]
		_damage[i] *= elite_config.damage_multiplier
	var p: Vector3 = _clamp_to_arena(_position[i], _type_body[type_index] * _size_mult[i])
	p.y = _unit_height(i)
	_position[i] = p
	_render_dirty[i] = 1
	return i


## Turns an elite into an Elite Dourada: a gold glow, and falling it purifies the whole
## screen (ConversionSystem).
func make_golden(index: int) -> void:
	if is_alive(index) and is_elite(index) and _team[index] == TEAM_ENEMY:
		_flags[index] = _flags[index] | FLAG_GOLDEN
		_render_dirty[index] = 1
		EventBus.golden_elite_appeared.emit(unit_types[_type[index]].id, _position[index])


func is_common(index: int) -> bool:
	return is_alive(index) and _dying[index] == 0 and (_flags[index] & (FLAG_ELITE | FLAG_GOLDEN)) == 0


func is_golden(index: int) -> bool:
	return is_alive(index) and _team[index] == TEAM_ENEMY and (_flags[index] & FLAG_GOLDEN) != 0


## Index of the living Elite Dourada that came last, or -1.
func find_golden() -> int:
	for k: int in range(_alive_count - 1, -1, -1):
		if is_golden(_alive_list[k]):
			return _alive_list[k]
	return -1


## Spawns an enemy of [param type_index] that escorts the elite [param leader]: it keeps
## close to it (EliteConfig.escort_leash) and never outruns it while the elite lives.
func spawn_escort(type_index: int, leader: int, at: Vector3) -> int:
	var i: int = spawn_unit(type_index, TEAM_ENEMY, at)
	if i >= 0 and is_elite(leader):
		_leader[i] = leader
	return i


## Creates a hunter (HunterConfig): it ignores the horde and only chases the Guardian.
## Returns its index or -1.
func spawn_hunter(type_index: int, at: Vector3) -> int:
	var i: int = spawn_unit(type_index, TEAM_ENEMY, at)
	if i < 0:
		return -1
	_flags[i] = _flags[i] | FLAG_HUNTER
	hunter_count += 1
	if hunter_config != null:
		_size_mult[i] = hunter_config.size_multiplier
		_max_hp[i] *= hunter_config.hp_multiplier
		_hp[i] = _max_hp[i]
		_damage[i] *= hunter_config.damage_multiplier
	_target[i] = TARGET_GUARDIAN
	var p: Vector3 = _position[i]
	p.y = _unit_height(i)
	_position[i] = p
	_render_dirty[i] = 1
	return i


func is_hunter(index: int) -> bool:
	return is_alive(index) and (_flags[index] & FLAG_HUNTER) != 0


## A small ally (girino): [param size] and [param stats] multiply the body and its hp and
## damage. Counts as a level 1 unit. Returns its index or -1 (horde full).
func spawn_minion(type_index: int, at: Vector3, size: float, stats: float) -> int:
	var i: int = spawn_unit(type_index, TEAM_ALLY, at)
	if i < 0:
		return -1
	_flags[i] = _flags[i] | FLAG_MINION
	_size_mult[i] = size
	_max_hp[i] *= stats
	_hp[i] = _max_hp[i]
	_damage[i] *= stats
	var p: Vector3 = _position[i]
	p.y = _unit_height(i)
	_position[i] = p
	return i


## A copy of one of the player's units on the Cuca's side (mirror army): same type and
## level, no wave bonus, [param hp] and [param damage] times the original. Returns its index
## or -1.
func spawn_mirror(type_index: int, level: int, at: Vector3, hp: float, damage: float) -> int:
	var i: int = spawn_unit(type_index, TEAM_ENEMY, at, level)
	if i < 0:
		return -1
	_flags[i] = _flags[i] | FLAG_MIRROR
	_flash[i] = config.corruption_flash_seconds
	_max_hp[i] = _type_hp[type_index] * CrowdConfig.level_multiplier(config.level_hp_multiplier, _level[i]) * hp
	_hp[i] = _max_hp[i]
	_damage[i] = _type_damage[type_index] * CrowdConfig.level_multiplier(config.level_damage_multiplier, _level[i]) * damage
	return i


## An enemy with its thread almost loose: [param hp] of its usual life, [param damage] of its
## usual damage, set free wherever it falls and keeping its [param level] (the toys that the
## jack-in-the-boxes throw to a sock left without its crew).
func spawn_loose(type_index: int, level: int, at: Vector3, hp: float, damage: float) -> int:
	var i: int = spawn_unit(type_index, TEAM_ENEMY, at, level)
	if i < 0:
		return -1
	_flags[i] = _flags[i] | FLAG_BLESSED | FLAG_STOLEN
	_max_hp[i] *= hp
	_hp[i] = _max_hp[i]
	_damage[i] *= damage
	return i


func is_mirror(index: int) -> bool:
	return is_alive(index) and _team[index] == TEAM_ENEMY and (_flags[index] & FLAG_MIRROR) != 0


## Living units of the mirror army.
func mirror_count() -> int:
	var total: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if (_flags[i] & FLAG_MIRROR) != 0 and _team[i] == TEAM_ENEMY:
			total += 1
	return total


## Turns up to [param count] units of the mirror army into allies, nearest to
## [param center] first (a cauldron fell). Returns how many became allies.
func purify_mirror(center: Vector3, count: int) -> int:
	if _stepping:
		return 0
	var made: int = 0
	for n: int in count:
		var best: int = -1
		var best_d2: float = INF
		for k: int in _alive_count:
			var i: int = _alive_list[k]
			if (_flags[i] & FLAG_MIRROR) == 0 or _team[i] != TEAM_ENEMY:
				continue
			var d2: float = _ground_d2(i, center)
			if d2 < best_d2:
				best_d2 = d2
				best = i
		if best < 0:
			break
		if purify_unit(best):
			made += 1
	return made


## The sunrise: every enemy that the light has already reached turns golden, whatever the ally
## cap says (the run is over). The light runs along [param direction] and its front is
## [param front] metres past the centre of the arena. Returns how many turned.
func purify_lit(direction: Vector2, front: float) -> int:
	if _stepping:
		return 0
	var cap: int = ally_cap
	# In the morning every toy stays to celebrate, also with the holey sock.
	no_allies = false
	ally_cap = _capacity
	var made: int = 0
	for i: int in _alive_list.slice(0, _alive_count):
		if _team[i] != TEAM_ENEMY or _position[i].x * direction.x + _position[i].z * direction.y > front:
			continue
		if convert_unit(i, &"sunrise"):
			_flash[i] = config.absorb_flash_seconds
			made += 1
	ally_cap = cap
	return made


## Every enemy on the field turns golden. Returns how many.
func purify_everyone() -> int:
	return purify_lit(Vector2.ZERO, 1.0)


## Leaves one unit out of the picture (-1 = nobody). Only looks: it goes on fighting.
func hide_unit(index: int) -> void:
	if _hidden >= 0:
		_render_dirty[_hidden] = 1
	_hidden = index if is_alive(index) else -1


func hidden_unit() -> int:
	return _hidden


## Everything the replay of the best moment needs (ReplayRecorder): one row of
## ReplayFormat.UNIT_BYTES per living unit, written from [param offset] on. Returns the rows.
func write_snapshot(out: PackedByteArray, offset: int, max_units: int) -> int:
	var rows: int = 0
	var o: int = offset
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _guest[i] == SEWN:
			# Drawn as a model of its own (PatchworkToy.write_replay).
			continue
		if rows >= max_units:
			break
		rows += 1
		var p: Vector3 = _position[i]
		out.encode_u16(o, i)
		out.encode_u16(o + 2, ReplayFormat.pack_place(p.x))
		out.encode_u16(o + 4, ReplayFormat.pack_place(p.z))
		out[o + 6] = ReplayFormat.pack_height(p.y)
		out[o + 7] = _type[i] | ((_level[i] - 1) << 3) | (32 if _team[i] == TEAM_ENEMY else 0) | (64 if (_flags[i] & FLAG_ELITE) != 0 else 0) | (128 if (_flags[i] & FLAG_HUNTER) != 0 else 0)
		out[o + 8] = ReplayFormat.pack_facing(_facing[i])
		out[o + 9] = ReplayFormat.pack_size(_level_scale(i))
		o += ReplayFormat.UNIT_BYTES
	return rows


## A cauldron of the Cuca takes an ally back: at the same index only the team, the colour
## and the target change (it keeps its level, hp and strength, so it can be purified again).
## Converted elites resist. Returns false if it cannot be taken.
func corrupt_unit(index: int) -> bool:
	if _stepping or not is_alive(index) or _team[index] != TEAM_ALLY or _dying[index] != 0:
		return false
	if (_flags[index] & FLAG_ELITE) != 0 or _guest[index] == SEWN or enemy_count >= enemy_cap:
		return false
	_add_force(index, -1)
	_team[index] = TEAM_ENEMY
	ally_count -= 1
	enemy_count += 1
	_flags[index] = FLAG_CONVERTIBLE | FLAG_STOLEN | (_flags[index] & FLAG_MINION)
	_guard_seat[index] = -1
	_leader[index] = -1
	_target[index] = NO_TARGET
	_attack_cd[index] = 0.0
	_clear_motion(index)
	_clear_status(index)
	_drain_time[index] = 0.0
	_flash[index] = config.corruption_flash_seconds
	_render_dirty[index] = 1
	EventBus.ally_corrupted.emit(unit_types[_type[index]].id, _position[index])
	return true


## Sends an ally somewhere: it stops fighting until clear_errand().
func set_errand(index: int, at: Vector3, speed_multiplier: float) -> void:
	if not is_alive(index) or _team[index] != TEAM_ALLY:
		return
	_errand[index] = speed_multiplier
	_errand_at[index] = at
	_target[index] = NO_TARGET


func clear_errand(index: int) -> void:
	_errand[index] = 0.0


func is_minion(index: int) -> bool:
	return is_alive(index) and (_flags[index] & FLAG_MINION) != 0


## Called by a listener of enemy_killed (Gorro do Saci): the enemy that has just fallen
## outside the aura joins the legion. Returns false outside of that moment.
func convert_dying(source: StringName) -> bool:
	if not _resolving_enemy:
		return false
	_rescue_source = source
	return true


## Force of one type that the Oferenda can take: everything but converted elites.
func sacrificable_force(type_index: int) -> int:
	var total: int = 0
	for level: int in range(1, _level_slots):
		total += count_allies(type_index, level) * force_for_level(level)
	return total


## The ally type with the most bodies, or -1.
func most_common_ally() -> int:
	var best: int = -1
	var best_count: int = 0
	for t: int in _type_count:
		var count: int = 0
		for level: int in range(1, _level_slots):
			count += count_allies(t, level)
		if count > best_count:
			best_count = count
			best = t
	return best


## The ally type with the most Force the Oferenda can take, or -1.
func most_numerous_type() -> int:
	var best: int = -1
	var best_force: int = 0
	for t: int in _type_count:
		var force: int = sacrificable_force(t)
		if force > best_force:
			best_force = force
			best = t
	return best


## Every living unit of a team into [param out]. Returns how many.
func living_units(team: int, out: PackedInt32Array) -> int:
	var found: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == team and _dying[i] == 0 and found < out.size():
			out[found] = i
			found += 1
	return found


## Units of [param team] inside a rotated rectangle on the ground: [param half_depth] along
## [param dir] (normalised) and [param half_width] across it.
func get_units_in_band(center: Vector3, dir: Vector2, half_width: float, half_depth: float, team: int, out: PackedInt32Array) -> int:
	var found: int = 0
	var ex: float = absf(dir.x) * half_depth + absf(dir.y) * half_width
	var ez: float = absf(dir.y) * half_depth + absf(dir.x) * half_width
	var base: int = team * (_grid_cells + 1)
	for gz: int in range(_cell_coord(center.z - ez), _cell_coord(center.z + ez) + 1):
		for gx: int in range(_cell_coord(center.x - ex), _cell_coord(center.x + ex) + 1):
			var cell: int = base + gz * _grid_cols + gx
			for s: int in range(_cell_start[cell], _cell_start[cell + 1]):
				var j: int = _cell_items[s]
				var dx: float = _position[j].x - center.x
				var dz: float = _position[j].z - center.z
				if absf(dx * dir.x + dz * dir.y) <= half_depth and absf(dz * dir.x - dx * dir.y) <= half_width:
					if found >= out.size():
						return found
					out[found] = j
					found += 1
	return found


## Every free ally of a type with a ChargeAbility charges along [param dir] at once.
func charge_all(type_index: int, dir: Vector2) -> int:
	if type_index < 0 or type_index >= _type_count or _type_charge[type_index] == null:
		return 0
	var ability: ChargeAbility = _type_charge[type_index]
	var started: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY and _type[i] == type_index and start_charge(i, dir, ability):
			_ability_cd[i] = _ability_cooldown(type_index, TEAM_ALLY, ability)
			started += 1
	return started


func enemy_hp_multiplier() -> float:
	return _enemy_hp_mult


func arena_half_size() -> float:
	return _half_size


## The enemy glows gold and converts wherever it falls (Totens, design section 9).
func bless_unit(index: int) -> void:
	if is_alive(index) and _team[index] == TEAM_ENEMY:
		_flags[index] = _flags[index] | FLAG_BLESSED
		_render_dirty[index] = 1


func get_leader(index: int) -> int:
	return _leader[index]


## Body radius of a unit (elite size included).
func get_body_radius(index: int) -> float:
	return _type_body[_type[index]] * _size_mult[index]


## Writes the indices of the living enemy elites into [param out] (up to its size).
func list_enemy_elites(out: PackedInt32Array) -> int:
	var found: int = 0
	if enemy_elite_count <= 0:
		return 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ENEMY and (_flags[i] & FLAG_ELITE) != 0:
			out[found] = i
			found += 1
			if found >= out.size():
				break
	return found


## Height of the top of a unit's body (world y), for bars and numbers above it.
func get_unit_top(index: int) -> float:
	var ty: int = _type[index]
	return _position[index].y + _type_half_height[ty] * _level_scale(index)


func is_elite(index: int) -> bool:
	return is_alive(index) and (_flags[index] & FLAG_ELITE) != 0


## Onda de Purificação targets around [param center]: the [param max_common] nearest common
## enemies within [param radius] (nearest first), followed by every enemy elite in it.
## Writes indices into [param out] and returns how many. [param scratch] must be at least as
## long as [param out]. No allocation.
func purification_targets(center: Vector3, radius: float, max_common: int, out: PackedInt32Array, scratch: PackedInt32Array) -> int:
	var found: int = get_units_in_radius(center, radius, TEAM_ENEMY, scratch)
	var commons: int = 0
	# Keep living, non-dying enemies only (the grid is a snapshot from the last tick).
	var kept: int = 0
	for k: int in found:
		var j: int = scratch[k]
		if _alive[j] != 0 and _dying[j] == 0 and _team[j] == TEAM_ENEMY:
			scratch[kept] = j
			kept += 1
	# Partial selection sort of the commons by distance (n is small, at most a few hundred).
	var limit: int = mini(max_common, out.size())
	for k: int in kept:
		var j: int = scratch[k]
		if (_flags[j] & FLAG_ELITE) != 0:
			continue
		var d2: float = _ground_d2(j, center)
		if commons < limit:
			out[commons] = j
			commons += 1
		else:
			var worst: int = 0
			var worst_d2: float = -1.0
			for w: int in commons:
				var wd2: float = _ground_d2(out[w], center)
				if wd2 > worst_d2:
					worst_d2 = wd2
					worst = w
			if d2 < worst_d2:
				out[worst] = j
	# Order the kept commons nearest first (insertion sort, at most max_common items).
	for a: int in range(1, commons):
		var item: int = out[a]
		var item_d2: float = _ground_d2(item, center)
		var b: int = a - 1
		while b >= 0 and _ground_d2(out[b], center) > item_d2:
			out[b + 1] = out[b]
			b -= 1
		out[b + 1] = item
	var total: int = commons
	for k: int in kept:
		var j: int = scratch[k]
		if (_flags[j] & FLAG_ELITE) != 0 and total < out.size():
			out[total] = j
			total += 1
	return total


## Onda de Purificação on one enemy: a common enemy converts (source &"purification"; with
## the horde full, a fusion makes room or it becomes Luz); an elite falls (and converts with
## its own wave). Returns true if the unit became an ally. Not during the simulation loop.
func purify_unit(index: int) -> bool:
	if not is_alive(index) or _team[index] != TEAM_ENEMY or _stepping:
		return false
	if (_flags[index] & FLAG_ELITE) != 0:
		_resolve_death(index)
		return is_alive(index) and _team[index] == TEAM_ALLY
	if _convert_with_room(index, &"purification"):
		return true
	GameState.add_luz(config.ally_cap_full_luz)
	_free_unit(index)
	return false


## A common enemy changes sides without dying (Canto do Uirapuru). With the horde full a
## fusion makes room; if there is none to make, it stays an enemy.
func charm_unit(index: int, source: StringName) -> bool:
	if not is_alive(index) or _team[index] != TEAM_ENEMY or _stepping or (_flags[index] & FLAG_ELITE) != 0:
		return false
	return _convert_with_room(index, source)


## Makes every living ally flash (the Lobisomem's howl "lights the whole army").
func flash_allies(seconds: float) -> void:
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY:
			_flash[i] = maxf(_flash[i], seconds)
			_render_dirty[i] = 1


## Ends every flash at once. Main calls it before it stops the game for the entrance of a boss
## or the end of the run: a flash only fades while the crowd moves, and a horde caught in one
## stayed white the whole time.
func stop_flashes() -> void:
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _flash[i] > 0.0:
			_flash[i] = 0.0
			_render_dirty[i] = 1
	_write_render_buffers()


func get_drain(index: int) -> float:
	return _drain_time[index] / _drain_total[index] if _drain_total[index] > 0.0 else 0.0


func get_size_multiplier(index: int) -> float:
	return _size_mult[index]


func _ground_d2(i: int, center: Vector3) -> float:
	var q: Vector3 = _position[i]
	var dx: float = q.x - center.x
	var dz: float = q.z - center.z
	return dx * dx + dz * dz


## Kills a unit. Enemies that die inside the Aura de Luz become allies (if the ally cap
## allows); outside, they disappear and give Luz. During the simulation loop the death is
## resolved at the end of the tick.
func kill_unit(index: int, killer_team: int) -> void:
	if not is_alive(index):
		return
	if _stepping:
		if _dying[index] == 0:
			_dying[index] = 1
			_kill_queue[_kill_queue_count] = index
			_kill_queue_team[_kill_queue_count] = killer_team
			_kill_queue_count += 1
		return
	_resolve_death(index)


## Removes a unit silently: no conversion, no Luz, no signal (cleanup, end of run).
func despawn_unit(index: int) -> void:
	if is_alive(index):
		_free_unit(index)


## Applies damage. Returns true if the unit's hp reached zero.
func damage_unit(index: int, amount: float, attacker_team: int) -> bool:
	if not is_alive(index) or _dying[index] != 0:
		return false
	if attacker_team == TEAM_ALLY:
		if _confused_bonus > 0.0 and _confusion[index] > sim_time:
			amount *= 1.0 + _confused_bonus
		if controlled_damage > 0.0 and _status_until[index] > sim_time:
			amount *= 1.0 + controlled_damage
		count_dealt(minf(amount, _hp[index]))
		if damage_source >= Source.TRICK:
			show_steady(index, amount)
	_hp[index] -= amount
	if _hp[index] > 0.0:
		return false
	_hp[index] = 0.0
	kill_unit(index, attacker_team)
	return true


## Damage that goes on, of a power or of a Remendado: one number per enemy (DamageNumbers).
func show_steady(index: int, amount: float) -> void:
	if numbers != null:
		var p: Vector3 = _position[index]
		numbers.add_steady(index, Vector3(p.x, get_unit_top(index), p.z), amount)


## Adds damage really taken off an enemy to who dealt it (bosses call it too).
func count_dealt(amount: float) -> void:
	var lent: float = 0.0
	if (damage_source == Source.HORDE or damage_source == Source.PATCHWORK) and crew_factor > 1.0:
		lent = 1.0 - 1.0 / crew_factor
		dealt[Source.CHIME] += amount * lent
	elif damage_source == Source.WEAPON and weapon_factor * weapon_growth > 1.0:
		lent = 1.0 - 1.0 / (weapon_factor * weapon_growth)
		var by_trick: float = (weapon_factor - 1.0) / (weapon_factor + weapon_growth - 2.0)
		dealt[Source.TRICK] += amount * lent * by_trick
		dealt[Source.CHIME] += amount * lent * (1.0 - by_trick)
	dealt[damage_source] += amount * (1.0 - lent)
	if damage_source == Source.WEAPON and dealt_to >= 0 and dealt_to < dealt_by_weapon.size():
		dealt_by_weapon[dealt_to] += amount * (1.0 - lent)
	elif damage_source == Source.PATCHWORK and sewn_now >= 0:
		dealt_by_sewn[sewn_now] = dealt_by_sewn.get(sewn_now, 0.0) + amount * (1.0 - lent)


## Takes off all the life an enemy has left and sets it free where it is. False inside the
## simulation loop or if there is nobody to free.
func cut_thread(index: int, source: StringName) -> bool:
	if _stepping or not is_alive(index) or _team[index] != TEAM_ENEMY or _dying[index] != 0:
		return false
	var before: StringName = frees_as
	frees_as = source
	count_dealt(_hp[index])
	_hp[index] = 0.0
	_resolve_death(index)
	frees_as = before
	return true


## The horde of the holey sock (no_allies): the toy loses its thread and goes home at once.
## It counts as a conversion for everything that listens.
func _send_home(index: int, source: StringName) -> bool:
	if not is_alive(index) or _team[index] != TEAM_ENEMY:
		return false
	var type_index: int = _type[index]
	var p: Vector3 = _position[index]
	_free_unit(index)
	count_freed(type_index, p, source)
	return true


## A toy set free that never stood in the arena as an enemy (altars) counts the same.
func count_freed(type_index: int, at: Vector3, source: StringName) -> void:
	freed_by_type[type_index] += 1
	EventBus.unit_converted.emit(unit_types[type_index].id, at, source)


## Turns an enemy into an ally at the same index: team, colour, level 1 and full hp from
## its UnitData (no wave difficulty bonus). Returns false if it cannot convert.
func convert_unit(index: int, source: StringName = &"aura") -> bool:
	if no_allies:
		return _send_home(index, source)
	if not is_alive(index) or _team[index] != TEAM_ENEMY or ally_count - guest_count >= ally_cap:
		return false
	var type_index: int = _type[index]
	_team[index] = TEAM_ALLY
	enemy_count -= 1
	ally_count += 1
	_dying[index] = 0
	# Purified units start at level 1; a stolen ally or a mirror unit comes with its level.
	if (_flags[index] & (FLAG_MIRROR | FLAG_STOLEN)) == 0:
		_level[index] = 1
	if _level[index] == 1 and convert_level2_chance > 0.0 and (_flags[index] & FLAG_ELITE) == 0 and GameState.rng_combat.randf() < convert_level2_chance:
		_level[index] = mini(2, config.max_level)
	_max_hp[index] = _type_hp[type_index] * _ally_hp_factor(type_index, _level[index]) * CrowdConfig.level_multiplier(config.level_hp_multiplier, _level[index])
	_damage[index] = _type_damage[type_index] * CrowdConfig.level_multiplier(config.level_damage_multiplier, _level[index])
	if (_flags[index] & FLAG_ELITE) != 0:
		# A converted elite stays big and tough on our side (no wave bonus).
		enemy_elite_count -= 1
		if elite_config != null:
			_max_hp[index] *= elite_config.hp_multiplier
			_damage[index] *= elite_config.damage_multiplier
	if (_flags[index] & FLAG_HUNTER) != 0:
		# A purified hunter is an ordinary ally of its type.
		hunter_count -= 1
		_size_mult[index] = 1.0
	_hp[index] = _max_hp[index]
	if juice_config != null:
		var mass: bool = source == &"purification" or source == &"elite"
		_drain_total[index] = juice_config.purification_drain_seconds if mass else juice_config.conversion_drain_seconds
		_drain_time[index] = _drain_total[index]
	_clear_motion(index)
	_leader[index] = -1
	_flags[index] = _flags[index] & ~(FLAG_CONVERTIBLE | FLAG_BLESSED | FLAG_MIRROR | FLAG_STOLEN | FLAG_HUNTER | FLAG_GOLDEN)
	_target[index] = NO_TARGET
	_attack_cd[index] = 0.0
	_ability_cd[index] = 0.0
	_clear_status(index)
	var p: Vector3 = _position[index]
	p.y = _unit_height(index)
	_position[index] = p
	_render_dirty[index] = 1
	_add_force(index, 1)
	EventBus.unit_converted.emit(unit_types[type_index].id, p, source)
	if fuse_always and not _stepping:
		var level: int = 1
		while fuse(type_index, level) >= 0:
			level += 1
	return true


## Merges fusion_need allies of [param type_index] at [param level] into one veteran
## of the next level at their centroid (design section 6.2). Emits units_merged. Returns the
## veteran's index, or -1 if there are not enough of them or the level is already the max.
## Not allowed during the simulation loop.
func fuse(type_index: int, level: int) -> int:
	if _stepping or type_index < 0 or type_index >= _type_count:
		return -1
	var n: int = fusion_need
	if level < 1 or level >= fusion_top or count_allies(type_index, level) < n:
		return -1
	var picked: int = 0
	var centroid: Vector3 = Vector3.ZERO
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY and _type[i] == type_index and _level[i] == level and _dying[i] == 0 and _guest[i] == 0 and (_flags[i] & FLAG_ELITE) == 0:
			_fusion_buffer[picked] = i
			centroid += _position[i]
			picked += 1
			if picked >= n:
				break
	if picked < n:
		return -1
	centroid /= float(n)
	for k: int in n:
		_free_unit(_fusion_buffer[k])
	var veteran: int = spawn_unit(type_index, TEAM_ALLY, centroid, level + 1)
	if veteran >= 0:
		fusions_total += 1
		_flash[veteran] = config.absorb_flash_seconds
		_jump_until[veteran] = sim_time + config.big_jump_seconds
		last_fusion_position = _position[veteran]
		EventBus.units_merged.emit(unit_types[type_index].id, level + 1)
	return veteran


## A conversion found the horde full: fuse the most numerous ally type that has
## fusion_need allies of one level below the max (lowest such level first). Returns true
## if a fusion freed room.
func fuse_most_numerous() -> bool:
	var best_type: int = -1
	var best_count: int = 0
	for t: int in _type_count:
		if _fusible_level(t) < 0:
			continue
		var total: int = 0
		for level: int in range(1, _level_slots):
			total += _count_by_type_level[t * _level_slots + level]
		if total > best_count:
			best_count = total
			best_type = t
	if best_type < 0:
		return false
	return fuse(best_type, _fusible_level(best_type)) >= 0


## Living allies of one type and level.
func count_allies(type_index: int, level: int) -> int:
	if type_index < 0 or type_index >= _type_count or level < 1 or level >= _level_slots:
		return 0
	return _count_by_type_level[type_index * _level_slots + level]


## Leap or dash: the unit rushes at [param target_position] at [param speed] (arcing up to
## [param arc_height]) and its next melee hit is multiplied by [param damage_multiplier].
## Returns false if it is already lunging or being pulled.
func start_lunge(index: int, target_position: Vector3, speed: float, damage_multiplier: float, arc_height: float) -> bool:
	if not is_alive(index) or _lunge_time[index] > 0.0 or _pull_time[index] > 0.0 or speed <= 0.0:
		return false
	var p: Vector3 = _position[index]
	var dx: float = target_position.x - p.x
	var dz: float = target_position.z - p.z
	var dist: float = sqrt(dx * dx + dz * dz)
	if dist < 0.01:
		return false
	var seconds: float = clampf(dist / speed, MIN_LUNGE_SECONDS, MAX_LUNGE_SECONDS)
	_lunge_time[index] = seconds
	_lunge_total[index] = seconds
	_lunge_arc[index] = arc_height
	_lunge_vel[index] = Vector3(dx / dist * speed, 0.0, dz / dist * speed)
	_hit_mult[index] = damage_multiplier
	return true


## Straight charge through the units on the way (Mula sem Cabeça): hits everyone within
## ability.hit_radius of the path once per stretch and leaves ability.trail behind.
func start_charge(index: int, direction: Vector2, ability: ChargeAbility) -> bool:
	if ability == null or not is_alive(index) or _lunge_time[index] > 0.0 or _pull_time[index] > 0.0:
		return false
	if direction.length_squared() < 0.0001 or _stun[index] > sim_time or _root[index] > sim_time:
		return false
	var d: Vector2 = direction.normalized()
	var seconds: float = ability.distance / maxf(ability.speed, 0.1)
	_lunge_time[index] = seconds
	_lunge_total[index] = seconds
	_lunge_arc[index] = 0.0
	_lunge_vel[index] = Vector3(d.x * ability.speed, 0.0, d.y * ability.speed)
	_charging[index] = 1
	_charge_left[index] = 0.0
	return true


## The unit stops, turns to [param direction] and gets ready for a marked attack
## (HazardSystem) for [param seconds].
func begin_aim(index: int, seconds: float, direction: Vector2) -> void:
	if not is_alive(index):
		return
	# A little longer than the warning, so the unit is still aiming when the blow starts.
	_aim_until[index] = sim_time + seconds + AIM_MARGIN
	_status_until[index] = maxf(_status_until[index], _aim_until[index])
	if direction.length_squared() > 0.0001:
		_facing[index] = direction.normalized() * 0.1
	_flash[index] = maxf(_flash[index], config.aim_flash_seconds)
	_render_dirty[index] = 1


func is_aiming(index: int) -> bool:
	return is_alive(index) and _team[index] == TEAM_ENEMY and _aim_until[index] > sim_time


## The run or jump of a marked attack: straight, through everyone. The mark does the damage
## to the Guardian; a unit with a ChargeAbility (Mula) also hits allies and leaves its trail.
func start_rush(index: int, direction: Vector2, distance: float, speed: float, arc_height: float) -> bool:
	if not is_alive(index) or _pull_time[index] > 0.0 or direction.length_squared() < 0.0001 or speed <= 0.0:
		return false
	_aim_until[index] = 0.0
	if _stun[index] > sim_time or _root[index] > sim_time:
		return false
	var d: Vector2 = direction.normalized()
	var seconds: float = clampf(distance / speed, MIN_LUNGE_SECONDS, MAX_RUSH_SECONDS)
	_lunge_time[index] = seconds
	_lunge_total[index] = seconds
	_lunge_arc[index] = arc_height
	_lunge_vel[index] = Vector3(d.x * speed, 0.0, d.y * speed)
	_charging[index] = 1
	_charge_left[index] = 0.0 if _type_charge[_type[index]] != null and arc_height <= 0.0 else INF
	var rest: float = _type_ability[_type[index]].cooldown if _type_ability[_type[index]] != null else 0.0
	if (_flags[index] & FLAG_HUNTER) != 0 and hunter_config != null:
		rest = hunter_config.lunge_interval
	_ability_cd[index] = maxf(_ability_cd[index], rest)
	return true


## Hunters ready for their marked lunge (HunterConfig.lunge). Writes indices into
## [param out] and returns how many.
func list_lunging_hunters(out: PackedInt32Array) -> int:
	if hunter_count <= 0 or hunter_config == null or hunter_config.lunge == null or not guardian_active:
		return 0
	var hazard: HazardData = hunter_config.lunge
	var found: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if (_flags[i] & FLAG_HUNTER) == 0 or _team[i] != TEAM_ENEMY or _dying[i] != 0 or _ability_cd[i] > 0.0:
			continue
		if _lunge_time[i] > 0.0 or _pull_time[i] > 0.0 or _status_until[i] > sim_time:
			continue
		var d2: float = _ground_d2(i, guardian_position)
		if d2 < hazard.min_range * hazard.min_range or d2 > hazard.max_range * hazard.max_range:
			continue
		out[found] = i
		found += 1
		if found >= out.size():
			break
	return found


## Enemies that can make a marked line attack at the Guardian right now (their ability has a
## HazardData): free, not an elite, within its range. Writes indices into [param out] and
## returns how many.
func list_line_attackers(out: PackedInt32Array) -> int:
	if not guardian_active:
		return 0
	var found: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] != TEAM_ENEMY or _dying[i] != 0:
			continue
		var ability: AbilityData = _type_ability[_type[i]]
		if ability == null or ability.hazard == null or (_flags[i] & (FLAG_ELITE | FLAG_HUNTER | FLAG_MIRROR)) != 0:
			continue
		if _lunge_time[i] > 0.0 or _pull_time[i] > 0.0 or _status_until[i] > sim_time or _leader[i] >= 0:
			continue
		var d2: float = _ground_d2(i, guardian_position)
		if d2 < ability.hazard.min_range * ability.hazard.min_range or d2 > ability.hazard.max_range * ability.hazard.max_range:
			continue
		out[found] = i
		found += 1
		if found >= out.size():
			break
	return found


## The marked attack of a unit's ability, or null.
func hazard_of(index: int) -> HazardData:
	var ability: AbilityData = _type_ability[_type[index]]
	return ability.hazard if ability != null else null


func is_charging(index: int) -> bool:
	return is_alive(index) and _charging[index] != 0


## Footprints: leaves [param effect] under the unit if it walks at least
## [param min_speed]. Tribe stats change its size, duration and root.
func leave_trail(index: int, effect: GroundEffectData, min_speed: float) -> bool:
	if ground_effects == null or effect == null:
		return false
	var v: Vector3 = _velocity[index]
	if v.x * v.x + v.z * v.z < min_speed * min_speed:
		return false
	var ty: int = _type[index]
	if _team[index] != TEAM_ALLY:
		return ground_effects.spawn(effect, _position[index], TEAM_ENEMY)
	return ground_effects.spawn(effect, _position[index], TEAM_ALLY, 1.0,
		1.0 + type_stat(ty, UnitStatModifierData.Stat.ABILITY_RADIUS),
		1.0 + type_stat(ty, UnitStatModifierData.Stat.STATUS_DURATION),
		type_stat(ty, UnitStatModifierData.Stat.TRAP_ROOT))


## Stun (no move, no attack), root (no move), confusion (walks backwards, no attack) or slow
## for [param seconds]. A longer status already running is kept. Elites shake it off sooner
## (EliteConfig.status_duration_multiplier). Returns false if the unit is immune.
func apply_status(index: int, status: Status, seconds: float) -> bool:
	if not is_alive(index) or seconds <= 0.0:
		return false
	if status == Status.SLOW and _team[index] == TEAM_ALLY and type_stat(_type[index], UnitStatModifierData.Stat.SLOW_IMMUNITY) > 0.0:
		return false
	if (_flags[index] & FLAG_ELITE) != 0 and elite_config != null:
		seconds *= elite_config.status_duration_multiplier
		if seconds <= 0.0:
			return false
	if _team[index] == TEAM_ENEMY:
		seconds *= control_duration
	var until: float = sim_time + seconds
	match status:
		Status.STUN:
			_stun[index] = maxf(_stun[index], until)
		Status.ROOT:
			_root[index] = maxf(_root[index], until)
		Status.CONFUSION:
			_confusion[index] = maxf(_confusion[index], until)
		Status.SLOW:
			_slow[index] = maxf(_slow[index], until)
	_status_until[index] = maxf(_status_until[index], until)
	if (status == Status.STUN or status == Status.ROOT) and _lunge_time[index] > 0.0:
		_cancel_lunge(index)
	return true


## Seconds left of a status (0 = none).
func status_left(index: int, status: Status) -> float:
	var until: float = 0.0
	match status:
		Status.STUN:
			until = _stun[index]
		Status.ROOT:
			until = _root[index]
		Status.CONFUSION:
			until = _confusion[index]
		Status.SLOW:
			until = _slow[index]
	return maxf(until - sim_time, 0.0)


## Allies within [param radius] of [param center] hit [param bonus] harder for
## [param seconds] (Tambor de Guerra). The strongest buff wins. Returns how many.
func buff_allies(center: Vector3, radius: float, bonus: float, seconds: float) -> int:
	var count: int = get_units_in_radius(center, radius, TEAM_ALLY, _charge_buffer)
	for k: int in count:
		var j: int = _charge_buffer[k]
		if _alive[j] == 0 or _team[j] != TEAM_ALLY:
			continue
		if _buff_until[j] <= sim_time or bonus >= _buff_damage[j]:
			_buff_damage[j] = bonus
			_buff_until[j] = sim_time + seconds
	return count


## Heals the allies within [param radius] of [param center] (never above their max). Returns
## how many were hurt.
func heal_allies(center: Vector3, radius: float, amount: float) -> int:
	var count: int = get_units_in_radius(center, radius, TEAM_ALLY, _charge_buffer)
	var healed: int = 0
	for k: int in count:
		var j: int = _charge_buffer[k]
		if _hp[j] < _max_hp[j] and _dying[j] == 0:
			_hp[j] = minf(_hp[j] + amount, _max_hp[j])
			healed += 1
	return healed


## Every ally is drawn [param size] times bigger for [param seconds] (Lua Cheia), growing and
## shrinking smoothly. Only the look: reach and spacing stay the same.
func grow_allies(size: float, seconds: float) -> void:
	_growth_target = size
	_growth_until = sim_time + seconds


## Every ally heals [param fraction] of the damage it deals for [param seconds] (Tambor do
## Lobisomem).
func set_horde_lifesteal(fraction: float, seconds: float) -> void:
	_horde_steal = fraction
	_horde_steal_until = sim_time + seconds


func horde_lifesteal() -> float:
	return _horde_steal if _horde_steal_until > sim_time else 0.0


## How big the allies are drawn right now (1 = normal).
func ally_growth() -> float:
	return _growth


## Smooth growth of the whole horde; while it changes, every ally is drawn again.
func _step_growth(delta: float) -> void:
	var wanted: float = _growth_target if _growth_until > sim_time else 1.0
	if _growth == wanted:
		return
	_growth = move_toward(_growth, wanted, GROWTH_PER_SECOND * delta)
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY:
			_render_dirty[i] = 1
			if _lunge_time[i] <= 0.0:
				_position[i].y = _unit_height(i)


## Timed damage bonus of an ally right now (fraction).
func damage_buff(index: int) -> float:
	return _buff_damage[index] if _buff_until[index] > sim_time else 0.0


## Per-type ally stat (UnitStatModifierData.Stat), 0 without bonuses.
func type_stat(type_index: int, stat: UnitStatModifierData.Stat) -> float:
	return _type_stat[type_index * UNIT_STATS + stat]


## Replaces the ally stats of one type ([param values] has STAT_COUNT entries). A new hp
## bonus rescales the living allies of the type.
func set_type_stats(type_index: int, values: PackedFloat32Array) -> void:
	if type_index < 0 or type_index >= _type_count or values.size() != UNIT_STATS:
		return
	var old_hp: float = _ally_hp_factor(type_index)
	for s: int in UNIT_STATS:
		_type_stat[type_index * UNIT_STATS + s] = values[s]
	var ratio: float = _ally_hp_factor(type_index) / maxf(old_hp, 0.001)
	if not is_equal_approx(ratio, 1.0):
		for k: int in _alive_count:
			var i: int = _alive_list[k]
			if _team[i] == TEAM_ALLY and _type[i] == type_index:
				_max_hp[i] *= ratio
				_hp[i] *= ratio
	_confused_bonus = 0.0
	for t: int in _type_count:
		_confused_bonus += type_stat(t, UnitStatModifierData.Stat.CONFUSED_DAMAGE_TAKEN)


## Zones, sweeps and tornados of the player hit the hostile boss when it is within
## [param radius] of [param at]. Returns true if it was hit.
func damage_boss_at(at: Vector3, radius: float, amount: float) -> bool:
	if boss == null or not boss.is_hostile() or amount <= 0.0:
		return false
	return boss.hit_at(at, radius, amount)


func is_flying(index: int) -> bool:
	return _type_flies[_type[index]] != 0


## Vortex: every unit of the other team within [param radius] of [param index] is pulled
## towards it for [param duration] seconds (and cannot attack meanwhile). Returns how many.
func pull_around(index: int, radius: float, duration: float, speed: float) -> int:
	if not is_alive(index):
		return 0
	var center: Vector3 = _position[index]
	var other: int = TEAM_ENEMY if _team[index] == TEAM_ALLY else TEAM_ALLY
	var dps: float = 0.0
	if _team[index] == TEAM_ALLY:
		var ty: int = _type[index]
		radius *= 1.0 + type_stat(ty, UnitStatModifierData.Stat.ABILITY_RADIUS)
		dps = type_stat(ty, UnitStatModifierData.Stat.VORTEX_DPS)
		if type_stat(ty, UnitStatModifierData.Stat.VORTEX_MERGE) > 0.0:
			_note_vortex(center)
	var found: int = get_units_in_radius(center, radius, other, _pull_buffer)
	var pulled: int = 0
	for k: int in found:
		var j: int = _pull_buffer[k]
		if _dying[j] != 0:
			continue
		_pull_time[j] = duration
		_pull_speed[j] = speed
		_pull_center[j] = center
		_pull_dps[j] = dps
		if _lunge_time[j] > 0.0:
			_cancel_lunge(j)
		pulled += 1
	return pulled


## Drags one unit towards [param center] for [param seconds] (tornado), like a vortex.
func pull_unit(index: int, center: Vector3, seconds: float, speed: float) -> void:
	if not is_alive(index) or _dying[index] != 0:
		return
	_pull_time[index] = seconds
	_pull_speed[index] = speed
	_pull_center[index] = center
	_pull_dps[index] = 0.0
	if _lunge_time[index] > 0.0:
		_cancel_lunge(index)


## Two ally vortices close in space and time merge (Sacis 27+): one signal, at most, per
## pair; the ones used are forgotten.
func _note_vortex(at: Vector3) -> void:
	vortices_total += 1
	last_vortex = at
	for k: int in VORTEX_MEMORY:
		if sim_time - _vortex_time[k] > config.vortex_merge_seconds:
			continue
		var d: Vector3 = _vortex_at[k] - at
		if d.x * d.x + d.z * d.z <= config.vortex_merge_distance * config.vortex_merge_distance:
			_vortex_time[k] = LONG_AGO
			_vortex_merged = (_vortex_at[k] + at) * 0.5
			_vortex_merge_pending = true
			return
	_vortex_at[_vortex_next] = at
	_vortex_time[_vortex_next] = sim_time
	_vortex_next = (_vortex_next + 1) % VORTEX_MEMORY


func _cancel_lunge(index: int) -> void:
	_lunge_time[index] = 0.0
	_charging[index] = 0
	_hit_mult[index] = 1.0
	var ground: Vector3 = _position[index]
	ground.y = _unit_height(index)
	_position[index] = ground


## Knockback: adds [param strength] m/s away from [param from] (ground plane) and stops a
## leap or dash in progress. The velocity then fades with the normal acceleration.
func push_unit(index: int, from: Vector3, strength: float) -> void:
	if not is_alive(index) or strength <= 0.0:
		return
	if _lunge_time[index] > 0.0:
		_cancel_lunge(index)
	var p: Vector3 = _position[index]
	var d: Vector2 = Vector2(p.x - from.x, p.z - from.z)
	if d.length_squared() < 0.000001:
		d = Vector2(cos(float(index) * GOLDEN_ANGLE), sin(float(index) * GOLDEN_ANGLE))
	d = d.normalized() * strength
	_velocity[index] += Vector3(d.x, 0.0, d.y)


## Removes every unit of [param team] silently (end of a wave). Returns how many.
func despawn_team(team: int) -> int:
	var removed: int = 0
	var k: int = _alive_count - 1
	while k >= 0:
		var i: int = _alive_list[k]
		if _team[i] == team:
			_free_unit(i)
			removed += 1
		k -= 1
	return removed


## Jaci's Chamado: for [param seconds] every free ally rushes to a disc around [param at].
func rally(at: Vector3, seconds: float, speed_multiplier: float) -> void:
	_rally_at = at
	_rally_until = sim_time + seconds
	_rally_speed = speed_multiplier
	_rally_spread = RALLY_SPACING * sqrt(float(maxi(ally_count, 1)))
	_rally_half = 0.0
	_rally_ring = 0.0


## Trincheira: the horde lines up in two rows [param half] metres to each side of [param at],
## along [param side]; with [param ring] above 0 it closes a circle of that radius instead.
func line_up(at: Vector3, side: Vector2, half: float, ring: float, seconds: float, speed_multiplier: float) -> void:
	rally(at, seconds, speed_multiplier)
	_rally_side = side
	_rally_half = half
	_rally_ring = ring


## The wall goes on with the Guardian or marches.
func move_rally(at: Vector3) -> void:
	_rally_at = at


## The middle of the horde ([param fallback] with nobody in it).
func crew_center(fallback: Vector3) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	var count: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY:
			sum += _position[i]
			count += 1
	return sum / float(count) if count > 0 else fallback


## Atacar!: every ally that can move runs [param distance] metres in one direction. Returns how
## many went.
func charge_crew(direction: Vector2, distance: float, speed: float) -> int:
	var went: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY and start_rush(i, direction, distance, speed, 0.0):
			went += 1
	return went


func is_rallying() -> bool:
	return sim_time < _rally_until


func set_formation(value: FormationData) -> void:
	formation = value
	if _is_setup:
		_update_guards()


## The formation in use (the CrowdConfig fallback ring when none was set).
func active_formation() -> FormationData:
	return formation if formation != null else _default_formation


## Ally multipliers from boons and relics. A new hp multiplier rescales living allies
## (current and max hp), so Couro Grosso works on the horde you already have.
func set_ally_stat_multipliers(damage: float, hp: float, attack_speed: float, speed: float) -> void:
	ally_damage_multiplier = maxf(damage, 0.0)
	ally_attack_speed_multiplier = maxf(attack_speed, 0.01)
	ally_speed_multiplier = maxf(speed, 0.01)
	var new_hp: float = maxf(hp, 0.01)
	if not is_equal_approx(new_hp, ally_hp_multiplier) and _is_setup:
		var ratio: float = new_hp / ally_hp_multiplier
		for k: int in _alive_count:
			var i: int = _alive_list[k]
			if _team[i] == TEAM_ALLY:
				_max_hp[i] *= ratio
				_hp[i] *= ratio
	ally_hp_multiplier = new_hp


## Fusion rules of this run (Dons and relics): merge at once, more or fewer allies per fusion
## and levels above the usual top.
func set_fusion_rules(at_once: bool, count_change: int, extra_levels: int) -> void:
	fuse_always = at_once or config.fusion_mode == CrowdConfig.FusionMode.ALWAYS
	fusion_need = clampi(config.fusion_count + count_change, 2, maxi(config.fusion_count, 2) + 1)
	fusion_top = config.max_level + clampi(extra_levels, 0, EXTRA_LEVELS)


## Power (damage and hp) of the allies of level 2 or more.
func set_veteran_power(power: float) -> void:
	var ratio: float = maxf(power, 0.05) / veteran_power
	veteran_power = maxf(power, 0.05)
	if is_equal_approx(ratio, 1.0) or not _is_setup:
		return
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY and _level[i] > 1:
			_max_hp[i] *= ratio
			_hp[i] *= ratio


## Writes into [param out] the indices of [param team] units within [param radius] of
## [param center] (ground plane distance) and returns how many were found. Writes at
## most out.size() entries, so size out once (e.g. to unit_capacity()) and reuse it.
## Uses the grid built at the start of the last tick.
func get_units_in_radius(center: Vector3, radius: float, team: int, out: PackedInt32Array) -> int:
	var found: int = 0
	var limit: int = out.size()
	if limit == 0 or not _is_setup:
		return 0
	var r2: float = radius * radius
	var x0: int = _cell_coord(center.x - radius)
	var x1: int = _cell_coord(center.x + radius)
	var z0: int = _cell_coord(center.z - radius)
	var z1: int = _cell_coord(center.z + radius)
	var base: int = team * (_grid_cells + 1)
	for gz: int in range(z0, z1 + 1):
		for gx: int in range(x0, x1 + 1):
			var cell: int = base + gz * _grid_cols + gx
			for s: int in range(_cell_start[cell], _cell_start[cell + 1]):
				var j: int = _cell_items[s]
				var q: Vector3 = _position[j]
				var dx: float = q.x - center.x
				var dz: float = q.z - center.z
				if dx * dx + dz * dz <= r2:
					out[found] = j
					found += 1
					if found >= limit:
						return found
	return found


## Index of the nearest [param team] unit within [param max_radius] of [param center]
## (ground plane distance), or -1. Searches grid rings outward and stops early.
func get_nearest(center: Vector3, team: int, max_radius: float) -> int:
	if not _is_setup:
		return -1
	var best: int = -1
	var best_d2: float = max_radius * max_radius
	var cx: int = _cell_coord(center.x)
	var cz: int = _cell_coord(center.z)
	var cell_size: float = config.grid_cell_size
	var max_ring: int = mini(int(ceilf(max_radius / cell_size)) + 1, _grid_cols)
	var base: int = team * (_grid_cells + 1)
	for ring: int in range(0, max_ring + 1):
		# Cells in this ring are at least (ring - 1) cells away from the center point.
		var ring_min: float = maxf(float(ring - 1), 0.0) * cell_size
		if ring_min * ring_min > best_d2:
			break
		var z0: int = cz - ring
		var z1: int = cz + ring
		for gz: int in range(maxi(z0, 0), mini(z1, _grid_cols - 1) + 1):
			var edge_row: bool = gz == z0 or gz == z1
			var x_step: int = 1 if edge_row else ring * 2
			var gx: int = cx - ring
			while gx <= cx + ring:
				if gx >= 0 and gx < _grid_cols:
					var cell: int = base + gz * _grid_cols + gx
					for s: int in range(_cell_start[cell], _cell_start[cell + 1]):
						var j: int = _cell_items[s]
						var q: Vector3 = _position[j]
						var dx: float = q.x - center.x
						var dz: float = q.z - center.z
						var d2: float = dx * dx + dz * dz
						if d2 < best_d2:
							best_d2 = d2
							best = j
				if ring == 0:
					break
				gx += x_step
	return best


## Raises (or lowers) the ally cap, never above the hard cap.
func set_ally_cap(value: int) -> void:
	var hard: int = config.effective_ally_cap_hard()
	if ally_cap_hard > 0:
		hard = mini(ally_cap_hard, config.effective_ally_cap_most())
	ally_cap = clampi(value, 0, hard)


## Sets the wave used for enemy scaling. Units already alive keep their stats.
func set_wave(value: int) -> void:
	wave = maxi(value, 1)
	if difficulty != null:
		_enemy_hp_mult = difficulty.hp_multiplier(wave) * night_hp
		_enemy_damage_mult = difficulty.damage_multiplier(wave) * night_damage
	else:
		_enemy_hp_mult = 1.0
		_enemy_damage_mult = 1.0


## Legion Force of one unit of [param level] (CrowdConfig.legion_force_by_level; each level
## past the end of the table is worth 3 times the previous one).
func force_for_level(level: int) -> int:
	var table: PackedInt32Array = config.legion_force_by_level
	if table.is_empty():
		return maxi(level, 1)
	var k: int = clampi(level, 1, 1000) - 1
	if k < table.size():
		return table[k]
	var value: int = table[table.size() - 1]
	for extra: int in k - table.size() + 1:
		value *= 3
	return value


## Legion Force of the allies of one unit type (needed for tribes in Etapa 6).
func legion_force_of_type(type_index: int) -> int:
	if type_index < 0 or type_index >= _type_count:
		return 0
	return _force_by_type[type_index]


## Recomputes the Legion Force from the level array (tests and debugging; the running
## total legion_force is kept up to date on every spawn, conversion and death).
func recompute_legion_force() -> int:
	var total: int = 0
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		if _team[i] == TEAM_ALLY and _guest[i] == 0:
			total += force_for_level(_level[i])
	return total + _lent_force


## Damage per hit of a unit (wave scaling included for enemies).
func get_damage(index: int) -> float:
	return _damage[index]


## A melee hit of [param amount] aimed at the Guardian. The closest ally within
## CrowdConfig.absorb_radius of the Guardian takes it instead and flashes, but the horde
## takes at most CrowdConfig.absorb_max_per_second hits in any second (coordinator rule,
## Etapa 8); hunters ([param past_the_horde]) are never absorbed. Returns that ally's index,
## or -1 when the Guardian takes the hit (applied at the end of the tick, or right away
## outside the tick).
func hit_guardian(amount: float, past_the_horde: bool = false) -> int:
	var ally: int = _absorbing_ally() if not past_the_horde and _can_absorb() else -1
	if ally >= 0:
		absorbed_hits_total += 1
		_absorb_times[_absorb_next] = sim_time
		_absorb_next = (_absorb_next + 1) % _absorb_times.size()
		_flash[ally] = config.absorb_flash_seconds
		_render_dirty[ally] = 1
		damage_unit(ally, amount, TEAM_ENEMY)
		return ally
	guardian_hits_total += 1
	if amount > _guardian_pending_damage:
		_guardian_pending_damage = amount
		_guardian_pending_source = &"hunter" if past_the_horde else &"melee"
	if not _stepping:
		_flush_guardian_damage()
	return -1


func type_index_of(unit_id: StringName) -> int:
	for t: int in _type_count:
		if unit_types[t].id == unit_id:
			return t
	return -1


func unit_capacity() -> int:
	return _capacity


func alive_count() -> int:
	return _alive_count


func is_alive(index: int) -> bool:
	return index >= 0 and index < _capacity and _alive[index] != 0


func get_team(index: int) -> int:
	return _team[index]


func get_type_index(index: int) -> int:
	return _type[index]


func get_level(index: int) -> int:
	return _level[index]


func get_hp(index: int) -> float:
	return _hp[index]


func get_max_hp(index: int) -> float:
	return _max_hp[index]


## One number for everything that decides a fight: two runs are identical while it is equal
## (robot option --autoplay-digest).
func state_digest() -> int:
	return hash([_alive_count, _position, _velocity, _hp, _max_hp, _type, _level, _team, _flags, _damage, _stun, _root, _confusion, _slow])


func get_unit_velocity(index: int) -> Vector3:
	return _velocity[index]


func get_unit_position(index: int) -> Vector3:
	return _position[index]


## Direction the unit looks at on the ground (x, z), not normalised.
func get_facing(index: int) -> Vector2:
	return _facing[index]


func get_target(index: int) -> int:
	return _target[index]


## Seconds left of the absorption flash of a unit.
func get_flash(index: int) -> float:
	return _flash[index]


func get_flags(index: int) -> int:
	return _flags[index]


func is_lunging(index: int) -> bool:
	return _lunge_time[index] > 0.0


func is_pulled(index: int) -> bool:
	return _pull_time[index] > 0.0


## Damage multiplier of the unit's next melee hit.
func get_hit_multiplier(index: int) -> float:
	return _hit_mult[index]


## Index of the unit's instance in its type's MultiMesh, -1 for a Remendado (tests, debugging).
func get_render_slot(index: int) -> int:
	return _render_slot[index]


func get_multimesh(type_index: int) -> MultiMesh:
	return _multimeshes[type_index]


func free_slot_count() -> int:
	return _free_count


## Rebuilds both team grids with a counting sort. Called at the start of every tick.
func rebuild_grid() -> void:
	_cell_count.fill(0)
	var cells: int = _grid_cells
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		var p: Vector3 = _position[i]
		var cell: int = _cell_coord(p.z) * _grid_cols + _cell_coord(p.x)
		_unit_cell[i] = cell
		_cell_count[_team[i] * cells + cell] += 1
	for t: int in TEAM_COUNT:
		var running: int = t * _capacity
		var base: int = t * (cells + 1)
		for c: int in cells:
			_cell_start[base + c] = running
			var n: int = _cell_count[t * cells + c]
			# Reuse the count array as the write cursor of each cell.
			_cell_count[t * cells + c] = running
			running += n
		_cell_start[base + cells] = running
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		var key: int = _team[i] * cells + _unit_cell[i]
		var write: int = _cell_count[key]
		_cell_items[write] = i
		var p: Vector3 = _position[i]
		_slot_x[write] = p.x
		_slot_z[write] = p.z
		var ty: int = _type[i]
		_slot_sep[write] = _type_separation[ty] * _size_mult[i]
		# 2 = in a piercing charge: nobody is pushed by it (it goes through the crowd).
		_slot_flies[write] = 2 if _charging[i] != 0 else _type_flies[ty]
		_cell_count[key] = write + 1


# ---------------------------------------------------------------------------
# Simulation
# ---------------------------------------------------------------------------

func _read_guardian() -> void:
	if guardian == null:
		return
	guardian_active = true
	guardian_position = guardian.global_position
	guardian_body_radius = guardian.data.body_radius
	aura_center = guardian_position
	aura_radius = guardian.aura_radius()
	_usual_aura_radius = guardian.usual_aura_radius()
	var hv: Vector2 = Vector2(guardian.velocity.x, guardian.velocity.z)
	guardian_velocity = hv
	if hv.length_squared() > MIN_FORWARD_SPEED_SQ:
		guardian_forward = hv.normalized()


## Keeps the formation's bodyguard seats filled: a seat whose ally died goes to the free
## ally nearest to the Guardian. Runs once per retarget interval.
func _update_guards() -> void:
	var seats: int = mini(active_formation().guard_count, MAX_GUARDS) if guardian_active else 0
	for seat: int in MAX_GUARDS:
		var holder: int = _guard_owner[seat]
		if holder >= 0 and (seat >= seats or _alive[holder] == 0 or _team[holder] != TEAM_ALLY or _guard_seat[holder] != seat):
			if _guard_seat[holder] == seat:
				_guard_seat[holder] = -1
			_guard_owner[seat] = -1
	for seat: int in seats:
		if _guard_owner[seat] >= 0:
			continue
		var best: int = -1
		var best_d2: float = INF
		for k: int in _alive_count:
			var i: int = _alive_list[k]
			if _team[i] != TEAM_ALLY or _guard_seat[i] >= 0 or _dying[i] != 0:
				continue
			var d2: float = _ground_d2(i, guardian_position)
			if d2 < best_d2:
				best_d2 = d2
				best = i
		if best < 0:
			return
		_guard_owner[seat] = best
		_guard_seat[best] = seat
		_target[best] = NO_TARGET


## Place of ally [param i] in formation [param f] (ground plane): its bodyguard seat, or its
## slot of the ring or wedge.
func _formation_slot(i: int, f: FormationData) -> Vector2:
	var g: Vector2 = Vector2(guardian_position.x, guardian_position.z)
	var seat: int = _guard_seat[i]
	if seat >= 0:
		var a: float = TAU * float(seat) / float(maxi(f.guard_count, 1))
		return g + Vector2(cos(a), sin(a)) * (f.guard_ring_radius + room_made())
	if f.shape == FormationData.Shape.WEDGE:
		var u: float = fposmod(float(i) * 0.6180339, 1.0)
		var w: float = fposmod(float(i) * 0.7548777, 1.0) * 2.0 - 1.0
		var along: float = f.wedge_tip_distance - u * f.wedge_length
		var across: float = w * f.wedge_half_width * (0.2 + 0.8 * u)
		return g + guardian_forward * along + Vector2(-guardian_forward.y, guardian_forward.x) * across
	var angle: float = float(i) * GOLDEN_ANGLE
	var depth: float = fposmod(float(i) * 0.6180339, 1.0)
	return g + Vector2(cos(angle), sin(angle)) * (f.ring_radius + room_made() + f.ring_spread * depth)


## Bodyguards on duty (tests, debugging).
func guard_total() -> int:
	var total: int = 0
	for seat: int in MAX_GUARDS:
		if _guard_owner[seat] >= 0:
			total += 1
	return total


func is_guard(index: int) -> bool:
	return is_alive(index) and _guard_seat[index] >= 0


func _retarget(delta: float) -> void:
	_guard_timer -= delta
	if _guard_timer <= 0.0:
		_guard_timer = config.retarget_interval
		_update_guards()
	var batches: int = config.retarget_batches
	var batch_time: float = config.retarget_interval / float(batches)
	_retarget_accum += delta
	var done: int = 0
	while _retarget_accum >= batch_time and done < batches:
		_retarget_accum -= batch_time
		var i: int = _retarget_next_batch
		while i < _capacity:
			if _alive[i] != 0:
				_choose_target(i)
			i += batches
		_retarget_next_batch = (_retarget_next_batch + 1) % batches
		done += 1
	if done == batches:
		_retarget_accum = 0.0


func _choose_target(i: int) -> void:
	var p: Vector3 = _position[i]
	if _team[i] == TEAM_ENEMY:
		# Escorts follow their living elite and do not pick targets (see _simulate).
		var leader: int = _leader[i]
		if leader >= 0 and _alive[leader] != 0 and _team[leader] == TEAM_ENEMY and (_flags[leader] & FLAG_ELITE) != 0:
			_target[i] = NO_TARGET
			return
		# Ranged enemies (Morcego) always shoot at the Guardian.
		if _type_projectile[_type[i]] != null or (_flags[i] & FLAG_HUNTER) != 0:
			_target[i] = TARGET_GUARDIAN if guardian_active else NO_TARGET
			return
		# Nearest of the Guardian and the allies.
		var limit: float = 1000.0
		if guardian_active:
			limit = Vector2(p.x - guardian_position.x, p.z - guardian_position.z).length()
		var ally: int = get_nearest(p, TEAM_ALLY, limit)
		if ally >= 0:
			_target[i] = ally
		else:
			_target[i] = TARGET_GUARDIAN if guardian_active else NO_TARGET
	else:
		_choose_ally_target(i, p)


## Allies: the nearest enemy (or the boss) their formation lets them chase. Bodyguards and
## formations that hold (Escudo) only fight what comes close to their place; the others
## hunt within the leash.
func _choose_ally_target(i: int, p: Vector3) -> void:
	var f: FormationData = active_formation()
	var boss_near: bool = boss != null and boss.is_hostile()
	if _errand[i] > 0.0:
		_target[i] = NO_TARGET
		return
	if guardian_active and (_guard_seat[i] >= 0 or f.holds()):
		var center: Vector3 = guardian_position
		var reach: float = f.guard_engage_radius
		if _guard_seat[i] < 0:
			var slot: Vector2 = _formation_slot(i, f)
			center = Vector3(slot.x, 0.0, slot.y)
			reach = f.hold_radius_for(ally_count)
		var found: int = _escorted_elite(get_nearest(p if _guard_seat[i] >= 0 else center, TEAM_ENEMY, reach))
		if found >= 0:
			# An elite's big body counts from its edge.
			var extra: float = _type_body[_type[found]] * (_size_mult[found] - 1.0)
			if sqrt(_ground_d2(found, center)) - extra > reach:
				found = NO_TARGET
			elif _guard_seat[i] < 0 and sqrt(_ground_d2(found, guardian_position)) - extra > f.leash_radius:
				# Never leaves to fight far from the Guardian (kills there would not convert).
				found = NO_TARGET
		if boss_near:
			var part: int = boss.nearest_part(center)
			var edge: float = boss.part_distance(part, center)
			if edge <= reach and (found < 0 or edge < sqrt(_ground_d2(found, center))):
				found = TARGET_BOSS
				_boss_part[i] = part
		_target[i] = found
		return
	var enemy: int = _escorted_elite(get_nearest(p, TEAM_ENEMY, f.aggro_radius))
	if enemy >= 0 and guardian_active:
		var q: Vector3 = _position[enemy]
		var dx: float = q.x - (guardian_position.x + guardian_forward.x * f.leash_forward_offset)
		var dz: float = q.z - (guardian_position.z + guardian_forward.y * f.leash_forward_offset)
		var leash: float = f.leash_radius
		if dx * dx + dz * dz > leash * leash:
			enemy = NO_TARGET
		elif f.min_ahead_distance > -100.0:
			var ahead: float = (q.x - guardian_position.x) * guardian_forward.x + (q.z - guardian_position.z) * guardian_forward.y
			if ahead < f.min_ahead_distance:
				enemy = NO_TARGET
	if boss_near:
		# The boss is a target like any enemy: the nearest of the two wins.
		var near_part: int = boss.nearest_part(p)
		var bd: float = boss.part_distance(near_part, p)
		var within: bool = bd <= f.aggro_radius + boss.ally_aggro_bonus
		if within and guardian_active:
			var b: Vector3 = boss.parts[near_part]
			var lx: float = b.x - (guardian_position.x + guardian_forward.x * f.leash_forward_offset)
			var lz: float = b.z - (guardian_position.z + guardian_forward.y * f.leash_forward_offset)
			var reach_leash: float = f.leash_radius + boss.part_radius[near_part]
			within = lx * lx + lz * lz <= reach_leash * reach_leash
		if within and (enemy < 0 or bd < Vector2(_position[enemy].x - p.x, _position[enemy].z - p.z).length()):
			enemy = TARGET_BOSS
			_boss_part[i] = near_part
	_target[i] = enemy


## Allies that find an escort go for its elite instead (the swarm is its shield).
func _escorted_elite(enemy: int) -> int:
	if enemy < 0:
		return NO_TARGET
	var escorted: int = _leader[enemy]
	if escorted >= 0 and _alive[escorted] != 0 and _team[escorted] == TEAM_ENEMY and (_flags[escorted] & FLAG_ELITE) != 0:
		return escorted
	return enemy


func _simulate(delta: float) -> void:
	var accel_step: float = config.acceleration * delta
	var sep_stride: int = maxi(config.separation_stride, 1)
	var sep_turn: int = total_ticks % sep_stride
	var sep_strength: float = minf(config.separation_strength * float(sep_stride), maxf(config.max_separation_strength, config.separation_strength))
	var max_neighbors: int = config.max_separation_neighbors
	var max_scan: int = config.max_separation_scan
	var obstacle_strength: float = config.obstacle_push_strength
	var cols: int = _grid_cols
	var cells_plus: int = _grid_cells + 1
	var inv_cell: float = _inv_cell
	var half: float = _half_size
	var f: FormationData = active_formation()
	var gvel: Vector2 = guardian_velocity if guardian_active else Vector2.ZERO
	var catchup_distance: float = config.ally_catchup_distance
	var catchup_mult: float = config.ally_catchup_speed_multiplier
	var ally_speed: float = ally_speed_multiplier
	var ally_interval: float = 1.0 / ally_attack_speed_multiplier
	var g_pos: Vector3 = guardian_position
	var g_body: float = guardian_body_radius
	var has_guardian: bool = guardian_active
	var boss_hostile: bool = boss != null and boss.is_hostile()
	# Part 0 is the boss's own body (nobody walks through it); the others only matter to the
	# allies that attack them.
	var boss_parts: PackedVector3Array = boss.parts if boss_hostile else PackedVector3Array()
	var boss_radii: PackedFloat32Array = boss.part_radius if boss_hostile else PackedFloat32Array()
	var boss_open: PackedByteArray = boss.part_open if boss_hostile else PackedByteArray()
	var boss_solid: bool = boss_hostile and boss_open[0] != 0
	var boss_pos: Vector3 = boss_parts[0] if boss_hostile else Vector3.ZERO
	var boss_body: float = boss_radii[0] if boss_hostile else 0.0
	var clearance: float = clear_space()
	var elite_speed: float = elite_config.speed_multiplier if elite_config != null else 1.0
	var escort_leash: float = elite_config.escort_leash if elite_config != null else 4.0
	var hunter_speed: float = _hunter_speed()
	var hunter_rest: float = hunter_config.rest_after_hit if hunter_config != null else 1.0
	var now: float = sim_time
	var slow_mult: float = config.slow_speed_multiplier
	var rallying: bool = now < _rally_until
	var frozen: bool = enemies_frozen
	var confusion_mult: float = config.confusion_speed_multiplier
	for k: int in _alive_count:
		var i: int = _alive_list[k]
		var p: Vector3 = _position[i]
		var ty: int = _type[i]
		var team: int = _team[i]
		var body: float = _type_body[ty] * _size_mult[i]
		var speed: float = _type_speed[ty]
		var interval: float = _type_interval[ty]
		if team == TEAM_ALLY:
			speed *= ally_speed * (1.0 + _type_stat[ty * UNIT_STATS + UnitStatModifierData.Stat.SPEED])
			interval *= ally_interval
		if (_flags[i] & FLAG_ELITE) != 0:
			speed *= elite_speed
		var hunter: bool = (_flags[i] & FLAG_HUNTER) != 0
		if hunter:
			speed = hunter_speed
			interval = hunter_rest
		# Statuses: one comparison for the units that have none.
		var st: int = 0
		if frozen and team == TEAM_ENEMY:
			# Tempo Parado: nothing about it goes on, not even its rest.
			_velocity[i] = Vector3.ZERO
			if _status_shown[i] != 1:
				_status_shown[i] = 1
				_render_dirty[i] = 1
			continue
		if _status_until[i] > now:
			if _stun[i] > now:
				st |= ST_STUN
			if _root[i] > now:
				st |= ST_ROOT
			if _confusion[i] > now:
				st |= ST_CONFUSION
			if _slow[i] > now:
				st |= ST_SLOW
				speed *= slow_mult
			var look: int = 1 if (st & (ST_STUN | ST_ROOT)) != 0 else (2 if (st & ST_CONFUSION) != 0 else (3 if st != 0 else 0))
			if _aim_until[i] > now:
				st |= ST_AIM
			if _status_shown[i] != look:
				_status_shown[i] = look
				_render_dirty[i] = 1
		elif _status_shown[i] != 0:
			_status_shown[i] = 0
			_render_dirty[i] = 1
		var leader: int = _leader[i]
		var escorting: bool = false
		if leader >= 0:
			if _alive[leader] != 0 and _team[leader] == TEAM_ENEMY and (_flags[leader] & FLAG_ELITE) != 0:
				escorting = true
			else:
				_leader[i] = -1
		var cd: float = _attack_cd[i] - delta
		var acd: float = _ability_cd[i] - delta
		var desired: Vector3 = Vector3.ZERO
		if _flash[i] > 0.0:
			_flash[i] = maxf(_flash[i] - delta, 0.0)
			_render_dirty[i] = 1
		if _drain_time[i] > 0.0:
			_drain_time[i] = maxf(_drain_time[i] - delta, 0.0)
			_render_dirty[i] = 1
		var tgt: int = _target[i]
		# Drop targets that died or changed team.
		if team == TEAM_ENEMY:
			if tgt >= 0 and (_alive[tgt] == 0 or _team[tgt] != TEAM_ALLY):
				tgt = TARGET_GUARDIAN if has_guardian else NO_TARGET
				_target[i] = tgt
		elif tgt >= 0 and (_alive[tgt] == 0 or _team[tgt] != TEAM_ENEMY or _dying[tgt] != 0):
			tgt = NO_TARGET
			_target[i] = tgt
		if tgt == TARGET_GUARDIAN and not has_guardian:
			tgt = NO_TARGET
		if tgt == TARGET_BOSS and (not boss_hostile or boss_open[_boss_part[i]] == 0):
			tgt = NO_TARGET
			_target[i] = tgt
		if acd <= 0.0 and _type_untargeted[ty] != 0 and st == 0:
			# Footprints: no target needed.
			var trail_ability: AbilityData = _type_ability[ty]
			acd = _ability_cooldown(ty, team, trail_ability) if trail_ability.activate(self, i, p) else 0.0
		# Target position and melee reach (edge to edge).
		var tp: Vector3 = g_pos
		var reach: float = body + g_body + _type_range[ty]
		if escorting:
			# Escort swarm: glued to its elite while it lives (moves with it, pulled back in
			# when it drifts past the leash), never attacks. When the elite falls the
			# swarm is still there for the Onda de Purificação.
			tp = _position[leader]
			reach = 1000000.0
			tgt = NO_TARGET
			_target[i] = NO_TARGET
			var lv: Vector3 = _velocity[leader]
			desired = Vector3(lv.x, 0.0, lv.z)
			var fx0: float = tp.x - p.x
			var fz0: float = tp.z - p.z
			var fd: float = sqrt(fx0 * fx0 + fz0 * fz0)
			var slack: float = fd - escort_leash
			if slack > 0.0 and fd > 0.001:
				var pull: float = speed * minf(slack, 1.0) / fd
				desired.x += fx0 * pull
				desired.z += fz0 * pull
		elif tgt == TARGET_BOSS:
			tp = boss_parts[_boss_part[i]]
			reach = body + boss_radii[_boss_part[i]] + _type_range[ty]
		elif tgt >= 0:
			tp = _position[tgt]
			reach = body + _type_body[_type[tgt]] * _size_mult[tgt] + _type_range[ty]
		var to_x: float = tp.x - p.x
		var to_z: float = tp.z - p.z
		var dist: float = sqrt(to_x * to_x + to_z * to_z)
		var v: Vector3
		if _lunge_time[i] > 0.0:
			# Leap / dash: fixed velocity, optional arc; the first contact is a multiplied hit.
			var left: float = _lunge_time[i] - delta
			v = _lunge_vel[i]
			var t: float = clampf(1.0 - left / maxf(_lunge_total[i], 0.001), 0.0, 1.0)
			p.y = _unit_height(i) + _lunge_arc[i] * 4.0 * t * (1.0 - t)
			if _charging[i] != 0:
				# Piercing charge (Mula): hits along the way, stops only at the end.
				_charge_left[i] -= sqrt(v.x * v.x + v.z * v.z) * delta
				if _charge_left[i] <= 0.0:
					_charge_left[i] = _charge_hit(i, p)
				if left <= 0.0:
					_charging[i] = 0
					if _lunge_arc[i] > 0.0:
						# Lands where the mark was, without sliding.
						v = Vector3.ZERO
			elif tgt != NO_TARGET and dist <= reach:
				left = 0.0
				cd = interval
				_melee_hit(i, tgt)
			if left <= 0.0:
				left = 0.0
				p.y = _unit_height(i)
				_hit_mult[i] = 1.0
			_lunge_time[i] = left
		elif _pull_time[i] > 0.0:
			# Caught in a vortex: dragged to its centre, no attacks.
			_pull_time[i] = maxf(_pull_time[i] - delta, 0.0)
			if _pull_dps[i] > 0.0:
				damage_unit(i, _pull_dps[i] * delta, TEAM_ENEMY if team == TEAM_ALLY else TEAM_ALLY)
			var c: Vector3 = _pull_center[i]
			var px: float = c.x - p.x
			var pz: float = c.z - p.z
			var pd: float = sqrt(px * px + pz * pz)
			if pd > PULL_STOP_DISTANCE:
				var ps: float = _pull_speed[i] / pd
				desired = Vector3(px * ps, 0.0, pz * ps)
			v = desired
		elif (st & (ST_STUN | ST_CONFUSION)) != 0:
			# Stunned: stands still. Confused: walks backwards, away from its target (or from
			# where it was heading). Neither attacks.
			if (st & (ST_STUN | ST_ROOT)) == 0:
				var bx: float = -to_x
				var bz: float = -to_z
				var bd0: float = dist
				if tgt == NO_TARGET or bd0 < 0.001:
					bx = -_facing[i].x
					bz = -_facing[i].y
					bd0 = maxf(sqrt(bx * bx + bz * bz), 0.001)
				var bs: float = speed * confusion_mult / bd0
				desired = Vector3(bx * bs, 0.0, bz * bs)
			v = _velocity[i].move_toward(desired, accel_step)
		elif (st & ST_AIM) != 0:
			# Aiming a marked attack: stands still.
			v = Vector3.ZERO
		elif rallying and team == TEAM_ALLY and (st & ST_ROOT) == 0:
			# Chamado: straight to its place in the disc, whatever it was doing.
			var ra: float = float(i) * GOLDEN_ANGLE
			var rd: float = _rally_spread * sqrt(fposmod(float(i) * 0.6180339, 1.0))
			var rx: float = _rally_at.x + cos(ra) * rd - p.x
			var rz: float = _rally_at.z + sin(ra) * rd - p.z
			if _rally_ring > 0.0:
				rx = _rally_at.x + cos(ra) * _rally_ring - p.x
				rz = _rally_at.z + sin(ra) * _rally_ring - p.z
			elif _rally_half > 0.0:
				# Two rows, spread evenly.
				var place: float = (fposmod(float(i) * 0.6180339, 1.0) * 2.0 - 1.0) * _rally_half
				var back: float = 0.45 if (i & 1) == 0 else -0.45
				rx = _rally_at.x + _rally_side.x * place - _rally_side.y * back - p.x
				rz = _rally_at.z + _rally_side.y * place + _rally_side.x * back - p.z
			var rl: float = sqrt(rx * rx + rz * rz)
			if rl > ARRIVE_DISTANCE:
				var rs: float = speed * _rally_speed * minf(1.0, rl / ARRIVE_SLOWDOWN) / rl
				desired = Vector3(rx * rs, 0.0, rz * rs)
			v = _velocity[i].move_toward(desired, accel_step * _rally_speed)
		elif hunter and tgt == TARGET_GUARDIAN and cd > 0.0:
			# Just hit: catches its breath, the Guardian can get away.
			v = _velocity[i].move_toward(desired, accel_step)
		else:
			var ranged: ProjectileAttackData = _type_projectile[ty] if team == TEAM_ENEMY and not hunter else null
			if ranged != null and tgt == TARGET_GUARDIAN:
				# Keeps its distance from the Guardian and shoots (allies in the way block it).
				if dist > ranged.shoot_range * 0.95:
					desired = Vector3(to_x / dist * speed, 0.0, to_z / dist * speed)
				elif dist < ranged.keep_distance and dist > 0.001:
					desired = Vector3(-to_x / dist * speed * 0.6, 0.0, -to_z / dist * speed * 0.6)
				elif dist > 0.001:
					var side: float = 0.35 if (i & 1) == 0 else -0.35
					desired = Vector3(-to_z / dist * speed * side, 0.0, to_x / dist * speed * side)
				if dist <= ranged.shoot_range and cd <= 0.0:
					cd = ranged.interval
					if projectiles != null:
						projectiles.fire(p, g_pos, ranged, _damage[i] * ranged.damage_multiplier)
			elif tgt != NO_TARGET:
				if dist > reach:
					desired = Vector3(to_x / dist * speed, 0.0, to_z / dist * speed)
				elif cd <= 0.0:
					cd = interval
					_melee_hit(i, tgt)
				var ability: AbilityData = _type_ability[ty]
				if hunter or (ability != null and ability.hazard != null and tgt == TARGET_GUARDIAN):
					# These attacks at the Guardian are always marked first (ThreatDirector).
					ability = null
				if ability != null and acd <= 0.0 and dist <= _type_ability_trigger[ty] and dist >= _type_ability_min[ty] and (st & ST_ROOT) == 0 and _type_untargeted[ty] == 0:
					if ability.activate(self, i, tp):
						acd = _ability_cooldown(ty, team, ability)
			elif team == TEAM_ALLY and _errand[i] > 0.0:
				# On an errand: straight there.
				var ex: float = _errand_at[i].x - p.x
				var ez: float = _errand_at[i].z - p.z
				var el: float = sqrt(ex * ex + ez * ez)
				if el > ARRIVE_DISTANCE:
					var es: float = speed * _errand[i] / el
					desired = Vector3(ex * es, 0.0, ez * es)
			elif team == TEAM_ALLY and has_guardian:
				# Idle: go to this ally's slot of the formation (or its bodyguard seat).
				var slot: Vector2 = _formation_slot(i, f)
				var sx: float = slot.x - p.x
				var sz: float = slot.y - p.z
				var sdist: float = sqrt(sx * sx + sz * sz)
				# The slot moves with the Guardian: follow its velocity, plus a correction.
				desired = Vector3(gvel.x, 0.0, gvel.y)
				if sdist > ARRIVE_DISTANCE:
					var slot_speed: float = speed * catchup_mult if sdist > catchup_distance else speed
					var s: float = slot_speed * minf(1.0, sdist / ARRIVE_SLOWDOWN) / sdist
					desired.x += sx * s
					desired.z += sz * s
			if (st & ST_ROOT) != 0:
				# Rooted: cannot move, still fights what is in reach.
				v = Vector3.ZERO
			else:
				v = _velocity[i].move_toward(desired, accel_step)
		_attack_cd[i] = maxf(cd, 0.0)
		_ability_cd[i] = maxf(acd, 0.0)
		p.x += v.x * delta
		p.z += v.z * delta

		# Separation from neighbours of both teams, searching the 2x2 cells nearest
		# to the unit (separation radii are smaller than half a cell).
		var flies: int = _type_flies[ty]
		var sep: float = _type_separation[ty] * _size_mult[i]
		var fx: float = (p.x + half) * inv_cell
		var fz: float = (p.z + half) * inv_cell
		var gx0: int = clampi(int(fx - 0.5), 0, cols - 2)
		var gz0: int = clampi(int(fz - 0.5), 0, cols - 2)
		var push_x: float = 0.0
		var push_z: float = 0.0
		var checked: int = 0
		var scanned: int = 0
		var piercing: bool = _charging[i] != 0
		if piercing or i % sep_stride != sep_turn:
			# Not this unit's separation turn (see CrowdConfig.separation_stride), or it is
			# charging through everyone.
			scanned = max_scan
		for t2: int in TEAM_COUNT:
			if checked >= max_neighbors or scanned >= max_scan:
				break
			if hunter and t2 == TEAM_ALLY:
				# Hunters slip between the allies.
				continue
			for gz: int in range(gz0, gz0 + 2):
				if checked >= max_neighbors or scanned >= max_scan:
					break
				var cell: int = t2 * cells_plus + gz * cols + gx0
				var s_begin: int = _cell_start[cell]
				var s_end: int = _cell_start[cell + 2]
				for s: int in range(s_begin, s_end):
					if _slot_flies[s] != flies or _cell_items[s] == i:
						continue
					scanned += 1
					if scanned > max_scan:
						break
					var dx: float = p.x - _slot_x[s]
					var dz: float = p.z - _slot_z[s]
					var rr: float = sep + _slot_sep[s]
					var d2: float = dx * dx + dz * dz
					if d2 >= rr * rr:
						continue
					checked += 1
					if d2 < 0.000001:
						# Exactly on top of each other: split them in a fixed direction.
						var a: float = float(i) * GOLDEN_ANGLE
						push_x += cos(a) * rr * 0.5
						push_z += sin(a) * rr * 0.5
					else:
						var d: float = sqrt(d2)
						var overlap: float = (rr - d) / d
						push_x += dx * overlap
						push_z += dz * overlap
					if checked >= max_neighbors:
						break
		p.x += push_x * sep_strength
		p.z += push_z * sep_strength

		# Keep ground units out of the Guardian's body.
		if has_guardian and flies == 0 and not piercing:
			var gdx: float = p.x - g_pos.x
			var gdz: float = p.z - g_pos.z
			var grr: float = body + g_body
			var gd2: float = gdx * gdx + gdz * gdz
			if gd2 < grr * grr and gd2 > 0.000001:
				var gd: float = sqrt(gd2)
				var gpush: float = (grr - gd) / gd
				p.x += gdx * gpush
				p.z += gdz * gpush
		# Free space around the Guardian: allies glide out of it, so it is always seen.
		if has_guardian and team == TEAM_ALLY and not piercing:
			var cdx: float = p.x - g_pos.x
			var cdz: float = p.z - g_pos.z
			var crr: float = body + clearance
			var cd2: float = cdx * cdx + cdz * cdz
			if cd2 < crr * crr and cd2 > 0.000001:
				var away: float = sqrt(cd2)
				var glide: float = (crr - away) / away * CLEARANCE_GLIDE
				p.x += cdx * glide
				p.z += cdz * glide

		# Keep ground units out of the hostile boss's body too.
		if boss_solid and flies == 0 and not piercing:
			var bdx: float = p.x - boss_pos.x
			var bdz: float = p.z - boss_pos.z
			var brr: float = body + boss_body
			var bd2: float = bdx * bdx + bdz * bdz
			if bd2 < brr * brr and bd2 > 0.000001:
				var bd: float = sqrt(bd2)
				var bpush: float = (brr - bd) / bd
				p.x += bdx * bpush
				p.z += bdz * bpush

		# Rocks and logs are circles; flying units pass over them.
		if flies == 0:
			var ocell: int = clampi(int(fz), 0, cols - 1) * cols + clampi(int(fx), 0, cols - 1)
			for o: int in range(_cell_obstacle_start[ocell], _cell_obstacle_start[ocell + 1]):
				var ob: int = _cell_obstacle_items[o]
				var oc: Vector2 = _obstacle_center[ob]
				var odx: float = p.x - oc.x
				var odz: float = p.z - oc.y
				var orr: float = _obstacle_radius[ob] + body
				var od2: float = odx * odx + odz * odz
				if od2 < orr * orr:
					if od2 < 0.000001:
						odx = 1.0
						odz = 0.0
						od2 = 1.0
					var od: float = sqrt(od2)
					var opush: float = (orr - od) / od * obstacle_strength
					p.x += odx * opush
					p.z += odz * opush

		var limit: float = half - body
		p.x = clampf(p.x, -limit, limit)
		p.z = clampf(p.z, -limit, limit)
		_position[i] = p
		_velocity[i] = v
		if v.x * v.x + v.z * v.z > MIN_FACING_SPEED_SQ:
			# A confused unit walks backwards: it keeps looking where it came from.
			_facing[i] = Vector2(-v.x, -v.z) if (st & ST_CONFUSION) != 0 else Vector2(v.x, v.z)
		else:
			# Its length is the walking speed for the shader: a unit that stopped keeps only the
			# direction, so it stops hopping.
			var look: Vector2 = _facing[i]
			if look.x * look.x + look.y * look.y > MIN_FACING_SPEED_SQ:
				_facing[i] = look * STOPPED_FACING_DECAY


## Hunters get a little faster in each wave.
func _hunter_speed() -> float:
	if hunter_config == null:
		return 5.0
	return hunter_config.speed + hunter_config.speed_per_wave * float(maxi(GameState.wave - hunter_config.first_wave, 0))


## Cooldown of a unit's ability with the tribe bonuses (Onças: dash every 2.5 s).
func _ability_cooldown(ty: int, team: int, ability: AbilityData) -> float:
	if team != TEAM_ALLY:
		return ability.cooldown
	return ability.cooldown * maxf(1.0 + _type_stat[ty * UNIT_STATS + UnitStatModifierData.Stat.ABILITY_COOLDOWN], 0.05)


## One stretch of a piercing charge at [param p]: everyone of the other team close to it is
## hit and the trail is left. Returns the distance to the next stretch.
func _charge_hit(i: int, p: Vector3) -> float:
	var ty: int = _type[i]
	var ability: ChargeAbility = _type_charge[ty]
	if ability == null:
		return 1000.0
	var ally: bool = _team[i] == TEAM_ALLY
	var other: int = TEAM_ENEMY if ally else TEAM_ALLY
	var reach: float = ability.hit_radius * _size_mult[i]
	var amount: float = _damage[i] * ability.damage_multiplier
	if ally:
		amount *= _ally_damage_factor(i)
	var count: int = get_units_in_radius(p, reach + CHARGE_BODY, other, _charge_buffer)
	for k: int in count:
		var j: int = _charge_buffer[k]
		if _alive[j] != 0 and _dying[j] == 0:
			var killed: bool = damage_unit(j, amount, _team[i])
			if ally:
				_credit(ty, amount, killed)
	if ally:
		if boss != null and boss.is_hostile():
			var part: int = boss.nearest_part(p)
			if boss.part_distance(part, p) <= reach:
				_note_boss_damage(part, amount)
				_credit(ty, amount, false)
	elif guardian_active and ability.hazard == null and _ground_d2(i, guardian_position) <= (reach + guardian_body_radius) * (reach + guardian_body_radius):
		hit_guardian(amount)
	if ability.trail != null and ground_effects != null:
		var power: float = _damage[i] / maxf(_type_damage[ty], 0.001) * (_ally_damage_factor(i) if ally else 1.0)
		var bigger: float = 1.0 + (type_stat(ty, UnitStatModifierData.Stat.ABILITY_RADIUS) if ally else 0.0)
		ground_effects.spawn(ability.trail, p, _team[i], power, bigger)
	return reach * 2.0


## Damage multiplier of one ally: Dons and relics, formation, tribe and timed buffs.
func _ally_damage_factor(i: int) -> float:
	var factor: float = crew_factor * ally_damage_multiplier * active_formation().ally_damage_multiplier * crowd_factor() * (1.0 + post_bonus)
	if _level[i] > 1:
		factor *= veteran_power
	factor *= 1.0 + _type_stat[_type[i] * UNIT_STATS + UnitStatModifierData.Stat.DAMAGE]
	if _buff_until[i] > sim_time:
		factor *= 1.0 + _buff_damage[i]
	return factor


## Bond of the crowd: the horde and the weapons hit harder for every 10 allies alive.
## The find Medalha do Cofrinho: the richer the player, the harder the blows.
func wealth_bonus() -> float:
	if wealth <= 0.0:
		return 0.0
	return minf(wealth * floorf(float(GameState.luz) / float(config.wealth_step)), config.wealth_most)


func crowd_factor() -> float:
	var pairs: int = mini(weapons_in_hand, floori(float(ally_count) / float(maxi(config.teamwork_allies, 1)))) if teamwork > 0.0 else 0
	return 1.0 + wealth_bonus() + crowd_bond * float(ally_count) / float(maxi(config.bond_allies, 1)) + teamwork * float(pairs)


func _ally_hp_factor(type_index: int, level: int = 1) -> float:
	return (veteran_power if level > 1 else 1.0) * ally_hp_multiplier * (1.0 + _type_stat[type_index * UNIT_STATS + UnitStatModifierData.Stat.HP])


## A unit is touching its target and its attack is ready: one melee hit (lunge
## multiplier, ally multipliers and formation bonus included), plus lifesteal.
func _melee_hit(i: int, target_index: int) -> void:
	var mult: float = _hit_mult[i]
	var amount: float = _damage[i] * mult
	_hit_mult[i] = 1.0
	melee_hits_total += 1
	var ty: int = _type[i]
	if mult >= STRONG_HIT_MULTIPLIER:
		# Onça dash and other strong lunges: hit-stop and shake (JuiceSystem).
		_note_strong_hit(_position[i], 1.0)
	if _team[i] == TEAM_ALLY:
		amount *= _ally_damage_factor(i)
		if target_index >= 0:
			ally_hits_total += 1
			last_ally_hit = _position[target_index]
			if (_flags[target_index] & FLAG_ELITE) != 0:
				_note_strong_hit(_position[target_index], 0.6)
			if mult > 1.0:
				var stun: float = _type_stat[ty * UNIT_STATS + UnitStatModifierData.Stat.DASH_STUN]
				if stun > 0.0:
					apply_status(target_index, Status.STUN, stun)
			if (_flags[target_index] & FLAG_HUNTER) != 0 and hunter_config != null:
				amount *= hunter_config.damage_from_allies
			if _guest[i] == SEWN:
				damage_source = Source.PATCHWORK
				sewn_now = i
				damage_unit(target_index, amount, TEAM_ALLY)
			else:
				if _guest[i] != 0:
					damage_source = Source.CHIME
				_credit(ty, amount, damage_unit(target_index, amount, TEAM_ALLY))
			damage_source = Source.HORDE
		elif target_index == TARGET_BOSS:
			_note_boss_damage(_boss_part[i], amount, _guest[i] == SEWN)
			if _guest[i] != SEWN:
				_credit(ty, amount, false)
	elif target_index >= 0:
		damage_unit(target_index, amount, TEAM_ENEMY)
	elif target_index == TARGET_GUARDIAN:
		hit_guardian(amount, (_flags[i] & FLAG_HUNTER) != 0)
	if _team[i] == TEAM_ALLY and _horde_steal_until > sim_time:
		_hp[i] = minf(_hp[i] + amount * _horde_steal, _max_hp[i])
	var steal: float = _type_lifesteal[ty]
	if steal > 0.0:
		if _team[i] == TEAM_ALLY:
			steal *= 1.0 + _type_stat[ty * UNIT_STATS + UnitStatModifierData.Stat.LIFESTEAL]
		_hp[i] = minf(_hp[i] + steal, _max_hp[i])


## The horde has not taken its hits of the last second yet.
func _can_absorb() -> bool:
	return _absorb_times.size() > 0 and sim_time - _absorb_times[_absorb_next] >= 1.0


## Closest living ally (not already dying) within absorb_radius of the Guardian, or -1.
func _absorbing_ally() -> int:
	if not guardian_active:
		return -1
	var found: int = get_units_in_radius(guardian_position, config.absorb_radius, TEAM_ALLY, _absorb_buffer)
	var best: int = -1
	var best_d2: float = INF
	for k: int in found:
		var j: int = _absorb_buffer[k]
		if _alive[j] == 0 or _dying[j] != 0:
			continue
		var q: Vector3 = _position[j]
		var dx: float = q.x - guardian_position.x
		var dz: float = q.z - guardian_position.z
		var d2: float = dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best = j
	return best


func _credit(type_index: int, amount: float, killed: bool) -> void:
	damage_by_type[type_index] += amount
	if killed:
		kills_by_type[type_index] += 1


func _note_boss_damage(part: int, amount: float, sewn: bool = false) -> void:
	if part >= _boss_pending.size():
		_boss_pending.resize(part + 1)
		_boss_sewn.resize(part + 1)
	if sewn:
		_boss_sewn[part] += amount
	else:
		_boss_pending[part] += amount
	_boss_pending_parts = maxi(_boss_pending_parts, part + 1)


## The allies' damage of this tick, one call per part of the boss.
func _flush_boss_damage() -> void:
	for part: int in _boss_pending_parts:
		var amount: float = _boss_pending[part]
		_boss_pending[part] = 0.0
		if amount > 0.0 and boss != null and boss.is_hostile():
			boss.hit_part(part, amount)
		var by_sewn: float = _boss_sewn[part]
		_boss_sewn[part] = 0.0
		if by_sewn > 0.0 and boss != null and boss.is_hostile():
			damage_source = Source.PATCHWORK
			boss.hit_part(part, by_sewn)
			damage_source = Source.HORDE
	_boss_pending_parts = 0


func _flush_strong_hit() -> void:
	if _strong_hit_strength <= 0.0:
		return
	EventBus.strong_hit.emit(_strong_hit_position, _strong_hit_strength)
	_strong_hit_strength = 0.0


func _note_strong_hit(at: Vector3, strength: float) -> void:
	if strength > _strong_hit_strength:
		_strong_hit_strength = strength
		_strong_hit_position = at


func _flush_guardian_damage() -> void:
	if _guardian_pending_damage <= 0.0:
		return
	last_guardian_damage = _guardian_pending_damage
	_guardian_pending_damage = 0.0
	if guardian != null:
		guardian.take_damage(last_guardian_damage, _guardian_pending_source)


## Keeps the Legion Force totals and the (type, level) ally counts. Called for allies only.
func _add_force(i: int, sign_value: int) -> void:
	if _guest[i] != 0:
		return
	var f: int = force_for_level(_level[i]) * sign_value
	legion_force += f
	_force_by_type[_type[i]] += f
	# Elite allies never fuse (they would lose their size), so they are not counted here.
	if (_flags[i] & FLAG_ELITE) == 0:
		_count_by_type_level[_type[i] * _level_slots + clampi(_level[i], 1, _level_slots - 1)] += sign_value


## Lowest level of [param type_index] with enough allies to fuse, or -1.
func _fusible_level(type_index: int) -> int:
	for level: int in range(1, mini(fusion_top, _level_slots)):
		if _count_by_type_level[type_index * _level_slots + level] >= fusion_need:
			return level
	return -1


func _formation_from_config() -> FormationData:
	var f: FormationData = FormationData.new()
	f.id = &"fallback"
	f.shape = FormationData.Shape.RING
	f.ring_radius = config.ally_ring_radius
	f.ring_spread = config.ally_ring_spread
	f.leash_radius = config.ally_leash_radius
	f.aggro_radius = config.ally_aggro_radius
	return f


func _flush_kills() -> void:
	var k: int = 0
	while k < _kill_queue_count:
		_resolve_death(_kill_queue[k])
		k += 1
	_kill_queue_count = 0


func _resolve_death(i: int) -> void:
	if _alive[i] == 0:
		return
	var type_index: int = _type[i]
	var unit: UnitData = unit_types[type_index]
	var p: Vector3 = _position[i]
	if _team[i] == TEAM_ENEMY:
		if (_flags[i] & FLAG_ELITE) != 0:
			# Elites always convert, wherever they fall (design section 4); counts as inside.
			var outer_dying: int = dying_index
			dying_index = i
			dying_elite = true
			EventBus.enemy_killed.emit(unit.id, p, true)
			dying_elite = false
			EventBus.elite_defeated.emit(unit.id, p)
			dying_index = outer_dying
			if _convert_with_room(i, &"elite"):
				return
			_free_unit(i)
			return
		var dx: float = p.x - aura_center.x
		var dz: float = p.z - aura_center.z
		var inside: bool = aura_radius > 0.0 and dx * dx + dz * dz <= aura_radius * aura_radius
		var power: StringName = frees_as
		var blessed: bool = (_flags[i] & FLAG_BLESSED) != 0 or power != &""
		# A listener may save this enemy (convert_dying). Kills set off by the listeners come
		# back here, so the state is kept on the stack.
		var outer: bool = _resolving_enemy
		var outer_source: StringName = _rescue_source
		_resolving_enemy = true
		_rescue_source = &""
		_dying[i] = 1
		var burned_before: bool = dying_burned
		var controlled_before: bool = dying_controlled
		dying_burned = damage_is_fire
		dying_controlled = _status_until[i] > sim_time
		EventBus.enemy_killed.emit(unit.id, p, inside or blessed)
		dying_burned = burned_before
		dying_controlled = controlled_before
		var rescue: StringName = _rescue_source
		_resolving_enemy = outer
		_rescue_source = outer_source
		if rescue != &"" and not inside and not blessed and _convert_with_room(i, rescue):
			return
		if inside or blessed:
			var by_light: StringName = &"aura" if dx * dx + dz * dz <= _usual_aura_radius * _usual_aura_radius or not guardian_active else ChimeSystem.SOURCE
			if _convert_with_room(i, power if power != &"" else (by_light if inside else &"totem")):
				return
		# The Retalhos it leaves are pickups on the ground (LuzPickups listens to enemy_killed).
		_free_unit(i)
	else:
		var minion: bool = (_flags[i] & FLAG_MINION) != 0
		if _guest[i] == SEWN:
			_free_unit(i)
			sewn_fell.emit(i, p)
			return
		_free_unit(i)
		dying_is_minion = minion
		EventBus.ally_died.emit(unit.id, p)
		dying_is_minion = false


## Converts, or with the horde full fuses the most numerous type to make room first.
func _convert_with_room(i: int, source: StringName) -> bool:
	if convert_unit(i, source):
		return true
	return ally_count - guest_count >= ally_cap and ally_cap > 0 and fuse_most_numerous() and convert_unit(i, source)


func _free_unit(i: int) -> void:
	if _alive[i] == 0:
		return
	if _team[i] == TEAM_ENEMY and (_flags[i] & FLAG_ELITE) != 0:
		enemy_elite_count -= 1
	if _team[i] == TEAM_ENEMY and (_flags[i] & FLAG_HUNTER) != 0:
		hunter_count -= 1
	_alive[i] = 0
	_dying[i] = 0
	if _team[i] == TEAM_ALLY:
		ally_count -= 1
		_add_force(i, -1)
		if _guest[i] != 0:
			if _guest[i] == SEWN:
				sewn_count -= 1
			_guest[i] = 0
			guest_count -= 1
	else:
		enemy_count -= 1
	# Swap-remove from the compact alive list.
	var pos_in_list: int = _alive_list_pos[i]
	_alive_count -= 1
	var last: int = _alive_list[_alive_count]
	_alive_list[pos_in_list] = last
	_alive_list_pos[last] = pos_in_list
	_alive_list_pos[i] = -1
	_release_render_slot(i)
	if _hidden == i:
		_hidden = -1
	_guard_seat[i] = -1
	_errand[i] = 0.0
	_target[i] = NO_TARGET
	_free[_free_count] = i
	_free_count += 1


func _clear_motion(i: int) -> void:
	_lunge_time[i] = 0.0
	_lunge_total[i] = 0.0
	_lunge_arc[i] = 0.0
	_lunge_vel[i] = Vector3.ZERO
	_hit_mult[i] = 1.0
	_pull_time[i] = 0.0
	_pull_dps[i] = 0.0
	_charging[i] = 0
	_charge_left[i] = 0.0
	_aim_until[i] = 0.0


func _clear_status(i: int) -> void:
	_status_until[i] = 0.0
	_status_shown[i] = 0
	_buff_until[i] = 0.0
	_stun[i] = 0.0
	_root[i] = 0.0
	_confusion[i] = 0.0
	_slow[i] = 0.0


func _level_scale(i: int) -> float:
	var size: float = (1.0 + config.size_per_level * float(_level[i] - 1)) * _size_mult[i]
	return size * _growth if _team[i] == TEAM_ALLY else size


func _unit_height(i: int) -> float:
	var ty: int = _type[i]
	return _type_fly_height[ty] + _type_half_height[ty] * _level_scale(i)


func _clamp_to_arena(p: Vector3, body: float) -> Vector3:
	var limit: float = _half_size - body
	return Vector3(clampf(p.x, -limit, limit), p.y, clampf(p.z, -limit, limit))


func _cell_coord(world: float) -> int:
	return clampi(int((world + _half_size) * _inv_cell), 0, _grid_cols - 1)


# ---------------------------------------------------------------------------
# Rendering
# ---------------------------------------------------------------------------

## The drawn units of a type are always the first ones of its MultiMesh, with no empty place
## between them: an empty place costs as many triangles as a creature.
func _take_render_slot(i: int) -> void:
	var ty: int = _type[i]
	var slot: int = _slot_high[ty]
	_slot_high[ty] = slot + 1
	_render_slot[i] = slot
	_slot_owner[ty * _capacity + slot] = i
	_reset_slot(ty, slot)


## The last unit of the type takes the place that is left.
func _release_render_slot(i: int) -> void:
	var ty: int = _type[i]
	var slot: int = _render_slot[i]
	if slot < 0:
		return
	var last: int = _slot_high[ty] - 1
	_slot_high[ty] = last
	_render_slot[i] = -1
	if last != slot:
		var moved: int = _slot_owner[ty * _capacity + last]
		_slot_owner[ty * _capacity + slot] = moved
		_render_slot[moved] = slot
		_render_dirty[moved] = 1
		_reset_slot(ty, slot)
	_slot_owner[ty * _capacity + last] = -1


## The instance appears where its unit is instead of sliding from its previous use. Each slot is
## queued once, so the queue never outgrows the number of slots even when units are spawned and
## removed many times between two ticks.
func _reset_slot(ty: int, slot: int) -> void:
	if _slot_reset_pending[ty * _capacity + slot] == 0:
		_slot_reset_pending[ty * _capacity + slot] = 1
		_pending_reset_type[_pending_reset_count] = ty
		_pending_reset_slot[_pending_reset_count] = slot
		_pending_reset_count += 1


func _write_render_buffers() -> void:
	if not drawing:
		for k: int in _pending_reset_count:
			_slot_reset_pending[_pending_reset_type[k] * _capacity + _pending_reset_slot[k]] = 0
		_pending_reset_count = 0
		return
	var ally_color: Color = config.ally_color
	var flash_scale: float = 1.0 / maxf(config.absorb_flash_seconds, 0.001)
	for ty: int in _type_count:
		# Take the buffer out of the array so writes happen in place (no copy-on-write).
		var buf: PackedFloat32Array = _buffers[ty]
		_buffers[ty] = PackedFloat32Array()
		var base: int = ty * _capacity
		var high: int = _slot_high[ty]
		for s: int in high:
			var o: int = s * FLOATS_PER_INSTANCE
			var unit_owner: int = _slot_owner[base + s]
			var p: Vector3 = _position[unit_owner]
			buf[o + 3] = p.x
			buf[o + 7] = p.y
			buf[o + 11] = p.z
			if _jump_until[unit_owner] > sim_time:
				var u: float = 1.0 - (_jump_until[unit_owner] - sim_time) / config.big_jump_seconds
				buf[o + 7] += config.big_jump_height * absf(sin(u * PI * 1.5)) * (1.0 - u * 0.5)
			var f: Vector2 = _facing[unit_owner]
			buf[o + 18] = f.x
			buf[o + 19] = f.y
			if _render_dirty[unit_owner] != 0:
				_render_dirty[unit_owner] = 0
				var sc: float = _level_scale(unit_owner)
				buf[o] = sc
				buf[o + 1] = 0.0
				buf[o + 2] = 0.0
				buf[o + 4] = 0.0
				buf[o + 5] = sc
				buf[o + 6] = 0.0
				buf[o + 8] = 0.0
				buf[o + 9] = 0.0
				buf[o + 10] = sc
				var is_enemy: bool = _team[unit_owner] == TEAM_ENEMY
				var hunting: bool = (_flags[unit_owner] & FLAG_HUNTER) != 0
				var color: Color = _type_color[ty] if is_enemy else ally_color
				if hunting and hunter_config != null:
					color = hunter_config.color
				buf[o + 12] = color.r
				buf[o + 13] = color.g
				buf[o + 14] = color.b
				buf[o + 15] = _flash[unit_owner] * flash_scale
				buf[o + 16] = _phase[unit_owner]
				# Code = team + 2 * (level - 1) + 8 * elite + 16 * blessed (Totem glow)
				# + 32 * status shown (1 held, 2 confused, 3 slowed) + 128 * hunter + 256 *
				# golden elite, plus the
				# conversion drain (0..1) in the fractional part.
				var code: float = (1.0 if is_enemy else 0.0) + 2.0 * float(_level[unit_owner] - 1)
				if (_flags[unit_owner] & FLAG_ELITE) != 0:
					code += 8.0
				if (_flags[unit_owner] & FLAG_BLESSED) != 0:
					code += 16.0
				if hunting:
					code += 128.0
				if (_flags[unit_owner] & FLAG_GOLDEN) != 0:
					code += 256.0
				code += 32.0 * float(_status_shown[unit_owner])
				var drain_total: float = _drain_total[unit_owner]
				if drain_total > 0.0:
					code += clampf(_drain_time[unit_owner] / drain_total, 0.0, 1.0) * 0.98
				buf[o + 17] = code
		if _hidden >= 0 and _type[_hidden] == ty and _render_slot[_hidden] >= 0:
			var h: int = _render_slot[_hidden] * FLOATS_PER_INSTANCE
			buf[h] = 0.0
			buf[h + 5] = 0.0
			buf[h + 10] = 0.0
			_render_dirty[_hidden] = 1
		_buffers[ty] = buf
		var mm: MultiMesh = _multimeshes[ty]
		mm.visible_instance_count = high
		mm.buffer = buf
	for k: int in _pending_reset_count:
		var reset_type: int = _pending_reset_type[k]
		var reset_slot: int = _pending_reset_slot[k]
		_slot_reset_pending[reset_type * _capacity + reset_slot] = 0
		if reset_slot < _slot_high[reset_type]:
			_multimeshes[reset_type].reset_instance_physics_interpolation(reset_slot)
	_pending_reset_count = 0
	_write_threads()


## The thread of each enemy; the one of a toy that was just freed is cut while its colours come
## back (the drain).
func _write_threads() -> void:
	var crowding: float = ToyThreads.crowding(enemy_count)
	var short: float = lerpf(ToyThreads.LONG, ToyThreads.SHORT, crowding)
	var short_light: float = lerpf(1.0, 0.8, crowding)
	var long_light: float = lerpf(1.0, 0.7, crowding)
	var used: int = 0
	var threads: ToyThreads = _threads
	for i: int in _capacity:
		var cut: float = 0.0
		if _alive[i] == 0 or i == _hidden:
			threads.hide_thread(i)
			continue
		if _team[i] != TEAM_ENEMY:
			if _drain_total[i] <= 0.0 or _drain_time[i] <= 0.0:
				threads.hide_thread(i)
				continue
			cut = clampf(1.0 - _drain_time[i] / _drain_total[i], 0.01, 1.0)
		var elite: bool = (_flags[i] & FLAG_ELITE) != 0
		var marked: bool = (_flags[i] & FLAG_BLESSED) != 0
		var long: bool = elite or i % ToyThreads.LONG_ONE_IN == 0
		var scale_now: float = _level_scale(i)
		var half: float = _type_half_height[_type[i]] * scale_now
		var p: Vector3 = _position[i]
		p.y -= half
		threads.put(i, p, 2.0 if elite else 1.0, 1.0 if elite else (long_light if long else short_light), _phase[i], cut, half * 2.04, ToyThreads.LONG * (1.4 if elite else 1.0) if long else short, marked)
		used = i + 1
	threads.send(used)


# ---------------------------------------------------------------------------
# Setup helpers
# ---------------------------------------------------------------------------

func _allocate_units() -> void:
	var n: int = _capacity
	damage_by_type = _floats(_type_count)
	kills_by_type = _ints(_type_count, 0)
	_hidden = -1
	_alive = _bytes(n)
	_dying = _bytes(n)
	_team = _bytes(n)
	_flags = _bytes(n)
	_render_dirty = _bytes(n)
	_guest = _bytes(n)
	guest_count = 0
	sewn_count = 0
	_lent_force = 0
	_type = _ints(n, 0)
	_level = _ints(n, 1)
	_target = _ints(n, NO_TARGET)
	_render_slot = _ints(n, -1)
	_unit_cell = _ints(n, 0)
	_alive_list = _ints(n, 0)
	_alive_list_pos = _ints(n, -1)
	_kill_queue = _ints(n, 0)
	_kill_queue_team = _bytes(n)
	_position = PackedVector3Array()
	_position.resize(n)
	_velocity = PackedVector3Array()
	_velocity.resize(n)
	_facing = PackedVector2Array()
	_facing.resize(n)
	_hp = _floats(n)
	_max_hp = _floats(n)
	_attack_cd = _floats(n)
	_ability_cd = _floats(n)
	_stun = _floats(n)
	_root = _floats(n)
	_confusion = _floats(n)
	_slow = _floats(n)
	_status_until = _floats(n)
	_status_shown = _bytes(n)
	_buff_until = _floats(n)
	_buff_damage = _floats(n)
	_charging = _bytes(n)
	_charge_left = _floats(n)
	_pull_dps = _floats(n)
	_charge_buffer = _ints(n, 0)
	_vortex_at = PackedVector3Array()
	_vortex_at.resize(VORTEX_MEMORY)
	_vortex_time = _floats(VORTEX_MEMORY)
	_vortex_time.fill(LONG_AGO)
	_vortex_next = 0
	_vortex_merge_pending = false
	_phase = _floats(n)
	_damage = _floats(n)
	_flash = _floats(n)
	_jump_until = _floats(n)
	_lunge_time = _floats(n)
	_lunge_total = _floats(n)
	_lunge_arc = _floats(n)
	_lunge_vel = PackedVector3Array()
	_lunge_vel.resize(n)
	_hit_mult = _floats(n)
	_hit_mult.fill(1.0)
	_size_mult = _floats(n)
	_size_mult.fill(1.0)
	_drain_time = _floats(n)
	_drain_total = _floats(n)
	_leader = PackedInt32Array()
	_leader.resize(n)
	_leader.fill(-1)
	_guard_seat = _ints(n, -1)
	_errand = _floats(n)
	_errand_at = PackedVector3Array()
	_errand_at.resize(n)
	_boss_part = _ints(n, 0)
	_guard_owner = _ints(MAX_GUARDS, -1)
	_guard_timer = 0.0
	_pull_time = _floats(n)
	_pull_speed = _floats(n)
	_pull_center = PackedVector3Array()
	_pull_center.resize(n)
	_absorb_buffer = _ints(ABSORB_CANDIDATES, 0)
	_absorb_times = _floats(maxi(config.absorb_max_per_second, 0))
	_absorb_times.fill(LONG_AGO)
	_absorb_next = 0
	_aim_until = _floats(n)
	_pull_buffer = _ints(PULL_CANDIDATES, 0)
	_fusion_buffer = _ints(maxi(config.fusion_count, 1) + 1, 0)
	# Free list as a stack: the lowest index is handed out first.
	_free = _ints(n, 0)
	for k: int in n:
		_free[k] = n - 1 - k
	_free_count = n
	_alive_count = 0
	_kill_queue_count = 0


func _setup_grid() -> void:
	_half_size = arena_data.half_size()
	_grid_cols = maxi(int(ceilf(arena_data.size / config.grid_cell_size)), 2)
	_grid_cells = _grid_cols * _grid_cols
	_inv_cell = 1.0 / config.grid_cell_size
	_cell_count = _ints(TEAM_COUNT * _grid_cells, 0)
	_cell_start = _ints(TEAM_COUNT * (_grid_cells + 1), 0)
	for t: int in TEAM_COUNT:
		for c: int in _grid_cells + 1:
			_cell_start[t * (_grid_cells + 1) + c] = t * _capacity
	_cell_items = _ints(TEAM_COUNT * _capacity, 0)
	_slot_x = _floats(TEAM_COUNT * _capacity)
	_slot_z = _floats(TEAM_COUNT * _capacity)
	_slot_sep = _floats(TEAM_COUNT * _capacity)
	_slot_flies = _bytes(TEAM_COUNT * _capacity)


func _setup_obstacles() -> void:
	_obstacle_center = PackedVector2Array()
	_obstacle_radius = PackedFloat32Array()
	for obstacle: ArenaObstacle in arena_data.obstacles:
		if obstacle != null:
			_obstacle_center.append(obstacle.center)
			_obstacle_radius.append(obstacle.radius)
	var margin: float = 0.0
	for unit: UnitData in unit_types:
		margin = maxf(margin, unit.body_radius)
	margin += 0.5
	# Bucket each obstacle into every cell its circle (grown by the largest body) touches.
	var cell_size: float = config.grid_cell_size
	_cell_obstacle_start = _ints(_grid_cells + 1, 0)
	var items: PackedInt32Array = PackedInt32Array()
	for c: int in _grid_cells:
		_cell_obstacle_start[c] = items.size()
		var gx: int = c % _grid_cols
		var gz: int = int(float(c) / float(_grid_cols))
		var min_x: float = -_half_size + float(gx) * cell_size
		var min_z: float = -_half_size + float(gz) * cell_size
		for o: int in _obstacle_center.size():
			var oc: Vector2 = _obstacle_center[o]
			var nearest_x: float = clampf(oc.x, min_x, min_x + cell_size)
			var nearest_z: float = clampf(oc.y, min_z, min_z + cell_size)
			var reach: float = _obstacle_radius[o] + margin
			if Vector2(oc.x - nearest_x, oc.y - nearest_z).length_squared() <= reach * reach:
				items.append(o)
	_cell_obstacle_start[_grid_cells] = items.size()
	_cell_obstacle_items = items


func _cache_types() -> void:
	var n: int = _type_count
	_type_speed = _floats(n)
	_type_damage = _floats(n)
	_type_range = _floats(n)
	_type_interval = _floats(n)
	_type_separation = _floats(n)
	_type_body = _floats(n)
	_type_hp = _floats(n)
	_type_half_height = _floats(n)
	_type_fly_height = _floats(n)
	_type_flies = _bytes(n)
	_type_color = PackedColorArray()
	_type_color.resize(n)
	_force_by_type = _ints(n, 0)
	_level_slots = maxi(config.max_level, 1) + 1 + EXTRA_LEVELS
	set_fusion_rules(false, 0, 0)
	_count_by_type_level = _ints(n * _level_slots, 0)
	_type_ability.clear()
	_type_projectile.clear()
	_type_ability_trigger = _floats(n)
	_type_ability_min = _floats(n)
	_type_lifesteal = _floats(n)
	_type_untargeted = _bytes(n)
	_type_charge.clear()
	_type_stat = _floats(n * UNIT_STATS)
	_confused_bonus = 0.0
	for t: int in n:
		var unit: UnitData = unit_types[t]
		_type_speed[t] = unit.move_speed
		_type_damage[t] = unit.damage
		_type_range[t] = unit.attack_range
		_type_interval[t] = unit.attack_interval
		_type_separation[t] = unit.separation_radius
		_type_body[t] = unit.body_radius
		_type_hp[t] = unit.max_hp
		_type_half_height[t] = unit.body_height * 0.5
		_type_fly_height[t] = unit.fly_height if unit.flies else 0.0
		_type_flies[t] = 1 if unit.flies else 0
		_type_color[t] = unit.base_color
		var active: AbilityData = null
		for ability: AbilityData in unit.abilities:
			if ability == null:
				continue
			_type_lifesteal[t] += ability.lifesteal_per_hit()
			if active == null and ability.is_active():
				active = ability
		_type_ability.append(active)
		if active != null:
			_type_ability_trigger[t] = active.trigger_range
			_type_ability_min[t] = active.min_range
			_type_untargeted[t] = 0 if active.needs_target() else 1
		_type_charge.append(active as ChargeAbility)
		_type_projectile.append(unit.enemy_projectile)


func _setup_rendering() -> void:
	for child: Node in get_children():
		if child is MultiMeshInstance3D:
			remove_child(child)
			child.queue_free()
	_multimeshes.clear()
	_materials.clear()
	_outlines.clear()
	_buffers.clear()
	var n: int = _capacity
	_slot_owner = _ints(_type_count * n, -1)
	_slot_high = _ints(_type_count, 0)
	_pending_reset_type = _ints(_type_count * n, 0)
	_pending_reset_slot = _ints(_type_count * n, 0)
	_pending_reset_count = 0
	_slot_reset_pending = _bytes(_type_count * n)
	var bounds: AABB = AABB(Vector3(-_half_size - 1.0, -1.0, -_half_size - 1.0), Vector3(_half_size * 2.0 + 2.0, 8.0, _half_size * 2.0 + 2.0))
	for t: int in _type_count:
		var unit: UnitData = unit_types[t]
		# Copies: every crowd writes its own aura position and colours.
		var material: ShaderMaterial = ShaderMaterial.new()
		var outline: ShaderMaterial = ShaderMaterial.new()
		if unit.material != null and unit.mesh != null:
			material = unit.material.duplicate() as ShaderMaterial
			outline = material.next_pass.duplicate() as ShaderMaterial
			material.next_pass = null
		else:
			push_error("CrowdManager: unit type %s has no mesh or material" % unit.id)
		for pass_material: ShaderMaterial in [material, outline]:
			pass_material.set_shader_parameter(PARAM_BODY_HALF_HEIGHT, _type_half_height[t])
			if elite_config != null:
				pass_material.set_shader_parameter(PARAM_ELITE_COLOR, elite_config.aura_color)
		material.set_shader_parameter(PARAM_ENEMY_COLOR, _type_color[t])
		_outlines.append(outline)
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.instance_count = n
		mm.visible_instance_count = 0
		mm.custom_aabb = bounds
		var buf: PackedFloat32Array = _floats(n * FLOATS_PER_INSTANCE)
		mm.buffer = buf
		var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
		instance.name = "Units_%s" % unit_types[t].id
		instance.multimesh = mm
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
		_multimeshes.append(mm)
		_materials.append(material)
		_buffers.append(buf)
	_threads = ToyThreads.new()
	_threads.setup(n)
	add_child(_threads)
	apply_quality(Settings.quality)
	if not Settings.quality_changed.is_connected(apply_quality):
		Settings.quality_changed.connect(apply_quality)


static func _bytes(n: int) -> PackedByteArray:
	var a: PackedByteArray = PackedByteArray()
	a.resize(n)
	a.fill(0)
	return a


static func _ints(n: int, value: int) -> PackedInt32Array:
	var a: PackedInt32Array = PackedInt32Array()
	a.resize(n)
	a.fill(value)
	return a


static func _floats(n: int) -> PackedFloat32Array:
	var a: PackedFloat32Array = PackedFloat32Array()
	a.resize(n)
	a.fill(0.0)
	return a
