class_name CrowdConfig
extends Resource
## Caps and tuning of the crowd simulation (CLAUDE.md section 6).

@export_group("Caps")
## Allies allowed at the start of a run (relics and boons raise it up to ally_cap_hard).
@export_range(0, 500, 1) var ally_cap_base: int = 80
@export_range(0, 500, 1) var ally_cap_hard: int = 120
## Highest limit any sock may ask for (the General).
@export_range(1, 400, 1) var ally_cap_most: int = 150
## Allies that make a pair with a weapon for the stat TEAMWORK.
@export_range(1, 100, 1) var teamwork_allies: int = 20
@export_range(0, 1000, 1) var enemy_cap: int = 250
## Extra slots beyond ally_cap_hard + enemy_cap (units dying this frame, future summons).
@export_range(0, 500, 1) var capacity_margin: int = 30

@export_group("Web overrides")
## Lower caps for the Web build if the Web benchmark (Etapa 4) needs them.
@export var use_web_overrides: bool = false
@export_range(0, 500, 1) var web_ally_cap_hard: int = 120
@export_range(1, 400, 1) var web_ally_cap_most: int = 150
@export_range(0, 1000, 1) var web_enemy_cap: int = 250

@export_group("Grid and targeting")
@export_range(0.5, 10.0, 0.1, "suffix:m") var grid_cell_size: float = 2.5
## Every unit re-evaluates its target once per interval...
@export_range(0.05, 2.0, 0.01, "suffix:s") var retarget_interval: float = 0.25
## ...with the units split into this many batches handled on different ticks.
@export_range(1, 60, 1) var retarget_batches: int = 15

@export_group("Steering")
## How fast units change velocity (m/s²).
@export_range(1.0, 200.0, 0.5, "suffix:m/s²") var acceleration: float = 30.0
## Fraction of the overlap between two units resolved per tick (0..1).
@export_range(0.0, 1.0, 0.01) var separation_strength: float = 0.35
## At most this many neighbours are considered for separation (cost cap in dense fights).
@export_range(1, 64, 1) var max_separation_neighbors: int = 10
## At most this many nearby units are looked at for separation, overlapping or not
## (cost cap when a crowd is packed in a few cells).
@export_range(4, 256, 1) var max_separation_scan: int = 32
## Separation is computed for 1 of every N units per tick, in turns (cost cap: it is the
## most expensive part of the simulation). Each unit's push is scaled by N (up to
## max_separation_strength), so the crowd spreads at about the same speed.
@export_range(1, 4, 1) var separation_stride: int = 2
@export_range(0.0, 1.0, 0.01) var max_separation_strength: float = 0.7
## Fraction of the overlap with a rock or log resolved per tick (1 = never inside).
@export_range(0.0, 1.0, 0.01) var obstacle_push_strength: float = 1.0

@export_group("Allies without a FormationData (tests, benchmark fallback)")
## Allies only chase enemies that are within this distance of the Guardian.
@export_range(1.0, 60.0, 0.5, "suffix:m") var ally_leash_radius: float = 4.5
## How far an ally looks for an enemy to chase.
@export_range(1.0, 60.0, 0.5, "suffix:m") var ally_aggro_radius: float = 6.0
## Idle allies gather on a loose ring around the Guardian.
@export_range(0.5, 20.0, 0.1, "suffix:m") var ally_ring_radius: float = 1.5
## Extra ring depth used as the horde grows.
@export_range(0.0, 20.0, 0.1, "suffix:m") var ally_ring_spread: float = 2.5
## Idle allies farther than this from their place around the Guardian run to catch up.
@export_range(0.0, 60.0, 0.5, "suffix:m") var ally_catchup_distance: float = 5.0
## Speed multiplier of an ally catching up with the Guardian.
@export_range(1.0, 5.0, 0.05) var ally_catchup_speed_multiplier: float = 2.2

@export_group("Guardian")
## Allies stay this far from the Guardian (body edge to its centre), so it is always seen.
@export_range(0.0, 5.0, 0.05, "suffix:m") var guardian_clearance: float = 1.1
## With more allies than this, the sock gets help to be seen: a light outline, an arrow above her
## and allies that fade when they stand in front of her.
@export_range(1, 200, 1) var sight_from: int = 25
## Allies that have to leave before that help goes away again, so that it does not blink.
@export_range(0, 20, 1) var sight_margin: int = 4
## Free space around her with a full crew (it grows from sight_from to sight_full allies).
@export_range(0.0, 5.0, 0.05, "suffix:m") var sight_clearance: float = 2.4
@export_range(2, 200, 1) var sight_full: int = 60
## How much of an ally in front of her disappears.
@export_range(0.0, 1.0, 0.01) var sight_fade: float = 0.82

