class_name SerpentBossData
extends BossData
## Boitatá: a fire serpent. The head moves and the segments follow its path; the body burns
## what touches it (contact_damage per contact_interval, at most contact_max_targets).

@export_group("Serpent body")
@export_range(3, 40, 1) var segment_count: int = 22
@export_range(0.3, 4.0, 0.05, "suffix:m") var segment_spacing: float = 1.25
@export_range(0.2, 3.0, 0.05, "suffix:m") var segment_radius: float = 0.75
## Size of the last segment compared with the first.
@export_range(0.1, 1.0, 0.05) var tail_scale: float = 0.4
@export var enemy_color: Color = Color(0.85, 0.15, 0.75)
@export var ally_color: Color = Color(1.0, 0.72, 0.2)

@export_group("Circling the Guardian")
## Between two attacks the head circles the Guardian at this distance (speed: move_speed).
@export_range(2.0, 25.0, 0.1, "suffix:m") var circle_radius: float = 9.0
## How fast the head can turn.
@export_range(0.5, 20.0, 0.1, "suffix:rad/s") var turn_speed: float = 4.0

@export_group("As a legendary ally: ring of fire")
## It orbits the horde on the edge of the Aura de Luz (fraction of the aura radius, at least
## ally_orbit_min), so what it burns joins the legion.
@export_range(0.1, 3.0, 0.05) var ally_orbit_aura: float = 0.95
@export_range(1.0, 20.0, 0.1, "suffix:m") var ally_orbit_min: float = 4.5
@export_range(0.0, 10.0, 0.1, "suffix:m") var ally_burn_reach: float = 1.2
@export_range(0.0, 1000.0, 0.5) var ally_burn_damage: float = 12.0
@export_range(0.05, 5.0, 0.05, "suffix:s") var ally_burn_interval: float = 0.4
