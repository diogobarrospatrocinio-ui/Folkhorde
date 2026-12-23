class_name TribeConfig
extends Resource
## Every tribe bonus plus the rules shared by all tribes (design section 7 and 9).

@export var bonuses: Array[TribeBonusData] = []
@export var training: TrainingConfig
## Seconds between two checks of the thresholds.
@export_range(0.05, 5.0, 0.05, "suffix:s") var check_interval: float = 0.25

@export_group("HUD (only close to a threshold)")
## Nothing about tribes before this wave: the first one teaches only movement and the aura
## (design section 2). The bonuses work all the same.
@export_range(1, 15, 1) var first_wave: int = 2
## The text shows from this fraction of the next threshold (0.6 = from 6 of 9).
@export_range(0.0, 1.0, 0.05) var near_fraction: float = 0.65
## How long the "reached" line stays.
@export_range(0.0, 20.0, 0.1, "suffix:s") var reached_seconds: float = 3.5
@export_range(1, 6, 1) var max_lines: int = 2