@export_group("Combat")
## A melee hit aimed at the Guardian is taken by the closest ally within this distance
## of the Guardian (design section 6.1).
@export_range(0.0, 20.0, 0.1, "suffix:m") var absorb_radius: float = 3.0
## The horde takes at most this many hits in any second; the others reach the Guardian
## (coordinator rule, Etapa 8).
@export_range(0, 60, 1) var absorb_max_per_second: int = 2
## White flash of an enemy that starts to aim a marked attack.
@export_range(0.0, 2.0, 0.01, "suffix:s") var aim_flash_seconds: float = 0.3
## How long the ally that took the hit flashes.
@export_range(0.0, 2.0, 0.01, "suffix:s") var absorb_flash_seconds: float = 0.3
## Legion Force of one unit per level: level 1, 2, 3 (design section 6.2).
@export var legion_force_by_level: PackedInt32Array = PackedInt32Array([1, 3, 9])

@export_group("Statuses")
## Speed multiplier of a slowed unit.
@export_range(0.05, 1.0, 0.01) var slow_speed_multiplier: float = 0.55
## A confused unit walks backwards, away from its target, at this fraction of its speed.
@export_range(0.05, 2.0, 0.01) var confusion_speed_multiplier: float = 0.7
## Two vortices of the same army opened within this distance and time of each other merge
## into a tornado (Sacis, 27+ of Force).
@export_range(0.5, 20.0, 0.1, "suffix:m") var vortex_merge_distance: float = 5.0
@export_range(0.1, 10.0, 0.1, "suffix:s") var vortex_merge_seconds: float = 1.5

## White flash of an ally stolen by a cauldron of the Cuca.
@export_range(0.0, 2.0, 0.05, "suffix:s") var corruption_flash_seconds: float = 0.5

@export_group("Fusion (design section 6.2)")
## WHEN_FULL: 3 allies of the same type and level merge when a conversion finds the horde
## full (the design's "limite e fusão"). ALWAYS: they merge as soon as 3 exist.
enum FusionMode { WHEN_FULL, ALWAYS }
## A new Grandão jumps for joy (only looks).
@export_range(0.05, 3.0, 0.05, "suffix:s") var big_jump_seconds: float = 0.7
@export_range(0.0, 5.0, 0.05, "suffix:m") var big_jump_height: float = 1.1
@export var fusion_mode: FusionMode = FusionMode.WHEN_FULL
## How many identical allies merge into one veteran.
@export_range(2, 10, 1) var fusion_count: int = 3
@export_range(1, 10, 1) var max_level: int = 3
## Below this many allies, StatModifierData.Stat.LONE_HUNTER makes the weapons stronger.
## WEALTH counts once for every this many Retalhos kept, up to this much damage in all.
@export_range(1, 500, 1) var wealth_step: int = 10
@export_range(0.0, 5.0, 0.05) var wealth_most: float = 0.6
@export_range(0, 200, 1) var lone_allies: int = 40
## StatModifierData.Stat.CROWD_BOND counts once for every group of this many living allies.
@export_range(1, 100, 1) var bond_allies: int = 10
## Hp and damage multipliers per level (level 1, 2, 3 and the 4th of the Sangue Antigo):
## about 2.5x per level.
@export var level_hp_multiplier: PackedFloat32Array = PackedFloat32Array([1.0, 2.5, 6.25, 15.6])
@export var level_damage_multiplier: PackedFloat32Array = PackedFloat32Array([1.0, 2.5, 6.25, 15.6])

@export_group("Conversion and rewards")
@export var ally_color: Color = Color(1.0, 0.72, 0.2)
## Retalhos given when a Tesourada cuts a thread and there is no room left in the crew.
@export_range(0, 100, 1) var ally_cap_full_luz: int = 5
## Size bonus per level above 1 (+25%).
@export_range(0.0, 2.0, 0.01) var size_per_level: float = 0.25
## Outline of the common units (a second pass: twice the triangles). Turn it off only if a
## slow computer needs it: the golden outline of the convertible enemies goes with it.
@export var unit_outline: bool = true


## Multiplier of [param level] in [param table] (the last entry repeats past the end).
static func level_multiplier(table: PackedFloat32Array, level: int) -> float:
	if table.is_empty():
		return 1.0
	return table[clampi(level, 1, table.size()) - 1]


func effective_ally_cap_hard() -> int:
	return web_ally_cap_hard if _web() else ally_cap_hard


## Limit of the sock with the biggest horde (GuardianData.ally_cap_hard).
func effective_ally_cap_most() -> int:
	return web_ally_cap_most if _web() else ally_cap_most


func effective_enemy_cap() -> int:
	return web_enemy_cap if _web() else enemy_cap


func capacity() -> int:
	return maxi(maxi(ally_cap_hard, web_ally_cap_hard), effective_ally_cap_most()) + maxi(enemy_cap, web_enemy_cap) + capacity_margin


func _web() -> bool:
	return use_web_overrides and OS.has_feature("web")
