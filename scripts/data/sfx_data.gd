class_name SfxData
extends Resource
## One sound effect (AudioManager). Limits keep mass events (50 conversions in one frame)
## from turning into noise: at most max_instances play at once and a new one needs
## min_interval since the last; each play gets a small random pitch change (cosmetic RNG).

@export var id: StringName = &""
@export var stream: AudioStream
## Audio bus: "SFX" for the game, "UI" for the menus.
@export var bus: StringName = &"SFX"
@export_range(-40.0, 12.0, 0.5, "suffix:dB") var volume_db: float = 0.0
@export_range(1, 16, 1) var max_instances: int = 3
@export_range(0.0, 2.0, 0.01, "suffix:s") var min_interval: float = 0.05
## Random pitch scale in 1 ± pitch_variation.
@export_range(0.0, 0.5, 0.01) var pitch_variation: float = 0.08
## Keep playing while the game is paused (shop, level-up, cinematics).
@export var plays_when_paused: bool = false
