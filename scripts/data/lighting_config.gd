class_name LightingConfig
extends Resource
## Light of the arena (design section 12.1): from the purple night of the first wave to the
## orange dawn of the last one, and the sunrise of the victory. The gradients and curves go
## from 0 (wave 1) to 1 (last_wave).

@export_group("Night to dawn")
@export_range(2, 99, 1) var last_wave: int = 15
## Each wave_started moves the light to the next step in this time.
@export_range(0.0, 60.0, 0.5, "suffix:s") var transition_seconds: float = 5.0
@export var light_color: Gradient
@export var light_energy: Curve
@export var ambient_color: Gradient
@export var ambient_energy: Curve
## Background and fog.
@export var sky_color: Gradient
## Low mist over the ground and among the trees.
@export var mist_color: Gradient
## How strong the fireflies are at the last wave (1 = like in the first night).
@export_range(0.0, 1.0, 0.05) var fireflies_at_dawn: float = 0.35
## Turn and drop of the light until the last wave (moon high, sun low).
@export_range(-180.0, 180.0, 1.0, "suffix:°") var sun_yaw_degrees: float = 40.0
@export_range(-60.0, 60.0, 1.0, "suffix:°") var sun_drop_degrees: float = 12.0

@export_group("Sunrise (victory)")
@export_range(0.1, 20.0, 0.1, "suffix:s") var sunrise_seconds: float = 3.0
@export var sunrise_light_color: Color = Color(1.0, 0.8, 0.45)
@export_range(0.0, 8.0, 0.05) var sunrise_light_energy: float = 1.5
@export var sunrise_ambient_color: Color = Color(1.0, 0.72, 0.42)
@export_range(0.0, 8.0, 0.05) var sunrise_ambient_energy: float = 1.2
@export var sunrise_sky_color: Color = Color(0.95, 0.55, 0.25)
@export var sunrise_mist_color: Color = Color(0.95, 0.72, 0.42)
@export var sunrise_flash_color: Color = Color(1.0, 0.85, 0.45)
@export_range(0.0, 1.0, 0.01) var sunrise_flash_alpha: float = 0.45
@export_range(0.05, 5.0, 0.05, "suffix:s") var sunrise_flash_seconds: float = 1.4
## The light crosses the arena in this time, in this direction (x, z).
@export_range(0.2, 20.0, 0.1, "suffix:s") var sweep_seconds: float = 2.6
@export var sweep_direction: Vector2 = Vector2(0.3, 1.0)
## The Cuca melts away in the light in this time.
@export_range(0.0, 10.0, 0.1, "suffix:s") var cuca_melt_seconds: float = 1.4
## From the fall of the Cuca to the victory screen.
@export_range(0.5, 30.0, 0.1, "suffix:s") var victory_scene_seconds: float = 6.0
@export_range(0.5, 30.0, 0.1, "suffix:s") var victory_text_seconds: float = 4.5


## 0 at wave 1, 1 at the last wave.
func progress(wave: int) -> float:
	return clampf(float(wave - 1) / float(maxi(last_wave - 1, 1)), 0.0, 1.0)
