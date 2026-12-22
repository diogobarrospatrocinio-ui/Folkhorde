class_name CurseConfig
extends Resource
## Maldição da Cuca (design section 8): in some of the late waves (WaveData.cuca_curse_eligible)
## the Cuca shows up laughing in the sky and takes part of the horde back.

@export_range(0.0, 1.0, 0.01) var chance_per_wave: float = 0.15
@export_range(0.0, 1.0, 0.01) var horde_fraction: float = 0.25
## When it happens, in seconds into the wave.
@export_range(0.0, 120.0, 0.5, "suffix:s") var earliest_seconds: float = 14.0
@export_range(0.0, 120.0, 0.5, "suffix:s") var latest_seconds: float = 32.0
## She laughs this long before the curse falls (the player can brace), and then leaves.
@export_range(0.0, 10.0, 0.1, "suffix:s") var warning_seconds: float = 1.6
@export_range(0.1, 10.0, 0.1, "suffix:s") var stay_seconds: float = 1.4
## Allies taken per physics tick.
@export_range(1, 100, 1) var per_tick: int = 6
@export var text_key: StringName = &"CURSE_TITLE"
@export var sfx: StringName = &"boss_growl"
@export var color: Color = Color(0.85, 0.35, 1.0)
