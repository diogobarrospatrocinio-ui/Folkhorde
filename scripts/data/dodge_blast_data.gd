class_name DodgeBlastData
extends Resource
## The rule of the baby sock: leaving a marked attack at the last instant sets off a blast
## around it (DodgeBlast).

## The last moments of a mark she stands in are golden: leaving it then, always, is a dodge.
@export_range(0.05, 2.0, 0.01, "suffix:s") var window: float = 0.6
## Least time between two blasts.
@export_range(0.0, 10.0, 0.05, "suffix:s") var pause: float = 0.5
@export_range(0.5, 20.0, 0.1, "suffix:m") var radius: float = 5.0
@export_range(0.0, 1000.0, 0.5) var damage: float = 40.0
## Damage grows with the wave like the hp of the enemies.
@export var follows_enemy_hp: bool = true
@export_range(0.0, 5.0, 0.05, "suffix:s") var stun_seconds: float = 0.6
## Critical chance won with each dodge at the last instant (0.02 = 2%), until the wave ends,
## up to `crit_most`.
@export_range(0.0, 1.0, 0.005) var crit_per_dodge: float = 0.02
@export_range(0.0, 1.0, 0.01) var crit_most: float = 0.3
@export_group("Look")
## The balloon she leaves behind swells for this long and then bursts.
@export_range(0.0, 1.0, 0.01, "suffix:s") var swell_seconds: float = 0.15
## How hard the toys fly away from it.
@export_range(0.0, 30.0, 0.5) var push: float = 9.0
## Slow motion of a dodge (never with fewer effects), and the least time between two.
@export_range(0.0, 1.0, 0.01, "suffix:s") var slow_seconds: float = 0.2
@export_range(0.05, 1.0, 0.01) var slow_scale: float = 0.35
@export_range(0.0, 30.0, 0.1, "suffix:s") var slow_pause: float = 3.0
## Her very first mark gives this much more time, with a hint.
@export_range(0.0, 5.0, 0.1, "suffix:s") var first_mark_extra: float = 1.6
## The rattle when a mark turns golden.
@export var warning_sfx: StringName = &"baby_rattle"
@export var gum: Color = Color(1.0, 0.55, 0.66)
@export var color: Color = Color(1.0, 0.86, 0.45)
@export var sfx: StringName = &"baby_pop"
