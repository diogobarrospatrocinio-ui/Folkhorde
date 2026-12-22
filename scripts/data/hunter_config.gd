class_name HunterConfig
extends Resource
## Hunters (Etapa 8): common enemies with a flag that ignore the horde. They pass between the
## allies, only chase the Guardian, and no ally takes their hit. Data of the crowd, no nodes.

@export_group("Stats")
@export_range(0.5, 5.0, 0.05) var size_multiplier: float = 1.25
## Times the normal unit's hp and damage (the wave bonus is already in them).
@export_range(0.1, 50.0, 0.1) var hp_multiplier: float = 4.0
@export_range(0.1, 10.0, 0.05) var damage_multiplier: float = 1.0
## Hunters all run at this speed, whatever their type: a little less than the Guardian's
## 6 m/s, so walking away works and standing still does not.
@export_range(0.5, 20.0, 0.1, "suffix:m/s") var speed: float = 5.0
## Speed gained per wave after the first wave with hunters.
@export_range(0.0, 1.0, 0.01, "suffix:m/s") var speed_per_wave: float = 0.05
@export_range(1, 15, 1) var first_wave: int = 4
## They come out this far from the Guardian, out of sight.
@export_range(5.0, 40.0, 0.5, "suffix:m") var spawn_distance: float = 17.0
## Damage multiplier of the horde's hits on a hunter (it slips between them).
@export_range(0.0, 1.0, 0.05) var damage_from_allies: float = 0.5
## After hitting the Guardian the hunter stops for this long: time to get away.
@export_range(0.0, 5.0, 0.05, "suffix:s") var rest_after_hit: float = 1.0

@export_group("Marked lunge")
## Close to the Guardian a hunter stops and lunges along a short marked line.
@export var lunge: HazardData
@export_range(0.5, 20.0, 0.1, "suffix:s") var lunge_interval: float = 2.6

@export_group("Look")
## Crimson instead of the enemy purple, with a red ring under the feet.
@export var color: Color = Color(0.95, 0.1, 0.08)
