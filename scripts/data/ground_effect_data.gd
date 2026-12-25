class_name GroundEffectData
extends Resource
## A zone on the ground (GroundEffects): backward footprints, fire trails, acid pools,
## corrupted ground... It affects the units of the other team that stand in it. The same
## system runs every kind; a new zone is just another .tres.

## RING is a wave that opens from the centre to the edge during the lifetime; ROOTS is the
## rope of the Boleadeira; FOREST, the roots of the Oferenda of the Curupiras, that run from
## the centre to the edge.
## WAX is a drip of hot wax with its flame.
enum Look { FIRE, FOOTPRINT, ACID, MAGIC, RING, ROOTS, FOREST, WAX }

@export var id: StringName = &""
@export_range(0.1, 40.0, 0.05, "suffix:m") var radius: float = 0.8
@export_range(0.1, 60.0, 0.1, "suffix:s") var lifetime: float = 3.0
## Seconds between two checks of who stands in it.
@export_range(0.05, 5.0, 0.05, "suffix:s") var tick_interval: float = 0.25
## Zones of this kind alive at once per team; above it the new one is not created.
@export_range(1, 400, 1) var max_active: int = 80
## Units it can affect before it disappears (0 = no limit).
@export_range(0, 1000, 1) var max_hits: int = 0

@export_group("Effect")
@export_range(0.0, 1000.0, 0.5) var damage_per_second: float = 0.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var confusion_seconds: float = 0.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var root_seconds: float = 0.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var slow_seconds: float = 0.0
## Damage to the Guardian standing in an enemy zone, once per check (allies do not absorb it).
@export_range(0.0, 100.0, 0.5) var guardian_damage: float = 0.0

@export_group("Look")
@export var look: Look = Look.FIRE
@export var ally_color: Color = Color(1.0, 0.65, 0.2)
@export var enemy_color: Color = Color(0.8, 0.2, 0.9)


## Fire of the player burns with the Efeitos of the run.
func burns() -> bool:
	return look == Look.FIRE or look == Look.WAX


## False for zones that are only a picture (rings).
func affects_units() -> bool:
	return damage_per_second > 0.0 or confusion_seconds > 0.0 or root_seconds > 0.0 or slow_seconds > 0.0 or guardian_damage > 0.0
