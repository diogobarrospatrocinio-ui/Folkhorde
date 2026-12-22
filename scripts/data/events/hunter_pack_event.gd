class_name HunterPackEvent
extends WaveEventData
## "Matilha": several hunters arrive together, each from its own side.

@export var unit: UnitData
@export_range(1, 40, 1) var count: int = 4
@export_range(3.0, 40.0, 0.5, "suffix:m") var distance: float = 14.0


func start(director: ThreatDirector) -> void:
	var from: float = director.rng().randf() * TAU
	var g: Vector2 = director.guardian_ground()
	for k: int in count:
		var a: float = from + TAU * float(k) / float(count)
		director.spawn_hunter_near(unit, g + Vector2(cos(a), sin(a)) * distance)
