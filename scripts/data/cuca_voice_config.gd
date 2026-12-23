class_name CucaVoiceConfig
extends Resource
## The balloons of the Cuca (design section 7, "Personalidade"): her lines, how long each one
## stays and how rarely she speaks.

@export var lines: Array[VoiceLineData] = []
@export_range(0.5, 15.0, 0.1, "suffix:s") var seconds: float = 3.6
## Silence after a balloon (urgent lines ignore it).
@export_range(0.0, 120.0, 0.5, "suffix:s") var cooldown_seconds: float = 14.0
@export_range(0.05, 2.0, 0.01, "suffix:s") var pop_seconds: float = 0.22
@export var sfx: StringName = &"cuca_voice"
@export_group("Balloon")
@export_range(10, 80, 1) var font_size: int = 32
@export_range(200.0, 1200.0, 10.0, "suffix:px") var width: float = 520.0
@export var paper: Color = Color(0.97, 0.94, 1.0)
@export var ink: Color = Color(0.2, 0.05, 0.28)
@export var border: Color = Color(0.55, 0.15, 0.75)
## Height of her head over the ground (the tail of the balloon points there).
@export_range(0.0, 10.0, 0.1, "suffix:m") var head_height: float = 4.6
