class_name SerpentWeaponData
extends TrailWeaponData
## Trilha do Boitatá: the trail lives on its own as a serpent of fire that hunts the enemies.
## Its body is the chain of zones it leaves (spacing, radius and seconds of TrailWeaponData);
## without enemies around it circles the Guardian.

@export_group("Serpent")
@export_range(0.5, 40.0, 0.1, "suffix:m/s") var speed: float = 9.0
## How sharply it turns.
@export_range(10.0, 1440.0, 5.0, "suffix:°/s") var turn_speed: float = 240.0
## It only hunts enemies this close to the Guardian.
@export_range(1.0, 60.0, 0.5, "suffix:m") var leash: float = 13.0
@export_range(0.5, 20.0, 0.1, "suffix:m") var circle_radius: float = 3.5


func create_runtime() -> WeaponRuntime:
	return SerpentWeaponRuntime.new(self)
