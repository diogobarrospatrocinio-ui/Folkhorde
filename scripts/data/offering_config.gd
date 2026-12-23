class_name OfferingConfig
extends Resource
## The Oferenda (design section 6.4): sacrifices Force of the most numerous type for a huge
## effect of that tribe.

@export_range(1, 99, 1) var unlock_wave: int = 6
## Force sacrificed.
@export_range(1, 1000, 1) var force_cost: int = 10
## The smallest cost that Dons and relics can reach.
@export_range(1, 100, 1) var min_force_cost: int = 4
## Seconds until an Oferenda that echoes comes back.
@export_range(0.1, 10.0, 0.05, "suffix:s") var echo_seconds: float = 1.6
@export_range(0.0, 600.0, 0.5, "suffix:s") var cooldown: float = 25.0
@export var offerings: Array[OfferingData] = []

@export_group("Look")
@export_range(0.0, 10.0, 0.1, "suffix:s") var text_seconds: float = 1.3
@export_range(10, 200, 1) var text_font_size: int = 80
@export var text_color: Color = Color(1.0, 0.75, 0.35)
@export_range(0.0, 1.0, 0.05) var trauma: float = 0.5
