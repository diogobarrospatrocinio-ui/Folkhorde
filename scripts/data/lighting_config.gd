class_name LightingConfig
extends Resource
## Light of the arena. Etapa 6: the placeholder sunrise of the victory (Etapa 7 adds the
## night-to-dawn gradient of the waves).

@export_group("Sunrise (victory)")
@export_range(0.1, 20.0, 0.1, "suffix:s") var sunrise_seconds: float = 3.0
@export var sunrise_light_color: Color = Color(1.0, 0.8, 0.45)
@export_range(0.0, 8.0, 0.05) var sunrise_light_energy: float = 1.5
@export var sunrise_ambient_color: Color = Color(1.0, 0.72, 0.42)
@export_range(0.0, 8.0, 0.05) var sunrise_ambient_energy: float = 1.2
@export var sunrise_sky_color: Color = Color(0.95, 0.55, 0.25)
@export var sunrise_flash_color: Color = Color(1.0, 0.85, 0.45)
@export_range(0.0, 1.0, 0.01) var sunrise_flash_alpha: float = 0.45
@export_range(0.05, 5.0, 0.05, "suffix:s") var sunrise_flash_seconds: float = 1.4
## From the fall of the Cuca to the victory screen.
@export_range(0.5, 30.0, 0.1, "suffix:s") var victory_scene_seconds: float = 6.0
@export_range(0.5, 30.0, 0.1, "suffix:s") var victory_text_seconds: float = 4.5
