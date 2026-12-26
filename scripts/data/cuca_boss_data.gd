class_name CucaBossData
extends BossData
## The Cuca (wave 15). Phase 1: area spells and cauldrons that take allies back. Phase 2
## (below fury_threshold of her hp): the cauldrons light up again and she calls a mirror
## army; every cauldron destroyed purifies its share of it.

@export_group("Movement")
## She stays about this far from the Guardian.
@export_range(1.0, 30.0, 0.5, "suffix:m") var keep_distance: float = 9.0
@export_range(0.0, 5.0, 0.1, "suffix:m") var keep_tolerance: float = 1.5

@export_group("Cauldrons")
@export var cauldron_positions: PackedVector3Array = PackedVector3Array([Vector3(-9, 0, -7), Vector3(9, 0, -7), Vector3(0, 0, 10)])
@export_range(1.0, 100000.0, 1.0) var cauldron_hp: float = 700.0
@export_range(0.2, 6.0, 0.05, "suffix:m") var cauldron_radius: float = 1.1
## Every corrupt_interval, after corrupt_warning seconds of a ring on the ground, the
## corrupt_count allies nearest to the cauldron within corrupt_radius turn against you.
@export_range(0.5, 60.0, 0.1, "suffix:s") var corrupt_interval: float = 5.0
@export_range(0.0, 10.0, 0.05, "suffix:s") var corrupt_warning: float = 1.2
@export_range(0.5, 20.0, 0.1, "suffix:m") var corrupt_radius: float = 5.0
@export_range(0, 100, 1) var corrupt_count: int = 4
@export var corrupt_ring: GroundEffectData
@export var corrupt_sfx: StringName = &"boss_growl"
@export var break_sfx: StringName = &"elite_fall"

@export_group("A way back")
## With no more allies than this (the holey sock: with less than rescue_bonus of the most that
## the freed toys give her), every box, open or broken, throws toys with the thread almost
## loose: they fall at a touch and are set free wherever they are.
@export_range(0, 50, 1) var rescue_crew: int = 6
@export_range(0.0, 1.0, 0.05) var rescue_bonus: float = 0.5
@export_range(1.0, 60.0, 0.5, "suffix:s") var rescue_interval: float = 6.0
## Toys of each box, their level, and their life and damage compared with a common enemy.
@export_range(0, 20, 1) var rescue_count: int = 2
@export_range(1, 3, 1) var rescue_level: int = 2
@export_range(0.01, 1.0, 0.01) var rescue_hp: float = 0.05
@export_range(0.0, 1.0, 0.05) var rescue_damage: float = 0.3

## The night cannot last forever: after this long in the fight her own threads start to snap, and
## she loses this share of her life per second, whatever the sock does.
@export_range(30.0, 600.0, 5.0, "suffix:s") var snap_seconds: float = 120.0
@export_range(0.0, 0.1, 0.001) var snap_per_second: float = 0.009
@export var snap_text_key: StringName = &"TOAST_THREADS_SNAP"

@export_group("Phase 2: mirror army")
## Hp of the cauldrons when they light up again (fraction of cauldron_hp).
@export_range(0.0, 1.0, 0.05) var relight_hp_fraction: float = 0.8
## Design section 8: min(60% of the Legion Force, 150 bodies), from the current horde.
@export_range(0.0, 2.0, 0.01) var mirror_force_fraction: float = 0.6
@export_range(0, 500, 1) var mirror_max_bodies: int = 150
## With a full horde the army has at least this many bodies (a smaller horde, in proportion):
## veterans come as several lower copies with the same Force.
@export_range(0, 500, 1) var mirror_min_bodies: int = 100
## Hp and damage of the copies compared with the player's units (no wave bonus). They are
## tougher than the originals: killing them one by one is slow, breaking the cauldrons is
## not (the key decision of the fight).
@export_range(0.05, 20.0, 0.05) var mirror_hp: float = 4.0
@export_range(0.05, 5.0, 0.05) var mirror_damage: float = 1.0
@export_range(1, 150, 1) var mirror_per_tick: int = 4
@export_range(1.0, 30.0, 0.5, "suffix:m") var mirror_spread: float = 8.0
## Giant text of the second phase.
@export var phase2_text_key: StringName = &"BOSS_CUCA_PHASE2"
@export_range(0.5, 10.0, 0.1, "suffix:s") var phase2_text_seconds: float = 2.4
